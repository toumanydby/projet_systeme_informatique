#ifndef SYMBOL_TABLE_H
#define SYMBOL_TABLE_H

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define BUFFER_SIZE 256
#define NUMBER_OF_SYMBOLES 256

typedef struct
{
    char name[BUFFER_SIZE]; // nom du symbole dans la table des symboles
    int address; // addresse du symbole dans la table
    int is_temp; // 0 = normal, 1 = temporaire 
} Symbol;

typedef struct
{
    Symbol *symbols; // table des symboles en elle meme
    int nb_symboles; // nb de symboles actuel dans la table
    int capacity; // capacité maximale de la table des symboles 
} Symbol_table;


void init_symbol_table(Symbol_table *symbols_table);
void free_symbol_table(Symbol_table *symbols_table);
int add_symbol(Symbol_table *symbols_table, const char *name, int is_temp);
int get_symbol_address(Symbol_table *symbols_table, const char *name);
void remove_temp_variable(Symbol_table *symbols_table, int address);
void print_symboles_table(const Symbol_table *symbols_table);

#endif