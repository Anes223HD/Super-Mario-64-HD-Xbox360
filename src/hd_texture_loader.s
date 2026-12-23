# HD texture loader for an Xbox 360 build of sm64-port.  MIT licence.
# This is the source of the machine code embedded in make_sm64_hd.py (LOADER_HEX).
# Build (for reference):
#   clang -target powerpc64-freestanding -c hd_texture_loader.s -o l.o
#   ld.lld -Ttext=0x823bc468 -e hook l.o -o l.elf  --defsym=FOPEN=0x823a8be8 --defsym=FREAD=0x823a94c8 \
#          --defsym=FCLOSE=0x823a87b8 --defsym=MALLOC=0x823a7d68 --defsym=FREE=0x823a7e30 --defsym=UPLOAD_REST=0x821648e4
#   objcopy -O binary -j .text l.elf loader.bin
# The addresses belong to ONE specific build (see README.md).
.set MAXBYTES_HI, 4
# HD texture loader for upload_texture(r3 = rgba pixels, r4 = width, r5 = height)
# Looks for game:\hdtex\XXXXXXXX.bin where X = FNV-1a(width, height, pixels).
# Frame: 0x60 file header, 0x80 file name, 0xC8.. saved registers
.text
.globl hook
hook:
    mflr  12
    stw   12,-8(1)
    std   31,-16(1)
    std   30,-24(1)
    std   29,-32(1)
    std   28,-40(1)
    std   27,-48(1)
    std   26,-56(1)
    std   25,-64(1)
    std   24,-72(1)
    stwu  1,-0x100(1)
    mr    31,3                  # pixels
    mr    30,4                  # width
    mr    29,5                  # height
    li    28,0                  # our buffer

    mullw 9,30,29
    slwi  9,9,2                 # byte count
    cmplwi 9,0
    beq   call
    lis   10,MAXBYTES_HI
    cmplw 9,10
    bgt   call

    # hash
    lis   11,0x811c
    ori   11,11,0x9dc5
    lis   10,0x0100
    ori   10,10,0x0193
    srwi  0,30,8
    xor   11,11,0
    mullw 11,11,10
    clrlwi 0,30,24
    xor   11,11,0
    mullw 11,11,10
    srwi  0,29,8
    xor   11,11,0
    mullw 11,11,10
    clrlwi 0,29,24
    xor   11,11,0
    mullw 11,11,10
    mtctr 9
    addi  8,31,-1
1:  lbzu  0,1(8)
    xor   11,11,0
    mullw 11,11,10
    bdnz  1b

    # file name: copy template, then write 8 hex digits
    bl    5f                    # position independent address of the template
5:  mflr  8
    addi  8,8,template-5b-1
    addi  7,1,0x7f
    li    9,template_end-template
    mtctr 9
2:  lbzu  0,1(8)
    stbu  0,1(7)
    bdnz  2b
    addi  7,1,0x80+11           # just before the digits (after game:\hdtex\)
    li    9,8
    mtctr 9
3:  rotlwi 11,11,4
    clrlwi 10,11,28
    cmplwi 10,10
    blt   4f
    addi  10,10,7
4:  addi  10,10,48
    stbu  10,1(7)
    bdnz  3b

    addi  3,1,0x80
    bl    6f
6:  mflr  4
    addi  4,4,mode-6b
    bl    FOPEN
    mr.   27,3
    beq   call

    addi  3,1,0x60              # header: "HDTX", u16 width, u16 height
    li    4,1
    li    5,8
    mr    6,27
    bl    FREAD
    cmplwi 3,8
    bne   close
    lwz   0,0x60(1)
    lis   9,0x4844
    ori   9,9,0x5458
    cmplw 0,9
    bne   close
    lhz   25,0x64(1)
    lhz   24,0x66(1)
    mullw 26,25,24
    slwi  26,26,2
    cmplwi 26,0
    beq   close
    lis   10,MAXBYTES_HI
    cmplw 26,10
    bgt   close

    mr    3,26
    bl    MALLOC
    mr.   28,3
    beq   close
    mr    3,28
    li    4,1
    mr    5,26
    mr    6,27
    bl    FREAD
    cmplw 3,26
    beq   use
    mr    3,28
    bl    FREE
    li    28,0
    b     close
use:                            # swap in the HD pixels and size
    mr    31,28
    mr    30,25
    mr    29,24
close:
    mr    3,27
    bl    FCLOSE
call:
    mr    3,31
    mr    4,30
    mr    5,29
    bl    original
    cmplwi 28,0
    beq   done
    mr    3,28
    bl    FREE
done:
    addi  1,1,0x100
    ld    24,-72(1)
    ld    25,-64(1)
    ld    26,-56(1)
    ld    27,-48(1)
    ld    28,-40(1)
    ld    29,-32(1)
    ld    30,-24(1)
    ld    31,-16(1)
    lwz   12,-8(1)
    mtlr  12
    blr

original:                       # the instruction we replaced, then the rest
    mflr  12
    b     UPLOAD_REST

template:
    .ascii "game:\\hdtex\\00000000.bin\0"
template_end:
mode:
    .asciz "rb"
