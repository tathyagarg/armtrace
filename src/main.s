.globl _main
.align 2

.equ SUCCESS, 0

.equ SYS_EXIT, 1
.equ SYS_WRITE, 4

.equ STDOUT, 1

write:
  str     lr, [sp, #-16]!

  // write(1, x1, x2)
  mov     x0, #STDOUT
  mov     x16, #SYS_WRITE
  svc     #0

  ldr     lr, [sp], #16

  ret

clear_screen:
  str     lr, [sp, #-16]!

  adr     x1, erase
  mov     x2, erase_len
  bl      write

  adr     x1, home
  mov     x2, home_len
  bl      write

  ldr     lr, [sp], #16

  ret

_main:
  bl clear_screen

  // exit(SUCCESS)
  mov     x0, #SUCCESS
  mov     x16, #SYS_EXIT
  svc     #0

erase: .ascii "\033[2J"
erase_len = . - erase

home: .ascii "\033[H"
home_len = . - home
