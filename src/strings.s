.global str_cmp
.align 2

/// Compare two strings for equality
/// Arguments:
///    x1: Pointer to the first string
///    x2: Pointer to the second string
/// Returns:
///   x0: 0 if equal, non-zero if not equal
str_cmp:
  str     x1, [sp]
  str     x2, [sp, #8]

  mov     x0, #0
  str.cmp_loop:
    ldrb    w4, [x1], #1
    ldrb    w5, [x2], #1
    cmp     w4, w5
    b.ne    str.cmp_not_equal
    cbz     w4, str.cmp_equal
    b       str.cmp_loop

  str.cmp_not_equal:
    mov     x0, x4
    b       str.cmp_done

  str.cmp_equal:
    mov     x0, #0

  str.cmp_done:
    ldr     x1, [sp]
    ldr     x2, [sp, #8]

  ret

.global str_len

/// Calculate the length of a null-terminated string
/// Arguments:
///    x3: Pointer to the string
/// Returns:
///    x0: Length of the string (excluding the null terminator)
str_len:
  str     x1, [sp]

  mov     x0, #0
  str.len_loop:
    ldrb    w4, [x1], #1
    cbz     w4, str.len_done
    add     x0, x0, #1
    b       str.len_loop
  str.len_done:
    ldr     x1, [sp]

  ret
