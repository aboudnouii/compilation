#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

#define MAX 10
int state_id = 1; 

typedef struct node {
    char *string;
    struct node *right;
    struct node *left;
    char operator;
} node;
/*
typedef struct automata{
    char state;
    struct automata *transitions[MAX];
    int is_final; // 1 if final state, 0 otherwise

} automata;
*/
typedef struct transitions{
    char symbol;
    struct State * nextstate;
}transitions;
typedef struct State {
    int id;
    int is_final;
    transitions * trans[MAX]; // a , b , epsilon
    int n;
} State;



node *create_node(const char *string, char operator) {
    node *new_node = (node *)malloc(sizeof(node));
    new_node->string = (char *)malloc(strlen(string) + 1);
    strcpy(new_node->string, string);
    new_node->operator = operator;
    new_node->right = NULL;
    new_node->left = NULL;
    return new_node;
}

int LowOperator(const char *string) {
    int n = strlen(string);

    for (int i = 0; i < n; i++) {
        if (string[i] == '|')
            return i;
    }
    for (int i = 0; i < n; i++) {
        if (string[i] == '.')
            return i;
    }
    for (int i = 0; i < n; i++) {
        if (string[i] == '*')
            return i;
    }
    return -1; 
}
char *create_sub_string(const char *string, int automation, int end) {
    if (automation > end) return NULL;

    int len = end - automation + 1;
    char *substr = (char *)malloc(len + 1);
    strncpy(substr, string + automation, len);
    substr[len] = '\0';
    return substr;
}
node *Create_Tree(const char *expr) {
    int index = LowOperator(expr);
    if (index == -1) {
        return create_node(expr, '\0');
    }
    char op = expr[index];
    node *root = create_node(expr, op);
    char *left_str = create_sub_string(expr, 0, index - 1);
    char *right_str = create_sub_string(expr, index + 1, strlen(expr) - 1);
    if (left_str && strlen(left_str) > 0)
        root->left = Create_Tree(left_str);
    if (right_str && strlen(right_str) > 0)
        root->right = Create_Tree(right_str);
    return root;
}
void print_tree(node *root, int n) {
    if (!root) return;
    for (int i = 0; i < n; i++) printf("%d |-",n);
    printf("Node: '%s' | op: '%c'\n", root->string, root->operator);
    print_tree(root->left, n + 1);
    print_tree(root->right, n + 1);
}
State *create_state() {
    State *state = (State *)malloc(sizeof(State));
    state->id = state_id++;
    state->is_final = 0;
    state->n = 0;
    return state;
}
void add_transition(State **from, State **to, char symbol) {
    if ((*from)->n >= MAX) {
        printf("Max transitions reached\n");
        return;
    }
    transitions *new = (transitions *)malloc(sizeof(transitions));
    new->symbol = symbol;
    new->nextstate = (*to);
    (*from)->trans[(*from)->n] = new;
    (*from)->n++;
}
State *GenerateSym(char symbol){
    State *start = create_state();
    State *end = create_state();
    end->is_final = 1;
    add_transition(&start, &end, symbol);
    return start;
}


int main() {
    const char *expression = "a.b|b.c*";
    node *root = Create_Tree(expression);
    printf("Tree:\n");
    print_tree(root, 0);
    State *automation = GenerateSym('a');
    printf("Start State ID: %d---%c", automation->id,automation->trans[0]->symbol);
    printf("--->End State ID: %d\n", automation->trans[0]->nextstate->id);   
    return 0;
}
