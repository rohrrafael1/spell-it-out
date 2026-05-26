# Processor
## Allen Ryu (ar706)

## Description of Design

### Pipelining
To ensure processor efficiency, I pipelined the processor into 5 stages: fetch, decode, execute, memory, and write. I put several registers between each stage that would hold data for 1 clock cycle for the next stage to use. This included the instructions and program count.

### Fetch
To implement the program counter (PC), I used a register that inputs the current count and outputs the wire that is the input to the ROM (there is a mux in the execute stage that chooses between current count and a different one depending on jump/branch, which will be explained in the execute stage). The output of the ROM gets the instruction from the instruction address. Then the counter is added by one with an alu. The instruction and PC are then latched for pipelining.

### Decode
I used muxes to determine what type of instruction it was based on the opcode. This information was then used to select which registers to read from. For instance, if the instruction is a branch or jump return, A would have to be the register denoted by rd. Otherwise, it would be the register denoted by rs. A similar action was taken for value B.

Based on which registers were being read from, I assigned the input wires to the regfile to read from those registers. I then latched which registers I read from, the values of A and B read from the regfile, PC, and instruction into the next stage (stall logic was involved for instruction, but will be explained under stalling). 

### Execute
#### ALU
Based on the opcode, I used a mux to select whether the second operand in the ALU would be B or the immediate. For instance, R-type and branch instructions would use B and the rest would use the immediate. I checked for overflow by checking the opcode and whether the ALU outputted an overflow. This included checking for a setx opcode. I then used a mux to choose whether the normal ALU output or an exception would be latched into O.

#### Multdiv
Though this takes multiple cycles, this is technically part of the execute stage. This is possible because I implemented stall logic, which is explained in the stalling section.

For ctrl_MULT and ctrl_DIV, which should only be high for one cycle, I used a d-flipflop to output a wire representing that the multdiv process was running. The input to this was boolean logic for the instruction being a multdiv instruction and the multdiv output not being ready yet. This ensured that I could make pulse instructions for ctrl_MULT and ctrl_DIV, which was found with boolean logic for an instruction being either mult or div and the multdiv process not currently running.

Similarly to the ALU, I have wires checking for overflow from the multdiv, depending on the opcode instruction and whether it outputted an exception. I used another mux to select whether I wanted to output the overflow information or the normal output for multdiv. Finally, I used a mux choosing what to latch into the X/M O register depending on whether it was a multdiv instruction. If it was not a multdiv instruction, I would latch the result of the ALU; otherwise, I would latch the result of the multdiv. I also latched an exception bit that determined whether there was an exception, which would be used in the writeback stage.

#### PC
In case there would be a jal or branch instruction, I used another ALU to add the immediate value to the current PC + 1.

#### Branch
To check whether a branch should be taken, I used the output of the main ALU and used some boolean logic to see if that aligned with the opcode of the instruction. I then use a mux to decide whether I want to output the result of the PC + 1 + immediate or just the PC count that was latched into that stage. 

#### Jump
To check if a jump should be taken, I use boolean logic to see if the opcode is a jump instruction. I used a mux, where, depending on what type of instruction it was, it would either output an extended T or the value held in the destination register, which was read in the decode stage and represented by A.

Finally, I used 2 muxes to determine whether the PC would latch the normal PC or PC to be taken on a branch or jump instruction.

I also used a flush wire that was high if the instruction was anything that would change the PC. This would flush the instruction register for F/D, because that instruction should no longer take place after the change in PC. From hazardous to final, I had to change this flush wire to latch it as I found in GTKwave that it was unstable when not registered. 

### Memory
For the memory stage, I used the built in inputs and outputs for the RAM module. The input to d came straight from B in the execute stage, which represents the data stored in the destination register, which would be used for a storeword. The write enable was determined by whether the opcode was a storeword instruction. The address came from the output of the ALU, which would represent the add immediate for the memory instructions. I latched O from the output of the execute stage. I latched D from the output of the RAM. And I continued to latch PC and exception.

### Writeback
To select the destination register, I used a mux and some boolean logic to determine what the opcode instruction was. Depending on the instruction, I would choose the correct register to write to, which would either be register 31, 30, or the designted destination register.

To select which data to write back, I used another mux. This selected between the PC, memory output, and operation output depending on whether it was a jal, lw, or other instruction.

Write enable was simply some boolean logic, where every instruction that would write to the regfile would make the write enable high.

## Bypassing
### Execute
In the execute stage, I implemented bypassing for both A and B. I used some muxes to check which register the instructions in the memory and write stages were writing to. This was because setx, exceptions, and jal wrote to different registers than others. I also used some boolean algebra to determine, based on the opcodes of the instructions in future stages, whether it was even an instruction that wrote back to the regfile. Finally, with all that, I used some muxes to determine if there would be bypassing and what kind of bypassing it would be.

### Memory
In the memory stage, I implemented bypassing for the data input to the RAM. This was done in a similar way to the bypassing in the execute stage, but just comparing with the instruction in the write stage. This comparison was used as the select bit for the mux to choose whether bypassing would occur or not.

## Stalling
### Multdiv
Stalling for multdiv was done by using some boolean logic, making sure that the instruction was a multdiv instruction and that the output of multdiv was not ready yet. The not of this stall wire was then put into every register holding instructions and data between stages. In this way, if multdiv was running, everything else would stall.

### Load Word Hazard
As the result of a load word can only be processed at the memory stage, there needs to be a stall in case the following instruction needs the destination of the load word register in any way. To accomplish this, in the decode stage, I had some boolean algebra to determmine every possible case that would require this stall due to a load word RAW hazard. I then used a mux such that if a stall was necessary, I would put a nop into the instruction register between the decode and execute stage. Finally, I made the enable pins of the F/D registers the not of (multdiv stall OR the load stall). This was becasue, if a load stall was necessary, the next instruction should not be written into the fetch stage, so PC should not increase.

## Optimizations

## Bugs
There was one main bug I really struggled with, which was the flush wire being unstable. I checked GTKWave a bunch of times, and every time, the flush looked low, but my F/D instruction register kept resetting for some reason. I learned that it was just an unstable wire somehow, so I had to latch it to make sure it was stable.