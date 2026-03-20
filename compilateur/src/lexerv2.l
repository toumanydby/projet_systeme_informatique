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
"-"	    { return tSUB; }
"+"	    { return tADD;  }
"*"	    { return tMULT; }
"/"	    { return tDIV;  }
"("	    { return tPO;   }
")"	    { return tPF;   }
"="     { return tAFFECT; }
"\n"    { return tLINEBREAK; }
[ \t]+  { return tTAB; }
","     { return tCOMMA; }
";"     { return tSEMICOL; }
"/\*.*\*/"              { return tCOMMENT; } //TODO: to fix, not working
"printf"  { return tPRINT; }

[0-9]+  {   
            yylval.nb = atoi(yytext); 
            return tNB;
        }

[0-9]+[eE][+-]?[0-9]+   { return tNBEXP; }

{V} { 
	    yylval.var = yytext[0];
        return tVAR; 
    }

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
