"""Build a compact, color-linked C and assembly handout for this project."""
from pathlib import Path
import re
import matplotlib.pyplot as plt
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.patches import Rectangle

SRC = Path('budget_planner.c').read_text(encoding='utf-8').splitlines()
ASM = Path('budget_planner.s').read_text(encoding='utf-8').splitlines()
OG = Path('main_Og.s').read_text(encoding='utf-8').splitlines()
O2 = Path('main_O2.s').read_text(encoding='utf-8').splitlines()
OUT = 'C_to_Assembly_Annotated.pdf'
COLORS = ['#2468A2', '#168273', '#C17616', '#7952A3', '#B44848', '#4B7F3C']
PALES = ['#E8F1F8', '#E6F3F0', '#FBF1E3', '#F0EBF7', '#F8EAEA', '#EDF3E8']
INK, MUTED, NAVY = '#252D36', '#5C6670', '#243746'
plt.rcParams.update({'font.family':'DejaVu Sans', 'pdf.fonttype':42})

def proc_lines(lines, name):
    a = lines.index(name + ':')
    # Optimized GCC may place cold blocks after a return, so prefer its function
    # boundary marker. The project's Intel listing has no such marker.
    b = next((i for i in range(a+1,len(lines)) if lines[i].strip()=='.seh_endproc'), None)
    if b is None:
        b = next((i for i in range(a+1,len(lines)) if lines[i].strip() in ('ret','retq')), len(lines)-1)
    return lines[a:b+1]

def source_lines(start,end): return [(i,SRC[i-1]) for i in range(start,end+1)]
def source_groups(start,end,ranges):
    return {i: k for i in range(start,end+1) for k,(a,b) in enumerate(ranges) if a<=i<=b}
def indices_by(lines, tests):
    return {i:k for k,needles in enumerate(tests) for i,line in enumerate(lines) if any(n in line for n in needles)}

def draw_code(ax, x,y,w,h,title, lines, groups, source=False, fontsize=None):
    ax.add_patch(Rectangle((x,y),w,h,facecolor='white',edgecolor='#BBC5CD',lw=.8))
    ax.text(x+.012,y+h-.019,title,fontsize=8.3,color=NAVY,weight='bold',va='top')
    top=y+h-.045
    step=(h-.057)/max(1,len(lines))
    if fontsize is None: fontsize=min(7.25, max(5.0,step*72*.83))
    charw=fontsize*.61/72
    for j,item in enumerate(lines):
        if source:
            lineno,text=item; prefix=f'{lineno:03}  '; idx=lineno
        else:
            text=item.strip('\r').expandtabs(4); prefix=''; idx=j
        yy=top-(j+1)*step
        g=groups.get(idx)
        if g is not None:
            color=COLORS[g%len(COLORS)]; fill=PALES[g%len(PALES)]
            ax.add_patch(Rectangle((x+.006,yy-step*.08),w-.012,step*.92,facecolor=fill,edgecolor=color,lw=.65))
            ax.text(x+.009,yy-step*.02,chr(65+g),fontsize=5.7,color=color,weight='bold',va='top')
        else: color=INK
        ax.text(x+.033 if g is not None else x+.010,yy,prefix+text,
                fontsize=fontsize,family='DejaVu Sans Mono',color=INK,va='top',clip_on=True)

def page(pdf,title,subtitle,srcspan,asm_title,asm,cranges=(),agrps=None,srcfontsize=None,asmfontsize=None):
    fig=plt.figure(figsize=(13.333,7.5),facecolor='#F5F6F7'); ax=fig.add_axes([0,0,1,1]); ax.set(xlim=(0,1),ylim=(0,1)); ax.axis('off')
    ax.add_patch(Rectangle((0,.93),1,.07,color=NAVY))
    ax.text(.04,.965,'PERSONAL BUDGET PLANNER   /   C ↔ x86-64',color='white',fontsize=10,weight='bold',va='center')
    ax.text(.04,.885,title,color=NAVY,fontsize=19,weight='bold',va='center')
    ax.text(.04,.842,subtitle,color=MUTED,fontsize=9.2,va='center')
    ax.text(.04,.795,'C source',fontsize=9,color=NAVY,weight='bold')
    ax.text(.51,.795,asm_title,fontsize=9,color=NAVY,weight='bold')
    draw_code(ax,.04,.105,.445,.675,'budget_planner.c',source_lines(*srcspan),source_groups(*srcspan,cranges),True,srcfontsize)
    draw_code(ax,.51,.105,.45,.675,asm_title,asm,agrps or {},False,asmfontsize)
    ax.text(.04,.061,'Same letter and color = one C idea carried out by one or more assembly instructions.',fontsize=8.2,color=INK)
    ax.text(.96,.032,'Assembly may split one C statement across several instructions.',fontsize=7.2,color=MUTED,ha='right')
    pdf.savefig(fig); plt.close(fig)

def hgroups(lines, specs):
    out={}
    for g, tests in enumerate(specs):
        for i,line in enumerate(lines):
            if any(t in line for t in tests): out[i]=g
    return out

def index_spans(lines, spans):
    return {i:g for g,ranges in enumerate(spans) for a,b in ranges for i in range(a,min(b+1,len(lines)))}

def add_bonus(pdf):
    chosen=[(i,SRC[i-1]) for i in range(32,58)]
    fig=plt.figure(figsize=(13.333,7.5),facecolor='#F5F6F7'); ax=fig.add_axes([0,0,1,1]); ax.set(xlim=(0,1),ylim=(0,1)); ax.axis('off')
    ax.add_patch(Rectangle((0,.93),1,.07,color=NAVY)); ax.text(.04,.965,'BONUS   /   EFFECT OF OPTIMIZATION',color='white',fontsize=10,weight='bold',va='center')
    ax.text(.04,.885,'Chosen function: showSummary',color=NAVY,fontsize=19,weight='bold',va='center')
    ax.text(.04,.842,'Same C logic, two compiler settings. The highlighted regions show two different changes.',color=MUTED,fontsize=9.2)
    draw_code(ax,.04,.14,.49,.64,'C function (complete)',chosen,{33:0,50:1},True,7.1)
    ax.add_patch(Rectangle((.56,.52),.39,.25,facecolor='#E8F1F8',edgecolor=COLORS[0],lw=1))
    ax.text(.58,.735,'A   Helper call removed at -O2',color=COLORS[0],weight='bold',fontsize=10)
    ax.text(.58,.69,'-Og calls calcTotal and uses its return value. -O2 inserts the three loads and additions directly. The helper is tiny and always sums three items, so the call and loop overhead can be avoided.',fontsize=8.5,wrap=True,va='top')
    ax.text(.58,.56,'C link:  int total = calcTotal(expenses);',fontsize=8,family='DejaVu Sans Mono',va='bottom')
    ax.add_patch(Rectangle((.56,.19),.39,.26,facecolor='#E6F3F0',edgecolor=COLORS[1],lw=1))
    ax.text(.58,.415,'B   Category loop index reworked',color=COLORS[1],weight='bold',fontsize=10)
    ax.text(.58,.37,'-Og counts 0 to 2 and sign-extends each index. -O2 uses a 64-bit counter from 1 to 3 with a shifted array address. This avoids repeating the index conversion.',fontsize=8.5,wrap=True,va='top')
    ax.text(.58,.225,'C link:  for (int i = 0; i < 3; i++)',fontsize=8,family='DejaVu Sans Mono',va='bottom')
    ax.text(.04,.075,'Whole program compiled as requested: gcc -Og -S budget_planner.c -o main_Og.s   |   gcc -O2 -S budget_planner.c -o main_O2.s',fontsize=7.6,color=MUTED)
    pdf.savefig(fig); plt.close(fig)
    a=proc_lines(OG,'showSummary'); b=proc_lines(O2,'showSummary')
    # Comparison pages retain the entire function, split at the category loop for legibility.
    def loop_start(lines, token): return next(i for i,l in enumerate(lines) if token in l)
    ai=loop_start(a,'movl\t$0, %ebx'); bi=loop_start(b,'movl\t$1, %ebx')
    parts=[(a[:ai],b[:bi],'Difference A: the helper call and direct sum',
            [['call\tcalcTotal','movl\t%eax, %ebx'],[]]),
           (a[ai:],b[bi:],'Difference B: category-loop counter and indexing',
            [['movslq\t%ebx, %rax','cmpl\t$2, %ebx','jg\t.L13'],['movl\t$1, %ebx','addq\t$1, %rbx','cmpq\t$4, %rbx']])]
    for (left,right,title,terms),num in zip(parts,(1,2)):
        # Wide landscape two-column assembly, keeping all lines in this portion visible.
        fig=plt.figure(figsize=(13.333,7.5),facecolor='#F5F6F7'); ax=fig.add_axes([0,0,1,1]); ax.set(xlim=(0,1),ylim=(0,1)); ax.axis('off')
        ax.add_patch(Rectangle((0,.93),1,.07,color=NAVY)); ax.text(.04,.965,'BONUS   /   ASSEMBLY COMPARISON',color='white',fontsize=10,weight='bold',va='center')
        ax.text(.04,.88,title,color=NAVY,fontsize=17,weight='bold',va='center')
        ax.text(.04,.835,'The comparison is grouped by behavior; it is not a line-by-line translation.',color=MUTED,fontsize=9)
        if num==1:
            lterms=['call\tcalcTotal','movl\t%eax, %ebx']; rterms=['movl\t4(%r8), %ebx','addl\t(%r8), %ebx','addl\t8(%r8), %ebx']
            lg={i:0 for i,l in enumerate(left) if any(t in l for t in lterms)}; rg={i:0 for i,l in enumerate(right) if any(t in l for t in rterms)}
            note='Blue: -Og call/return path. Blue in -O2: direct three-value sum replacing the call.'
        else:
            lterms=['movl\t$0, %ebx','movslq\t%ebx, %rax','cmpl\t$2, %ebx','jg\t.L13','addl\t$1, %ebx']
            rterms=['movl\t$1, %ebx','movl\t-4(%rsi,%rbx,4)','movl\t-4(%rdi,%rbx,4)','addq\t$1, %rbx','cmpq\t$4, %rbx','jne\t.L7']
            lg={i:1 for i,l in enumerate(left) if any(t in l for t in lterms)}; rg={i:1 for i,l in enumerate(right) if any(t in l for t in rterms)}
            note='Green: -Og counts 0 to 2 and converts the index. -O2 counts 1 to 3 and uses a 64-bit index.'
        draw_code(ax,.04,.12,.445,.68,'-Og  |  main_Og.s  |  showSummary',left,lg,fontsize=min(7.3,max(4.6,.62*72/(max(1,len(left))*.88))))
        draw_code(ax,.51,.12,.445,.68,'-O2  |  main_O2.s  |  showSummary',right,rg,fontsize=min(7.3,max(4.6,.62*72/(max(1,len(right))*.88))))
        ax.text(.04,.075,note,fontsize=8,color=INK); pdf.savefig(fig); plt.close(fig)

with PdfPages(OUT) as pdf:
    calc=proc_lines(ASM,'calcTotal')
    page(pdf,'1. Add up the three expenses','calcTotal: the loop reads one array value at a time, adds it to a running total, then returns that total.',(1,17),'budget_planner.s  |  calcTotal',calc,[(12,12),(13,13),(14,14),(16,16)],hgroups(calc,[['mov\tDWORD PTR -4[rbp], 0'],['mov\tDWORD PTR -8[rbp], 0','.L2:','cmp\tDWORD PTR -8[rbp], 2','jle\t.L3','jmp\t.L2','add\tDWORD PTR -8[rbp], 1'],['cdqe','lea\trdx','mov\teax, DWORD PTR [rax]','add\tDWORD PTR -4[rbp], eax'],['mov\teax, DWORD PTR -4[rbp]','ret']]))
    show=proc_lines(ASM,'showSummary')
    # Split around the two independent checks so both C and assembly remain readable.
    s1=show[:next(i for i,l in enumerate(show) if l.strip()=='.L7:')+1]
    s2=show[next(i for i,l in enumerate(show) if l.strip()=='.L7:')+1:next(i for i,l in enumerate(show) if l.strip()=='.L9:')+1]
    s3=show[next(i for i,l in enumerate(show) if l.strip()=='.L9:')+1:]
    page(pdf,'2. Calculate the summary and check income','showSummary: call the total function, subtract to find the balance, then choose an income status message.',(20,42),'budget_planner.s  |  showSummary, part 1',s1,[(32,33),(34,34),(36,36),(38,42)],hgroups(s1,[['call\tcalcTotal','mov\tDWORD PTR -8[rbp], eax'],['sub\teax, DWORD PTR -8[rbp]','mov\tDWORD PTR -12[rbp], eax'],['.LC0','call\t__mingw_printf'],['cmp\teax, DWORD PTR 16[rbp]','jle\t.L6','jmp\t.L7','.LC1','.LC2']]))
    page(pdf,'3. Check the savings goal','The second if-else compares the calculated balance with the goal and prints one of two messages.',(43,48),'budget_planner.s  |  showSummary, part 2',s2,[(44,48)],hgroups(s2,[['cmp\teax, DWORD PTR 24[rbp]','jl\t.L8','jmp\t.L9','.LC3','.LC4']]))
    page(pdf,'4. Check each category limit','The loop reads expenses[i] and limits[i]. The comparison selects OVER or OK, then advances to the next category.',(49,58),'budget_planner.s  |  showSummary, part 3',s3,[(50,50),(51,51),(52,52),(54,54)],hgroups(s3,[['mov\tDWORD PTR -4[rbp], 0','add\tDWORD PTR -4[rbp], 1','cmp\tDWORD PTR -4[rbp], 2','jle\t.L13','jmp\t.L13'],['lea\trdx','lea\trcx','mov\tedx, DWORD PTR [rax]','mov\teax, DWORD PTR [rax]','cmp\tedx, eax','jle\t.L11'],['.LC5','call\t__mingw_printf'],['.LC6','call\t__mingw_printf']]))
    main=proc_lines(ASM,'main'); m1=main[:next(i for i,l in enumerate(main) if l.strip()=='.L24:')]
    k=next(i for i,l in enumerate(main) if l.strip()=='.L24:'); k2=next(i for i,l in enumerate(main) if l.strip()=='.L20:'); m2=main[k:k2]
    k3=k2; m3=main[k3:]
    page(pdf,'5. Set up the planner and read the limits','main starts with local values, asks for income and goal, then loops through the three category limits.',(59,84),'budget_planner.s  |  main, setup',m1,[(68,68),(69,71),(73,74),(76,77),(79,80),(81,83)],index_spans(m1,[[(0,13)],[(14,20)],[(21,27)],[(28,33),(47,50)],[(34,46)]]))
    page(pdf,'6. Show the menu and validate an expense','The switch routes each choice. For choice 1, three checks implement the C && condition before the array is updated.',(85,100),'budget_planner.s  |  main, menu and add-expense',m2,[(85,89),(90,93),(94,94),(95,95),(96,98)],index_spans(m2,[[(0,17)],[(18,29)],[(30,38)],[(39,49)],[(50,54)]]))
    page(pdf,'7. Summary, exit, and repeat','The remaining switch cases call showSummary or print a message. At the bottom, choice != 3 sends execution back to the menu.',(101,113),'budget_planner.s  |  main, remaining cases',m3,[(102,104),(105,107),(108,109),(112,112),(113,113)],hgroups(m3,[['.L20:','call\tshowSummary'],['.L17:','Goodbye','call\tputs'],['.L18:','Invalid choice','call\tputs'],['.L23:','cmp\teax, 3','jne\t.L24'],['mov\teax, 0','ret']]))
    add_bonus(pdf)
print(OUT)
