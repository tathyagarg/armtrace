#include "utils.s"

.text
.globl _start
.align 2

.equ SUCCESS, 0

.equ SYS_EXIT, 1
.equ SYS_WRITE, 4

.equ STDOUT, 1

.equ HEIGHT, 24
.equ WIDTH, 80

.macro sys.write
  // write(1, x1, x2)
  mov     x0, #STDOUT
  mov     x16, #SYS_WRITE
  svc     #0
.endm

/// Replace a character in the framebuffer at a given position
/// Arguments:
///     x1: String to modify (framebuffer)
///     x2: Position in the string (0-based index)
///     x3: Character to replace with
.macro term.replace_char
  add     x4, x1, x2
  strb    w3, [x4]
.endm

_start:
  str     x1, [sp]

  // Check argc == 2
  cmp     x0, #2
  b.ne    _terminate

  // Terminal mode?
  ldr     x2, [sp]
  ldr     x1, [x2, #8]

  adrp    x2, TERMINAL_MODE@PAGE
  add     x2, x2, TERMINAL_MODE@PAGEOFF
  bl      str_cmp

  cbz     x0, terminal_mode

  // Image mode?
  adrp    x2, IMAGE_MODE@PAGE
  add     x2, x2, IMAGE_MODE@PAGEOFF
  bl      str_cmp
  cbz     x0, image_mode

  // If we reach here, the mode is not recognized

  b       _terminate

terminal_mode:
  utils.clear

  adrp    x1, framebuffer@PAGE
  add     x1, x1, framebuffer@PAGEOFF
  mov     x2, #0
  mov     x3, #'-'
  term.replace_char

  mov     x2, #framebuffer_len
  sys.write

  b       _terminate

image_mode:

_terminate:
  // exit(SUCCESS)
  mov     x0, #SUCCESS
  mov     x16, #SYS_EXIT
  svc     #0

erase: .ascii "\033[2J"
erase_len = . - erase

home: .ascii "\033[H"
home_len = . - home

TERMINAL_MODE: .ascii "terminal\0"
IMAGE_MODE: .ascii "image\0"

.set default_char, 'X'

.data

framebuffer:
  .rept HEIGHT
    .rept WIDTH
      .byte default_char
    .endr
    .byte '\n'
  .endr
framebuffer_len = . - framebuffer
