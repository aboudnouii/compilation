%{
// C Declarations section
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// Function declarations for error handling
void yyerror(const char *s);
extern int yylex();

// The union defines the different types of values that can be stored in yylval
// We use simple types here. For a full compiler, this would include AST nodes.
%}

%union {
    int num;          // For NUMBER
    char *str;        // For IDENTIF
    // Note: For a real compiler, you would add structures/pointers for AST nodes
    // e.g., struct Node *node;
}

// --- Token Declarations (Terminal Symbols) ---

// Tokens with associated values (must be declared in Flex too)
%token <num> NUMBER [cite: 9]
%token <str> IDENTIF [cite: 9]

// Keywords
%token INTEGER ARRAY FUNCTION RETURN WRITE IF THEN ELSE WHILE DO READ AND OR [cite: 9]

// Relational Operators
%token EQUAL DIFFERENT INFEG [cite: 9] // For '==' (EQUAL), '!=' (DIFFERENT), '<=' (INFEG)

// Single-character symbols (often better handled as character literals in Bison)
// %token SEMICOLON COLON COMMA DOT LPAREN RPAREN LBRACE RBRACE LBRACK RBRACK PLUS MINUS STAR SLASH ASSIGN [cite: 9]

// --- Non-terminal Declarations and Types ---

%type <str> Program VarDecl ArrDecl FuncDecl Inst BlocInst Ifinst Whinst Calinst Retulnst Winst Eminst Assinst Args exp conj comp expArith terme factor [cite: 9]

// Start symbol
%start Program [cite: 9]

// Operator Precedence and Associativity (simple arithmetic/logical precedence)
// This helps resolve shift/reduce conflicts for expressions
%left OR [cite: 9]
%left AND [cite: 9]
%left EQUAL DIFFERENT [cite: 9]
%left '<' INFEG [cite: 9]
%left '+' '-' [cite: 9]
%left '*' '/' [cite: 9]
%right UMINUS // Unary minus

%%
// --- Grammar Rules ---

// PROGRAM
Program : VarDecl_list ArrDecl_list FuncDecl_list '.'
        { printf("Parsing successful! Program structure recognized.\n"); }
    ;

// Helper lists for optional/multiple declarations
VarDecl_list : /* empty */
             | VarDecl_list VarDecl
             ;
ArrDecl_list : /* empty */
             | ArrDecl_list ArrDecl
             ;
FuncDecl_list : /* empty */
              | FuncDecl_list FuncDecl
              ;

// DECLARATIONS [cite: 9]
VarDecl   : INTEGER IDENTIF ':' ';' [cite: 9]
          ;

ArrDecl   : ARRAY IDENTIF '[' NUMBER ']' ';' [cite: 9]
          ;

FuncDecl  : FUNCTION IDENTIF '(' OptIdentList ')' VarDecl_list BlocInst [cite: 9]
          ;

OptIdentList : /* empty */ // Corresponds to the optional part [IDENTIF {','IDENTIF}]
             | IdentList
             ;

IdentList : IDENTIF
          | IdentList ',' IDENTIF
          ;

// INSTRUCTIONS [cite: 9]
Inst      : Assinst
          | BlocInst
          | Ifinst
          | Whinst
          | Calinst
          | Retulnst
          | Winst
          | Eminst
          ;

Assinst   : IDENTIF OptArrAccess '=' exp ';' [cite: 9]
          ;

OptArrAccess : /* empty */ // Corresponds to optional array access [ '[' exp ']']
             | '[' exp ']'
             ;

BlocInst  : '{' Inst_list '}' [cite: 9]
          ;

Inst_list : /* empty */ // Corresponds to { Inst }
          | Inst_list Inst
          ;

Ifinst    : IF exp THEN Inst
          | IF exp THEN Inst ELSE Inst [cite: 9]
          ;

Whinst    : WHILE exp DO Inst [cite: 9]
          ;

Calinst   : IDENTIF '(' Args ')' ';' [cite: 9]
          ;

Retulnst  : RETURN exp ';' [cite: 9]
          ;

Winst     : WRITE '(' exp ')' ';' [cite: 9]
          ;

Eminst    : ';' [cite: 9] // Empty statement

// ARGUMENTS [cite: 9]
Args      : /* empty */ // Corresponds to [ exp { ',' exp}]
          | exp ArgList
          ;

ArgList   : /* empty */ // Corresponds to { ',' exp}
          | ',' exp ArgList
          ;

// EXPRESSIONS (LOGICAL) [cite: 9]
exp       : conj
          | exp OR conj [cite: 9]
          ;

conj      : comp
          | conj AND comp [cite: 9]
          ;

comp      : expArith OptCompOp [cite: 9]
          ;

OptCompOp : /* empty */
          | EQUAL expArith
          | DIFFERENT expArith
          | '<' expArith
          | INFEG expArith [cite: 9] // INFEG corresponds to '<='

// EXPRESSIONS (ARITHMETIC) [cite: 9]
expArith  : terme
          | expArith '+' terme [cite: 9]
          | expArith '-' terme [cite: 9]
          ;

terme     : factor
          | terme '*' factor [cite: 9]
          | terme '/' factor [cite: 9]
          ;

factor    : '(' exp ')'
          | NUMBER [cite: 9]
          | IDENTIF OptIdentAccess [cite: 9]
          | READ '(' ')' [cite: 9]
          ;

OptIdentAccess : /* empty */
               | '[' exp ']' // Array access [cite: 9]
               | '(' Args ')' // Function call [cite: 9]

%%

// --- C Code Section ---

// Error reporting function
void yyerror(const char *s) {
    fprintf(stderr, "Parsing error at line %d: %s\n", yylineno, s);
}