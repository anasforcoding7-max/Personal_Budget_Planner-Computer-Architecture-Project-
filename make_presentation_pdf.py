"""Create an explanatory PDF that includes the complete C source."""
from pathlib import Path
from matplotlib.backends.backend_pdf import PdfPages
import matplotlib.pyplot as plt
from matplotlib import font_manager
from matplotlib.patches import FancyBboxPatch
import textwrap

OUT = "C_to_Assembly_With_Optimization_Bonus.pdf"
SOURCE = Path("budget_planner.c").read_text(encoding="utf-8").splitlines()
NAVY, BLUE, TEAL = "#17304D", "#3673B8", "#188C83"
ORANGE, GREEN = "#D28A2C", "#39836A"
INK, MUTED, PAPER, WHITE = "#26354A", "#5F7187", "#F2F5F8", "#FFFFFF"
PALEBLUE, PALETEAL, PALEORANGE = "#E6EFF9", "#E4F3F0", "#FAF0E1"
PALEGREEN, LINE = "#E7F2EC", "#D6DFE8"

try:
    font_manager.fontManager.addfont(r"C:\Windows\Fonts\segoeui.ttf")
    plt.rcParams["font.family"] = "Segoe UI"
except Exception:
    plt.rcParams["font.family"] = "DejaVu Sans"
plt.rcParams["pdf.fonttype"] = 42


def page(pdf, title, subtitle, number, total):
    fig = plt.figure(figsize=(13.333, 7.5), facecolor=PAPER)
    ax = fig.add_axes([0, 0, 1, 1]); ax.set(xlim=(0, 1), ylim=(0, 1)); ax.axis("off")
    ax.add_patch(plt.Rectangle((0, .915), 1, .085, color=NAVY, transform=ax.transAxes))
    ax.text(.045, .957, "STEP 2  |  HOW C BECOMES ASSEMBLY", color="#BBD5EF",
            fontsize=10, fontweight="bold", va="center", transform=ax.transAxes)
    ax.text(.045, .875, title, color=NAVY, fontsize=23, fontweight="bold",
            va="center", transform=ax.transAxes)
    ax.text(.047, .827, subtitle, color=MUTED, fontsize=10.5, va="center",
            transform=ax.transAxes)
    ax.plot([.045, .955], [.065, .065], color=LINE, lw=1, transform=ax.transAxes)
    ax.text(.045, .035, "Complete C source | Explanations use the project's generated x86-64 assembly",
            color=MUTED, fontsize=8.3, va="center", transform=ax.transAxes)
    ax.text(.955, .035, f"{number} / {total}", color=MUTED, fontsize=8.5,
            ha="right", va="center", transform=ax.transAxes)
    return fig, ax


def wrap_text(text, max_chars):
    result = []
    for line in text.splitlines():
        if not line:
            result.append("")
        else:
            indent = len(line) - len(line.lstrip())
            result.extend(textwrap.wrap(line, width=max_chars,
                subsequent_indent=" " * indent, break_long_words=False,
                break_on_hyphens=False) or [""])
    return "\n".join(result)


def code_panel(ax, start, end):
    x, y, w, h = .045, .135, .525, .635
    ax.add_patch(FancyBboxPatch((x, y), w, h,
        boxstyle="round,pad=.005,rounding_size=.014", facecolor=PALEBLUE,
        edgecolor=BLUE, linewidth=1.1, transform=ax.transAxes))
    ax.text(x+.015, y+h-.02, f"COMPLETE C SOURCE  |  lines {start}-{end}",
        color=BLUE, fontsize=9, fontweight="bold", va="top", transform=ax.transAxes)
    source_lines = SOURCE[start-1:end]
    listing = "\n".join(f"{line_no:02}  {line}" for line_no, line in
                        zip(range(start, end+1), source_lines))
    # All current C lines fit in this wide listing column at this font size.
    ax.text(x+.015, y+h-.052, listing, color=INK, fontsize=8.8,
        family="DejaVu Sans Mono", va="top", linespacing=1.24,
        transform=ax.transAxes)


def explain_panel(ax, groups):
    x, y, w, h = .59, .135, .365, .635
    ax.add_patch(FancyBboxPatch((x, y), w, h,
        boxstyle="round,pad=.005,rounding_size=.014", facecolor=WHITE,
        edgecolor=LINE, linewidth=1.1, transform=ax.transAxes))
    ax.text(x+.016, y+h-.02, "HOW THE COMPILER CARRIES IT OUT",
        color=NAVY, fontsize=9, fontweight="bold", va="top", transform=ax.transAxes)
    available = h - .075
    gap = .012
    item_h = (available-gap*(len(groups)-1))/len(groups)
    palette = [BLUE, TEAL, ORANGE, GREEN]
    for n, (heading, explanation, assembly) in enumerate(groups):
        top = y+h-.055-n*(item_h+gap)
        color = palette[n % len(palette)]
        ax.text(x+.018, top, heading, color=color, fontsize=9.5,
            fontweight="bold", va="top", transform=ax.transAxes)
        body_width = 48
        body = wrap_text(explanation, body_width)
        body_y = top-.027
        ax.text(x+.018, body_y, body, color=INK, fontsize=8.5,
            va="top", linespacing=1.25, transform=ax.transAxes)
        # Short, real examples from budget_planner.s anchor each explanation.
        body_lines = body.count("\n")+1
        asm_y = body_y - body_lines*.020 - .008
        ax.text(x+.018, asm_y, assembly, color=MUTED, fontsize=7.6,
            family="DejaVu Sans Mono", va="top", linespacing=1.18,
            transform=ax.transAxes)


def content_page(pdf, title, subtitle, number, start, end, groups):
    fig, ax = page(pdf, title, subtitle, number, 10)
    code_panel(ax, start, end)
    explain_panel(ax, groups)
    pdf.savefig(fig); plt.close(fig)


def read_function_asm(filename, name):
    lines = Path(filename).read_text(encoding="utf-8").splitlines()
    start = lines.index(name + ":")
    end = next(i for i in range(start, len(lines)) if lines[i].strip() == ".seh_endproc")
    return lines[start:end+1]


def source_listing(start, end):
    return [f"{n:02}  {SOURCE[n-1]}" for n in range(start, end+1)]


def draw_listing(ax, x, y, w, h, heading, lines, highlights=None, font_size=None):
    highlights = highlights or {}
    ax.add_patch(FancyBboxPatch((x, y), w, h,
        boxstyle="round,pad=.005,rounding_size=.014", facecolor=WHITE,
        edgecolor=LINE, linewidth=1.1, transform=ax.transAxes))
    ax.text(x+.014, y+h-.018, heading, color=NAVY, fontsize=8.8,
        fontweight="bold", va="top", transform=ax.transAxes)
    code = [line.expandtabs(4) for line in lines]
    available = h-.055
    if font_size is None:
        font_size = min(8.4, max(5.8, available*540/(max(1,len(code))*1.18)))
    line_step = font_size*1.18/540
    text_y = y+h-.045
    for i, line in enumerate(code):
        color, fill = highlights.get(i, (INK, None))
        yy = text_y - i*line_step
        if fill:
            ax.add_patch(plt.Rectangle((x+.008, yy-line_step*.87), w-.016,
                line_step*1.05, color=fill, transform=ax.transAxes, zorder=1))
        ax.text(x+.013, yy, line, color=color, fontsize=font_size,
            family="DejaVu Sans Mono", va="top", transform=ax.transAxes, zorder=2)


def add_asm_compare_page(pdf, number, title, subtitle, og_lines, o2_lines,
                         og_highlight=None, o2_highlight=None):
    fig, ax = page(pdf, title, subtitle, number, 10)
    max_count = max(len(og_lines), len(o2_lines))
    fsize = min(8.2, max(6.0, .595*540/(max_count*1.18)))
    draw_listing(ax, .045, .135, .445, .635, "-Og  |  main_Og.s", og_lines,
                 highlights=og_highlight, font_size=fsize)
    draw_listing(ax, .51, .135, .445, .635, "-O2  |  main_O2.s", o2_lines,
                 highlights=o2_highlight, font_size=fsize)
    pdf.savefig(fig); plt.close(fig)


def highlighted(lines, predicates, color, fill):
    return {i: (color, fill) for i, line in enumerate(lines)
            if any(test in line for test in predicates)}


def add_bonus_pages(pdf):
    # Page 8: the complete selected C function and the two distinct changes.
    fig, ax = page(pdf, "Bonus: Effect of Optimization",
        "Chosen function: showSummary. It contains if/else decisions and the category loop.", 8, 10)
    draw_listing(ax, .045, .135, .525, .635, "COMPLETE C FUNCTION  |  showSummary",
        source_listing(13, 38), font_size=8.0)
    x, w = .59, .365
    explanations = [
        ("Difference 1  |  inline the helper", PALEBLUE, BLUE,
        "At -Og, showSummary calls calcTotal and receives its answer. At -O2, the call is replaced by three direct expense loads and additions. The fixed three-item helper loop is unrolled at this call site.",
         "Why: calcTotal is small, and always processes exactly three items. The compiler can avoid a call and loop overhead here.\nC: int total = calcTotal(expenses);"),
        ("Difference 2  |  restructure the category loop", PALETEAL, TEAL,
         "-Og counts i from 0 to 2, sign-extends it, then checks if it passed 2. -O2 counts 1 to 3, shifts the array base by -4 bytes, and exits when the counter reaches 4.",
         "Why: the optimized loop uses a 64-bit counter directly and avoids sign-extending the index on each pass.\nC: for (int i = 0; i < 3; i++)"),
    ]
    for idx, (heading, fill, edge, explanation, why) in enumerate(explanations):
        y = .465-idx*.32
        ax.add_patch(FancyBboxPatch((x, y), w, .30,
            boxstyle="round,pad=.006,rounding_size=.014", facecolor=fill,
            edgecolor=edge, linewidth=1, transform=ax.transAxes))
        ax.text(x+.014, y+.275, heading, color=edge, fontsize=9.1,
            fontweight="bold", va="top", transform=ax.transAxes)
        ax.text(x+.014, y+.237, wrap_text(explanation, 54), color=INK,
            fontsize=8.0, va="top", linespacing=1.18, transform=ax.transAxes)
        ax.text(x+.014, y+.085, wrap_text(why, 54), color=NAVY,
            fontsize=7.7, va="top", linespacing=1.16, transform=ax.transAxes)
    ax.text(.045, .095,
        "Both builds compile the whole program: gcc -Og -S budget_planner.c -o main_Og.s  |  gcc -O2 -S budget_planner.c -o main_O2.s",
        color=MUTED, fontsize=7.4, transform=ax.transAxes)
    pdf.savefig(fig); plt.close(fig)

    # Compare every line in showSummary, split at natural C logic boundaries.
    og = read_function_asm("main_Og.s", "showSummary")
    o2 = read_function_asm("main_O2.s", "showSummary")
    og_loop = next(i for i, line in enumerate(og) if line.strip() == "movl\t$0, %ebx")
    o2_loop = next(i for i, line in enumerate(o2) if line.strip() == "movl\t$1, %ebx")
    og_a, og_b = og[:og_loop], og[og_loop:]
    o2_a, o2_b = o2[:o2_loop], o2[o2_loop:]

    diff1_og = highlighted(og_a, ["call\tcalcTotal", "movl\t%eax, %ebx"], ORANGE, PALEORANGE)
    diff1_o2 = highlighted(o2_a, ["movl\t4(%r8), %ebx", "addl\t(%r8), %ebx", "addl\t8(%r8), %ebx"], GREEN, PALEGREEN)
    add_asm_compare_page(pdf, 9, "Bonus difference 1: the helper call is inlined",
        "Amber marks the -Og call to calcTotal. Green marks the three-item sum inserted at -O2. This is the function through its two summary checks.",
        og_a, o2_a, diff1_og, diff1_o2)
    diff2_og = highlighted(og_b, ["movl\t$0, %ebx", "cmpl\t$2, %ebx", "jg\t.L13", "movslq\t%ebx, %rax", "addl\t$1, %ebx"], ORANGE, PALEORANGE)
    diff2_o2 = highlighted(o2_b, ["movl\t$1, %ebx", "movl\t-4(%rsi,%rbx,4)", "movl\t-4(%rdi,%rbx,4)", "addq\t$1, %rbx", "cmpq\t$4, %rbx", "jne\t.L7"], GREEN, PALEGREEN)
    add_asm_compare_page(pdf, 10, "Bonus difference 2: the category loop is restructured",
        "Amber is -Og; green is -O2. The optimized version counts 1 to 3 and uses a shifted array base, instead of counting 0 to 2 and sign-extending the index.",
        og_b, o2_b, diff2_og, diff2_o2)


with PdfPages(OUT) as pdf:
    # Intro page: how to read the full-source sections.
    fig = plt.figure(figsize=(13.333, 7.5), facecolor=PAPER)
    ax = fig.add_axes([0, 0, 1, 1]); ax.axis("off")
    ax.add_patch(plt.Rectangle((0, .915), 1, .085, color=NAVY, transform=ax.transAxes))
    ax.text(.045, .957, "PERSONAL BUDGET PLANNER  |  COMPUTER ARCHITECTURE",
        color="#BBD5EF", fontsize=10, fontweight="bold", va="center", transform=ax.transAxes)
    ax.text(.045, .865, "How C becomes assembly", color=NAVY, fontsize=27,
        fontweight="bold", va="center", transform=ax.transAxes)
    ax.text(.047, .817, "A plain-language guide using the complete program", color=MUTED,
        fontsize=12, va="center", transform=ax.transAxes)

    cards = [
        (.045, .565, "1  C describes the job", "Examples: add expenses, check a budget, repeat a menu." , PALEBLUE, BLUE),
        (.52, .565, "2  Assembly breaks it into actions", "Move values, do arithmetic, compare, jump, call." , PALETEAL, TEAL),
        (.045, .335, "3  A C statement can use many instructions", "An array update needs address work, a read, an addition, and a write." , PALEORANGE, ORANGE),
        (.52, .335, "4  Assembly follows the same logic", "The labels and register names are just the route and temporary workspaces." , PALEGREEN, GREEN),
    ]
    for x, y, heading, body, fill, color in cards:
        ax.add_patch(FancyBboxPatch((x, y), .435, .19,
            boxstyle="round,pad=.008,rounding_size=.014", facecolor=fill,
            edgecolor=color, linewidth=1.1, transform=ax.transAxes))
        ax.text(x+.02, y+.14, heading, color=color, fontsize=12,
            fontweight="bold", va="center", transform=ax.transAxes)
        ax.text(x+.02, y+.085, wrap_text(body, 60), color=INK,
            fontsize=10.2, va="center", linespacing=1.3, transform=ax.transAxes)

    ax.add_patch(FancyBboxPatch((.045, .12), .91, .14,
        boxstyle="round,pad=.008,rounding_size=.014", facecolor=WHITE,
        edgecolor=LINE, transform=ax.transAxes))
    ax.text(.065, .218, "How to use the next pages", color=NAVY, fontsize=11,
        fontweight="bold", transform=ax.transAxes)
    ax.text(.065, .17,
        "The full C source is shown on the left in program order. The notes on the right explain the main assembly patterns for that section.\n"
        "The assembly examples are grouped by purpose; they are not intended as a line-by-line translation.",
        color=INK, fontsize=9.5, linespacing=1.35, transform=ax.transAxes)
    ax.plot([.045, .955], [.065, .065], color=LINE, lw=1, transform=ax.transAxes)
    ax.text(.045, .035, "Source: budget_planner.c and budget_planner.s", color=MUTED,
        fontsize=8.3, transform=ax.transAxes)
    ax.text(.955, .035, "1 / 10", color=MUTED, fontsize=8.5,
        ha="right", transform=ax.transAxes)
    pdf.savefig(fig); plt.close(fig)

    content_page(pdf, "Part 1: adding the expense values",
        "This function turns a short C loop into a repeated set of memory and arithmetic actions.", 2, 1, 12, [
        ("Set up local values", "The function saves its working area. The running total and loop counter start at zero.",
         "push rbp   |   sub rsp, 16\nmov DWORD PTR -4[rbp], 0"),
        ("Find expenses[i]", "The index is multiplied by 4 because each int occupies 4 bytes. The address is calculated, then the value is read.",
         "cdqe\nlea rdx, 0[0+rax*4]\nmov eax, DWORD PTR [rax]"),
        ("Add, repeat, return", "The total and index are updated. cmp checks the loop limit; jle jumps back while i is 0, 1, or 2. The final answer is returned in EAX.",
         "add DWORD PTR -4[rbp], eax\ncmp DWORD PTR -8[rbp], 2\njle .L3\nret"),
    ])

    content_page(pdf, "Part 2: calculate and explain the summary",
        "showSummary calls calcTotal, calculates the balance, prints it, and chooses messages using comparisons.", 3, 13, 30, [
        ("Receive values and call calcTotal", "The four inputs arrive in temporary CPU workspaces and are saved. call visits calcTotal; its integer answer returns in EAX.",
         "mov DWORD PTR 16[rbp], ecx\nmov rcx, rax\ncall calcTotal\nmov DWORD PTR -8[rbp], eax"),
        ("Calculate the balance", "The processor subtracts total expenses from income and saves the result as balance.",
         "mov eax, DWORD PTR 16[rbp]\nsub eax, DWORD PTR -8[rbp]"),
        ("Print and choose messages", "printf receives its text and values. cmp sets flags; jle and jl jump to the matching else paths.",
         "cmp eax, DWORD PTR 16[rbp]\njle .L6\n...\ncmp eax, DWORD PTR 24[rbp]\njl .L8"),
    ])

    content_page(pdf, "Part 3: check the three category limits",
        "The same index visits the expense list and the limit list. The comparison selects OVER or OK.", 4, 31, 39, [
        ("Walk through each category", "The loop counter starts at zero. The assembly calculates an address for each array using index times 4.",
         "mov DWORD PTR -4[rbp], 0\nlea rdx, 0[0+rax*4]"),
        ("Compare expense with limit", "The expense is placed in EDX and the limit in EAX. jle jumps to the OK branch when expense is not greater.",
         "cmp edx, eax\njle .L11"),
        ("Print and continue", "Each branch prepares the category number and values for printf. Then i increases and the loop checks whether to repeat.",
         "call __mingw_printf\nadd DWORD PTR -4[rbp], 1\njle .L13"),
    ])

    content_page(pdf, "Part 4: set up the planner and read inputs",
        "main reserves local storage, initializes the arrays, and calls printf/scanf to communicate with the user.", 5, 40, 56, [
        ("Make room for local values", "The stack is the program's temporary storage. These slots hold income, goal, choice, limits, and expenses.",
         "sub rsp, 80\nmov DWORD PTR -8[rbp], 0"),
        ("Ask and read", "lea gets an address. scanf needs the address of a variable so it knows where to store the user's number.",
         "lea rax, -8[rbp]\nmov rdx, rax\ncall __mingw_scanf"),
        ("Read the three limits", "A second loop prints a prompt for each category. The index is scaled by 4 to locate limits[i].", 
         "sal rdx, 2\nadd rdx, rax\ncmp DWORD PTR -4[rbp], 2\njle .L16"),
    ])

    content_page(pdf, "Part 5: repeat the menu and validate a new expense",
        "The menu loop and switch are control flow: comparisons send execution to the matching case.", 6, 57, 72, [
        ("Start each menu turn", "The label .L24 marks the start of the menu. After scanf reads choice, cmp and je/jg select a case.",
         " .L24:\ncall __mingw_scanf\ncmp eax, 3\nje .L17\ncmp eax, 1\nje .L19"),
        ("Read category and amount", "The program gives scanf two addresses: one for category and one for amount. The values are checked one at a time.",
         "lea rdx, -48[rbp]\nlea rax, -44[rbp]\ncall __mingw_scanf"),
        ("Reject invalid values", "Each failed check jumps to .L21. That is how the C condition with && becomes a short-circuit path.",
         "test eax, eax\njle .L21\ncmp eax, 3\njg .L21"),
    ])

    content_page(pdf, "Part 6: update expenses, show summary, and exit",
        "After the chosen case runs, the program checks whether choice is 3. If not, it jumps back to the menu.", 7, 73, 85, [
        ("Convert category to an array index", "Category 1-3 becomes index 0-2. The index locates the int; the amount is added and the new value is stored.",
         "mov eax, DWORD PTR -44[rbp]\nsub eax, 1\ncdqe\nmov edx, DWORD PTR -40[rbp+rax*4]\nmov eax, DWORD PTR -48[rbp]\nmov ecx, DWORD PTR -44[rbp]\nsub ecx, 1\nadd edx, eax\nmovsx rax, ecx\nmov DWORD PTR -40[rbp+rax*4], edx"),
        ("Call summary, repeat, or return", "main places the four inputs in argument workspaces and calls showSummary. Afterward, jne repeats the menu unless choice is 3; then EAX is set to zero and main returns.",
         "mov ecx, eax\ncall showSummary\ncmp eax, 3\njne .L24\nmov eax, 0\nret"),
    ])

    add_bonus_pages(pdf)

print(OUT)
