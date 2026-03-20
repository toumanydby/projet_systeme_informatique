%{
#include <stdlib.h>
#include <stdio.h>
#include <y.tab.h>
#include <string.h>
%}

TYPE    "int"|"bool"

%%

[ \t]+	{};

"const"    { 
    return tCONST;
}
