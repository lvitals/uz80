CC = gcc
CFLAGS = -std=c99 -Wall -Wextra -pedantic
TARGET = uz80

.PHONY: all clean test install uninstall

all: $(TARGET)

$(TARGET): uz80.c
	$(CC) -x c $(CFLAGS) -o $(TARGET) uz80.c

clean:
	rm -f $(TARGET) tests/general/*.bin tests/general/*.o tests/include_test/*.bin tests/include_test/*.o tests/instructions/*.bin tests/instructions/*.o

test: all
	./generate_tests.sh
	./run_tests.sh

PREFIX ?= /usr/local

install: all
	install -m 0755 $(TARGET) $(PREFIX)/bin

uninstall:
	rm -f $(PREFIX)/bin/$(TARGET)