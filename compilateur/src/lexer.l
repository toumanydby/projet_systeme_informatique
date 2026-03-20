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
"int"  { printf("voici un entier\n");}
"const"  { printf("voici une constante\n");}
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
"/\*.*\*/"  {printf("commentaire");} //TODO: ne fonctionne pas pour l'instant, to fix
"printf"    {printf("la fonction print\n");}
[0-9]+  {printf("voici un nombre\n");}
[0-9]+[eE][+-]?[0-9]+   {printf("voici une exponentielle\n");}
"=" {printf("affectation\n");}
{V}   {printf("une variable de nom: %s\n", yytext);}
.   {printf("Aucun token %s\n", yytext);}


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
