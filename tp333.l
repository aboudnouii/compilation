%{
#include <stdio.h>
#include <string.h>

int yylineo = 1;

#define Keyword            1000
#define Identifiers        1001
#define Integers           1002
#define Float              1003
#define String             1006
#define Relational_Op      1004
#define Delimiters         1005
#define Comment            1007
#define Error              1008

extern FILE *yyin;
extern FILE *yyout;

int muilticom =0;
%}

%x COM

keyword        (select|from|where|order|by|desc|asc|is|NULL|null|and|or|not|like|contains)
identifier     [A-Za-z_][A-Za-z0-9_]*
floatnum       [-]?[0-9]+\.[0-9]+
integer        [-]?[0-9]+
string         (\"([^\\\"]|\\.)*\")|(\'([^\\\']|\\.)*\')
relop          (<=|>=|<>|<|>|=)
delim          [,()*]
linecomment    ("#".*)

%%

[ \t\r]+                ;   

\n                      { yylineo++; }

{linecomment}           { return Comment; }

"/*"                    { BEGIN(COM); }  
<COM>"\/"               ;
<COM>"\*"               ;
<COM>\n                 { yylineo++; }
<COM>"*/"               { if(muilticom==0){BEGIN(INITIAL); return Comment;}else{muilticom--;} }
<COM>.                  ;   

{string}                { return String; }
{floatnum}              { return Float; }
{integer}               { return Integers; }
{relop}                 { return Relational_Op; }
{delim}                 { return Delimiters; }
{keyword}               { return Keyword; }
{identifier}            { return Identifiers; }
.                       { return Error; }
%%
int yywrap() { return 1; }
/*<COM><<EOF>>            { return Error; }*/
/*<COM>"/*"               {muilticom++;}*/

int main(int argc, char **argv) {


    yyin = fopen(argv[1], "r");
    if(!yyin){
        printf("Error: Cannot open input file %s\n", argv[1]);
        return 1;
    }

    yyout = fopen(argv[2], "w");
    if(!yyout){
        printf("Error: Cannot open output file %s\n", argv[2]);
        return 1;
    }

    fprintf(yyout, "%-20s | %-22s | %s\n", "Lexeme", "Type", "Line");
    fprintf(yyout, "-----------------------------------------------------------\n");

    int token;
    while((token = yylex()) != 0) {
        switch(token){
            case Keyword:
                fprintf(yyout, "%-20s | %-22s | %d\n", yytext, "KEYWORD", yylineo);
                break;
            case Identifiers:
                fprintf(yyout, "%-20s | %-22s | %d\n", yytext, "IDENTIFIER", yylineo);
                break;
            case Integers:
                fprintf(yyout, "%-20s | %-22s | %d\n", yytext, "INTEGER", yylineo);
                break;
            case Float:
                fprintf(yyout, "%-20s | %-22s | %d\n", yytext, "FLOAT", yylineo);
                break;
            case String:
                fprintf(yyout, "%-20s | %-22s | %d\n", yytext, "STRING", yylineo);
                break;
            case Relational_Op:
                fprintf(yyout, "%-20s | %-22s | %d\n", yytext, "REL_OP", yylineo);
                break;
            case Delimiters:
                fprintf(yyout, "%-20s | %-22s | %d\n", yytext, "DELIMITER", yylineo);
                break;
            case Comment:
                fprintf(yyout, "%-20s | %-22s | %d\n", yytext, "COMMENT", yylineo);
                break;
            case Error:
                fprintf(yyout, "%-20s | %-22s | %d\n", yytext, "ERROR", yylineo);
                break;
        }
    }

    fclose(yyin);
    fclose(yyout);

    return 0;
}

