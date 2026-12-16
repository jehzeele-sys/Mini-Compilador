%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylex();
extern int yylineno;
void yyerror(const char *s);
FILE *f_salida;
%}

%union {
    char *texto;
    int valor;
}

%token <texto> ID STRING_LITERAL
%token <valor> NUM
%token DIM AS INTEGER STRING INPUT PRINT DO WHILE LOOP SELECT CASE END MOD MID CONST
%token OP_SUMA OP_RESTA OP_MULT OP_DIV OP_GT OP_LT

%type <texto> expresion termino factor lista_ids

%left OP_SUMA OP_RESTA
%left OP_MULT OP_DIV MOD
%left OP_GT OP_LT

%%

programa: lista_instrucciones ;

lista_instrucciones: 
    instruccion 
    | lista_instrucciones instruccion 
;

instruccion: 
    declaracion 
    | asignacion 
    | input_stmt 
    | print_stmt 
    | do_loop 
    | select_stmt
;

declaracion: 
    DIM lista_ids AS INTEGER { 
        fprintf(f_salida, "    int %s = 0;\n", $2); 
        free($2);
    }
    | DIM lista_ids AS STRING { 
        fprintf(f_salida, "    char *%s = (char*)calloc(100, sizeof(char));\n", $2); 
        free($2);
    }
    | CONST ID '=' NUM {
        fprintf(f_salida, "    const int %s = %d;\n", $2, $4);
        free($2);
    }
;

lista_ids: 
    ID { $$ = strdup($1); } 
    | lista_ids ',' ID { 
        char tmp[256]; 
        sprintf(tmp, "%s, %s", $1, $3); 
        free($1); free($3);
        $$ = strdup(tmp); 
    }
;

asignacion: 
    ID '=' expresion { 
        fprintf(f_salida, "    %s = %s;\n", $1, $3);
        free($1); free($3);
    }
    | ID '=' STRING_LITERAL { 
        fprintf(f_salida, "    strcpy(%s, %s);\n", $1, $3); 
        free($1); free($3);
    }
;

input_stmt: 
    INPUT STRING_LITERAL ',' ID { 
        fprintf(f_salida, "    printf(%s);\n", $2); 
        fprintf(f_salida, "    scanf(\"%%d\", &%s);\n", $4); 
        free($2); free($4); 
    }
;

print_stmt: 
    PRINT STRING_LITERAL ',' ID { 
        fprintf(f_salida, "    printf(\"%%s %%s\\n\", %s, %s);\n", $2, $4); 
        free($2); free($4);
    }
    | PRINT STRING_LITERAL ';' ID { 
        fprintf(f_salida, "    printf(\"%%s %%s\\n\", %s, %s);\n", $2, $4); 
        free($2); free($4);
    }
    | PRINT ID { 
        fprintf(f_salida, "    printf(\"%%s\\n\", %s);\n", $2); 
        free($2);
    }
;

do_loop:
    DO WHILE expresion {
        fprintf(f_salida, "    while (%s) {\n", $3);
    }
    lista_instrucciones LOOP {
        fprintf(f_salida, "    }\n");
        free($3);
    }
;

select_stmt:
    SELECT CASE expresion {
        fprintf(f_salida, "    switch(%s) {\n", $3);
    }
    lista_casos END SELECT {
        fprintf(f_salida, "    }\n");
        free($3);
    }
;

lista_casos:
    caso
    | lista_casos caso
;

caso:
    CASE NUM {
        fprintf(f_salida, "        case %d:\n", $2);
    }
    lista_instrucciones {
        fprintf(f_salida, "            break;\n");
    }
;

expresion: 
    termino { $$ = $1; }

    | expresion OP_SUMA termino { 
        char tmp[512]; 
        if (strstr($1, "mid_alloc") || strstr($3, "mid_alloc") ||
            strstr($1, "\"") || strstr($3, "\"")) {
            sprintf(tmp, "strcat_alloc(%s, %s)", $1, $3);
        } else {
            sprintf(tmp, "(%s + %s)", $1, $3);
        }
        free($1); free($3);
        $$ = strdup(tmp); 
    }

    | expresion OP_RESTA termino { 
        char tmp[256]; 
        sprintf(tmp, "(%s - %s)", $1, $3); 
        free($1); free($3);
        $$ = strdup(tmp); 
    }

    | expresion OP_GT termino { 
        char tmp[256]; 
        sprintf(tmp, "(%s > %s)", $1, $3); 
        free($1); free($3);
        $$ = strdup(tmp); 
    }

    | expresion OP_LT termino { 
        char tmp[256]; 
        sprintf(tmp, "(%s < %s)", $1, $3); 
        free($1); free($3);
        $$ = strdup(tmp); 
    }
;

termino: 
    termino OP_MULT factor { 
        char tmp[256]; 
        sprintf(tmp, "(%s * %s)", $1, $3); 
        free($1); free($3);
        $$ = strdup(tmp); 
    }
    | termino OP_DIV factor { 
        char tmp[256]; 
        sprintf(tmp, "(%s / %s)", $1, $3); 
        free($1); free($3);
        $$ = strdup(tmp); 
    }
    | termino MOD factor { 
        char tmp[256]; 
        sprintf(tmp, "(%s %% %s)", $1, $3); 
        free($1); free($3);
        $$ = strdup(tmp); 
    }
    | factor { $$ = $1; }
;

factor: 
    ID { $$ = strdup($1); }
    | NUM { 
        char tmp[20]; 
        sprintf(tmp, "%d", $1); 
        $$ = strdup(tmp); 
    }
    | STRING_LITERAL { $$ = strdup($1); }
    | '(' expresion ')' { $$ = $2; }
    | MID '(' expresion ',' expresion ',' expresion ')' { 
        char tmp[300]; 
        sprintf(tmp, "mid_alloc(%s, %s, %s)", $3, $5, $7); 
        free($3); free($5); free($7);
        $$ = strdup(tmp); 
    }
;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Error en línea %d: %s\n", yylineno, s);
}

int main(int argc, char **argv) {
    if (argc > 1) {
        extern FILE *yyin;
        yyin = fopen(argv[1], "r");
    }

    f_salida = fopen("salida.c", "w");

    fprintf(f_salida, "#include <stdio.h>\n#include <string.h>\n#include <stdlib.h>\n\n");

    fprintf(f_salida, "char* strcat_alloc(char* s1, char* s2) {\n");
    fprintf(f_salida, "    char* res = malloc(strlen(s1) + strlen(s2) + 1);\n");
    fprintf(f_salida, "    strcpy(res, s1);\n");
    fprintf(f_salida, "    strcat(res, s2);\n");
    fprintf(f_salida, "    return res;\n}\n\n");

    fprintf(f_salida, "char* mid_alloc(char* s, int start, int len) {\n");
    fprintf(f_salida, "    char* res = malloc(len + 1);\n");
    fprintf(f_salida, "    strncpy(res, s + start - 1, len);\n");
    fprintf(f_salida, "    res[len] = '\\0';\n");
    fprintf(f_salida, "    return res;\n}\n\n");

    fprintf(f_salida, "int main() {\n");

    yyparse();

    fprintf(f_salida, "    return 0;\n}\n");
    fclose(f_salida);

    return 0;
}