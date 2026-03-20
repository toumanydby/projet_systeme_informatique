%{
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
%}

TYPE    "int"|"bool"
V   [A-Za-z][A-Za-z0-9_]*
%%

"main"  {printf("le main de notre programme\n");}
"{"   {printf("voici une accolade ouvrante\n");}
"}"  { printf("voici une accolade fermante\n");}
"const"{V} {printf("voici une constante et son nom %s\n", yytext);}
"int"{V} {printf("voici un entier et son nom %s\n", yytext);}
"==" {printf("egalité\n");}
"-"	 {printf("soustraction\n");}
"+"	 {printf("addition\n"); }
"*"	 {printf("multiplication\n"); }
"/"	{ printf("division\n"); }
"("	 {printf("parenthese ouvrante\n"); }
")"	 {printf("parenthese fermante\n");}
"\n"   {printf("retour a la ligne\n");}
[ \t]+   {printf("tabulation ou espace\n");}
"," {printf("virgule\n");}
";" {printf("end of instruction\n");}
"/\*.*\*/"  {printf("commentaire");}
"printf"\({V}+\)  {printf("la fonction print qui affiche le contenu de la variable: %s\n", yytext);}
[0-9]+  {printf("voici un nombre\n");}
[0-9]+[eE][+-]?[0-9]+   {printf("voici une exponentielle\n");}
"=" {printf("affectation\n");}
{V}   {printf("une variable\n");}


%% 
int yywrap()
{
    return 1;
}

int main()
{
    yylex();
    return 1;
}
