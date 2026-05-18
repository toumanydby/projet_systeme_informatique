/*
 * interpreter.c
 * 
 * Interpréteur du langage assembleur généré par le compilateur.
 * Lit le fichier output.asm et exécute chaque instruction.
 * 
 * Jeu d'instructions supporté :
 *   AFC  addr  value          -- memory[addr] = value
 *   COP  dest  src            -- memory[dest] = memory[src]
 *   ADD  res   op1   op2      -- memory[res]  = memory[op1] + memory[op2]
 *   SOU  res   op1   op2      -- memory[res]  = memory[op1] - memory[op2]
 *   MUL  res   op1   op2      -- memory[res]  = memory[op1] * memory[op2]
 *   DIV  res   op1   op2      -- memory[res]  = memory[op1] / memory[op2]
 *   EQU  res   op1   op2      -- memory[res]  = (memory[op1] == memory[op2]) ? 1 : 0
 *   INF  res   op1   op2      -- memory[res]  = (memory[op1] <  memory[op2]) ? 1 : 0
 *   SUP  res   op1   op2      -- memory[res]  = (memory[op1] >  memory[op2]) ? 1 : 0
 *   JMP  line                 -- PC = line  (1-indexé)
 *   JMPF cond  line           -- if memory[cond] == 0 then PC = line
 *   LOAD res   @addr          -- memory[res] = data_mem[addr]
 *   STORE @addr src           -- data_mem[addr] = memory[src]
 *   PRI  addr                 -- affiche memory[addr]
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// Constantes
#define MAX_INSTRUCTIONS 1024
#define MEMORY_SIZE      1024

// Types
typedef enum {
    OP_AFC, OP_COP,
    OP_ADD, OP_SOU, OP_MUL, OP_DIV,
    OP_EQU, OP_INF, OP_SUP,
    OP_JMP, OP_JMPF,
    OP_LOAD, OP_STORE,
    OP_PRI,
    OP_UNKNOWN
} Opcode;

typedef struct {
    Opcode op;
    int    a, b, c;   /* opérandes (sémantique dépend de l'instruction) */
} Instruction;

// Mémoires
static int memory[MEMORY_SIZE]   = {0};  /* mémoire de données (variables) */
static int data_mem[MEMORY_SIZE] = {0};  /* mémoire de données LOAD/STORE  */

// Programme chargé
static Instruction program[MAX_INSTRUCTIONS];
static int         prog_size = 0;

// Parsing
static Opcode parse_opcode(const char *s)
{
    if (strcmp(s, "AFC")   == 0) return OP_AFC;
    if (strcmp(s, "COP")   == 0) return OP_COP;
    if (strcmp(s, "ADD")   == 0) return OP_ADD;
    if (strcmp(s, "SOU")   == 0) return OP_SOU;
    if (strcmp(s, "MUL")   == 0) return OP_MUL;
    if (strcmp(s, "DIV")   == 0) return OP_DIV;
    if (strcmp(s, "EQU")   == 0) return OP_EQU;
    if (strcmp(s, "INF")   == 0) return OP_INF;
    if (strcmp(s, "SUP")   == 0) return OP_SUP;
    if (strcmp(s, "JMP")   == 0) return OP_JMP;
    if (strcmp(s, "JMPF")  == 0) return OP_JMPF;
    if (strcmp(s, "LOAD")  == 0) return OP_LOAD;
    if (strcmp(s, "STORE") == 0) return OP_STORE;
    if (strcmp(s, "PRI")   == 0) return OP_PRI;
    return OP_UNKNOWN;
}

/* Parse un opérande : supprime le '@' si présent, retourne l'entier */
static int parse_operand(const char *s)
{
    if (s[0] == '@')
        return atoi(s + 1);
    return atoi(s);
}

/*
 * Charge le fichier assembleur dans le tableau program[].
 * Retourne le nombre d'instructions chargées, ou -1 en cas d'erreur.
 */
static int load_program(const char *filename)
{
    FILE *f = fopen(filename, "r");
    if (!f) {
        fprintf(stderr, "Erreur : impossible d'ouvrir '%s'\n", filename);
        return -1;
    }

    char line[256];
    int  count = 0;

    while (fgets(line, sizeof(line), f) && count < MAX_INSTRUCTIONS) {
        /* Ignorer les lignes vides */
        char op_str[32], a_str[32], b_str[32], c_str[32];
        op_str[0] = a_str[0] = b_str[0] = c_str[0] = '\0';

        int n = sscanf(line, "%31s %31s %31s %31s",
                       op_str, a_str, b_str, c_str);
        if (n < 1 || op_str[0] == '\0' || op_str[0] == '\n')
            continue;

        Instruction instr = {OP_UNKNOWN, 0, 0, 0};
        instr.op = parse_opcode(op_str);

        switch (instr.op) {
        /*  AFC  addr  value  */
        case OP_AFC:
            instr.a = parse_operand(a_str);
            instr.b = atoi(b_str);          /* valeur constante brute */
            break;

        /*  COP  dest  src  */
        case OP_COP:
            instr.a = parse_operand(a_str);
            instr.b = parse_operand(b_str);
            break;

        /*  ADD/SOU/MUL/DIV/EQU/INF/SUP  res  op1  op2  */
        case OP_ADD: case OP_SOU: case OP_MUL: case OP_DIV:
        case OP_EQU: case OP_INF: case OP_SUP:
            instr.a = parse_operand(a_str);
            instr.b = parse_operand(b_str);
            instr.c = parse_operand(c_str);
            break;

        /*  JMP  line  */
        case OP_JMP:
            instr.a = atoi(a_str);          /* numéro de ligne 1-indexé */
            break;

        /*  JMPF  cond  line  */
        case OP_JMPF:
            instr.a = parse_operand(a_str); /* adresse de la condition  */
            instr.b = atoi(b_str);          /* numéro de ligne 1-indexé */
            break;

        /*  LOAD  res  @addr  */
        case OP_LOAD:
            instr.a = parse_operand(a_str); /* registre résultat        */
            instr.b = parse_operand(b_str); /* adresse mémoire données  */
            break;

        /*  STORE  @addr  src  */
        case OP_STORE:
            instr.a = parse_operand(a_str); /* adresse mémoire données  */
            instr.b = parse_operand(b_str); /* registre source          */
            break;

        /*  PRI  addr  */
        case OP_PRI:
            instr.a = parse_operand(a_str);
            break;

        default:
            fprintf(stderr,
                    "Avertissement : instruction inconnue ligne %d : '%s'\n",
                    count + 1, op_str);
            break;
        }

        program[count++] = instr;
    }

    fclose(f);
    return count;
}

// Exécution
static void run(void)
{
    int pc = 0; /* compteur programme (0-indexé) */

    while (pc >= 0 && pc < prog_size) {
        Instruction *i = &program[pc];
        int next_pc = pc + 1; /* par défaut : instruction suivante */

        switch (i->op) {
        case OP_AFC:
            memory[i->a] = i->b;
            break;

        case OP_COP:
            memory[i->a] = memory[i->b];
            break;

        case OP_ADD:
            memory[i->a] = memory[i->b] + memory[i->c];
            break;

        case OP_SOU:
            memory[i->a] = memory[i->b] - memory[i->c];
            break;

        case OP_MUL:
            memory[i->a] = memory[i->b] * memory[i->c];
            break;

        case OP_DIV:
            if (memory[i->c] == 0) {
                fprintf(stderr,
                        "Erreur : division par zéro à la ligne %d\n", pc + 1);
                exit(EXIT_FAILURE);
            }
            memory[i->a] = memory[i->b] / memory[i->c];
            break;

        case OP_EQU:
            memory[i->a] = (memory[i->b] == memory[i->c]) ? 1 : 0;
            break;

        case OP_INF:
            memory[i->a] = (memory[i->b] <  memory[i->c]) ? 1 : 0;
            break;

        case OP_SUP:
            memory[i->a] = (memory[i->b] >  memory[i->c]) ? 1 : 0;
            break;

        // JMP : saut inconditionnel. Les lignes dans le .asm sont 1-indexées.
        case OP_JMP:
            next_pc = i->a - 1;
            break;

        // JMPF : saut si la condition est fausse (== 0)
        case OP_JMPF:
            if (memory[i->a] == 0)
                next_pc = i->b - 1;
            break;

        case OP_LOAD:
            memory[i->a] = data_mem[i->b];
            break;

        case OP_STORE:
            data_mem[i->a] = memory[i->b];
            break;

        case OP_PRI:
            printf("%d\n", memory[i->a]);
            break;

        default:
            // instruction inconnue : on l'ignore
            break;
        }

        pc = next_pc;
    }
}

// Point d'entrée
int main(int argc, char *argv[])
{
    const char *filename = "output.asm";
    if (argc >= 2)
        filename = argv[1];

    prog_size = load_program(filename);
    if (prog_size < 0)
        return EXIT_FAILURE;

    if (prog_size == 0) {
        fprintf(stderr, "Avertissement : programme vide.\n");
        return EXIT_SUCCESS;
    }

    run();
    return EXIT_SUCCESS;
}