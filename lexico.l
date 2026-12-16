%{
#include "sintactico.tab.h"
#include <string.h>
#include <stdlib.h>
%}

%option yylineno
%option noyywrap

%%

"DIM"           { return DIM; }
"AS"            { return AS; }
"INTEGER"       { return INTEGER; }
"STRING"        { return STRING; }
"CONST"         { return CONST; }
"INPUT"         { return INPUT; }
"PRINT"         { return PRINT; }
"DO"            { return DO; }
"WHILE"         { return WHILE; }
"LOOP"          { return LOOP; }
"SELECT"        { return SELECT; }
"CASE"          { return CASE; }
"END"           { return END; }
"MOD"           { return MOD; }
"MID$"          { return MID; }

[a-zA-Z][a-zA-Z0-9]* { 
    yylval.texto = strdup(yytext); 
    return ID; 
}

[0-9]+          { 
    yylval.valor = atoi(yytext); 
    return NUM; 
}

\"[^\"]*\"      { 
    yylval.texto = strdup(yytext);
    return STRING_LITERAL; 
}

"="             { return '='; }
"+"             { return OP_SUMA; }
"-"             { return OP_RESTA; }
"*"             { return OP_MULT; }
"/"             { return OP_DIV; }
">"             { return OP_GT; }
"<"             { return OP_LT; }

","             { return ','; }
"("             { return '('; }
")"             { return ')'; }
";"             { return ';'; }

[ \t\n\r\f\v]+  { /* Ignorar espacios en blanco */ }

.               { 
    printf("Carácter desconocido: %s en línea %d\n", yytext, yylineno); 
}

%%