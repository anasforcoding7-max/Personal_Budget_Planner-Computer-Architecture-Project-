#include <stdio.h>


/**
 * @brief Calculates the total expenses across all three budget categories.
 *
 * Purpose: Iterates over the 3-element expenses array and accumulates the sum.
 * Inputs:  expenses[] - integer array of 3 category expense totals.
 * Output:  Returns the total expense amount (int).
 */
int calcTotal(int expenses[]) {
    int total = 0;
    for (int i = 0; i < 3; i++) {
        total += expenses[i];
    }
    return total;
}


/**
 * @brief Displays the complete budget summary, goal status, and category checks.
 *
 * Purpose: Computes total expenses and remaining balance, checks whether total
 *          expenses exceed income, checks if balance meets the savings goal,
 *          and reports whether each category is within or over its limit.
 * Inputs:  income     - monthly income amount (int).
 *          goal       - target savings goal for future expenses (int).
 *          expenses[] - integer array of 3 category expenses.
 *          limits[]   - integer array of 3 category spending limits.
 * Output:  None (void); prints the formatted summary report to stdout.
 */
void showSummary(int income, int goal, int expenses[], int limits[]) {
    int total = calcTotal(expenses);
    int balance = income - total;

    printf("\nIncome: %d | Expenses: %d | Balance: %d\n", income, total, balance);

    if (total > income) {
        printf("WARNING: Expenses exceed income by %d!\n", total - income);
    } else {
        printf("Status: Within income.\n");
    }

    if (balance >= goal) {
        printf("Savings Goal (%d): Met for future family expenses!\n", goal);
    } else {
        printf("Savings Goal (%d): Short by %d.\n", goal, goal - balance);
    }

    for (int i = 0; i < 3; i++) {
        if (expenses[i] > limits[i]) {
            printf("Category %d: OVER budget (%d / %d)\n", i + 1, expenses[i], limits[i]);
        } else {
            printf("Category %d: OK (%d / %d)\n", i + 1, expenses[i], limits[i]);
        }
    }
}

/**
 * @brief Program entry point for the Personal Budget Planner.
 *
 * Purpose: Prompts the user for monthly income, savings goal, and 3 category
 *          limits, then runs an interactive do-while menu loop (Add Expense,
 *          Show Summary, Exit) until the user chooses option 3.
 * Inputs:  None via parameters; reads user choices and values from stdin.
 * Output:  Returns 0 upon successful program termination (int).
 */
int main() {
    int income = 0, goal = 0, choice = 0;
    int limits[3] = {0, 0, 0};
    int expenses[3] = {0, 0, 0};

    printf("Monthly income: ");
    scanf("%d", &income);

    printf("Savings goal (future expenses): ");
    scanf("%d", &goal);

    printf("Set limits (1=Rent, 2=Groceries, 3=Entertainment):\n");
    for (int i = 0; i < 3; i++) {
        printf("  Category %d limit: ", i + 1);
        scanf("%d", &limits[i]);
    }

    do {
        printf("\n1. Add Expense  2. Summary  3. Exit\nChoice: ");
        scanf("%d", &choice);

        switch (choice) {
            case 1: {
                int category = 0, amount = 0;
                printf("Category (1-3) and amount: ");
                scanf("%d %d", &category, &amount);
                if (category >= 1 && category <= 3 && amount > 0) {
                    expenses[category - 1] += amount;
                } else {
                    printf("Invalid input.\n");
                }
                break;
            }
            case 2:
                showSummary(income, goal, expenses, limits);
                break;
            case 3:
                printf("Goodbye!\n");
                break;
            default:
                printf("Invalid choice.\n");
        }
    } while (choice != 3);

    return 0;
}
