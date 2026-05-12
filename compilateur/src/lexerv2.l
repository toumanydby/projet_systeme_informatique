%{
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include "y.tab.h"
%}

TYPE    "int"|"bool"
V   [A-Za-z][A-Za-z0-9_]*
%%

"main"  { return tMAIN; }
"{"     { return tACO;  }
"}"     { return tACF;  }
"int"   { return tINT;  }
"const" { return tCONST;}
"void"  { return tVOID; }
"=="    { return tEQUAL;}
"-"	    { return tSUB; }
"+"	    { return tADD;  }
"*"	    { return tMULT; }
"/"	    { return tDIV;  }
"("	    { return tPO;   }
")"	    { return tPF;   }
"="     { return tAFFECT; }
","     { return tCOMMA; }
";"     { return tSEMICOL; }
"printf"  { return tPRINT; }
"if"    {return tIF;}
"else"  {return tELSE;}
"while" {return tWHILE;}
"&"     {return tAND;}

[ \t\n]+  ; 
[0-9]+  {   
            yylval.nb = atoi(yytext); 
            return tNB;
        }
[0-9]+[eE][+-]?[0-9]+   { 
                        yylval.nb = atoi(yytext);
                        return tNBEXP; 
                        }
{V} {
        yylval.var = strdup(yytext); 
        return tVAR; 
    }

%% 
int yywrap()
{
    return 1;
}