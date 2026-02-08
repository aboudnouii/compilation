%{
// C Declarations section
#include "parser.tab.h" // Includes token definitions and YYSTYPE from Bison output
#include <string.h>
#include <stdlib.h>

// Global variable for line counting
int yylineno = 1;

// Declare yylval as extern
extern YYSTYPE yylval;

%}

// Definitions section
digit   [0-9]
letter  [a-zA-Z]
ident   {letter}({letter}|{digit})*

%%
// --- Rules Section ---

// Keywords [cite: 9]
"INTEGER"   { return INTEGER; }
"ARRAY"     { return ARRAY; }
"FUNCTION"  { return FUNCTION; }
"RETURN"    { return RETURN; }
"WRITE"     { return WRITE; }
"IF"        { return IF; }
"THEN"      { return THEN; }
"ELSE"      { return ELSE; }
"WHILE"     { return WHILE; }
"DO"        { return DO; }
"READ"      { return READ; }
"AND"       { return AND; }
"OR"        { return OR; }

// Relational/Logical Operators [cite: 9]
"=="        { return EQUAL; }
"!="        { return DIFFERENT; }
"<="        { return INFEG; }

// Single-character operators/symbols [cite: 9]
"="         { return '='; }
":"         { return ':'; }
";"         { return ';'; }
","         { return ','; }
"."         { return '.'; }
"("         { return '('; }
")"         { return ')'; }
"{"         { return '{'; }
"}"         { return '}'; }
"["         { return '['; }
"]"         { return ']'; }
"+"         { return '+'; }
"-"         { return '-'; }
"*"         { return '*'; }
"/"         { return '/'; }
"<"         { return '<'; }

// Numbers [cite: 9]
{digit}+    {
                yylval.num = atoi(yytext);
                return NUMBER;
            }

// Identifiers [cite: 9]
{ident}     {
                // Allocate memory and copy the identifier string
                yylval.str = strdup(yytext);
                return IDENTIF;
            }

// Whitespace and Newlines
[ \t]+      { /* ignore whitespace */ }
\n          { yylineno++; } // Update line number

// Catch-all for unknown characters [cite: 16]
.           {
                fprintf(stderr, "Lexical Error: Unknown character '%s' at line %d\n", yytext, yylineno);
            }

%%
// --- C Code Section ---
// Required for Bison to work correctly
int yywrap() {
    return 1;
}