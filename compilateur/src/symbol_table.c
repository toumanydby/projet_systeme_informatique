#include "symbol_table.h"

void init_symbol_table(Symbol_table *symbols_table)
{
    symbols_table->vars = NULL;
    symbols_table->temps = NULL;
    symbols_table->temp_count = 0;
    symbols_table->var_count = 0;
}

void free_list(Symbol *head)
{
    Symbol *current = head;
    while (current != NULL)
    {
        Symbol *next = current->next_symbol;
        free(current);
        current = next;
    }
}

void free_symbol_table(Symbol_table *symbols_table)
{
    if (!symbols_table)
        return;

    free_list(symbols_table->vars);
    free_list(symbols_table->temps);
    symbols_table->vars = NULL;
    symbols_table->temps = NULL;
    symbols_table->var_count = 0;
    symbols_table->temp_count = 0;
}

int add_symbol(Symbol_table *symbols_table, const char *name, int depth)
{
    Symbol *current = symbols_table->vars;

    while (current)
    {
        if (current->depth != depth)
            break;
        
        if (strcmp(current->name, name) == 0){
            printf("ERREUR : variable déjà déclaré dans cette profondeur");
            exit(1);
        }
        current = current->next_symbol;
    }

    Symbol *new_var = malloc(sizeof(Symbol));
    strcpy(new_var->name, name);
    new_var->is_temp = 0;
    new_var->is_pointer = 0;
    new_var->depth = depth;
    new_var->address = symbols_table->var_count++;

    new_var->next_symbol = symbols_table->vars;
    symbols_table->vars = new_var;

    return new_var->address;
}

int new_temp_variable(Symbol_table *symbols_table)
{
    Symbol *temp = malloc(sizeof(Symbol));
    temp->is_temp = 1;
    temp->is_pointer = 0;
    temp->address = symbols_table->var_count + symbols_table->temp_count;
    sprintf(temp->name, "t%d", symbols_table->temp_count);

    temp->next_symbol = symbols_table->temps;
    symbols_table->temps = temp;

    symbols_table->temp_count++;
    return temp->address;
}

void free_temp_variable(Symbol_table *table)
{
    if (!table->temps)
        return;

    Symbol *temp = table->temps;
    table->temps = (Symbol *)temp->next_symbol;

    free(temp);
    table->temp_count--;
}

int get_symbol_address(Symbol_table *table, const char *name) {
    Symbol *curr = table->vars;
    while (curr != NULL) {
        if (strcmp(curr->name, name) == 0) {
            return curr->address;
        }
        curr = curr->next_symbol;
    }

    fprintf(stderr, "Erreur: symbole '%s' non trouvé\n", name);
    exit(EXIT_FAILURE);
}

void print_table(Symbol_table *table)
{
    Symbol *current_vars = table->vars;
    Symbol *current_temps = table->temps;

    printf("---- TABLE DES SYMBOLES ----\n");
    if (current_vars != NULL){
        printf("-- variables classiques --\n");
        while (current_vars != NULL){
            printf("Name: %s | Addr: %d | %s\n",
                   current_vars->name,
                   current_vars->address,
                   current_vars->is_temp ? "TEMP" : "VAR");
            current_vars = current_vars->next_symbol;
        }
    }
    if (current_temps != NULL){
        printf("-- variables temporaires --\n");
        while (current_temps != NULL){
            printf("Name: %s | Addr: %d | %s\n",
                   current_temps->name,
                   current_temps->address,
                   current_temps->is_temp ? "TEMP" : "VAR");
            current_temps = current_temps->next_symbol;
        }
    }
}

void remove_depth(Symbol_table *symbols_table, int depth)
{
    while (symbols_table->vars && symbols_table->vars->depth == depth){
        Symbol *tmp = symbols_table->vars;
        symbols_table->vars = tmp->next_symbol;
        free(tmp);
    }
}

int add_pointer_symbol(Symbol_table *table, const char *name, int depth)
{
    int addr = add_symbol(table, name, depth);
    Symbol *current = table->vars;

    while (current){
        if (current->address == addr){
            current->is_pointer = 1;
            break;
        }
        current = current->next_symbol;
    }

    return addr;
}

int is_pointer_symbol(Symbol_table *table, const char *name)
{
    Symbol *current = table->vars;
    while (current != NULL) {
        if (strcmp(current->name, name) == 0) {
            return current->is_pointer;
        }
        current = current->next_symbol;
    }
    fprintf(stderr, "Erreur: symbole '%s' non trouvé\n", name);
    exit(1);
}

void set_pointer_target(Symbol_table *table, const char *name, int target_addr) {
    Symbol *current = table->vars;
    while (current) {
        if (strcmp(current->name, name) == 0) {
            current->target_address = target_addr;
            return;
        }
        current = current->next_symbol;
    }
}

int get_pointer_target_by_address(Symbol_table *table, int addr) {
    Symbol *current = table->vars;
    while (current) {
        if (current->address == addr && current->is_pointer) {
            return current->target_address;
        }
        current = current->next_symbol;
    }
    return -1;
}

int is_pointer_by_address(Symbol_table *table, int addr) {
    Symbol *current = table->vars;
    while (current) {
        if (current->address == addr) {
            return current->is_pointer;
        }
        current = current->next_symbol;
    }
    return 0;
}



// int main()
// {
//     Symbol_table table;
//     init_symbol_table(&table);

//     add_symbol(&table, "a");
//     add_symbol(&table, "b");

//     int t1 = new_temp_variable(&table);
//     int t2 = new_temp_variable(&table);
//     add_symbol(&table, "c");

//     print_table(&table);
//     int t3 = new_temp_variable(&table);
//     new_temp_variable(&table);
//     new_temp_variable(&table);

//     print_table(&table);
//     free_temp_variable(&table);
//     free_temp_variable(&table);
//     free_temp_variable(&table);
//     print_table(&table);
//     free_temp_variable(&table);
//     free_temp_variable(&table);
//     print_table(&table);
//     free_symbol_table(&table);
//     print_table(&table);

//     return 0;
// }