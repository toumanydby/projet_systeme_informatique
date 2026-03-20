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
