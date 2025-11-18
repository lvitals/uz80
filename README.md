# UZ80 Assembler

## Introduction

UZ80 is a small, fast, and cross-platform Z80 macro assembler written by Cesar Nicolas-Gonzalez. It supports the full Z80 instruction set, macro instructions, and conditional assembly. Designed for efficiency, UZ80 processes code in a single pass, resolving forward references as symbols become known.

## Building and Installation

UZ80 relies on the standard C library and does not require additional external libraries. To build UZ80 from source, navigate to the project directory and use `make`:

```bash
make uz80
```

This will create the `uz80` executable in the current directory.

## Command Line Usage

The command line syntax for UZ80 is as follows:

```
UZ80 [-qvz] [-D[label[=value]]] [-Ipath] source [-o]target
```

*   `-q`: **Quiet mode**. Suppresses all messages except fatal errors.
*   `-v`: **Verbose mode**. Displays all messages, including symbols and macros.
*   `-z`: **Zero fill**. Fills memory gaps with `0x00` instead of the default `0xFF`.
*   `-Dlabel=value`: **Define symbol**. Defines a symbol named `label` with the specified `value`.
*   `-Dlabel`: **Define symbol (shortcut)**. Equivalent to `-Dlabel=1`.
*   `-D`: **Debug mode (shortcut)**. Equivalent to `-DDEBUG=1`.
*   `-Ipath`: **Include path**. Specifies an additional path for `include` and `incbin` directives to search for files.
*   `source`: The input Z80 assembly source file. Can be `-` for standard input.
*   `target`: The output binary file. Must follow the source file.

**Examples:**

```bash
uz80 -v my_program.z80 -o my_program.bin
uz80 -DVERSION=10 -I./includes main.asm -o output.bin
cat my_code.z80 | uz80 - -o output.bin
```

## Assembly Language Syntax

### General Structure

Each line of assembly code can optionally contain a label, an instruction (opcode or pseudo-instruction), and parameters:

```
[LABEL[:]] [INSTRUCTION [PARAMETER[,PARAMETER ...]]]
```

### Indentation

Indentation is crucial in UZ80:

*   **Labels:** Must begin on the first character of the line (column 1).
*   **Instructions (Opcodes and Macro Calls):** Must be indented (start with a space or tab) even if no label is present on the line.
*   **Pseudo-instructions (Directives):** Most pseudo-instructions (e.g., `org`, `defb`) can be indented or not, depending on context. However, `equ` and `macro` *must* begin on the first character of the line as they define symbols/macros. `if`, `elif`, `else`, `endif`, `endm` also typically start at column 1.

### Comments

Comments start with a semicolon (`;`) and extend to the end of the line.

```assembly
    ld a, 0x05 ; Load 5 into accumulator
MY_LABEL:   ; This is a label
    inc b     ; Increment B register
```

## Z80 Instruction Set

UZ80 supports the full Z80 instruction set. This includes:

*   **8-bit Loads:** `LD r, n`, `LD r, r'`, `LD r, (HL)`, `LD (HL), r`, `LD A, (BC)`, `LD A, (DE)`, `LD A, (nn)`, `LD (BC), A`, `LD (DE), A`, `LD (nn), A`, `LD A, I`, `LD A, R`, `LD I, A`, `LD R, A`.
*   **16-bit Loads:** `LD dd, nn`, `LD IX, nn`, `LD IY, nn`, `LD HL, (nn)`, `LD dd, (nn)`, `LD (nn), HL`, `LD (nn), dd`, `PUSH qq`, `POP qq`, `LD SP, HL`, `LD SP, IX`, `LD SP, IY`.
*   **Exchanges, Block Transfers, Search:** `EX DE, HL`, `EX AF, AF'`, `EXX`, `EX (SP), HL`, `EX (SP), IX`, `EX (SP), IY`, `LDI`, `LDIR`, `LDD`, `LDDR`, `CPI`, `CPIR`, `CPD`, `CPDR`.
*   **8-bit Arithmetic/Logical:** `ADD A, r`, `ADC A, r`, `SUB r`, `SBC A, r`, `AND r`, `XOR r`, `OR r`, `CP r`, `INC r`, `DEC r`, and their immediate (`n`) and indirect (`(HL)`, `(IX+d)`, `(IY+d)`) counterparts.
*   **16-bit Arithmetic:** `ADD HL, ss`, `ADC HL, ss`, `SBC HL, ss`, `ADD IX, pp`, `ADD IY, rr`, `INC ss`, `DEC ss`, `INC IX`, `DEC IX`, `INC IY`, `DEC IY`.
*   **General-Purpose Arithmetic/CPU Control:** `DAA`, `CPL`, `NEG`, `CCF`, `SCF`, `NOP`, `HALT`, `DI`, `EI`, `IM 0`, `IM 1`, `IM 2`.
*   **Rotates and Shifts:** `RLCA`, `RLA`, `RRCA`, `RRA`, `RLC r`, `RL r`, `RRC r`, `RR r`, `SLA r`, `SRA r`, `SRL r`, `RLD`, `RRD`. These also apply to `(HL)`, `(IX+d)`, `(IY+d)`.
*   **Bit Set, Reset, Test:** `BIT b, r`, `SET b, r`, `RES b, r`, and their indirect counterparts.
*   **Jumps:** `JP nn`, `JP cc, nn`, `JP (HL)`, `JP (IX)`, `JP (IY)`, `JR e`, `JR cc, e`, `DJNZ e`.
*   **Calls and Returns:** `CALL nn`, `CALL cc, nn`, `RET`, `RET cc`, `RETI`, `RETN`.
*   **Restarts:** `RST p`.
*   **Input/Output:** `IN A, (n)`, `IN r, (C)`, `OUT (n), A`, `OUT (C), r`.

### Specific Z80 Extensions and Nuances

*   **IX/IY Register Halves:** UZ80 supports direct access to the high and low bytes of IX and IY using `XH`, `XL`, `YH`, `YL` (and synonyms like `IXH`, `IXL`, `IYH`, `IYL`, `HX`, `LX`, `HY`, `LY`, `HIX`, `LIX`, `HIY`, `LIY`).
*   **R800 Opcodes:** Supports `MULUB` and `MULUW` for R800 processors.
*   **`BRK`:** A shortcut for `db $ED,$FF` (RASM breakpoint).

## Pseudo-Instructions (Directives)

UZ80 provides several pseudo-instructions to control assembly process and data definition:

*   `org EXPRESSION`: Sets the assembly origin point (current address) to the value of `EXPRESSION`.
    ```assembly
    org 0x8000
    ```
*   `align EXPRESSION`: Aligns the current assembly address to the next address that is a multiple of `EXPRESSION`. Fills with `0xFF` (or `0x00` if `-z` is used).
    ```assembly
    align 256 ; Align to the next 256-byte boundary
    ```
*   `defb EXPRESSION...`: Defines a data block of bytes. `EXPRESSION` can be a numeric value or a string literal. Multiple values/strings are separated by commas.
    ```assembly
    defb 0x10, 20, "Hello", '!'
    defm "Another string" ; Synonym for DEFB
    ```
*   `defw EXPRESSION...`: Defines a data block of 16-bit words. Multiple values are separated by commas. Strings are not supported.
    ```assembly
    defw 0x1234, MY_ADDRESS
    dw 0xABCD ; Synonym for DEFW
    ```
*   `defd EXPRESSION...`: Defines a data block of 32-bit double words. Multiple values are separated by commas.
    ```assembly
    defd 0x12345678
    dd 0xDEADBEEF ; Synonym for DEFD
    ```
*   `defc EXPRESSION...`: Similar to `defb`, but for string literals, the highest bit of the *last* character in each string is toggled. Useful for creating terminated strings with a high-bit flag.
    ```assembly
    defc "DISK", "TAPE" ; Equivalent to DEFB "DIS","K"+128,"TAP","E"+128
    ```
*   `defs EXPRESSION1[,EXPRESSION2]`: Fills a block of memory. `EXPRESSION1` specifies the number of bytes to fill. `EXPRESSION2` (optional) specifies the byte value to fill with; if omitted, it defaults to `0x00`.
    ```assembly
    defs 100        ; Reserve 100 bytes, filled with 0x00
    defs 50, 0xFF   ; Reserve 50 bytes, filled with 0xFF
    ds 20           ; Synonym for DEFS
    ```
*   `LABEL equ EXPRESSION` / `LABEL = EXPRESSION`: Creates a symbol named `LABEL` whose value is `EXPRESSION`. `equ` and `=` must start at column 1.
    ```assembly
    MY_CONSTANT equ 123
    ANOTHER_VAR = 0xABCD
    ```
*   `if EXPRESSION`: Begins a conditional assembly block. The lines following will be assembled only if `EXPRESSION` evaluates to true (non-zero). Ends with `else`, `elif`, or `endif`.
*   `elif EXPRESSION`: Continues a conditional assembly block. If the preceding `if` or `elif` was false, and `EXPRESSION` is true, these lines are assembled. Must follow `if` or `elif`.
*   `else`: Continues a conditional assembly block. If all preceding `if` and `elif` conditions were false, these lines are assembled. Must follow `if` or `elif`.
*   `endif`: Ends the current conditional assembly block. Must follow `if`, `elif`, or `else`.
    ```assembly
    DEBUG_MODE equ 1
    if DEBUG_MODE
        ld a, 0x01
    elif VERSION = 2
        ld a, 0x02
    else
        ld a, 0x00
    endif
    ```
*   `incbin "FILENAME"[,EXPRESSION1[,EXPRESSION2]]`: Includes the contents of a binary file.
    *   `FILENAME`: Path to the binary file.
    *   `EXPRESSION1` (optional): Starting offset within the file. Can be negative to specify an offset from the end of the file.
    *   `EXPRESSION2` (optional): Number of bytes to read from the file.
    ```assembly
    incbin "image.bin"          ; Include entire image.bin
    incbin "data.dat", 100      ; Include from offset 100 to end
    incbin "font.bin", 0, 256   ; Include first 256 bytes of font.bin
    incbin "footer.bin", -10, 8 ; Include 8 bytes, starting 10 bytes from end
    ```
*   `include "FILENAME"`: Includes the contents of another source file. The assembler searches for `FILENAME` in the same directory as the current source file, and then in any paths specified by `-I`.
    ```assembly
    include "macros.inc"
    ```
*   `LABEL macro [PARAM1[,PARAM2 ...]]`: Defines a macro instruction named `LABEL`. Optionally accepts up to nine parameters. `macro` must start at column 1.
*   `endm`: Ends the definition of the current macro.
    ```assembly
    MY_MACRO macro param1, param2
        ld a, param1
        ld b, param2
    endm
    ```
*   `end`: Stops assembling the current source file.

## Expressions

Expressions in UZ80 are similar to C-style expressions and support various number formats and operators.

### Number Formats

*   **Decimal:** `1234` or `1234d`
*   **Hexadecimal:** `#1234`, `$1234`, `1234h`, or `0x1234`
*   **Octal:** `1234o`
*   **Binary:** `%10110111` or `10110111b`

### Symbols

*   **Case-Insensitive:** Symbols (labels, variables) are case-insensitive.
*   `$`: Represents the current assembly address.

### Operators and Precedence

Operators follow standard precedence rules (e.g., multiplication/division before addition/subtraction), which can be overridden by parentheses.

*   **Unary:**
    *   `+`: Unary plus
    *   `-`: Unary minus
    *   `!`: Logical NOT
    *   `~`: Bitwise NOT
*   **Multiplicative:**
    *   `*`: Multiplication
    *   `/`: Division
    *   `%`: Modulo
*   **Shift:**
    *   `<<`: Left shift
    *   `>>`: Right shift
*   **Bitwise:**
    *   `&`: Bitwise AND
    *   `^`: Bitwise XOR
    *   `|`: Bitwise OR
*   **Additive:**
    *   `+`: Addition
    *   `-`: Subtraction
*   **Comparison:**
    *   `<`: Less than
    *   `<=`: Less than or equal to
    *   `=`, `==`: Equal to
    *   `<>`, `!=`: Not equal to
    *   `>=`: Greater than or equal to
    *   `>`: Greater than

**Example:**

```assembly
MY_VALUE equ (10 * 2) / 5 + (1 << 2) ; Evaluates to 4 + 4 = 8
```

## Macros

Macros allow defining reusable blocks of code.

### Defining a Macro

```assembly
LABEL macro [PARAM1[,PARAM2 ...]]
    ; Macro body
endm
```

### Using a Macro

Macro calls must be indented like regular instructions.

```assembly
    MY_MACRO arg1, arg2
```

### Special Macro Symbols

*   `\0`: Represents the number of parameters passed to the macro.
*   `\1`, `\2`, `\3`...: Represent the first, second, third, etc., parameters passed to the macro.
*   `\?`: Appended to a label name (e.g., `LOCAL_LABEL\?`) to create a local label unique to each macro expansion.

**Example `memcpy` Macro:**

```assembly
memcpy macro target,source,length
    ld hl,source
    ld de,target
    ld bc,length
    ldir
endm

    ; Usage:
    memcpy buffer,string,10
```

This usage would expand to:

```assembly
    ld hl,string
    ld de,buffer
    ld bc,10
    ldir
```

## Conditional Assembly

Conditional assembly allows including or excluding blocks of code based on expression evaluation.

```assembly
.ifdef DEBUG_MODE
    ; Code to include if DEBUG_MODE is true
.else
    ; Code to include otherwise
.endif
```

## Synonyms and Shortcuts

UZ80 provides several convenient synonyms and shortcuts for common Z80 instructions and patterns:

*   `DEFM`, `DB`: Synonyms for `DEFB`.
*   `DW`: Synonym for `DEFW`.
*   `DD`: Synonym for `DEFD`.
*   `DC`: Synonym for `DEFC`.
*   `DS`: Synonym for `DEFS`.
*   `IXH`, `HX`, `HIX`: Synonyms for `XH` (high byte of IX).
*   `IXL`, `LX`, `LIX`: Synonyms for `XL` (low byte of IX).
*   `IYH`, `HY`, `HIY`: Synonyms for `YH` (high byte of IY).
*   `IYL`, `LY`, `LIY`: Synonyms for `YL` (low byte of IY).
*   `EXA`: Synonym for `EX AF,AF'`.
*   `SL1`: Synonym for `SLL`.
*   `SHL`: Synonym for `SLA`.
*   `SHR`: Synonym for `SRL`.
*   `JP/CALL V/NV/S/NS,ADDR`: Extended conditions for `JP` and `CALL` (equivalent to `PO/PE/M/P`).
*   `PUSH REG1,REG2,...`: Allows pushing multiple registers in a single instruction (expands to multiple `PUSH` instructions).
*   `POP REG1,REG2,...`: Allows popping multiple registers in a single instruction (expands to multiple `POP` instructions in reverse order).
*   `NOP EXPRESSION`: Repeats the `NOP` instruction `EXPRESSION` times.
*   `LD BC/DE/HL/IX/IY,(IX/IY+NN)` and `LD (IX/IY+NN),BC/DE/HL/IX/IY`: SJASM-compatible shortcuts for loading/storing 16-bit registers to/from indexed memory locations (expands to two 8-bit `LD` instructions).
*   `RL/RR/SLA/SRA/SLL/SRL BC/DE/HL`: SJASM-compatible shortcuts for rotating/shifting 16-bit registers (expands to two 8-bit rotate/shift instructions).
*   `SUB HL,BC/DE/HL`: SJASM-compatible shortcut (expands to `CP A` followed by `SBC HL,BC/DE/HL`).

## Nesting

Macros and conditional assembly (`if`, `elif`, `else`, `endif`) can be recursively nested. However, excessive nesting levels may lead to a fatal error due to stack overflow. `include` directives can also be nested.

## Error Handling and Exit Codes

*   **Exit Code 0:** Indicates successful assembly.
*   **Exit Code 1:** Indicates a fatal error during assembly. Error messages will be displayed to `stderr`, providing details about the type and location of the error.

## Compatibility

*   **AS80 Compatibility:** UZ80 offers an AS80-compatible mode activated by the command-line parameter `-$`. In this mode, some AS80-specific bugs are emulated (e.g., `IX-1-1 = IX-0`), and certain non-AS80 pseudo-instructions (`ELIF`, `INCBIN`) and R800 opcodes (`MULUB`, `MULUW`) are rejected.
*   **SJASM Compatibility:** Several SJASM-compatible shortcuts are supported for convenience.

## License

UZ80 is free software; you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version. Please refer to the `LICENSE` file for full details.
