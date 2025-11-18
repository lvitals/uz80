# Makefile for MSX Z80 assembly projects

# Define the assembler
AS = ../uz80

# Define the source files
SRC_DOS = hello_dos.z80
SRC_BASIC = hello_basic.z80
SRC_ROM = msx_rom_hello.z80

# Define the output files
BIN_DOS = $(SRC_DOS:.z80=.com)
BIN_BASIC = $(SRC_BASIC:.z80=.bin)
BIN_ROM = $(SRC_ROM:.z80=.rom)

# Default target
all: $(BIN_DOS) $(BIN_BASIC) $(BIN_ROM)

# Rule to assemble .z80 to .com
$(BIN_DOS): $(SRC_DOS)
	$(AS) $< -o $@

# Rule to assemble .z80 to .bin (for BASIC)
$(BIN_BASIC): $(SRC_BASIC)
	$(AS) $< -o $@

# Rule to assemble .z80 to .rom
$(BIN_ROM): $(SRC_ROM)
	$(AS) $< -o $@

# Clean up generated files
clean:
	rm -f $(BIN_DOS) $(BIN_BASIC) $(BIN_ROM) *.lst
