#!/usr/bin/env python3
"""The compiler's fidelity estimate (--atom-fidelity, docs/QUANTUM_MACHINE.md) against a simulation with noise.

    python3 compiler/mlir/utils/noise_check.py path/to/nova-compile scratch-folder machine.json

Each circuit is compiled to timed hardware instructions, which are run here twice: without noise, and 3,000 times with
errors drawn at the machine file's own rates. A gate, a cz or a moved atom fails with probability 1 - f, and then a random
Pauli hits its atoms; every atom dephases at rate 1/T2. The simulated fidelity is the mean overlap with the state without
noise. Readout errors are left out on both sides. Needs NumPy.
"""
import json
import math
import os
import re
import subprocess
import sys

import numpy as np
NC,W,M=sys.argv[1:4]
rng=np.random.default_rng(1)
NUM=r'-?\d+(?:\.\d+)?(?:[eE][-+]?\d+)?'
def machine(name,**fid):
    m=json.load(open(M)) if name!='one zone' else {"name":"one-zone"}
    m.setdefault('fidelity',{}); base={"one_qubit":0.9995,"cz":0.995,"move":0.999,"measure":0.99,"t2_s":1.0}; base.update(m['fidelity']); base.update(fid); m['fidelity']=base
    p=os.path.join(W,'m.json'); json.dump(m,open(p,'w')); return p,base
def compile_(qasm,mp):
    q=os.path.join(W,'c.qasm'); open(q,'w',newline='\n').write(qasm)
    r=subprocess.run([NC,q,'--hardware','--qnova-stats','--emit=mlir','--machine='+mp],capture_output=True,text=True)
    if r.returncode: raise SystemExit(r.stderr)
    return r.stdout, float(re.search(r'atom-fidelity @main: ([\d.]+)',r.stderr).group(1))
def parse(t):
    P=[];at={}
    for l in t.splitlines():
        l=l.strip()
        o=re.match(r'(?:%\S+ = )?atom\.(\w+)',l)
        if not o: continue
        k=o.group(1); br=[[int(x) for x in b.split(',')] for b in re.findall(r'\[([^\]]*)\]',l)]
        st=re.search(r' at (\d+) for (\d+)',l); s,d=(int(st.group(1)),int(st.group(2))) if st else (0,0)
        th=re.search(r'theta ('+NUM+')',l); ph=re.search(r'phi ('+NUM+')',l)
        P.append((k,br,s,d,float(th.group(1)) if th else 0,float(ph.group(1)) if ph else 0))
    return P
def pairs(v): return [tuple(v[i:i+2]) for i in range(0,len(v),2)]
class Sim:
    def __init__(s,n,T): s.n=n; s.p=np.zeros((T,)+(2,)*n,complex); s.p[(slice(None),)+(0,)*n]=1; s.T=T
    def one(s,q,u): s.p=np.moveaxis(np.tensordot(s.p,u,axes=([q+1],[1])),-1,q+1)
    def cz(s,a,b):
        i=[slice(None)]*(s.n+1); i[a+1]=1; i[b+1]=1; s.p[tuple(i)]*=-1
    def paulis(s,q,which):   # which: 0 none, 1 X, 2 Y, 3 Z, one a trajectory
        for k in (1,2):
            w=np.nonzero((which==1)|(which==2))[0] if k==1 else np.nonzero((which==2)|(which==3))[0]
            if len(w)==0: continue
            x=s.p[w]
            if k==1: x=np.flip(x,axis=q+1).copy()
            else:
                i=[slice(None)]*(s.n+1); i[q+1]=1; x[tuple(i)]*=-1
            s.p[w]=x
def r(t,p): c,s=math.cos(t/2),math.sin(t/2); return np.array([[c,-1j*np.exp(-1j*p)*s],[-1j*np.exp(1j*p)*s,c]])
def rz(t): return np.diag([np.exp(-.5j*t),np.exp(.5j*t)])
def run(P,f,T,noise):
    n=sum(k=='load' for k,*_ in P); S=Sim(n,T); site={}; now=0; c=dict(one=0,cz=0,move=0,n=n)
    def hit(q,p):
        if noise: S.paulis(q,np.where(rng.random(T)<p,rng.integers(1,4,T),0))
    def wait(t):
        nonlocal now
        if t>now and noise:
            for q in range(n): S.paulis(q,np.where(rng.random(T)<(1-math.exp(-(t-now)*1e-9/f['t2_s']))/2,3,0))
        now=max(now,t)
    order=sorted([x for x in P if x[0]!='load'],key=lambda x:x[2])
    for i,x in enumerate([x for x in P if x[0]=='load']): site[tuple(x[1][0])]=i
    moves=[]
    for k,br,s,d,th,ph in order:
        if k in('measure','readout'): continue
        wait(s)
        if k in('raman','shift'):
            for at in pairs(br[0]): q=site[at]; S.one(q,r(th,ph) if k=='raman' else rz(th)); hit(q,1-f['one_qubit']); c['one']+=1
        elif k=='rydberg':
            for b in br:
                for i in range(0,len(b),4):
                    a,e=site[tuple(b[i:i+2])],site[tuple(b[i+2:i+4])]; S.cz(a,e); c['cz']+=1
                    if noise:
                        z=np.where(rng.random(T)<1-f['cz'],rng.integers(1,16,T),0); S.paulis(a,z//4); S.paulis(e,z%4)
        elif k in('move','sweep'):
            fr,to=pairs(br[0]),pairs(br[1]); ids=[site.pop(a) for a in fr]
            for q,b in zip(ids,to): assert b not in site,(b,'collision'); site[b]=q; hit(q,1-f['move']); c['move']+=1
        else: raise Exception(k)
        c['end']=max(c.get('end',0),s+d)
    wait(c['end']); return S,c
def qasm(n,g): return 'OPENQASM 3.0;\ninclude "stdgates.inc";\nqubit[%d] q;\n'%n+''.join(x+';\n' for x in g)
def ghz(n): return n,['h q[0]']+['cx q[%d], q[%d]'%(i,i+1) for i in range(n-1)]
def qft(n):
    g=['x q[0]','h q[1]']
    for i in range(n):
        g.append('h q[%d]'%i); g+=['cp(%.12f) q[%d], q[%d]'%(math.pi/2**(j-i),j,i) for j in range(i+1,n)]
    return n,g
def rand(n,m,seed):
    z=np.random.default_rng(seed); g=[]
    for _ in range(m):
        a,b=z.choice(n,2,replace=False); g+=['ry(%.6f) q[%d]'%(z.uniform(0,3),a),'cx q[%d], q[%d]'%(a,b)]
    return n,g
def ansatz(n,L):
    z=np.random.default_rng(5); g=[]
    for _ in range(L): g+=['ry(%.6f) q[%d]'%(z.uniform(0,3),i) for i in range(n)]+['cz q[%d], q[%d]'%(i,i+1) for i in range(n-1)]
    return n,g
C={'GHZ 4':ghz(4),'GHZ 8':ghz(8),'QFT 5':qft(5),'QFT 7':qft(7),'random 6, 15 cx':rand(6,15,1),'random 8, 30 cx':rand(8,30,2),'ansatz 6, 3 layers':ansatz(6,3)}
if __name__=='__main__':
    T=3000; rows=[]
    print('%-19s %-9s %-13s %4s %3s %5s  %7s  %8s %8s  %7s'%('circuit','machine','errors','1q','cz','moves','printed','no-error','measured','+-'))
    for mname in('zoned','one zone'):
        for en,e in(('as given',{}),('cz 0.98',{'cz':.98}),('move 0.99',{'move':.99})):
            for cn,(n,g) in C.items():
                mp,f=machine(mname,**e); t,est=compile_(qasm(n,g),mp); P=parse(t)
                I,c=run(P,f,1,False); S,_=run(P,f,T,True)
                ov=np.abs(np.tensordot(S.p.reshape(T,-1),I.p.reshape(-1).conj(),axes=1))**2
                q=f['one_qubit']**c['one']*f['cz']**c['cz']*f['move']**c['move']*math.exp(-c['n']*c['end']*1e-9/f['t2_s'])
                rows.append((cn,mname,en,est,q,ov.mean(),ov.std()/T**.5,c)); print('%-19s %-9s %-13s %4d %3d %5d  %7.4f  %8.4f %8.4f  %7.4f'%(cn,mname,en,c['one'],c['cz'],c['move'],est,q,ov.mean(),ov.std()/T**.5),flush=True)
    a=np.array([[x[4],x[5]] for x in rows]); rk=lambda v:np.argsort(np.argsort(v))
    print('cases',len(rows),'measured below no-error estimate by >3 sigma:',sum(x[5]<x[4]-3*x[6] for x in rows),'above:',sum(x[5]>x[4]+3*x[6] for x in rows))
    print('largest gap %.4f, rank correlation %.4f'%(max(x[5]-x[4] for x in rows),np.corrcoef(rk(a[:,0]),rk(a[:,1]))[0,1]))
    sys.exit(any(x[5]<x[4]-4*x[6] for x in rows))  # a lower bound: nothing may come out clearly below it
