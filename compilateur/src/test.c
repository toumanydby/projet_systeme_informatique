main()
{
    /* --- PARTIE DECLARATIVE (Obligatoirement au début) --- */
    
    int toto, mimi=5;
    int calcul;
    const pi=3;
    const grand_nombre=1e10;
    int valeur_exp=2E-2;

    /* --- PARTIE INSTRUCTIONS (Après les déclarations) --- */

    toto = 10;
    mimi = toto;
    
    /* Opérations classiques */
    calcul = toto + mimi;
    calcul = calcul * pi;
    
    /* Utilisation de printf avec 1 seul paramètre (la variable) */
    printf(toto);
    printf(mimi);
    printf(calcul);
    printf(grand_nombre);
}

"="     { return tAFFECT; }


"\n"    { return tLINEBREAK; }
[ \t]+  { return tTAB; }

","     { return tCOMMA; }
";"     { return tEOL; }

"/\*.*\*/"              { return tCOMMENT; }
"printf"\({V}+\)  {printf("la fonction print qui affiche le contenu de la variable: %s\n", yytext);}

[0-9]+                  { return tNB; }
[0-9]+[eE][+-]?[0-9]+   { return tNBEXP; }

{V} { return tVAR; }