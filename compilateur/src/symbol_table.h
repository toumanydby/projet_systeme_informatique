#ifndef SYMBOL_TABLE_H
#define SYMBOL_TABLE_H

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define BUFFER_SIZE 64

enum OPCODE {
    ADD=1, MUL=2, SOU=3, DIV=4, COP=5, AFC=6, LOAD=7, STORE=8  
};

typedef struct Symobl {
    char name[BUFFER_SIZE]; // nom du symbole dans la table des symboles
    int address; // addresse du symbole dans la table
    int is_temp; // 0 = normal, 1 = temporaire 
    struct Symbol *next_symbol;
} Symbol;

typedef struct {
    Symbol *vars;     // variables persistantes
    Symbol *temps;    // pile de temporaires
    int var_count;
    int temp_count;
} Symbol_table;

void init_symbol_table(Symbol_table *symbols_table);
void free_symbol_table(Symbol_table *symbols_table);
int add_symbol(Symbol_table *symbols_table, const char *name);
int new_temp_variable(Symbol_table *symbols_table);
void free_temp_variable(Symbol_table *table);
int get_symbol_address(Symbol_table *symbols_table, const char *name);
void print_table(Symbol_table *symbols_table);

#endif