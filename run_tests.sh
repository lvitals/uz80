#!/bin/bash

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color
FAILURES=0
TESTS_RUN=0

# Ensure uz80 is built
if [ ! -f "./uz80" ]; then
    echo "uz80 executable not found. Attempting to build..."
    make uz80
    if [ ! -f "./uz80" ]; then
        echo "Failed to build uz80. Please build it manually (e.g., 'make uz80') and try again."
        exit 1
    fi
fi

echo "Running Z80 assembler tests..."

while IFS= read -r test_file; do
    # Skip "included.z80" as it's not a main test file
    if [[ "$test_file" == *"included.z80"* ]]; then
        continue
    fi

    dir_name=$(dirname "$test_file")
    base_name=$(basename "$test_file" .z80)
    bin_file="$dir_name/$base_name.bin"
    expected_bin_file="$dir_name/$base_name.expected.bin"

    echo -n "Testing $base_name from $dir_name... "
    
    # Assemble the .z80 file
    ./uz80 "$test_file" -o "$bin_file" > /dev/null 2>&1
    if [ $? -ne 0 ]; then
        echo -e "${RED}ASSEMBLY FAILED!${NC}"
        FAILURES=$((FAILURES + 1))
        continue
    fi
    
    # Compare with the expected .bin file
    if [ ! -f "$expected_bin_file" ]; then
        echo -e "${RED}SKIPPED (No .expected.bin file found)${NC}"
        FAILURES=$((FAILURES + 1)) # Consider it a failure if no expected file exists
        continue
    fi

    if cmp -s "$bin_file" "$expected_bin_file"; then
        echo -e "${GREEN}PASSED${NC}"
    else
        echo -e "${RED}FAILED (Binary mismatch)${NC}"
        FAILURES=$((FAILURES + 1))
    fi
    TESTS_RUN=$((TESTS_RUN + 1))
done < <(find tests -name "*.z80")

echo "--------------------"
echo "Total tests run: $TESTS_RUN"
if [ "$FAILURES" -eq 0 ]; then
    echo -e "${GREEN}All tests passed!${NC}"
    exit 0
else
    echo -e "${RED}$FAILURES test(s) failed.${NC}"
    exit 1
fi