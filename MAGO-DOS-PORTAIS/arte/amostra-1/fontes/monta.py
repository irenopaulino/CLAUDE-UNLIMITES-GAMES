# linhas "y x:letras x:letras" -> txt da skill (so posiciona o que foi escrito a mao)
import sys
def monta(nome,w,h,anc,txt,base=None,dx=0,dy=0):
    g=base or [['.']*w for _ in range(h)]
    for l in txt.strip('\n').split('\n'):
        if not l.strip(): continue
        y,*segs=l.split()
        for s in segs:
            x,t=s.split(':')
            for i,c in enumerate(t):
                if c!='_': g[int(y)+dy][int(x)+dx+i]='.' if c==',' else c
    if nome: open(nome+'.txt','w').write('@ancora %d %d\n'%anc+'\n'.join(''.join(r) for r in g)+'\n')
    return g
