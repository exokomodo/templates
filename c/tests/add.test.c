#include <stdio.h>
#include <stdlib.h>
#include <template_c/add.h>

#define CHECK_EQ(expected, actual)                                                           \
    do {                                                                                     \
        int exp_ = (expected);                                                               \
        int act_ = (actual);                                                                 \
        if (exp_ != act_) {                                                                  \
            fprintf(stderr, "%s:%d: expected %d, got %d\n", __FILE__, __LINE__, exp_, act_); \
            exit(1);                                                                         \
        }                                                                                    \
    } while (0)

int main(void) {
    CHECK_EQ(0, template_c_add(0, 0));
    CHECK_EQ(5, template_c_add(2, 3));
    CHECK_EQ(6, template_c_add(-4, 10));
    CHECK_EQ(-15, template_c_add(-7, -8));
    printf("All template_c add tests passed.\n");
    return 0;
}
