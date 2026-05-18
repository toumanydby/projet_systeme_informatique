GRM       = src/yaccer.y
LEX       = src/lexerv2.l

BIN_DIR   = bin
BIN       = compil.exe
INTERP    = interp.exe

CC        = gcc
CFLAGS    = -Wall -g

OBJ       = $(addprefix $(BIN_DIR)/, y.tab.o lex.yy.o symbol_table.o)

.PHONY: all run clean run-interp run-cross

all: $(BIN) $(INTERP)

$(BIN_DIR):
	mkdir -p $(BIN_DIR)

src/y.tab.c src/y.tab.h: $(GRM)
	cd src && bison -d -y $(notdir $(GRM))

src/lex.yy.c: $(LEX) src/y.tab.h
	cd src && flex -o lex.yy.c $(notdir $(LEX))

$(BIN_DIR)/%.o: src/%.c | $(BIN_DIR)
	$(CC) -c $(CFLAGS) $(CPPFLAGS) $< -o $@

$(BIN): $(OBJ) | $(BIN_DIR)
	$(CC) $(CFLAGS) $(CPPFLAGS) $^ -o $@

$(INTERP): src/interpreteur.c | $(BIN_DIR)
	$(CC) $(CFLAGS) $< -o $@

run: $(BIN)
	./$(BIN) < src/test.c

run-interp: $(INTERP)
	./$(INTERP) output.asm

run-cross:
	python3 src/cross-assembleur.py

clean:
	rm -f $(OBJ) $(BIN) $(INTERP) src/y.tab.c src/y.tab.h src/lex.yy.c