%{
#include <stdlib.h>
#include <stdio.h>
void yyerror(char *s);
%}

%union { int nb; char *var; }
%token tMAIN tACO tACF tINT tCONST tEQUAL tSUB tADD tMULT TDIV tPO tPF tAFFECT tLINEBREAK tTAB tCOMMA tSEMICOL tCOMMENT tPRINT tVOID

%token <nb> tNB tNBEXP
%token <var> tVAR

%type <nb> Expression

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


Compilateur : tMAIN tPO tPF {printf("Programme main valide\n");} Corps
            {printf("Programme main valide\n");}
            ;
            
Corps : tACO Declarations Instructions tACF {printf("Corps du programme valide\n");}

Declarations: Declaration Declarations
            | /* vide */
            ;

Declaration : tINT tVAR tSEMICOL {printf("Declaration sans affectation valide de la variable : %s\n", $2);}
            | tINT tVAR tAFFECT Expression tSEMICOL {printf("Declaration avec affectation d'un nombre valide de la variable : %s\n", $2);}
            | tCONST tINT tVAR tAFFECT Expression tSEMICOL {printf("Declaration avec affectation d'une constante valide de nom : %s\n", $3);}
            | tINT tVAR tCOMMA LineDeclaration {printf("Declaration de plusieurs variables de type int\n");}
            | tINT tVAR tAFFECT Expression tCOMMA LineDeclaration {printf("Declaration avec affectation de plusieurs variables de type int\n");} 
            | tCONST tVAR tCOMMA LineDeclaration {printf("Declaration de plusieurs variables de type const\n");}
            | tCONST tVAR tAFFECT Expression tCOMMA LineDeclaration {printf("Declaration avec affectation de plusieurs variables de type const\n");} 
            ;

LineDeclaration : tVAR tAFFECT Expression tCOMMA LineDeclaration
                | tVAR tAFFECT Expression tSEMICOL
                ;

Instructions: Instruction Instructions
            | /* vide */
            ;

Instruction : tVAR tAFFECT Expression tSEMICOL {printf("Affectation expression à la variable : %s\n", $1);}
            | tPRINT tPO Expression tPF tSEMICOL {printf("Affichage d'une expression\n");}
            ;
        
Expression : Expression tADD Expression { printf("Addition de : %d et %d\n", $1, $3); $$ = $1 + $3; }
           | Expression tSUB Expression { printf("Soustraction de : %d et %d\n", $1, $3); $$ = $1 - $3; }
           | Expression tMULT Expression { printf("Multiplication de : %d et %d\n", $1, $3); $$ = $1 * $3; }
           | Expression tDIV Expression { printf("Division de : %d et %d\n", $1, $3); $$ = $1 / $3; }
           | tNB { printf("Nombre : %d\n", $1);}
           | tNBEXP { printf("Nombre exponentiel : %d\n", $1);}
           | tVAR { printf("Variable : %s\n", $1);}
           ;

%%

int main(void) {
  printf("Compilateur\n"); 
  return yyparse();
}

yyerror(char *s) {
  fprintf(stderr, "Erreur: %s\n", s);
}
