Pour compiler le LEX il faut suivre les etapes suivantes:
  - compiler le lex: lex src/lexer.l
  - compiler le fichier obtenu: gcc lex.yy.c -o an-lex.exe
  - lancer l'executable en redirigeant le fichier de test vers lui: ./an-lex.exe < src/test.c
  
  Pour compiler le YACC, on suit les etapes suivantes:
  - yacc -d prog.y ou bison prog.y ( l'option -d pas sur que ça marche en bison )
  - gcc yaccer.tab.c lex.yy.c -o monexecutable.exe
  