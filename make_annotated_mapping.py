"""Generate a compact three-page C / x86-64 assembly mapping."""
from pathlib import Path
import matplotlib.pyplot as plt
from matplotlib.backends.backend_pdf import PdfPages
from matplotlib.patches import Rectangle

CFILE=Path('budget_planner.c').read_text(encoding='utf-8').splitlines()
AFILE=Path('budget_planner.s').read_text(encoding='utf-8').splitlines()
OUT='C_to_Assembly_Mapping_Rectangles.pdf'
COLORS=['#2878A8','#23877B','#C1832E','#795AA5','#B75D53','#648B42','#386A92','#A45C86','#77813C','#58616B','#3D7B70','#9A7135','#5C6E9C']
INK='#202A32'; MUTED='#58636C'; NAVY='#263C4C'
plt.rcParams.update({'font.family':'DejaVu Sans','pdf.fonttype':42})

def function_asm(name):
    start=AFILE.index(name+':')
    end=next(i for i in range(start+1,len(AFILE)) if AFILE[i].strip() in ('ret','retq'))
    return [s.rstrip().expandtabs(4) for s in AFILE[start:end+1]]

def c_function(first,last):
    # Preserve all executable C statements, line numbers, and braces; doc comments and blank lines add no code.
    rows=[]; comment=False
    for n in range(first,last+1):
        raw=CFILE[n-1]
        if '/*' in raw: comment=True
        if not comment and raw.strip() and not raw.lstrip().startswith('//'):
            rows.append((n,raw.rstrip()))
        if '*/' in raw: comment=False
    return rows

def find_group(lines, group_tests):
    result={}
    for g, tests in enumerate(group_tests):
        for i,line in enumerate(lines):
            if any(t in line for t in tests): result[i]=g
    return result

def spans_group(lines, spans):
    return {i:g for g, intervals in enumerate(spans) for a,b in intervals for i in range(a,min(b+1,len(lines)))}

def paint(pdf,title,subtitle,crows,arows,cgroups,agroups):
    fig=plt.figure(figsize=(13.333,7.5),facecolor='white')
    ax=fig.add_axes([0,0,1,1]); ax.set(xlim=(0,1),ylim=(0,1)); ax.axis('off')
    ax.text(.035,.963,title,fontsize=17,weight='bold',color=NAVY,va='center')
    ax.text(.035,.923,subtitle,fontsize=8.7,color=MUTED,va='center')
    ax.plot([.035,.965],[.89,.89],color='#B9C4CB',lw=.8)
    ax.text(.04,.865,'C SOURCE',fontsize=8,color=NAVY,weight='bold')
    ax.text(.40,.865,'x86-64 ASSEMBLY  |  budget_planner.s',fontsize=8,color=NAVY,weight='bold')
    # Left C listing, compact and in source order.
    cx,cy,cw,ch=.04,.08,.34,.765
    cfont=min(6.4, max(5.4, (ch*540/max(1,len(crows)))/1.22))
    cstep=cfont*1.18/540
    ctop=cy+ch-.012
    for j,(lineno,text) in enumerate(crows):
        y=ctop-(j+1)*cstep; g=cgroups.get(lineno)
        ax.text(cx+.009,y,f'{lineno:03} {text}',fontsize=cfont,
                family='DejaVu Sans Mono',color=INK,va='top',clip_on=True)
    # Outline contiguous C rows as a single mapped block; keep the code unfilled.
    runs=[]
    for j,(lineno,text) in enumerate(crows):
        g=cgroups.get(lineno)
        if g is None: continue
        if runs and runs[-1][2]==g and runs[-1][1]==j-1:
            runs[-1]=(runs[-1][0],j,g,max(runs[-1][3],len(f'{lineno:03} {text}')))
        else: runs.append((j,j,g,len(f'{lineno:03} {text}')))
    for first,last,g,nchars in runs:
        top=ctop-(first+1)*cstep+cstep*.10
        bottom=ctop-(last+1)*cstep-cstep*.84
        width=min(cw-.006,.012+nchars*cfont*.61/960)
        ax.add_patch(Rectangle((cx+.004,bottom),width,top-bottom,fill=False,edgecolor=COLORS[g%len(COLORS)],lw=.7))
    # Assembly uses two narrow columns when needed; chronological order continues at column 2.
    axw=.565; axx=.40; ay=.08; ah=.765
    two=len(arows)>62; cols=[arows[:(len(arows)+1)//2],arows[(len(arows)+1)//2:]] if two else [arows]
    colw=(axw-.012)/len(cols)
    for ci,lines in enumerate(cols):
        x=axx+ci*(colw+.012); font=min(7.0,max(5.0,(ah*540/max(1,len(lines)))/1.18)); step=font*1.15/540
        for j,text in enumerate(lines):
            idx=j+(len(cols[0]) if ci==1 else 0); y=ay+ah-.012-(j+1)*step; g=agroups.get(idx)
            ax.text(x+.005,y,text,fontsize=font,family='DejaVu Sans Mono',color=INK,va='top',clip_on=True)
        # Outline adjacent assembly instructions with the corresponding color.
        runs=[]
        offset=len(cols[0]) if ci==1 else 0
        for j,text in enumerate(lines):
            g=agroups.get(j+offset)
            if g is None: continue
            if runs and runs[-1][2]==g and runs[-1][1]==j-1:
                runs[-1]=(runs[-1][0],j,g,max(runs[-1][3],len(text)))
            else: runs.append((j,j,g,len(text)))
        top0=ay+ah-.012
        for first,last,g,nchars in runs:
            top=top0-(first+1)*step+step*.10
            bottom=top0-(last+1)*step-step*.84
            width=min(colw-.004,.008+nchars*font*.61/960)
            ax.add_patch(Rectangle((x+.003,bottom),width,top-bottom,fill=False,edgecolor=COLORS[g%len(COLORS)],lw=.65))
    ax.text(.04,.038,'Matching letters and colors connect a C idea to its assembly work. A C statement can map to several instructions.',fontsize=7.7,color=MUTED)
    pdf.savefig(fig); plt.close(fig)

calc=function_asm('calcTotal'); show=function_asm('showSummary'); main=function_asm('main')
with PdfPages(OUT) as pdf:
    # calcTotal: A setup, B loop control, C indexed read and add, D return.
    paint(pdf,'C and assembly mapping  |  calcTotal','Add each of the three expenses to a running total.',
          [(1,'#include <stdio.h>')]+c_function(11,17),calc,
          {11:0,12:0,13:1,14:2,16:3},
          spans_group(calc,[[(0,5)],[(6,8),(16,19)],[(9,15)],[(20,22)]]))
    # showSummary: each branch and loop is paired by letter with its assembly block.
    paint(pdf,'C and assembly mapping  |  showSummary','Compute the summary, choose messages, and check each category.',
          c_function(32,57),show,
          {32:0,33:0,34:1,36:2,38:3,39:3,40:3,41:3,44:4,45:4,46:4,47:4,50:5,51:6,52:7,54:8},
          spans_group(show,[[(0,11)],[(12,14)],[(15,22)],[(23,36)],[(37,54)],
                            [(55,57),(112,120)],[(58,71)],[(72,91)],[(92,111)]]))
    # main: setup/input, limits loop, menu/switch, validation/update, summary/exit/return.
    main_c=c_function(68,113)
    main_cgroups={68:0,69:0,70:0,71:0,73:1,74:1,76:1,77:1,79:2,80:2,81:2,82:2,83:2,
                  85:3,86:3,87:3,88:3,89:4,90:5,91:5,92:5,93:5,94:6,95:7,96:8,97:8,99:7,
                  102:9,103:9,104:9,105:10,106:10,107:10,108:11,109:11,112:3,113:12}
    # Each range is one C action; the same group is boxed in the assembly listing.
    main_agroups=spans_group(main,[[(0,13)],[(14,27)],[(28,50)],[(51,58),(125,128)],
                                  [(59,68)],[(69,80)],[(81,89)],[(90,100)],
                                  [(101,105)],[(106,115)],[(116,120)],[(121,124)],[(129,131)]])
    paint(pdf,'C and assembly mapping  |  main','Read the budget inputs, run the menu, update expenses, or display the summary.',
          main_c,main,main_cgroups,main_agroups)
print(OUT)
