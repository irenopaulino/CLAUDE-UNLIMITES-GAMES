import re,sys,os
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'))
def exp(t):
    o=''
    for m in re.finditer(r'(.)\*(\d+),?|(.)',t):
        if m.group(1): o+=m.group(1)*int(m.group(2))
        elif m.group(3)!=',': o+=m.group(3)
    return o
for n in sys.argv[1:]:
    G={}
    for l in open(f'pecas/{n}.src'):
        a,*q=l.split(); r=a.split('-'); r=range(int(r[0]),int(r[-1])+1)
        for y in r:
            for z in q:
                c,t=z.split(':',1)
                for i,ch in enumerate(exp(t)):
                    G[y,int(c)+i]=ch
    G={k:v for k,v in G.items() if v!='.'}
    w=max(x for _,x in G)+1; H=max(y for y,_ in G)+1
    open(f'pecas/{n}.txt','w').write(f'@ancora {w//2} {H-1}\n'+'\n'.join(''.join(G.get((y,x),'.') for x in range(w)) for y in range(H))+'\n'); print(n,w,H)
