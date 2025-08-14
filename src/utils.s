.macro utils.clear
  adr     x1, erase
  mov     x2, erase_len
  sys.write

  adr     x1, home
  mov     x2, home_len
  sys.write
.endm
