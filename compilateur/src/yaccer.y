%{
#include <stdlib.h>
#include <stdio.h>
#include "symbol_table.h"
void yyerror(char *s);
int yylex();
FILE *output_asm;
Symbol_table table;
%}

%union { int nb; char *var; }
%token tMAIN tACO tACF tINT tCONST tEQUAL tSUB tADD tMULT tDIV tPO tPF tAFFECT tLINEBREAK tTAB tCOMMA tSEMICOL tCOMMENT tPRINT tVOID

%token <nb> tNB tNBEXP
%token <var> tVAR

%type <nb> Expression // nb a la fin du compilateur

%right tAFFECT
%left tADD tSUB
%left tMULT tDIV

%start Compilateur

%%

/* Program:  Functions ; 

Functions: Function Functions
         | Function 
         ; */

/* Function: tINT tMAIN tPO Params tPF {printf("")} Corps
        ;
         */

/* Params: tINT tVAR
      | tVOID 
      | Params tCOMMA tINT tVAR
      ; */


Compilateur : tMAIN tPO tPF {printf("Programme main valide\n");} Corps;            ;
            
Corps : tACO Declarations Instructions tACF {printf("Corps du programme valide\n");}

Declarations: Declaration Declarations
            | /* vide */
            ;

Declaration : tINT Vars tSEMICOL 
            | tCONST tINT Consts tSEMICOL ;

Vars : tVAR { add_symbol(&table, $1); }

     | tVAR tCOMMA Vars { add_symbol(&table, $1); }

     | tVAR tAFFECT Expression {int addr = add_symbol(&table, $1);
                                fprintf(output_asm,"COP %d %d\n", addr, $3); 
                                free_temp_variable(&table);}

     | tVAR tAFFECT Expression tCOMMA Vars {int addr = add_symbol(&table, $1);
                                            fprintf(output_asm,"COP %d %d\n", addr, $3);};

Consts : tVAR tAFFECT Expression {int addr = add_symbol(&table, $1);
                                  fprintf(output_asm,"COP %d %d\n", addr, $3);
                                  free_temp_variable(&table);}

       | tVAR tAFFECT Expression tCOMMA Consts {int addr = add_symbol(&table, $1);
                                                fprintf(output_asm,"COP %d %d\n", addr, $3);};

Instructions: Instruction Instructions
            | /* vide */
            ;

Instruction : tVAR tAFFECT Expression tSEMICOL {int addr = get_symbol_address(&table, $1);
                                                fprintf(output_asm,"COP %d %d\n", addr, $3);
                                                free_temp_variable(&table);}

            | tPRINT tPO Expression tPF tSEMICOL {fprintf(output_asm,"PRI %d\n", $3);
                                                  free_temp_variable(&table);}
            ;
        
Expression : Expression tADD Expression { int res = new_temp_variable(&table);
                                          fprintf(output_asm,"ADD %d %d %d\n", res, $1, $3); 
                                          free_temp_variable(&table);
                                          free_temp_variable(&table);
                                          $$ = res;}

           | Expression tSUB Expression { int res = new_temp_variable(&table);
                                          fprintf(output_asm,"SOU %d %d %d\n", res, $1, $3); 
                                          free_temp_variable(&table);
                                          free_temp_variable(&table);
                                          $$ = res;}

           | Expression tMULT Expression { int res = new_temp_variable(&table);
                                          fprintf(output_asm,"MUL %d %d %d\n", res, $1, $3); 
                                          free_temp_variable(&table);
                                          free_temp_variable(&table);
                                          $$ = res;}

           | Expression tDIV Expression { int res = new_temp_variable(&table);
                                          fprintf(output_asm,"DIV %d %d %d\n", res, $1, $3); 
                                          free_temp_variable(&table);
                                          free_temp_variable(&table);
                                          $$ = res;}

           | tNB {int res = new_temp_variable(&table);
                  fprintf(output_asm,"AFC %d %d\n", res, $1); 
                  $$ = res;}

           | tNBEXP { int res = new_temp_variable(&table);
                      fprintf(output_asm,"AFC %d %d\n", res, $1); 
                      $$ = res;}

           | tVAR { $$ = get_symbol_address(&table, $1);}
           ;

%%

int main(void) {
  printf("Compilateur\n");
  init_symbol_table(&table);
  output_asm = fopen("output.asm", "w"); 
  return yyparse();
}

void yyerror(char *s) {
  fprintf(stderr, "Erreur: %s\n", s);
}
