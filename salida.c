#include <stdio.h>
#include <string.h>
#include <stdlib.h>

char* strcat_alloc(char* s1, char* s2) {
    char* res = malloc(strlen(s1) + strlen(s2) + 1);
    strcpy(res, s1);
    strcat(res, s2);
    return res;
}

char* mid_alloc(char* s, int start, int len) {
    char* res = malloc(len + 1);
    strncpy(res, s + start - 1, len);
    res[len] = '\0';
    return res;
}

int main() {
    int N = 0;
    int I = 0;
    int Digit = 0;
    char *Temp = (char*)calloc(100, sizeof(char));
    char *Digits = (char*)calloc(100, sizeof(char));
    strcpy(Digits, "IVXLCDM");
    printf("Numero Natural: ");
    scanf("%d", &N);
    I = 1;
    strcpy(Temp, "");
    while ((N > 0)) {
    Digit = (N % 10);
    N = (N / 10);
    switch(Digit) {
        case 1:
    Temp = strcat_alloc(mid_alloc(Digits, I, 1), Temp);
            break;
        case 2:
    Temp = strcat_alloc(strcat_alloc(mid_alloc(Digits, I, 1), mid_alloc(Digits, I, 1)), Temp);
            break;
        case 3:
    Temp = strcat_alloc(strcat_alloc(strcat_alloc(mid_alloc(Digits, I, 1), mid_alloc(Digits, I, 1)), mid_alloc(Digits, I, 1)), Temp);
            break;
        case 4:
    Temp = strcat_alloc(mid_alloc(Digits, I, 2), Temp);
            break;
        case 5:
    Temp = strcat_alloc(mid_alloc(Digits, (I + 1), 1), Temp);
            break;
        case 6:
    Temp = strcat_alloc(strcat_alloc(mid_alloc(Digits, (I + 1), 1), mid_alloc(Digits, I, 1)), Temp);
            break;
        case 7:
    Temp = strcat_alloc(strcat_alloc(strcat_alloc(mid_alloc(Digits, (I + 1), 1), mid_alloc(Digits, I, 1)), mid_alloc(Digits, I, 1)), Temp);
            break;
        case 8:
    Temp = strcat_alloc(strcat_alloc(strcat_alloc(strcat_alloc(mid_alloc(Digits, (I + 1), 1), mid_alloc(Digits, I, 1)), mid_alloc(Digits, I, 1)), mid_alloc(Digits, I, 1)), Temp);
            break;
        case 9:
    Temp = strcat_alloc(strcat_alloc(mid_alloc(Digits, I, 1), mid_alloc(Digits, (I + 2), 1)), Temp);
            break;
    }
    I = (I + 2);
    }
    printf("%s %s\n", "Numero en Romano", Temp);
    return 0;
}
