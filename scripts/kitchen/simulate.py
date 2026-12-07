import random
from collections import Counter
from dishes import DISHES, HARD
from seasonings import SEASONINGS
FAM = {s[0]: s[1] for s in SEASONINGS}
ALL = [s[0] for s in SEASONINGS]
FAMS = sorted(set(FAM.values()))
def feedback(guess, answer):
    out=[]
    for i,g in enumerate(guess):
        if answer[i]==g: out.append(('G',False))
        elif g in answer: out.append(('Y',FAM[answer[i]]==FAM[g]))
        else: out.append(('X',FAM[answer[i]]==FAM[g]))
    return out
def prior(dish, rw=2.0):
    w={s:0.2 for s in ALL}
    for d in DISHES+HARD:
        if d['id']==dish['id']: continue
        for s in d['answer']:
            w[s]+=0.3
            if d['region']==dish['region']: w[s]+=rw
    return w
def solve(dish, mode, rng, counts=True, firstAfter=4, posfamStart=False):
    ans=dish['answer']; n=len(ans); maxg=6 if n==5 else 7
    fc=Counter(FAM[a] for a in ans) if counts else None
    w=prior(dish) if mode=='smart' else {s:1 for s in ALL}
    excl=set(); green={}; forbid={}; notat=[set() for _ in range(n)]
    posfam=[set(FAMS) if not posfamStart else {FAM[ans[i]]} for i in range(n)]
    hist=[]
    for t in range(1,maxg+1):
        if firstAfter is not None and t-1>=firstAfter:
            green[0]=ans[0]; forbid.setdefault(ans[0],set()); posfam[0]={FAM[ans[0]]}
        if mode=='random': g=rng.sample(ALL,n)
        else:
            g=None; best=-1
            noise=0.5 if mode=='smart' else 3.0
            for _ in range(80):
                slots=[None]*n; used=set()
                for i,s in green.items(): slots[i]=s; used.add(s)
                ys=[y for y in forbid if y not in used]; rng.shuffle(ys); ok=True
                for y in ys:
                    opts=[i for i in range(n) if slots[i] is None and i not in forbid[y] and y not in notat[i] and FAM[y] in posfam[i]]
                    if not opts: ok=False; break
                    slots[rng.choice(opts)]=y; used.add(y)
                if not ok: continue
                rem=Counter(fc) if fc else None
                if rem:
                    for s in used: rem[FAM[s]]-=1
                sc=1.0
                order=[i for i in range(n) if slots[i] is None]; rng.shuffle(order)
                for i in order:
                    opts=[s for s in ALL if s not in used and s not in forbid and s not in excl and s not in notat[i] and FAM[s] in posfam[i] and (rem is None or rem[FAM[s]]>0)]
                    if not opts: opts=[s for s in ALL if s not in used]; sc*=0.01
                    opts.sort(key=lambda s: w[s]*(1+noise*(rng.random()-.5)), reverse=True)
                    s=opts[0]; slots[i]=s; used.add(s); sc*=w[s]
                    if rem is not None: rem[FAM[s]]-=1
                if sc>best: best=sc; g=slots
            if g is None: g=rng.sample(ALL,n)
        fb=feedback(g,ans); hist.append((g,fb))
        if all(c=='G' for c,_ in fb): return t,hist
        for i,(s,(c,h)) in enumerate(zip(g,fb)):
            if c=='G': green[i]=s; posfam[i]={FAM[s]}; forbid.setdefault(s,set())
            else:
                notat[i].add(s)
                if c=='Y': forbid.setdefault(s,set()).add(i)
                else: excl.add(s)
                if h: posfam[i]&={FAM[s]}
                else: posfam[i].discard(FAM[s])
    return None,hist
def run(mode,dishes,reps,**kw):
    rng=random.Random(5); res=[]; late=0; fails=Counter(); found_at=[]
    for d in dishes:
        for _ in range(reps):
            t,h=solve(d,mode,rng,**kw); res.append(t)
            if not t: fails[d['id']]+=1
            first=[i for i,(g,fb) in enumerate(h) if all(c!='X' for c,_ in fb)]
            if t and first and first[0]+1<t and t>=5: late+=1
    wins=[t for t in res if t]
    print(mode,kw,'win %.3f'%(len(wins)/len(res)),'avg %.2f'%(sum(wins)/max(1,len(wins))),'late %.3f'%(late/len(res)),Counter(res).most_common(), fails.most_common(4))
import sys
for kw in [dict(counts=True,firstAfter=4),dict(counts=True,firstAfter=3),dict(counts=True,firstAfter=None)]:
    run('smart',DISHES,6,**kw); run('family',DISHES,6,**kw)
