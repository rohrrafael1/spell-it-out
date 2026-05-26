# MultDiv
## Allen Ryu

## Description of Design

### Counter
In order to count to 32 properly, I used a 5 T-flipflop modules. These T-flipflop modules were made using the lecture slides and combined to make a 5-bit counter from 0 to 31. I gave them a clr pin to be controlled by ctrl_MULT or ctrl_DIV, should there be any interrupts. I also gave them an enable pin that was the not of the bitwise calculation of whether all of the bits of the T-flipflops were 1 AKA 11111 = 31, then enable = 0.

### Multiplication
To implement multiplication, I used Booth's algorithm. I used 65 bit numbers to store the 32 sum bits, 32 product bits, and implicit bit. This was initialized with 2 32-bit muxes and 1 ternary operator with the ctrl_MULT as the select bit. Essentially, if ctrl_MULT went high, this 65 bit number would be reset to 32 0's, the multiplier, and the implicit 0. Otherwise, it would maintain the same bits. 

This number then went into 2 32-bit regiters and one D-flipflop to be stored when clock went high. The enable pins to these registers were designed a similar way to the T-flipflops, where if the counter was not 11111, enable would be high. Otherwise, it would prevent further edits to the memory.

The output of this memory then went to an adder/subtractor. I used the 32-bit carry look ahead adder with the first 32 bits of the memory, adding and subtracting it with the multiplicand. Then, I used a 4-input mux to select whether I would be adding, subtracting, or making no change based on the 2 least significant bits of the 65-bit number.

The output of this adder/subtractor is then combined with the lower 33 bits. This whole number is then shifted to the right arithmetically.

Back to the muxes, they would decide between the output of the shifted result and the initialized result. Then this cycle would continue until the counter reaches 31. The product is tied to the lower 32 bits (excluding the implicit bit) of the input to the register. This is because the answer happens after the 32nd shift, but at that point the registers have been disabled.

Finally, to check for overflow, I checked that the first 33 bits were all 1 or all 0. I did this with some bitwise arithmetic. If this was the case, there would be no overflow, so I notted the whole thing. 

### Divider
To implement the divider, I used the non-restoring implementation. The main numbers manipulated was 64 bits, very similar to the multiplier, but without the implicit bit. Similarly to the multiplier, I used 2 muxes selected by ctrl_DIV to determine whether the 64 bits would be initialized to 32 0's and the dividend or kept the same.

The outputs of these muxes are sent into 2 32-bit registers to hold the bits. Like the multipliers, the enable pins are decided by whether the count is 11111 The output of the registers then goes into a left shifter.

After shifting, I have an adder and subtractor to add or subtract the first 32 bits with the divisor. I then have a 2-input mux to choose between the adder and subtractor, determined by the most significant bit of the shifted result. If the MSB is 0, subtraction would be chosen, and otherwise, addition would be chosen.

The output of this adder/subtractor is then used to determine the LSB. If the MSB of the sum is 1, the LSB is 0, and vice versa. This output is then put back into the mux, which will determine whether the initialized 64-bit number or the edited number is put into the register.

Finally, to check for overflow, I just check whether the divisor is equal to 0. If the divisor equals 0, overflow is 1. Otherwise, it is 0.

### Putting it All Together
One of the main things in the main module is negating the dividend and divisor, as the divider only works with positive inputs. I input the original dividend and divisor into a mux with their complements, and I choose the positive option using the MSB as the select bit. Then, depending on sign of the dividend and divisor, I use an XOR gate to determine whether to negate the quotient as well. This is also done with a 32-bit 2-input mux.

I use a D-flipflop to essentially hold a bit high when ctrl_MULT was high at any point, meaning that the final data_result would pick the product. Otherwise, it would pick the quotient. This input is ANDed with the NOT of ctrl_DIV, as if there is any interruption, it would set the bit back low. In that case, all the outputs would come from the divisor.

## Bugs
I encountered several bugs with timing. I had to use GTKwave to pick the correct bits to tie the output to. But now it is all good.