# Um calabouco so. Vem por ultimo e manda nos outros: a mesma pedra na fase inteira, sem pilar nem parede
# trocando no meio da sala, e o cenario apagado. Cor viva fica para quem importa:
# dourado = da para usar, vermelho = machuca, roxo = runa que barra portal (contornos em block_render.gd).
PEDRA=dict(reb='PWZ',pedras=('WZP','WZP','ZwW'),junta='P',tijolo=('M','Z'))
for _t in TEMAS: TEMAS[_t]=PEDRA
for _t in SOMBRA: SOMBRA[_t]=(.60,.60,.80)
_parede=parede_velha
def parede_velha(x0,x1,tema,seed,y0=24,y1=152,quanto=.35): _parede(x0,x1,tema,seed,y0,186 if y1==152 else y1,.45)
def lambri(*a): pass
def viga_velha(*a): pass
def arco_velho(*a): pass
def pilar_velho(*a): pass
# menos coisa: nada de porta falsa (parece saida), pouca coisa na parede, nada solto no chao que pareca item. Fogo de lareira confunde com o que queima
ENCHE=()
for _l in GRANDES: GRANDES[_l]=tuple(dict.fromkeys([n for n in GRANDES[_l] if n not in('lareira','porta','botica')]+['banco_g','lenha_g','armas_g','ruina']))
CHAO_M=[]
for _l in LUGAR.values(): _l['g']=[]; _l['m']=[]; _l['p']=['janela','corrente','papeis','gaiola','corrente']
# recuo: a coisa de fundo guarda a forma e perde a forca. Troca cada cor pela vizinha apagada da paleta
FICA=set('PWZwXxDKuUvi'); CALMAS='PWZwMD'   # so pedra fria: vermelho e do perigo, dourado e do que se usa
def _recua(c):
    r=np.array(RGB[c],float); l=r@[.3,.55,.15]; alvo=(r*.3+l*np.array([.96,.94,1.12])*.7)*.72
    return min(CALMAS,key=lambda k:float((((np.array(RGB[k],float)-alvo)*[1,1.2,.9])**2).sum()))
RECUO={c:(c if c in FICA else _recua(c)) for c in RGB}
_fecha=fecha_kit
def fecha_kit(buracos):
    for y in range(24,238):
        for x in range(W):
            if sala_m[y,x]: g[y][x]=RECUO.get(g[y][x],g[y][x])
    _fecha(buracos)
SALAS['2.6']=lambda:automatica('2.6')
