main()
{
    int toto, mimi;
    int calcul;
    const int pi=3;
    const int grand_nombre=1000000;
    int valeur_exp=2E2;
    
    int *ptr;

    toto = 10;
    mimi = toto;
    
    ptr = &toto;
    *ptr = 20;
    
    calcul = toto + mimi;
    calcul = calcul * pi;
    
    mimi = *ptr;
    
    printf(toto);
    printf(mimi);
    printf(calcul);
    printf(grand_nombre);
    
    if (toto == mimi) {
        printf(toto);
    } else {
        printf(mimi);
    }

    while (toto == mimi) {
        toto = toto * valeur_exp;
    }
}