# Assignment 2 — Register and Memory Operations Analyzer

**Course:** Assembly Language (NASM x86-64)  
**Environment:** SASM IDE, NASM, x64  
**Student:** Adelina  
**University:** Astana IT University

## 1. Project Overview

This project demonstrates general-purpose and special-purpose registers, register sizes, different memory addressing modes, arithmetic processor flags, and bitwise operations. The experiments were executed in SASM and checked step by step using its debugger.

The main source file is `src/register_analyzer.asm`. The program intentionally produces no console output: the values are examined in registers and in memory while debugging.

## 2. Register Organization

General-purpose registers store values and addresses. In the experiments, RAX stores arithmetic results, RBX holds values and the array base address, RCX is used as an index, and RDX holds additional data.

| 64-bit | 32-bit | 16-bit | High 8-bit | Low 8-bit |
|---|---|---|---|---|
| RAX | EAX | AX | AH | AL |
| RBX | EBX | BX | BH | BL |
| RCX | ECX | CX | CH | CL |
| RDX | EDX | DX | DH | DL |

These names represent overlapping parts of the same physical registers. Writing to AL replaces the lowest 8 bits of RAX; writing to AX replaces the lowest 16 bits. A write to EAX clears the upper 32 bits of RAX in 64-bit mode.

### Register experiment

| Instruction | Observed RAX |
|---|---|
| `mov rax, 0x123456789ABCDEF0` | `0x123456789ABCDEF0` |
| `mov al, 0x55` | `0x123456789ABCDE55` |
| `mov ax, 0x1122` | `0x123456789ABC1122` |
| `mov eax, 0xAABBCCDD` | `0x00000000AABBCCDD` |

![Initial RAX value](docs/screenshots/part1.register/1register.png)
![AL modification](docs/screenshots/part1.register/2register.png)
![AX modification](docs/screenshots/part1.register/3register.png)
![EAX modification](docs/screenshots/part1.register/4register.png)

### Special-purpose and segment registers

| Register | Purpose |
|---|---|
| RIP | Instruction pointer: location of the next instruction to execute |
| RFLAGS | Status and control flags, including ZF, CF, SF, and OF |
| RSP | Stack pointer |
| RBP | Base/frame pointer, useful for stack-frame references |
| CS | Code segment |
| DS | Data segment |
| SS | Stack segment |
| ES | Extra segment |

RIP advances as the CPU executes instructions and can change when control flow jumps. In the debugger, its value changed from one instruction address to another. RSP decreased after pushing a register onto the stack and increased after popping it. RFLAGS indicated the results of arithmetic operations. Segment registers were studied conceptually and were not modified.

## 3. Addressing Modes

An operand can be a register, a constant, or a value in memory.

| Instruction | Destination | Source | Mode |
|---|---|---|---|
| `mov rax, rbx` | RAX | RBX | Register |
| `mov rcx, 100` | RCX | Constant 100 | Immediate |
| `mov rdx, 0x1234` | RDX | Constant 0x1234 | Immediate |

Register addressing transfers data between registers; immediate addressing puts a constant into a register.

The program declares `numbers dq 10, 20, 30, 40, 50`. Each element is 8 bytes long, so an array index must be multiplied by 8 to reach the correct element.

**Effective address = Base + Index × Scale + Displacement.**

The base is the array's starting address, the index selects an element, the scale reflects the 8-byte element size, and displacement adds a fixed byte offset.

| Memory operation | Result | Method |
|---|---:|---|
| `[numbers]` | 10 | Direct |
| `[rbx]` after `lea rbx, [numbers]` | 10 | Register-indirect |
| `[rbx + rcx*8]` with RCX=2 | 30 | Based-indexed |
| `[rbx + 8]` | 20 | Base + displacement |
| `[rbx + 16]` | 30 | Base + displacement |
| `[rbx + rcx*8 + 8]` with RCX=3 | 50 | Base + index + scale + displacement |

Each retrieved value was saved to a separate `dq` result variable. The SASM debugger and memory display showed `10, 10, 30, 20, 30, 50`.

![Direct memory access](docs/screenshots/part2.register/%D0%A1%D0%BD%D0%B8%D0%BC%D0%BE%D0%BA%20%D1%8D%D0%BA%D1%80%D0%B0%D0%BD%D0%B0%202026-12-22%20111244.png)
![Indirect memory access](docs/screenshots/part2.register/%D0%A1%D0%BD%D0%B8%D0%BC%D0%BE%D0%BA%20%D1%8D%D0%BA%D1%80%D0%B0%D0%BD%D0%B0%202026-12-22%20111317.png)
![Indexed memory access](docs/screenshots/part2.register/%D0%A1%D0%BD%D0%B8%D0%BC%D0%BE%D0%BA%20%D1%8D%D0%BA%D1%80%D0%B0%D0%BD%D0%B0%202026-12-22%20111334.png)
![Second array element](docs/screenshots/part2.register/%D0%A1%D0%BD%D0%B8%D0%BC%D0%BE%D0%BA%20%D1%8D%D0%BA%D1%80%D0%B0%D0%BD%D0%B0%202026-12-22%20111349.png)
![Third array element](docs/screenshots/part2.register/%D0%A1%D0%BD%D0%B8%D0%BC%D0%BE%D0%BA%20%D1%8D%D0%BA%D1%80%D0%B0%D0%BD%D0%B0%202026-12-22%20111414.png)
![Fifth array element](docs/screenshots/part2.register/%D0%A1%D0%BD%D0%B8%D0%BC%D0%BE%D0%BA%20%D1%8D%D0%BA%D1%80%D0%B0%D0%BD%D0%B0%202026-12-22%20111430.png)
![Saved array values in memory](docs/screenshots/part2.register/%D0%A1%D0%BD%D0%B8%D0%BC%D0%BE%D0%BA%20%D1%8D%D0%BA%D1%80%D0%B0%D0%BD%D0%B0%202026-12-22%20111920.png)

## 4. Processor Flags

The processor uses status flags to describe arithmetic results.

- **ZF (Zero Flag):** 1 when the result is zero.
- **CF (Carry Flag):** 1 for an unsigned carry or borrow.
- **SF (Sign Flag):** copies the most significant bit of the result.
- **OF (Overflow Flag):** 1 for overflow in signed arithmetic.

| Operation | Result | ZF | CF | SF | OF |
|---|---|---:|---:|---:|---:|
| 25 − 25 (64-bit) | `0x0` | 1 | 0 | 0 | 0 |
| 3 − 5 (16-bit) | `0xFFFE` | 0 | 1 | 1 | 0 |
| 127 + 1 (8-bit) | `0x80` | 0 | 0 | 1 | 1 |

The first subtraction gives zero and therefore sets ZF. The second subtracts a larger unsigned number from a smaller one, which causes a borrow and sets CF; its high result bit also sets SF. Signed 8-bit integers have a maximum value of 127. Adding one gives the bit pattern `0x80`, interpreted as −128, so OF is set. CF and OF describe **different** kinds of overflow: unsigned and signed.

![Zero Flag](docs/screenshots/part3.register/%D0%A1%D0%BD%D0%B8%D0%BC%D0%BE%D0%BA%20%D1%8D%D0%BA%D1%80%D0%B0%D0%BD%D0%B0%202026-12-22%20112203.png)
![Carry and Sign Flags](docs/screenshots/part3.register/%D0%A1%D0%BD%D0%B8%D0%BC%D0%BE%D0%BA%20%D1%8D%D0%BA%D1%80%D0%B0%D0%BD%D0%B0%202026-12-22%20112221.png)
![Overflow Flag](docs/screenshots/part3.register/%D0%A1%D0%BD%D0%B8%D0%BC%D0%BE%D0%BA%20%D1%8D%D0%BA%D1%80%D0%B0%D0%BD%D0%B0%202026-12-22%20112235.png)

## 5. Bitwise Operations

The experiment uses `bit_a = 0x3C` (`00111100`) and `bit_b = 0x0F` (`00001111`).

| Operation | A (binary) | B (binary) | Result (hex) | Result (binary) |
|---|---|---|---|---|
| AND | 00111100 | 00001111 | `0x0C` | 00001100 |
| OR | 00111100 | 00001111 | `0x3F` | 00111111 |
| XOR | 00111100 | 00001111 | `0x33` | 00110011 |
| NOT | 00111100 | — | `0xC3` | 11000011 |

**AND** leaves a bit set only if both input bits are set (bits 2 and 3). **OR** sets a bit if at least one input bit is set (bits 0–5). **XOR** sets a bit when input bits differ (bits 0, 1, 4, and 5). **NOT** flips each bit in the 8-bit operand. Unlike AND, OR and XOR, NOT does not change the processor flags.

The results were saved to `and_result`, `or_result`, `xor_result`, and `not_result`.

![AND result](docs/screenshots/part4.register/%D0%A1%D0%BD%D0%B8%D0%BC%D0%BE%D0%BA%20%D1%8D%D0%BA%D1%80%D0%B0%D0%BD%D0%B0%202026-12-22%20112700.png)
![OR result](docs/screenshots/part4.register/%D0%A1%D0%BD%D0%B8%D0%BC%D0%BE%D0%BA%20%D1%8D%D0%BA%D1%80%D0%B0%D0%BD%D0%B0%202026-12-22%20112714.png)
![XOR result](docs/screenshots/part4.register/%D0%A1%D0%BD%D0%B8%D0%BC%D0%BE%D0%BA%20%D1%8D%D0%BA%D1%80%D0%B0%D0%BD%D0%B0%202026-12-22%20112729.png)
![NOT result](docs/screenshots/part4.register/%D0%A1%D0%BD%D0%B8%D0%BC%D0%BE%D0%BA%20%D1%8D%D0%BA%D1%80%D0%B0%D0%BD%D0%B0%202026-12-22%20112739.png)

## 6. Verification

The SASM output reported successful building and execution. In debugger screenshots, the register values and the main flags matched the expected results. The array result values were also inspected in memory. The four bitwise results were observed in AL/RAX after executing each operation.

The screenshot files were captured during the student's own SASM execution. The final source code includes saving and restoring RBP in addition to RBX, to preserve the register state across `main`.

## 7. How to Build and Run

1. Install **SASM** with the **NASM assembler**.
2. Select **NASM** and **x64** in SASM settings.
3. Open `src/register_analyzer.asm`.
4. Build and run the program with the green Run button.
5. Start the debugger and step through the instructions with **F11**.
6. View register values, RIP/RSP/RFLAGS, and the memory result variables.

The program does not need keyboard input. An empty output panel is expected.

## 8. Reflection

During this assignment, I gained a better understanding of processor registers and how different register sizes are connected. I learned how changing a smaller register affects a larger register. I also understood how addressing modes help access values in memory and how processor flags show the results of arithmetic operations.

The most challenging part was understanding processor flags and working with hexadecimal values. Using the SASM debugger helped me see how registers change after each instruction. I also learned that bitwise operations can be useful for working with individual bits and managing data. Compared to the first assignment, I feel more confident working with Assembly, although I still need more practice.

## 9. Repository Structure

```text
assignment2-register-analyzer/
├── src/
│   └── register_analyzer.asm
├── docs/
│   └── screenshots/
│       └── part1.register/ ... part4.register/ (18 screenshots)
├── README.md
└── .gitignore
```
