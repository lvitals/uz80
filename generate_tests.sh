#!/bin/bash

TEST_DIR="tests/instructions"
UZ80_BIN="./uz80" # Assuming uz80 executable is in the current directory

# Ensure uz80 is built
if [ ! -f "$UZ80_BIN" ]; then
    echo "uz80 executable not found. Attempting to build..."
    make uz80
    if [ ! -f "$UZ80_BIN" ]; then
        echo "Failed to build uz80. Please build it manually (e.g., 'make uz80') and try again."
        exit 1
    fi
fi

# Function to create a .z80 file
# $1: filename
# $2: content
# $3: optional - "no_indent" if content should not be indented (for single-line directives)
create_z80_test() {
    local filename=$1
    local content=$2
    local indent_flag=$3

    echo "org 0x100" > "$TEST_DIR/$filename.z80"
    if [ "$indent_flag" == "no_indent" ]; then
        echo -e "$content" >> "$TEST_DIR/$filename.z80"
    else
        # Indent the content by adding a tab or spaces
        echo -e "\t$content" >> "$TEST_DIR/$filename.z80"
    fi
    echo -e "\tnop" >> "$TEST_DIR/$filename.z80" # Add a NOP at the end for consistency
}

# Function to create a .z80 file with explicit line-by-line content (for complex cases)
# $1: filename
# $2: content (multi-line string)
create_z80_test_raw() {
    local filename=$1
    local content=$2
    echo "org 0x100" > "$TEST_DIR/$filename.z80"
    echo -e "$content" >> "$TEST_DIR/$filename.z80"
    echo -e "\tnop" >> "$TEST_DIR/$filename.z80" # Add a NOP at the end for consistency
}


# Function to assemble and create expected bin
assemble_and_create_expected() {
    local filename=$1
    local test_dir=${2:-$TEST_DIR} # Use provided directory or default to TEST_DIR
    echo "Assembling $test_dir/$filename.z80..."
    "$UZ80_BIN" "$test_dir/$filename.z80" -o "$test_dir/$filename.bin"
    if [ $? -eq 0 ]; then
        cp "$test_dir/$filename.bin" "$test_dir/$filename.expected.bin"
        echo "Created $filename.bin and $filename.expected.bin"
    else
        echo "Error assembling $filename.z80"
    fi
}

# Clean up previous test artifacts
echo "Cleaning up previous test artifacts in $TEST_DIR..."
rm -f "$TEST_DIR/*.z80" "$TEST_DIR/*.bin" "$TEST_DIR/*.expected.bin"

# 8-bit Loads (LD r, n)
create_z80_test "ld_b_n" "ld b, 0x12"
assemble_and_create_expected "ld_b_n"
create_z80_test "ld_c_n" "ld c, 0x34"
assemble_and_create_expected "ld_c_n"
create_z80_test "ld_d_n" "ld d, 0x56"
assemble_and_create_expected "ld_d_n"
create_z80_test "ld_e_n" "ld e, 0x78"
assemble_and_create_expected "ld_e_n"
create_z80_test "ld_h_n" "ld h, 0x9A"
assemble_and_create_expected "ld_h_n"
create_z80_test "ld_l_n" "ld l, 0xBC"
assemble_and_create_expected "ld_l_n"
create_z80_test "ld_a_n" "ld a, 0xDE"
assemble_and_create_expected "ld_a_n"

# 8-bit Loads (LD r, r')
create_z80_test "ld_b_c" "ld b, c"
assemble_and_create_expected "ld_b_c"
create_z80_test "ld_a_l" "ld a, l"
assemble_and_create_expected "ld_a_l"
create_z80_test "ld_h_e" "ld h, e"
assemble_and_create_expected "ld_h_e"

# More 8-bit Loads
create_z80_test "ld_a_bc" "ld a, (bc)"
assemble_and_create_expected "ld_a_bc"
create_z80_test "ld_a_de" "ld a, (de)"
assemble_and_create_expected "ld_a_de"
create_z80_test "ld_a_nn" "ld a, (0x1234)"
assemble_and_create_expected "ld_a_nn"
create_z80_test "ld_bc_a" "ld (bc), a"
assemble_and_create_expected "ld_bc_a"
create_z80_test "ld_de_a" "ld (de), a"
assemble_and_create_expected "ld_de_a"
create_z80_test "ld_nn_a" "ld (0x5678), a"
assemble_and_create_expected "ld_nn_a"
create_z80_test "ld_hl_n" "ld (hl), 0xAA"
assemble_and_create_expected "ld_hl_n"
create_z80_test "ld_hl_b" "ld (hl), b"
assemble_and_create_expected "ld_hl_b"
create_z80_test "ld_a_i" "ld a, i"
assemble_and_create_expected "ld_a_i"
create_z80_test "ld_a_r" "ld a, r"
assemble_and_create_expected "ld_a_r"
create_z80_test "ld_i_a" "ld i, a"
assemble_and_create_expected "ld_i_a"
create_z80_test "ld_r_a" "ld r, a"
assemble_and_create_expected "ld_r_a"

# 8-bit Arithmetic/Logical (INC/DEC r)
create_z80_test "inc_b" "ld b, 0x01\n\tinc b"
assemble_and_create_expected "inc_b"
create_z80_test "dec_c" "ld c, 0x01\n\tdec c"
assemble_and_create_expected "dec_c"
create_z80_test "inc_a" "ld a, 0x01\n\tinc a"
assemble_and_create_expected "inc_a"
create_z80_test "inc_hl_mem" "ld hl, 0x2000\n\tdefb 0x05\n\torg 0x2000\n\tinc (hl)"
assemble_and_create_expected "inc_hl_mem"
create_z80_test "dec_hl_mem" "ld hl, 0x2000\n\tdefb 0x05\n\torg 0x2000\n\tdec (hl)"
assemble_and_create_expected "dec_hl_mem"

# 8-bit Arithmetic/Logical (ADD, SUB, AND, OR, XOR, CP)
create_z80_test "add_a_b" "ld a, 0x10\n\tld b, 0x05\n\tadd a, b"
assemble_and_create_expected "add_a_b"
create_z80_test "sub_c" "ld a, 0x10\n\tld c, 0x05\n\tsub c"
assemble_and_create_expected "sub_c"
create_z80_test "and_d" "ld a, 0xFF\n\tld d, 0xF0\n\tand d"
assemble_and_create_expected "and_d"
create_z80_test "or_e" "ld a, 0x0F\n\tld e, 0xF0\n\tor e"
assemble_and_create_expected "or_e"
create_z80_test "xor_h" "ld a, 0xAA\n\tld h, 0x55\n\txor h"
assemble_and_create_expected "xor_h"
create_z80_test "cp_l" "ld a, 0x10\n\tld l, 0x10\n\tcp l"
assemble_and_create_expected "cp_l"
create_z80_test "add_a_n" "ld a, 0x10\n\tadd a, 0x05"
assemble_and_create_expected "add_a_n"
create_z80_test "sub_n" "ld a, 0x10\n\tsub 0x05"
assemble_and_create_expected "sub_n"
create_z80_test "and_n" "ld a, 0xFF\n\tand 0xF0"
assemble_and_create_expected "and_n"
create_z80_test "or_n" "ld a, 0x0F\n\tor 0xF0"
assemble_and_create_expected "or_n"
create_z80_test "xor_n" "ld a, 0xAA\n\txor 0x55"
assemble_and_create_expected "xor_n"
create_z80_test "cp_n" "ld a, 0x10\n\tcp 0x10"
assemble_and_create_expected "cp_n"
create_z80_test "add_a_hl_mem" "ld a, 0x10\n\tld hl, 0x2000\n\tdefb 0x05\n\torg 0x2000\n\tadd a, (hl)"
assemble_and_create_expected "add_a_hl_mem"
create_z80_test "sub_hl_mem" "ld a, 0x10\n\tld hl, 0x2000\n\tdefb 0x05\n\torg 0x2000\n\tsub (hl)"
assemble_and_create_expected "sub_hl_mem"
create_z80_test "and_hl_mem" "ld a, 0xFF\n\tld hl, 0x2000\n\tdefb 0xF0\n\torg 0x2000\n\tand (hl)"
assemble_and_create_expected "and_hl_mem"
create_z80_test "or_hl_mem" "ld a, 0x0F\n\tld hl, 0x2000\n\tdefb 0xF0\n\torg 0x2000\n\tor (hl)"
assemble_and_create_expected "or_hl_mem"
create_z80_test "xor_hl_mem" "ld a, 0xAA\n\tld hl, 0x2000\n\tdefb 0x55\n\torg 0x2000\n\txor (hl)"
assemble_and_create_expected "xor_hl_mem"
create_z80_test "cp_hl_mem" "ld a, 0x10\n\tld hl, 0x2000\n\tdefb 0x10\n\torg 0x2000\n\tcp (hl)"
assemble_and_create_expected "cp_hl_mem"

# 16-bit Loads
create_z80_test "ld_bc_nn" "ld bc, 0x1234"
assemble_and_create_expected "ld_bc_nn"
create_z80_test "ld_de_nn" "ld de, 0x5678"
assemble_and_create_expected "ld_de_nn"
create_z80_test "ld_hl_nn" "ld hl, 0x9ABC"
assemble_and_create_expected "ld_hl_nn"
create_z80_test "ld_sp_nn" "ld sp, 0xDEF0"
assemble_and_create_expected "ld_sp_nn"
create_z80_test "ld_hl_nn_mem" "ld hl, (0x1234)"
assemble_and_create_expected "ld_hl_nn_mem"
create_z80_test "ld_nn_hl" "ld (0x5678), hl"
assemble_and_create_expected "ld_nn_hl"
create_z80_test "push_bc" "ld bc, 0x1234\n\tpush bc"
assemble_and_create_expected "push_bc"
create_z80_test "pop_bc" "ld sp, 0xFFFE\n\tld bc, 0x1234\n\tpush bc\n\tpop de" # Pop into DE to see change
assemble_and_create_expected "pop_bc"
create_z80_test "ld_sp_hl" "ld hl, 0x1234\n\tld sp, hl"
assemble_and_create_expected "ld_sp_hl"
create_z80_test "ld_sp_ix" "ld ix, 0x1234\n\tld sp, ix"
assemble_and_create_expected "ld_sp_ix"
create_z80_test "ld_sp_iy" "ld iy, 0x1234\n\tld sp, iy"
assemble_and_create_expected "ld_sp_iy"

# Exchanges, Block Transfers, Search
create_z80_test "ex_de_hl" "ex de, hl"
assemble_and_create_expected "ex_de_hl"
create_z80_test "ex_af_af_prime" "ex af, af'"
assemble_and_create_expected "ex_af_af_prime"
create_z80_test "exx" "exx"
assemble_and_create_expected "exx"

create_z80_test "brk" "brk"
assemble_and_create_expected "brk"
create_z80_test "exa" "exa"
assemble_and_create_expected "exa"
create_z80_test "ex_sp_hl" "ld sp, 0xFFFE\n\tld hl, 0x1234\n\tpush hl\n\tld hl, 0x5678\n\tex (sp), hl"
assemble_and_create_expected "ex_sp_hl"
create_z80_test "ldi" "ldi"
assemble_and_create_expected "ldi"
create_z80_test "ldir" "ld hl, 0x1000\n\tld de, 0x1001\n\tld bc, 0x0003\n\tdefb 0xAA, 0xBB, 0xCC\n\torg 0x1000\n\tldir"
assemble_and_create_expected "ldir"

create_z80_test "ldd" "ld hl, 0x1000\n\tld de, 0x2000\n\tld bc, 1\n\tdefb 0xAA\n\torg 0x1000\n\tldd"
assemble_and_create_expected "ldd"
create_z80_test "lddr" "ld hl, 0x1002\n\tld de, 0x2002\n\tld bc, 3\n\tdefb 0xAA, 0xBB, 0xCC\n\torg 0x1000\n\tlddr"
assemble_and_create_expected "lddr"
create_z80_test "cpi" "ld hl, 0x1000\n\tld a, 0xAA\n\tld bc, 0x0001\n\tdefb 0xAA\n\torg 0x1000\n\tcpi"
assemble_and_create_expected "cpi"
create_z80_test "cpir" "ld hl, 0x1000\n\tld a, 0xBB\n\tld bc, 0x0003\n\tdefb 0xAA, 0xBB, 0xCC\n\torg 0x1000\n\tcpir"
assemble_and_create_expected "cpir"

create_z80_test "cpd" "ld hl, 0x1002\n\tld bc, 0x0003\n\tld a, 0xAA\n\tdefb 0xAA, 0xBB, 0xCC\n\torg 0x1002\n\tcpd"
assemble_and_create_expected "cpd"
create_z80_test "cpdr" "ld hl, 0x1002\n\tld bc, 0x0003\n\tld a, 0xBB\n\tdefb 0xAA, 0xBB, 0xCC\n\torg 0x1002\n\tcpdr"
assemble_and_create_expected "cpdr"

# 16-bit Arithmetic
create_z80_test "add_hl_bc" "ld hl, 0x1000\n\tld bc, 0x0010\n\tadd hl, bc"
assemble_and_create_expected "add_hl_bc"
create_z80_test "adc_hl_de" "ld hl, 0x1000\n\tld de, 0x0010\n\tadc hl, de"
assemble_and_create_expected "adc_hl_de"
create_z80_test "sbc_hl_sp" "ld hl, 0x1000\n\tld sp, 0x0010\n\tsbc hl, sp"
assemble_and_create_expected "sbc_hl_sp"
create_z80_test "inc_bc" "ld bc, 0x1234\n\tinc bc"
assemble_and_create_expected "inc_bc"
create_z80_test "dec_de" "ld de, 0x1234\n\tdec de"
assemble_and_create_expected "dec_de"

# General-Purpose Arithmetic/CPU Control
create_z80_test "halt" "halt"
assemble_and_create_expected "halt"
create_z80_test "di" "di"
assemble_and_create_expected "di"
create_z80_test "ei" "ei"
assemble_and_create_expected "ei"
create_z80_test "daa" "ld a, 0x99\n\tadd a, 0x01\n\tdaa"
assemble_and_create_expected "daa"
create_z80_test "cpl" "ld a, 0xAA\n\tcpl"
assemble_and_create_expected "cpl"
create_z80_test "neg" "ld a, 0x05\n\tneg"
assemble_and_create_expected "neg"
create_z80_test "ccf" "ccf"
assemble_and_create_expected "ccf"
create_z80_test "scf" "scf"
assemble_and_create_expected "scf"
create_z80_test "im0" "im 0"
assemble_and_create_expected "im0"
create_z80_test "im1" "im 1"
assemble_and_create_expected "im1"
create_z80_test "im2" "im 2"
assemble_and_create_expected "im2"

create_z80_test "in_a_n" "in a, (0x10)"
assemble_and_create_expected "in_a_n"
create_z80_test "out_n_a" "out (0x10), a"
assemble_and_create_expected "out_n_a"
create_z80_test "in_c_c" "in c, (c)"
assemble_and_create_expected "in_c_c"
create_z80_test "out_c_c" "out (c), c"
assemble_and_create_expected "out_c_c"
create_z80_test "ind" "ind"
assemble_and_create_expected "ind"
create_z80_test "indr" "indr"
assemble_and_create_expected "indr"
create_z80_test "ini" "ini"
assemble_and_create_expected "ini"
create_z80_test "inir" "inir"
assemble_and_create_expected "inir"
create_z80_test "outd" "outd"
assemble_and_create_expected "outd"
create_z80_test "outi" "outi"
assemble_and_create_expected "outi"
create_z80_test "otdr" "otdr"
assemble_and_create_expected "otdr"
create_z80_test "otir" "otir"
assemble_and_create_expected "otir"

# Rotates and Shifts
create_z80_test "rlca" "rlca"
assemble_and_create_expected "rlca"
create_z80_test "rla" "rla"
assemble_and_create_expected "rla"
create_z80_test "rrca" "rrca"
assemble_and_create_expected "rrca"
create_z80_test "rra" "rra"
assemble_and_create_expected "rra"

create_z80_test "rl_c" "ld c, 0x80\n\trl c"
assemble_and_create_expected "rl_c"
create_z80_test "rr_d" "ld d, 0x01\n\trr d"
assemble_and_create_expected "rr_d"
create_z80_test "sll_e" "ld e, 0x80\n\tsll e"
assemble_and_create_expected "sll_e"
create_z80_test "rlc_b" "ld b, 0x80\n\trlc b"
assemble_and_create_expected "rlc_b"
create_z80_test "rrc_c" "ld c, 0x01\n\trrc c"
assemble_and_create_expected "rrc_c"
create_z80_test "sla_d" "ld d, 0x80\n\tsla d"
assemble_and_create_expected "sla_d"
create_z80_test "sra_e" "ld e, 0x80\n\tsra e"
assemble_and_create_expected "sra_e"
create_z80_test "srl_h" "ld h, 0x01\n\tsrl h"
assemble_and_create_expected "srl_h"
create_z80_test "rld" "ld hl, 0x1000\n\tld a, 0x01\n\tdefb 0x23\n\torg 0x1000\n\trld"
assemble_and_create_expected "rld"
create_z80_test "rrd" "ld hl, 0x1000\n\tld a, 0x10\n\tdefb 0x23\n\torg 0x1000\n\trrd"
assemble_and_create_expected "rrd"

# Bit Set, Reset, Test
create_z80_test "bit_0_b" "ld b, 0x01\n\tbit 0, b"
assemble_and_create_expected "bit_0_b"
create_z80_test "set_7_c" "ld c, 0x00\n\tset 7, c"
assemble_and_create_expected "set_7_c"
create_z80_test "res_0_d" "ld d, 0xFF\n\tres 0, d"
assemble_and_create_expected "res_0_d"
create_z80_test "bit_0_hl_mem" "ld hl, 0x1000\n\tdefb 0x01\n\torg 0x1000\n\tbit 0, (hl)"
assemble_and_create_expected "bit_0_hl_mem"
create_z80_test "set_7_hl_mem" "ld hl, 0x1000\n\tdefb 0x00\n\torg 0x1000\n\tset 7, (hl)"
assemble_and_create_expected "set_7_hl_mem"
create_z80_test "res_0_hl_mem" "ld hl, 0x1000\n\tdefb 0xFF\n\torg 0x1000\n\tres 0, (hl)"
assemble_and_create_expected "res_0_hl_mem"

# Jumps
create_z80_test "jp_nn" "jp 0x1234"
assemble_and_create_expected "jp_nn"
create_z80_test "jp_nz_nn" "jp nz, 0x1234"
assemble_and_create_expected "jp_nz_nn"
create_z80_test "jr_e" "jr target\ntarget:"
assemble_and_create_expected "jr_e"
create_z80_test "jr_z_e" "jr z, target\ntarget:"
assemble_and_create_expected "jr_z_e"
create_z80_test "djnz_e" "ld b, 0x02\n\tdjnz target\ntarget:"
assemble_and_create_expected "djnz_e"

# Calls and Returns
create_z80_test "call_nn" "call 0x1234"
assemble_and_create_expected "call_nn"
create_z80_test "call_c_nn" "call c, 0x1234"
assemble_and_create_expected "call_c_nn"
create_z80_test "ret" "ret"
assemble_and_create_expected "ret"
create_z80_test "ret_nc" "ret nc"
assemble_and_create_expected "ret_nc"
create_z80_test "reti" "reti"
assemble_and_create_expected "reti"
create_z80_test "retn" "retn"
assemble_and_create_expected "retn"

# Restarts
create_z80_test "rst_00h" "rst 0x00"
assemble_and_create_expected "rst_00h"
create_z80_test "rst_38h" "rst 0x38"
assemble_and_create_expected "rst_38h"

# Instructions with IX/IY
create_z80_test "ld_ix_nn" "ld ix, 0x1234"
assemble_and_create_expected "ld_ix_nn"
create_z80_test "ld_iy_nn" "ld iy, 0x5678"
assemble_and_create_expected "ld_iy_nn"
create_z80_test "ld_ix_d_n" "ld (ix+5), 0xAA"
assemble_and_create_expected "ld_ix_d_n"
create_z80_test "ld_iy_d_n" "ld (iy-5), 0xBB"
assemble_and_create_expected "ld_iy_d_n"
create_z80_test "ld_b_ix_d" "ld b, (ix+5)"
assemble_and_create_expected "ld_b_ix_d"
create_z80_test "ld_c_iy_d" "ld c, (iy-5)"
assemble_and_create_expected "ld_c_iy_d"
create_z80_test "ld_ix_d_b" "ld (ix+5), b"
assemble_and_create_expected "ld_ix_d_b"
create_z80_test "ld_iy_d_c" "ld (iy-5), c"
assemble_and_create_expected "ld_iy_d_c"
create_z80_test "add_a_ix_d" "ld a, 0x10\n\tld (ix+5), 0x05\n\tadd a, (ix+5)"
assemble_and_create_expected "add_a_ix_d"
create_z80_test "inc_ix_d" "ld (ix+5), 0x05\n\tinc (ix+5)"
assemble_and_create_expected "inc_ix_d"
create_z80_test "bit_0_ix_d" "ld (ix+5), 0x01\n\tbit 0, (ix+5)"
assemble_and_create_expected "bit_0_ix_d"
create_z80_test "set_7_iy_d" "ld (iy-5), 0x00\n\tset 7, (iy-5)"
assemble_and_create_expected "set_7_iy_d"
create_z80_test "res_0_ix_d" "ld (ix+5), 0xFF\n\tres 0, (ix+5)"
assemble_and_create_expected "res_0_ix_d"
create_z80_test "push_ix" "ld ix, 0x1234\n\tpush ix"
assemble_and_create_expected "push_ix"
create_z80_test "pop_ix" "ld sp, 0xFFFE\n\tld ix, 0x1234\n\tpush ix\n\tpop iy"
assemble_and_create_expected "pop_ix"
create_z80_test "add_ix_bc" "ld ix, 0x1000\n\tld bc, 0x0010\n\tadd ix, bc"
assemble_and_create_expected "add_ix_bc"
create_z80_test "add_iy_de" "ld iy, 0x1000\n\tld de, 0x0010\n\tadd iy, de"
assemble_and_create_expected "add_iy_de"

# --- New tests for pseudo-instructions and expressions ---

# ORG and ALIGN
create_z80_test "org_align" "org 0x200\n\tdefb 0x01\n\talign 0x100\n\tdefb 0x02"
assemble_and_create_expected "org_align"

# DEFB, DEFW, DEFD, DEFC, DEFS
create_z80_test "defb_data" "defb 0x11, 0x22, \"ABC\""
assemble_and_create_expected "defb_data"
create_z80_test "defw_data" "defw 0x1234, 0x5678"
assemble_and_create_expected "defw_data"
create_z80_test "defd_data" "defd 0x12345678"
assemble_and_create_expected "defd_data"
create_z80_test "defc_data" "defc \"Hello\""
assemble_and_create_expected "defc_data"
create_z80_test "defs_data" "defs 10, 0xAA"
assemble_and_create_expected "defs_data"

create_z80_test "defz_data" "defz \"Hello\""
assemble_and_create_expected "defz_data"

# EQU and Expressions
create_z80_test_raw "equ_expression" "MY_VAR equ 0x10 + 5\n\tld a, MY_VAR"
assemble_and_create_expected "equ_expression"
create_z80_test_raw "label_equals_expression" "MY_VAR = 0x20 - 2\n\tld a, MY_VAR"
assemble_and_create_expected "label_equals_expression"
create_z80_test_raw "complex_expression" "VAL = (10 * 2) / 5 + (1 << 2)\n\tld a, VAL"
assemble_and_create_expected "complex_expression"
# Corrected current_address_symbol
create_z80_test_raw "current_address_symbol" "START:\n\tdefb $ - START"
assemble_and_create_expected "current_address_symbol"

# Conditional Assembly (IF/ELSE/ENDIF)
create_z80_test_raw "if_true" "MY_FLAG equ 1\nif MY_FLAG\n\tld a, 0x01\nelse\n\tld a, 0x00\nendif"
assemble_and_create_expected "if_true"
create_z80_test_raw "if_false" "MY_FLAG equ 0\nif MY_FLAG\n\tld a, 0x01\nelse\n\tld a, 0x00\nendif"
assemble_and_create_expected "if_false"
create_z80_test_raw "if_elif_else" "MODE equ 2\nif MODE = 1\n\tld a, 0x01\nelif MODE = 2\n\tld a, 0x02\nelse\n\tld a, 0x03\nendif"
assemble_and_create_expected "if_elif_else"

create_z80_test "end_simple" "ld a, 0x10\n\tend\n\tld a, 0x20"
assemble_and_create_expected "end_simple"

# Macros (simple)
create_z80_test_raw "macro_simple" "MY_MACRO macro\n\tld a, 0x11\nendm\nMY_MACRO"
assemble_and_create_expected "macro_simple"
# Corrected macro_with_params
create_z80_test_raw "macro_with_params" "ADD_VAL macro val\n\tadd a, val\nendm\n\tld a, 0x05\n\tADD_VAL 0x03"
assemble_and_create_expected "macro_with_params"
create_z80_test_raw "macro_local_label" "LOOP_MACRO macro\nLOCAL_LABEL\\?:\n\tdec b\n\tjr nz, LOCAL_LABEL\\? \nendm\n\tld b, 0x05\nLOOP_MACRO"
assemble_and_create_expected "macro_local_label"

create_z80_test "mulub_a_b" "mulub a, b"
assemble_and_create_expected "mulub_a_b"
create_z80_test "muluw_hl_de" "muluw hl, de"
assemble_and_create_expected "muluw_hl_de"

# NOP (already there, keeping for consistency)
create_z80_test "nop_single" "nop"
assemble_and_create_expected "nop_single"


INCLUDE_TEST_DIR="tests/include_test"
echo "Cleaning up previous test artifacts in $INCLUDE_TEST_DIR..."
rm -f "$INCLUDE_TEST_DIR/*.bin" "$INCLUDE_TEST_DIR/*.expected.bin"

# --- New tests for include directive ---
assemble_and_create_expected "main" "$INCLUDE_TEST_DIR"

# --- Generate expected files for general tests ---
GENERAL_TEST_DIR="tests/general"
echo "Generating expected files for general tests in $GENERAL_TEST_DIR..."
rm -f "$GENERAL_TEST_DIR/*.bin" "$GENERAL_TEST_DIR/*.expected.bin"
assemble_and_create_expected "simple" "$GENERAL_TEST_DIR"
assemble_and_create_expected "labels" "$GENERAL_TEST_DIR"
assemble_and_create_expected "macros" "$GENERAL_TEST_DIR"

echo "Generated and assembled all initial .z80 test files and created .expected.bin files in $TEST_DIR, $INCLUDE_TEST_DIR and $GENERAL_TEST_DIR"