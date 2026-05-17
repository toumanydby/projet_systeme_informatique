%{
#include <stdlib.h>
#include <stdio.h>
#include "symbol_table.h"
void yyerror(char *s);
int yylex();

FILE *output_asm;
Symbol_table table;

long pos_jmpf;
long pos_jmpf_else;

long pos_while_jump;
int line_while_cond;

int current_line = 0;

int current_depth = 0;
%}

%union { int nb; char *var; }
%token tMAIN tACO tACF tINT tCONST tEQUAL tSUB tADD tMULT tDIV tPO tPF tAFFECT tLINEBREAK tTAB tCOMMA tSEMICOL tCOMMENT tPRINT tVOID tIF tELSE tWHILE tAND 

%token <nb> tNB tNBEXP
%token <var> tVAR

%type <nb> Expression // nb a la fin du compilateur

%right tAFFECT
%left tADD tSUB
%left tMULT tDIV
%right UDEREF
%right UREF
%left tEQUAL  

%start Compilateur

%%

Compilateur : tMAIN tPO tPF Corps;
            
Corps : tACO {current_depth ++;} Declarations Instructions tACF {remove_depth(&table, current_depth); current_depth--;};

Declarations: Declaration Declarations
            | /* vide */
            ;

Declaration : tINT Vars tSEMICOL 
            | tCONST tINT Consts tSEMICOL
            | tINT PointerVars tSEMICOL;

PointerVars     : tMULT tVAR { add_pointer_symbol(&table, $2, current_depth); }
 
                | tMULT tVAR tAFFECT Expression { int addr = add_pointer_symbol(&table, $2, current_depth);
                                                  fprintf(output_asm, "COP %d %d\n", addr, $4);
                                                  current_line++;
                                                  free_temp_variable(&table);}
                ;

Vars : tVAR { add_symbol(&table, $1, current_depth); }

     | tVAR tCOMMA Vars { add_symbol(&table, $1, current_depth); }

     | tVAR tAFFECT Expression { int addr = add_symbol(&table, $1, current_depth);
                                 fprintf(output_asm,"COP %d %d\n", addr, $3);
                                 current_line++;
                                 free_temp_variable(&table);}

     | tVAR tAFFECT Expression tCOMMA Vars { int addr = add_symbol(&table, $1, current_depth);
                                             fprintf(output_asm,"COP %d %d\n", addr, $3);
                                             current_line++;};

Consts : tVAR tAFFECT Expression { int addr = add_symbol(&table, $1, current_depth);
                                   fprintf(output_asm,"COP %d %d\n", addr, $3);
                                   current_line++;
                                   free_temp_variable(&table);}

       | tVAR tAFFECT Expression tCOMMA Consts { int addr = add_symbol(&table, $1, current_depth);
                                                 fprintf(output_asm,"COP %d %d\n", addr, $3);
                                                 current_line++;};

Instructions: Instruction Instructions
            | /* vide */
            ;

Instruction : tVAR tAFFECT Expression tSEMICOL { int addr = get_symbol_address(&table, $1);
                                                 if (is_pointer_symbol(&table, $1)) {
                                                     set_pointer_target(&table, $1, $3); 
                                                 }
                                                 fprintf(output_asm,"COP %d %d\n", addr, $3);
                                                 current_line++;
                                                 free_temp_variable(&table);}

            | tMULT tVAR tAFFECT Expression tSEMICOL {  if (!is_pointer_symbol(&table, $2)) {
                                                           fprintf(stderr, "Erreur: '%s' n'est pas un pointeur\n", $2);
                                                           exit(1);
                                                        }
                                                        int ptr_addr = get_pointer_target_by_address(&table, get_symbol_address(&table, $2));
                                                        fprintf(output_asm,"STORE @%d %d\n", ptr_addr, $4);
                                                        current_line++;
                                                        free_temp_variable(&table);}

            | tPRINT tPO Expression tPF tSEMICOL { fprintf(output_asm,"PRI %d\n", $3);
                                                   current_line++;
                                                   free_temp_variable(&table);}

            | If
            | While
            ;

If : tIF tPO Expression tPF { fprintf(output_asm, "JMPF %d ", $3);
                              pos_jmpf = ftell(output_asm);
                              fprintf(output_asm, "    \n");
                              current_line++;
                              free_temp_variable(&table);} 

                      Corps { fprintf(output_asm, "JMP ");
                              pos_jmpf_else = ftell(output_asm);
                              fprintf(output_asm, "    \n");
                              current_line++;

                              long fin_if = ftell(output_asm);
                              fseek(output_asm, pos_jmpf, SEEK_SET);
                              fprintf(output_asm, "%-4d\n", current_line + 1);
                              fseek(output_asm, fin_if, SEEK_SET); }

                      Else { long fin_else = ftell(output_asm);
                            fseek(output_asm, pos_jmpf_else, SEEK_SET);
                            fprintf(output_asm, "%-4d\n", current_line + 1);
                            fseek(output_asm, fin_else, SEEK_SET); }
  ;

Else : tELSE Corps
     | /* vide */
     ;

While : tWHILE { line_while_cond = current_line; }
        tPO Expression tPF {  fprintf(output_asm, "JMPF %d ", $4);
                              pos_while_jump = ftell(output_asm);
                              fprintf(output_asm, "    \n");  
                              current_line++;
                              free_temp_variable(&table);}

        Corps { fprintf(output_asm, "JMP %d\n", line_while_cond + 1);
                current_line++;
                long fin_while = ftell(output_asm);
                fseek(output_asm, pos_while_jump, SEEK_SET);
                fprintf(output_asm, "%-4d", current_line + 1);
                fseek(output_asm, fin_while, SEEK_SET); }
      ;
        
Expression : Expression tADD Expression { int res = new_temp_variable(&table);
                                          fprintf(output_asm,"ADD %d %d %d\n", res, $1, $3); 
                                          current_line++;
                                          free_temp_variable(&table);
                                          free_temp_variable(&table);
                                          $$ = res;}

           | Expression tSUB Expression { int res = new_temp_variable(&table);
                                          fprintf(output_asm,"SOU %d %d %d\n", res, $1, $3); 
                                          current_line++;
                                          free_temp_variable(&table);
                                          free_temp_variable(&table);
                                          $$ = res;}

           | Expression tMULT Expression { int res = new_temp_variable(&table);
                                          fprintf(output_asm,"MUL %d %d %d\n", res, $1, $3); 
                                          current_line++;
                                          free_temp_variable(&table);
                                          free_temp_variable(&table);
                                          $$ = res;}

           | Expression tDIV Expression { int res = new_temp_variable(&table);
                                          fprintf(output_asm,"DIV %d %d %d\n", res, $1, $3); 
                                          current_line++;
                                          free_temp_variable(&table);
                                          free_temp_variable(&table);
                                          $$ = res;}

          | Expression tEQUAL Expression { int res = new_temp_variable(&table);
                                           fprintf(output_asm, "EQU %d %d %d\n", res, $1, $3); 
                                           current_line++;
                                           free_temp_variable(&table);
                                           free_temp_variable(&table);
                                           $$ = res; }

           | tAND tVAR %prec UREF {$$ = get_symbol_address(&table, $2);}

           | tMULT Expression %prec UDEREF { int res = new_temp_variable(&table);
                                             int target_addr = -1;
                                             if (is_pointer_by_address(&table, $2)) {
                                                 target_addr = get_pointer_target_by_address(&table, $2);
                                             }
                                             if (target_addr != -1) {
                                                 fprintf(output_asm, "LOAD %d @%d\n", res, target_addr);
                                             } else {
                                                 fprintf(output_asm, "LOAD %d @%d\n", res, $2);
                                             }
                                             current_line++;
                                             $$ = res;;}
        
           | tNB { int res = new_temp_variable(&table);
                   fprintf(output_asm,"AFC %d %d\n", res, $1); 
                   current_line++;
                   $$ = res;}

           | tNBEXP { int res = new_temp_variable(&table);
                      fprintf(output_asm,"AFC %d %d\n", res, $1); 
                      current_line++;
                      $$ = res;}

           | tVAR { $$ = get_symbol_address(&table, $1);}
           ;

%%

int main(void) {
  init_symbol_table(&table);
  output_asm = fopen("output.asm", "w+"); 
  int res = yyparse();
  fclose(output_asm); 
  return res;
}

void yyerror(char *s) {
  fprintf(stderr, "Erreur: %s\n", s);
}
