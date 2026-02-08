%{
#include "yacc.tab.h"
#include <stdlib.h>
#include <string.h>

extern YYSTYPE yylval;
%}

DIGIT    [0-9]
LETTER   [a-zA-Z]
IDENT    {LETTER}({LETTER}|{DIGIT})*
INTEGER  "INTEGER"
ARRAY    "ARRAY"
FUNCTION "FUNCTION"
RETURN   "RETURN"
WRITE    "WRITE"
IF       "IF"
THEN     "THEN"
ELSE     "ELSE"
WHILE    "WHILE"
DO       "DO"
OR       "OR"
AND      "AND"
EQUAL    "=="
DIFFERENT "!="
INFEG    "<="
READY    "READ"

%%

{INTEGER}    { return INTEGER; }
{ARRAY}      { return ARRAY; }
{FUNCTION}   { return FUNCTION; }
{RETURN}     { return RETURN; }
{WRITE}      { return WRITE; }
{IF}         { return IF; }
{THEN}       { return THEN; }
{ELSE}       { return ELSE; }
{WHILE}      { return WHILE; }
{DO}         { return DO; }
{OR}         { return OR; }
{AND}        { return AND; }
{EQUAL}      { return EQUAL; }
{DIFFERENT}  { return DIFFERENT; }
{INFEG}      { return INFEG; }
{READY}      { return READY; }

{DIGIT}+     { 
    yylval.intVal = atoi(yytext); 
    return NUMBER; 
}

{IDENT}      { 
    yylval.strVal = strdup(yytext); 
    return IDENTIF; 
}

"["          { return '['; }
"]"          { return ']'; }
"("          { return '('; }
")"          { return ')'; }
"{"          { return '{'; }
"}"          { return '}'; }
";"          { return ';'; }
":"          { return ':'; }
"."          { return '.'; }
"="          { return '='; }
"+"          { return '+'; }
"-"          { return '-'; }
"*"          { return '*'; }
"/"          { return '/'; }
"<"          { return '<'; }
"!"          { return '!'; }
","          { return ','; }

[ \t\n]+     { /* ignore whitespace */ }

.            { 
    fprintf(stderr, "Unknown character: %s\n", yytext); 
    return yytext[0]; 
}

%%

int yywrap() {
    return 1;
}