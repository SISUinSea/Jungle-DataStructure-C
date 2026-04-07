#include <stdio.h>

int main(void) {
    if (1) {
        printf("YES");
    }
    if (0) {
        return -100;
    }
    return 0;
}