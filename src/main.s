.text
.globl _main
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

.macro util.clear
  adr     x1, erase
  mov     x2, erase_len
  sys.write

  adr     x1, home
  mov     x2, home_len
  sys.write
.endm

/// Calculate the length of a null-terminated string
/// Arguments:
///    x3: Pointer to the string
/// Returns:
///    x2: Length of the string (excluding the null terminator)
.macro str.len
  str     x3, [sp]

  mov     x2, #0
  str.len_loop:
    ldrb    w4, [x3], #1
    cbz     w4, str.len_done
    add     x2, x2, #1
    b       str.len_loop
  str.len_done:
    ldr     x3, [sp]
.endm

/// Compare two strings for equality
/// Arguments:
///    x1: Pointer to the first string
///    x2: Pointer to the second string
/// Returns:
///    x0: 0 if equal, non-zero if not equal
.macro str.cmp
  str     x3, [sp]
  str     x2, [sp, #8]

  mov     x0, #0
  str.cmp_loop:
    ldrb    w4, [x3], #1
    ldrb    w5, [x2], #1
    cmp     w4, w5
    b.ne    str.cmp_not_equal
    cbz     w4, str.cmp_equal
    b       str.cmp_loop

  str.cmp_not_equal:
    mov     x0, #1
    b       str.cmp_done

  str.cmp_equal:
    mov     x0, #0

  str.cmp_done:
    ldr     x3, [sp]
    ldr     x2, [sp, #8]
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

_main:
  str     x1, [sp]

  // Check argc == 2
  cmp     x0, #2
  b.ne    _terminate

  util.clear

  ldr     x1, [sp]

  ldr  x3, [x1, #8]
  mov  x1, x3

  str.len
  sys.write

  adrp      x2, TERMINAL_MODE@PAGE
  add       x2, x2, TERMINAL_MODE@PAGEOFF
  str.cmp

  mov       x16, #SYS_EXIT
  svc       #0

  b    _terminate

  util.clear

  adrp    x1, framebuffer@PAGE
  add     x1, x1, framebuffer@PAGEOFF
  mov     x2, #0
  mov     x3, #'-'
  term.replace_char

  mov     x2, #framebuffer_len
  sys.write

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
