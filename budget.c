#include <stdio.h>
#include <stdlib.h>

int limits[3], expenses[3], income, goal, choice, cat, amt;

void ask(const char *msg, int n, int *p) {
    int result;
    do {
        printf(msg, n);
        result = scanf("%d", p);
        if (result == EOF) {
            puts("Goodbye!");
            exit(0);
        }
        if (result != 1) {
            puts("Invalid input.");
            scanf("%*s");
        }
    } while (result != 1);
}

void print_category(int i) {
    printf("Category %d: %s (%d / %d)\n", i + 1,
           expenses[i] > limits[i] ? "OVER budget" : "OK",
           expenses[i], limits[i]);
}

void summary(void) {
    int total = expenses[0] + expenses[1] + expenses[2];
    int bal = income - total;
    printf("\nIncome: %d | Expenses: %d | Balance: %d\n", income, total, bal);
    printf(bal < 0 ? "WARNING: Expenses exceed income by %d!\n"
                   : "Status: Within income.\n", -bal);
    printf(goal > bal ? "Savings Goal (%d): Short by %d.\n"
                      : "Savings Goal (%d): Met for future family expenses!\n",
           goal, goal - bal);
    for (int i = 0; i < 3; i++)
        print_category(i);
}

int main(void) {
    ask("Monthly income: ", 0, &income);
    ask("Savings goal (future expenses): ", 0, &goal);
    puts("Set limits (1=Rent, 2=Groceries, 3=Entertainment):");
    for (int i = 0; i < 3; i++)
        ask("  Category %d limit: ", i + 1, &limits[i]);

    do {
        ask("\n1. Add Expense  2. Summary  3. Exit\nChoice: ", 0, &choice);
        switch (choice) {
            case 1:
                cat = amt = 0;
                ask("Category (1-3): ", 0, &cat);
                ask("Amount: ", 0, &amt);
                if (cat >= 1 && cat <= 3 && amt > 0)
                    expenses[cat - 1] += amt;
                else
                    puts("Invalid input.");
                break;
            case 2:  summary();               break;
            case 3:  puts("Goodbye!");        break;
            default: puts("Invalid choice.");
        }
    } while (choice != 3);
    return 0;
}
