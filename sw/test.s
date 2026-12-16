# Sum 1 to 5 using a loop
addi x1, x0, 1      # i = 1
addi x2, x0, 6      # limit = 6
addi x3, x0, 0      # sum = 0

loop:
add x3, x3, x1      # sum += i
addi x1, x1, 1      # i++
blt x1, x2, loop    # if i < 6, loop
nop