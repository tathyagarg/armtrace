.globl _main
.align 2

.equ SUCCESS, 0

.equ SYS_EXIT, 1
.equ SYS_WRITE, 4

.equ STDOUT, 1

_main:
  // write(1, hello, hello_len)
  mov     x0, #STDOUT
  adr     x1, hello
  mov     x2, hello_len
  mov     x16, #SYS_WRITE
  svc     #0

  // exit(SUCCESS)
  mov     x0, #SUCCESS
  mov     x16, #SYS_EXIT
  svc     #0

hello: .ascii "Hello, World!\n"
hello_len = . - hello
