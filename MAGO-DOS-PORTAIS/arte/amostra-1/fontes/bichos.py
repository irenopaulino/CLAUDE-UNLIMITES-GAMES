import sys; sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__)))
from monta import monta
g=monta(None,54,40,None,'''
23 14:BBBNkkBDDDDBllmNBB
24 12:BBDDBNkklBDDBlllmNEEBB
25 11:BDEEEBNkkllBBlllmmBEEEEB
26 11:BDEEDBNkkllllllllmNBEEEEB
27 10:BDEEDBNkkkllllllllmNBBEEEBB
28 10:BDEEB.GggggggghhhhhhG.BBEEEB
29 9:BDEEEB.GGGggghhhhhGGG...BEFFB
30 9:BDEFFB.NkkkNklllNllmN...BBBB
31 10:BBBB..NkkkNklllNlllmN
32 15:NNNNNNNNNNNNNNN
33 16:BDDDB...BDEEB
34 16:BDDEB...BEEFB
35 15:n4445nn.n11223nn
36 14:n445566n.n1122233n
37 14:nnnnnnnn.nnnnnnnnn
14 43:KK
15 42:KMHK
16 41:KMHHK
17 41:KMHHK
18 40:KTMHK
19 40:KTMHK
20 39:KTMHK
21 39:KTMHK
22 39:KTMK
23 38:KTMHK
24 38:KTMK
25 34:GgghhhhG
26 35:GGGGGG
27 35:BFFFB
28 35:BEFFB
29 35:NklN
30 36:NN
''')
monta('goblin',54,40,(23,38),'''
2 19:BBBBBBBB
3 17:BBEEEEFFFFBB
4 15:BBEEEEEFFFFFFFB
5 14:BjEEEEEEFFFFFFFFB
6 13:BjDEEEEEEEFFFFFFFFB
7 1:BBB 13:BjDEEEEEEEFFFFFFFFB 37:BBB
8 1:BjEBBBB 12:BjDEEEEEEEEEFFFFFFFFB 35:BBFFB
9 2:BjEEEEBBB 12:BjDEEEEEEEEEEFFFFFFFB 33:BBFFFB
10 2:BBDEEEEEEBDDEEEEDDDDEEEEFDDDFFFBFFFeFB
11 3:BBDsssEEEDDDEEEEhhoEEEEFhoFFFBFFeesFB
12 5:BBDsssDEDDEEEEEhhoEEEFFhoFFFFEssFB
13 7:BBDDsDDDDEEEEEEDFFuuFFDFFFFFFDDBB
14 9:BBBBBDDEEEEEEDFFuuuFFFDFBBBBB
15 13:BjDEEEEEEDFFFuuFFFDB
16 13:BjDDEEEEEEDDEFFFDDFB
17 14:BjDDEEEEEEEDDDDEFB
18 14:BDDDEEDyEEEEEEEyDB
19 15:BDDDDDDyDDDDDDDyB
20 16:BBDDDEEEEEEEEEEB
21 18:BBBDDDEEEEBBB
22 21:BBBBBBBB
''',g,3,1)
monta('morcego',56,28,(27,14),'''
2 4:CC 20:CC 33:CC
3 3:CUvCC 20:CvC 32:CwC
4 3:CUvvvCC 20:CvvC 31:CwwC
5 2:CUUCvvvvCCC 20:CUsvCCCCCCCvewC
6 2:CUUCvvvvvvvCCC 19:CUUsvvvwwwwwewwC
7 1:CUUUCvvvvvvvvvvCCCUUvvvvvwwwwwwwwwC
8 1:CUUUCvvvvvvvCvvvvCUvvvvvvvvwwwwwwwC
9 1:CUUUCvvvvvvCvvvvCUUvvvvvvvvwwwwwwwC
10 1:CUUCvvvvvvCvvvvvCUUvvUUUvvvwUUUwwwC
11 1:CUUCUvvvvvCvvvvvCUUvvhhovvvwhhowwwC
12 1:CUCUUUvvvCvvvvvvCUUvvhhovsswhhowwwC
13 1:CUCUUUUvvCvvvvvvCUUUvvvvvvsvvwwwwwC
14 1:CCUUCCUUvCUvvvvvvCUUvvvUUUUUUvwwwC
15 1:CCCC..CCUCUUvvvvvCUUvvvyUvvvwywwwC
16 1:CC......CCUUUCCvvCCUUvvyvvvwwywwC
17 9:CUUCC..CCCCUUvvvvvvvwwC
18 9:CUC........CUUUvvvvvwC
19 9:CC..........CCUUvvwwCC
20 23:CCCCCCCC
21 23:CsC..CsC
22 24:C....C
2 47:CC
3 45:CCwwC
4 43:CCwwwwC
5 40:CCCwwwvCvC
6 37:CCCwwwwwwCvvC
7 36:CwwwwwwwwwwvvC
8 36:wwwwCwwwwwwCvvC
9 36:wwwwwCwwwwwCvvC
10 36:wwwwwCwwwwwvCvC
11 36:wwwwwwCwwwwvCvC
12 36:wwwwwwCwwwvvvCvC
13 36:vwwwwwCwwvvvvCvC
14 35:vwwwwwvCwvvCCvvCC
15 35:vwwwwvvCvCC..CCCC
16 34:Cwwvvvv,,,,,,,,
16 35:vwCCvvvCC
17 37:C..CCvvC
18 42:CvC
19 43:CC
7 50:C
''')
g=monta(None,58,52,None,'''
1 17:OOOOO
2 13:OOOXXZZZOKKKKK
3 10:OOXXXXXXXOOTMMMHHHKK
4 8:OXXXXXXXOOKTTMMMMMHHHHK
5 7:OXXXXXXOO.KTTTMMMMMMHHHHHK
6 6:OXXXXOO..KTTTTMMMMMMMHHHHHK
7 6:OXXXO....KTTTTMMMMMMMHHHHHK
8 6:OXXO....KTTTTTMMMMMMMMHHHHHK
9 6:OXO....KKKKKKKKKKKKKKKKKKKKKK
10 7:O......KTTTMMMMMMMMMMMHHHHHHK
11 14:KKKKKKKKKKKKKKKKKKKKK
12 15:WxxzzzzzzzyyyyyyyyyW
13 15:WxxzWWWWzzyyyWWWyyyW
14 15:WxzWooooWzyyWoooWyyW
15 15:WxzWoohoWzyyWohoWyyW
16 15:WxzWooooWzyyWoooWyyW
17 15:WxxzWWWWzzxxyWWWyyyW
18 16:WxxzzzzzzWWyyyyyyyW
19 17:WWxxzzzzzzyyyyyyWW
20 19:WxxyyyyyyyyyyyW
21 19:WxWyyWyyWyyWyyW
22 19:WxxxzzzzyyyyyyW
23 20:WWxxzzzzyyyWW
24 22:WWWWWWWWW
''')
monta('caveira',58,52,(24,50),'''
25 19:OOOOOOOOOOOO
26 17:OOXXXXXXXZZZZZOOWWWW
27 16:OXXXXXXXXXXZZZZZOzzyWWW
28 16:OXXXXXXXXXXXZZZZOWWWzzyWW
29 16:OXXXXXXXXXXXZZZZO...WWzyyW
30 16:OXXXXXXXXXXXXZZZO
31 16:OXXXXXXXXXXXXZZZO
32 16:OXXXXXXXXXXXXXZZO
33 15:GggggggggggghhhhhhG
34 15:GGGGGGGGGGGGGGGGGGG
35 15:OXXXXXXXXXXXXXZZZZO
36 14:OXXXXXXXXXXXXXXZZZZO
37 14:OXXXXXOXXXXXOXXXZZZZO
38 14:OXXXXXOXXXXXOXXXZZZZO
39 14:OXXXXOXXXXXXOXXXXZZZZO
40 13:GgggggggggggghhhhhhhhhhG
41 13:GGGGGGGGGGGGGGGGGGGGGGGG
42 19:WxzW....WzyW
43 19:WxxW....WzyW
44 18:WxxzW...WzyyW
45 17:n4456n..n11223n
46 17:n44556n.n111223n
47 16:n444556nn1112233n
48 16:nnnnnnnnnnnnnnnnn
27 12:KKKKKK
28 10:KKTMMMHHKK
29 9:KTMMNNNNMHHK
30 8:KTMNklllmmNMHK
31 7:KTMNklllllmmNMHK
32 7:KTNkkllGGllmmNHK
33 6:KTMNkkGgghGllmNMHK
34 6:KTMNkkGghyhGlmNMHK
35 6:KTMNkkGgghhGlmNMHK
36 6:KTTNkkkGgghGllNMMK
37 7:KTTNkkllGGlllNMMK
38 7:KTTNNkkkllllNNMMK
39 8:KTTTNNkkkllNNMMK
40 9:KKTTTNNNNNTMMKK
41 11:KKTTTTTTTMKK
42 13:KKKKKKKKK
6 42:KK
7 41:KMHK
8 41:KMHK
9 40:KTMHHK
10 40:KTMHHK
11 40:KTMHHK
12 40:KTMHHK
13 40:KTMHHK
14 40:KTMHHK
15 40:KTMHHK
16 40:KTMHHK
17 40:KTMHHK
18 40:KTMHHK
19 40:KTMHHK
20 40:KTMHHK
21 40:KTMHHK
22 40:KTMHHK
23 40:KTMHHK
24 40:KTMHHK
25 37:GgggghhhhhhG
26 37:GGGGGGGGGGGG
27 40:WzzyW
28 39:WxzzyyW
29 39:WxzyyyW
30 40:WWWWW
31 41:NkN
32 41:NlN
33 40:GghG
34 41:GG
''',g)
# aranha: patas atras, corpo, cabeca, patas da frente
def linha(g,pts,cor,larg=2):
    for (x0,y0),(x1,y1) in zip(pts,pts[1:]):
        n=max(abs(x1-x0),abs(y1-y0))
        for i in range(n+1):
            x=round(x0+(x1-x0)*i/n); y=round(y0+(y1-y0)*i/n)
            for k in range(larg): g[y][x+(k if abs(y1-y0)>=abs(x1-x0) else 0)][:] if False else None
            for k in range(larg):
                if abs(y1-y0)>=abs(x1-x0): cor_=cor[k%len(cor)]; g[y][x+k]=cor_
                else: g[y+k][x]=cor[::-1][k%len(cor)]
def contorna(g,c):
    h,w=len(g),len(g[0]); m=[r[:] for r in g]
    for y in range(h):
        for x in range(w):
            if m[y][x]=='.' and any(0<=y+b<h and 0<=x+a<w and m[y+b][x+a] not in '.'+c for a,b in((1,0),(-1,0),(0,1),(0,-1))): g[y][x]=c
W,H=64,36
g=[['.']*W for _ in range(H)]
for p in [[(28,20),(8,12),(4,24),(3,33)],[(42,22),(47,18),(49,33)],[(46,22),(57,13),(61,24),(61,33)]]: linha(g,p,'77')
contorna(g,'0')
g=monta(None,W,H,None,'''
2 13:00000000
3 10:000777888000
4 8:0077778888899900
5 7:077777888888999990
6 6:07777788888889999990
7 5:0777777888888899999990
8 5:0777777888888889999990
9 4:077777778888888889999990
10 4:0777777788888888889999990
11 4:0777777778888888888999990
12 4:07777777888ZZ888888999980
13 4:0777777788ZZZZ88888999980
14 4:07777777888ZZ888888899880
15 5:077777788ZZZZ8888888880
16 5:0777777788ZZ88888888880
17 6:07777777788888888888880
18 6:07777777777888888888870
19 7:077777777777788888770
20 8:0077777777777777700
21 10:000000000000000
''',g,6,2)
g=monta(None,W,H,None,'''
0 6:0000000
1 4:00888999900
2 2:008888899999900
3 1:07788888999999990
4 0:0778888888999999990
5 0:0777888888889999990
6 0:077788hho8888hho990
7 0:077788hho8888hho990
8 0:0777888888888899990
9 0:077778hh88888hh8990
10 1:07777888888888890
11 2:077777888888880
12 3:0077788888800
13 5:00y77777y0
14 6:0y0000y0
15 6:00....00
''',g,33,12)
f=[['.']*W for _ in range(H)]
for p in [[(35,25),(21,22),(16,29),(15,33)],[(38,26),(31,26),(28,33)],[(48,25),(54,23),(56,33)]]: linha(f,p,'788',3) if False else linha(f,p,'78')
contorna(f,'0')
for y in range(H):
    for x in range(W):
        if f[y][x]!='.': g[y][x]=f[y][x]
monta('aranha',W,H,(33,34),'0 0:.',g)

# contorno mais claro onde bate a luz (frente e topo), como no mago
def aclara(nome,troca,luz):
    L=open(nome+'.txt').read().split('\n'); cab=L[0]; g=[list(l) for l in L[1:] if l]; h=len(g);w=len(g[0]); m=[r[:] for r in g]
    at=lambda x,y: m[y][x] if 0<=x<w and 0<=y<h else '.'
    for y in range(h):
        for x in range(w):
            if m[y][x] in troca and ((at(x+1,y)=='.' and at(x-1,y) in luz) or (at(x,y-1)=='.' and at(x,y+1) in luz)): g[y][x]=troca[m[y][x]]
    open(nome+'.txt','w').write(cab+'\n'+'\n'.join(map(''.join,g))+'\n')
aclara('goblin',{'B':'f','K':'p'},'FfuH'); aclara('caveira',{'K':'p','O':'Y'},'HZ'); aclara('morcego',{'C':'!'},'w'); aclara('aranha',{'0':'?'},'98')
