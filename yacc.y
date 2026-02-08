%{
#include <stdio.h>
#include <stdlib.h>

extern int yylex();
extern int yyparse();
extern FILE* yyin;

void yyerror(const char* s);
%}

%union {
    int intVal;
    char* strVal;
}

%nonassoc THEN      // لا ترابطية
%nonassoc ELSE      // أسبقية أعلى من THEN

%token INTEGER ARRAY FUNCTION RETURN WRITE IF THEN ELSE WHILE DO OR AND EQUAL DIFFERENT INFEG READY
%token <intVal> NUMBER
%token <strVal> IDENTIF

%type <strVal> Program VarDecl ArrDecl FuncDecl Inst Asslnst Bloclnst Iflnst Whlnst Callnst Retulnst Wlnst Emlnst
%type <strVal> Args exp conj comp expArith terme factor

%%

Program:
    VarDecl Program { printf("VarDecl\n"); }
    | ArrDecl Program { printf("ArrDecl\n"); }
    | FuncDecl '.' { printf("FuncDecl\n"); }
    | /* epsilon */ { printf("Empty Program\n"); }
    ;

VarDecl:
    INTEGER IDENTIF ';' { printf("VarDecl: %s\n", $2); free($2); }
    ;

ArrDecl:
    ARRAY IDENTIF '[' NUMBER ']' ';' { printf("ArrDecl: %s[%d]\n", $2, $4); free($2); }
    ;

FuncDecl:
    FUNCTION IDENTIF '(' Args ')' VarDecl Bloclnst { 
        printf("FuncDecl: %s\n", $2); 
        free($2);
    }
    ;

Args:
    /* empty */ { $$ = NULL; }
    | exp { $$ = $1; }
    | exp ',' Args { $$ = $1; }
    ;

Inst:
    Asslnst { $$ = $1; }
    | Bloclnst { $$ = $1; }
    | Iflnst { $$ = $1; }
    | Whlnst { $$ = $1; }
    | Callnst { $$ = $1; }
    | Retulnst { $$ = $1; }
    | Wlnst { $$ = $1; }
    | Emlnst { $$ = $1; }
    ;

Asslnst:
    IDENTIF '=' exp ';' { 
        printf("Assignment: %s\n", $1); 
        free($1); 
        $$ = "Asslnst";
    }
    | IDENTIF '[' exp ']' '=' exp ';' { 
        printf("Array Assignment: %s[exp]\n", $1); 
        free($1); 
        $$ = "ArrayAsslnst";
    }
    ;

Bloclnst:
    '{' Inst '}' { $$ = "Bloclnst"; }
    | '{' '}' { $$ = "EmptyBloclnst"; }
    ;

Iflnst:
    IF exp THEN Inst          %prec THEN { 
        printf("If statement without else\n"); 
        $$ = "Iflnst"; 
    }
    | IF exp THEN Inst ELSE Inst { 
        printf("If-Else statement\n"); 
        $$ = "Iflnst"; 
    }
    ;

Whlnst:
    WHILE exp DO Inst { 
        printf("While loop\n"); 
        $$ = "Whlnst"; 
    }
    ;

Callnst:
    IDENTIF '(' Args ')' ';' { 
        printf("Function Call: %s\n", $1); 
        free($1); 
        $$ = "Callnst";
    }
    ;

Retulnst:
    RETURN exp ';' { 
        printf("Return statement\n"); 
        $$ = "Retulnst"; 
    }
    ;

Wlnst:
    WRITE '(' exp ')' ';' { 
        printf("Write statement\n"); 
        $$ = "Wlnst"; 
    }
    ;

Emlnst:
    ';' { $$ = "Emlnst"; }
    ;

exp:
    conj { $$ = $1; }
    | exp OR conj { $$ = "ORexp"; }
    ;

conj:
    comp { $$ = $1; }
    | conj AND comp { $$ = "ANDconj"; }
    ;

comp:
    expArith { $$ = $1; }
    | expArith EQUAL expArith { $$ = "EQUALcomp"; }
    | expArith DIFFERENT expArith { $$ = "DIFFcomp"; }
    | expArith '<' expArith { $$ = "LTcomp"; }
    | expArith INFEG expArith { $$ = "INFEGcomp"; }
    ;

expArith:
    terme { $$ = $1; }
    | expArith '+' terme { $$ = "ADD"; }
    | expArith '-' terme { $$ = "SUB"; }
    ;

terme:
    factor { $$ = $1; }
    | terme '*' factor { $$ = "MUL"; }
    | terme '/' factor { $$ = "DIV"; }
    ;

factor:
    '(' exp ')' { $$ = "PARENexp"; }
    | NUMBER { 
        printf("Number: %d\n", $1); 
        $$ = "NUMBER"; 
    }
    | IDENTIF { 
        printf("Identifier: %s\n", $1); 
        free($1); 
        $$ = "IDENTIF"; 
    }
    | IDENTIF '[' exp ']' { 
        printf("Array Access: %s[exp]\n", $1); 
        free($1); 
        $$ = "ARRAY_ACCESS"; 
    }
    | IDENTIF '(' Args ')' { 
        printf("Function Call in expr: %s\n", $1); 
        free($1); 
        $$ = "FUNC_CALL"; 
    }
    | READY '!' { 
        printf("Read statement\n"); 
        $$ = "READ"; 
    }
    ;

%%

void yyerror(const char* s) {
    fprintf(stderr, "Error: %s\n", s);
}

int main(int argc, char** argv) {
    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (!yyin) {
            fprintf(stderr, "Cannot open file: %s\n", argv[1]);
            return 1;
        }
    } else {
        yyin = stdin;
    }

    if (yyparse() == 0) {
        printf("Parsing successful!\n");
    } else {
        printf("Parsing failed!\n");
    }

    if (argc > 1) fclose(yyin);
    return 0;
}