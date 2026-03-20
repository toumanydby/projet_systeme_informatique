%{
#include <stdlib.h>
#include <stdio.h>
int var[26];
void yyerror(char *s);
%}

%union { int nb; char var; }
%token tMAIN tACO tACF tINT tCONST tEQUAL tSUB tADD tMULT TDIV tPO tPF tAFFECT tLINEBREAK tTAB tCOMMA tSEMICOL tCOMMENT tPRINT

%token <nb> tNB tNBEXP
%token <var> tVAR

%type <nb> //TODO
%type <var> //TODO

%right tAFFECT
%left tADD tSUB
%left tMULT tDIV

%start Compilateur

%%

Compilateur : tMAIN tPO tPF tACO Corps tACF {printf("Programme valide\n");}

Corps : Declaration Instruction {printf("Cors du programme valide\n");}

Declaration : tINT tVAR tSEMICOL {printf("Declaration sans affectation valide de la variable : %c\n", $2);}
            | tINT tVAR tAFFECT tNB tSEMICOL {printf("Declaration avec affectation d'un nombre valide de la variable : %c\n", $2);}
            | tINT tVAR tAFFECT tNBEXP tSEMICOL {printf("Declaration avec affectation d'un nombre exponentielle valide de la variable : %c\n", $2);}
            | tCONST tINT tVAR tAFFECT tNB tSEMICOL {printf("Declaration avec affectation d'une constante valide de nom : %c\n", $3);}
            | tCONST tINT tVAR tAFFECT tNBEXP tSEMICOL {printf("Declaration avec affectation d'un nombre exponentielle à une constante de nom : %c\n", $3);}
            ;

Instruction : tVAR tAFFECT Expression tSEMICOL {printf("Affectation expression à la variable : %c", $1);}
            | tPRINT tPO tVAR tPF tSEMICOL {printf("Affichage de : %c", $3);}
            ;
        
Expression : 

%%

int main(void) {
  printf("Compilateur\n"); 
  yyparse();
  return 0;
}

