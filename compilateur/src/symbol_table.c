#include "symbol_table.h"

void init_symbol_table(Symbol_table *symbols_table){

    symbols_table->nb_symboles = 0;
    symbols_table->capacity = NUMBER_OF_SYMBOLES;
    symbols_table->symbols = malloc(symbols_table->capacity * sizeof(Symbol));
    if (!symbols_table->symbols) {
        fprintf(stderr, "Erreur: allocation mémoire échouée\n");
        exit(EXIT_FAILURE);
    }
}
