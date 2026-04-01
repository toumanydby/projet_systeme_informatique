%{
#include <stdlib.h>
#include <stdio.h>
void yyerror(char *s);
int yylex();
%}

%union { int nb; char *var; }
%token tMAIN tACO tACF tINT tCONST tEQUAL tSUB tADD tMULT tDIV tPO tPF tAFFECT tLINEBREAK tTAB tCOMMA tSEMICOL tCOMMENT tPRINT tVOID

%token <nb> tNB tNBEXP
%token <var> tVAR

%type <var> Expression // nb a la fin du compilateur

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

Declaration : tINT tVAR tSEMICOL {printf("Declaration sans affectation valide de la variable : %s\n", $2); add_symbol(&table, $2);}

            | tINT tVAR tAFFECT Expression tSEMICOL { printf("Declaration avec affectation d'un nombre valide de la variable : %s\n", $2); 
                                                      int add_temp = add_symbol(&table, $2); 
                                                      fprintf("AFC %d %d\n", add_temp, $4);}

            | tCONST tINT tVAR tAFFECT Expression tSEMICOL {  printf("Declaration avec affectation d'une constante valide de nom : %s\n", $3);
                                                              int add_temp = add_symbol(&table, $3); 
                                                              fprintf("AFC %d %d\n", add_temp, $5);}

            | tINT tVAR tCOMMA Declaration {printf("Declaration de plusieurs variables de type int\n"); add_symbol(&table, $2);}

            | tINT tVAR tAFFECT Expression tCOMMA Declaration { printf("Declaration avec affectation de plusieurs variables de type int\n");
                                                                int add_temp = add_symbol(&table, $2); 
                                                                fprintf("AFC %d %d\n", add_temp, $4);} 

            | tCONST tVAR tCOMMA Declaration {printf("Declaration de plusieurs variables de type const\n"); add_symbol(&table, $2);}

            | tCONST tVAR tAFFECT Expression tCOMMA Declaration { printf("Declaration avec affectation de plusieurs variables de type const\n");
                                                                  int add_temp = add_symbol(&table, $2); 
                                                                  fprintf("AFC %d %d\n", add_temp, $4);} 

            | tVAR tCOMMA Declaration {add_symbol(&table, $1);}

            | tVAR tAFFECT Expression tCOMMA Declaration {int add_temp = add_symbol(&table, $1); 
                                                          fprintf("AFC %d %d\n", add_temp, $3);}

            | tVAR tAFFECT Expression tSEMICOL {int add_temp = add_symbol(&table, $1); 
                                                fprintf("AFC %d %d\n", add_temp, $3);}
            ;

Instructions: Instruction Instructions
            | /* vide */
            ;

Instruction : tVAR tAFFECT Expression tSEMICOL {printf("Affectation expression à la variable : %s\n", $1);}
            | tPRINT tPO Expression tPF tSEMICOL {printf("Affichage d'une expression\n");}
            ;
        
Expression : Expression tADD Expression { fprintf("ADD %s %s\n", $1, $3); }
           | Expression tSUB Expression { fprintf("SOU %s %s\n", $1, $3); }
           | Expression tMULT Expression { fprintf("MUL %s %s\n", $1, $3); }
           | Expression tDIV Expression { fprintf("DIV %s %s\n", $1, $3); }
           | tNB {  fprintf("AFC %d %d\n", $1);}
           | tNBEXP { $$ = $1; printf("Nombre exponentiel : %d\n", $1);}
           | tVAR { $$ = $1; printf("yacc: Variable : %s\n", $1);}
           ;

%%

int main(void) {
  printf("Compilateur\n"); 
  return yyparse();
}

void yyerror(char *s) {
  fprintf(stderr, "Erreur: %s\n", s);
}
