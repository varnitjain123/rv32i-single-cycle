# Store and load test
addi x1, x0, 10      # x1 = 10
addi x2, x0, 4       # x2 = 4 (byte address)
sw x1, 0(x2)         # store 10 at address 4
lw x3, 0(x2)         # load from address 4 into x3
nop