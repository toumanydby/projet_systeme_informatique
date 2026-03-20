%{
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
%}

TYPE    "int"|"bool"
V   [A-Za-z][A-Za-z0-9_]*
%%

"main"  { return tMAIN; }
"{"     { return tACO;  }
"}"     { return tACF;  }
"int"   { return tINT;  }
"const" { return tCONST;}
"=="    { return tEQUAL;}
"-"	    { return tSOUS; }
"+"	    { return tADD;  }
"*"	    { return tMULT; }
"/"	    { return tDIV;  }
"("	    { return tPO;   }
")"	    { return tPF;   }
"\n"   {printf("retour a la ligne\n");}
[ \t]+   {printf("tabulation ou espace\n");}
"," {printf("virgule\n");}
";" {printf("end of instruction\n");}
"/\*.*\*/"  {printf("commentaire");} // 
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
