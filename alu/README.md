# ALU
## Allen Ryu

## Description of Design
### Adding
To create the add module, I used the 8 bit carry look ahead (CLA) adder we learned in class. I then combined 4 of those by connecting the carries between them to create a 32 bit CLA adder.

### Subtracting
To implement the subtraction feature, I just made it use the same add module, but instead have C<sub>0</sub> = 1. I also made a bitwiseNOT module, where the ouput is every single input bit through a NOT gate. This bitwiseNOT module was used to make B negative. Combined with having C<sub>0</sub> = 1 allows A to be aded with -B, as flipping the bits and adding 1 makes B negative in 2's complement.

### Bitwise AND and OR
To implement these modules, I just made each bit of the input go through an AND or an OR gate.

### Shift left and right
I implemented these shifts separately as barrel shifters, each with an option to shift by 1, 2, 4, 8, or 16 bits. To shift left logically, I wired the input bits to bits shifted left. The remaining bits I replaced with 0. To shift right arithmetically, I wired the input bits to bits shifted right. The remaning bits I remained with the MSB of the input, allowing an arithmetic shift. To bring it all together with the barrel shifters, I added muxes from lab 1 that would take in the bits of the shift amount and apply the correct number of shifts.

### isnotequal
To check that the two inputs to the ALU are not equal, I made a 32bit OR gate to take all the outputs of the subtraction module. Thus, if any of the bits are not zero, then A and B are not equal. They would only be equal if all of those bits are equal to 0.

### islessthan
islessthan is implemented by an xor gate with the inputs being the MSB of the subtraction output and the overflow output. This is because, generally, the MSB of the subtraction should be 1 if A is less than B. This would only not work if the subtraction resulted in an overflow. If there is a subtraction overflow, it would only happen if either A is positive and B is negative or if A is negative and B is positive. In the first case, the MSB of S would be 1, and in the latter it would be 0. Thus, the XOR gate allows the overflow cases to be accounted for.

### Overflow
Overflow is checked for both addition and subtraction. For addition, if both MSBs of A and B are the same and the MSB of S is the opposite, overflow is high. For subtraction, if the MSB of A is different from that of B and S, overflow is high. These two are then put into a mux and chosen by the LSB of the opcode to determine which overflow to output.

### Decision Mux
The final decision on what the ALU outputs is decided by a 32-way mux where the possible outputs correspond to the opcodes given in the doc.

## Bugs
NA