"""Gera toda a arte do jogo (PNG). Rode: python3 gerar_arte.py
Para mudar um personagem, altere os parametros de pessoa()."""
from PIL import Image, ImageDraw
import os, random
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','arte')
INK=(38,30,48,255)
def novo(w,h):
    im=Image.new('RGBA',(w,h),(0,0,0,0)); return im,ImageDraw.Draw(im)
def r(d,x,y,w,h,c): d.rectangle((x,y,x+w-1,y+h-1),fill=c)
def contorno(im):
    o=im.copy();s=im.load();p=o.load();W,H=im.size
    for y in range(H):
        for x in range(W):
            if s[x,y][3]==0 and any(0<=x+a<W and 0<=y+b<H and s[x+a,y+b][3]>0 for a,b in((1,0),(-1,0),(0,1),(0,-1))): p[x,y]=INK
    return o
def folha(nome,fs):
    w,h=fs[0].size; im=Image.new('RGBA',(w*len(fs),h),(0,0,0,0))
    for i,f in enumerate(fs): im.paste(f,(i*w,0))
    im.save(f'{OUT}/{nome}.png')
def salva(nome,im): im.save(f'{OUT}/{nome}.png')
def esc(c,k=.78): return tuple(int(v*k) for v in c[:3])+(255,)

# ---- pessoas: 24x32, olhando para a direita
def pessoa(pose,pele=(240,190,150),cabelo=(84,52,38),camisa=(244,244,250),gravata=(42,120,190),calca=(52,62,104),oculos=False,barba=False,longo=False,caneca=False,fone=False,grito=False,gole=False):
    im,d=novo(24,32); sap=(70,44,40)
    dy={'idle2':1,'run2':-1,'run4':-1}.get(pose,0)
    # pernas: (x,y,altura) para cada perna
    P={'run1':((6,23,5,-2),(14,23,6,2)),'run2':((9,23,7,0),(12,23,4,0)),'run3':((8,23,6,2),(12,23,5,-2)),'run4':((9,23,4,0),(12,23,7,0)),
       'pulo':((7,22,5,-1),(13,21,5,2)),'queda':((7,23,6,-1),(13,23,6,1)),'dano':((7,23,6,-2),(14,23,6,2))}.get(pose,((8,23,7,0),(13,23,7,0)))
    if pose=='sentado':
        r(d,8,21,10,4,calca); r(d,15,24,4,5,calca); r(d,15,29,5,2,sap); P=()
    for i,(x,y,h,dx) in enumerate(P):
        c=esc(calca) if i==0 else calca
        r(d,x,y,4,h-2,c); r(d,x+dx//2,y+h-2,4,2,c); r(d,x+dx//2,y+h,5,2,sap)
    y=dy
    if longo: r(d,5,6+y,4,11,cabelo)
    # braco de tras
    if pose in('pulo','dano'): r(d,4,11+y,3,5,esc(camisa)); r(d,4,9+y,3,2,pele)
    elif pose in('run1','run4'): r(d,16,16+y,3,3,esc(camisa)); r(d,18,17+y,3,2,pele)
    # tronco
    r(d,7,14+y,10,9,camisa); r(d,7,14+y,2,9,esc(camisa,.86)); r(d,7,22+y,10,1,INK)
    if gravata: r(d,13,14+y,2,2,esc(gravata)); r(d,13,16+y,2,4,gravata); r(d,13,20+y,1,1,gravata)
    r(d,9,18+y,3,3,(250,205,70)); 
    # cabeca
    r(d,6,4+y,12,9,pele); r(d,7,13+y,9,1,esc(pele,.88)); r(d,18,8+y,1,3,pele)
    r(d,6,2+y,11,3,cabelo); r(d,8,1+y,9,1,cabelo); r(d,5,3+y,3,6,cabelo); r(d,14,4+y,4,1,cabelo); r(d,16,2+y,2,2,cabelo)
    r(d,10,2+y,4,1,tuple(min(255,int(v*1.35)) for v in cabelo[:3]))
    r(d,8,8+y,2,3,esc(pele,.86))
    if barba: r(d,9,11+y,9,3,cabelo); r(d,13,11+y,4,1,(170,80,80))
    if pose=='dano' and not grito:
        for x in(11,15): r(d,x,8+y,3,1,INK); r(d,x+1,7+y,1,3,INK)
        r(d,13,11+y,3,2,(130,40,50))
    else:
        r(d,12,7+y,2,3,INK); r(d,16,7+y,1,3,INK)
        if grito: r(d,12,10+y,5,4,(130,30,50)); r(d,13,12+y,3,1,(240,120,130)); r(d,11,5+y,3,1,INK); r(d,15,5+y,3,1,INK)
        elif not barba: r(d,13,11+y,4,1,(170,80,80))
    if oculos:
        for x in(11,15): d.rectangle((x,6+y,x+3,10+y),outline=(30,30,40,255))
        r(d,8,7+y,3,1,(30,30,40))
    if fone:
        r(d,7,0+y,9,1,(40,40,54)); r(d,6,1+y,2,5,(40,40,54)); r(d,7,6+y,4,5,(40,40,54)); r(d,8,7+y,2,3,(90,220,190))
        r(d,10,11+y,3,1,(40,40,54)); r(d,12,12+y,3,1,(40,40,54))
    # braco da frente
    if pose in('pulo','dano'): r(d,16,11+y,3,5,camisa); r(d,17,9+y,3,3,pele)
    elif pose in('run1','run4'): r(d,6,16+y,3,4,camisa); r(d,4,19+y,3,2,pele)
    elif pose in('run2','run3'): r(d,10,16+y,4,3,camisa); r(d,14,17+y,3,2,pele)
    else: r(d,7,16+y,3,5,esc(camisa,.92)); r(d,7,21+y,3,2,pele)
    if gole: r(d,18,10+y,4,4,(240,240,245)); r(d,16,13+y,3,3,pele)
    elif caneca: r(d,17,17+y,4,4,(220,70,70)); r(d,15,18+y,3,2,pele)
    return contorno(im)
poses=['idle','idle2','run1','run2','run3','run4','pulo','queda','dano']
folha('jogador',[pessoa(p,camisa=(58,64,84),gravata=None,calca=(70,104,160),oculos=False,fone=True) for p in poses])
folha('colega1',[pessoa(p,pele=(150,98,70),cabelo=(35,28,34),camisa=(232,150,60),gravata=None,calca=(80,70,66),barba=True,caneca=True) for p in('idle','idle2')])
folha('colega2',[pessoa(p,pele=(248,208,176),cabelo=(190,86,48),camisa=(90,176,140),gravata=None,calca=(60,54,80),oculos=True,longo=True,caneca=True) for p in('idle','idle2')])
folha('rh',[pessoa(p,pele=(190,130,96),cabelo=(56,34,40),camisa=(150,96,190),gravata=None,calca=(60,56,80),longo=True,caneca=True) for p in('idle','idle2')])
folha('financeiro',[pessoa(p,pele=(244,200,164),cabelo=(140,96,50),camisa=(120,190,140),gravata=(40,110,70),calca=(70,66,60),barba=True) for p in('idle','idle2')])
folha('contador',[pessoa(p,pele=(236,190,150),cabelo=(70,60,64),camisa=(240,232,206),gravata=(150,60,50),calca=(90,74,60),oculos=True) for p in('idle','idle2')])
folha('chefe',[pessoa(p,pele=(236,184,150),cabelo=(176,176,186),camisa=(60,60,76),gravata=(200,50,60),calca=(48,48,62),oculos=True) for p in('idle','idle2')])

L=dict(pele=(250,212,182),cabelo=(250,208,84),camisa=(226,70,130),gravata=None,calca=(56,50,74),longo=True)
folha('loira',[pessoa('idle',**L),pessoa('dano',grito=True,**L)]+[pessoa(p,grito=True,**L) for p in('run1','run2','run3','run4')])

def freira(f):
    im,d=novo(24,32); H=(44,46,72); H2=(66,70,104); W=(250,250,255); P=(240,194,160)
    b=1 if f==1 else 0
    r(d,6,15,12,14,H); r(d,5,22,14,7,H); r(d,8,15,2,14,H2); r(d,8+b*2,29,4,2,INK); r(d,14-b*2,29,4,2,INK)
    r(d,6,3,12,12,H); r(d,7,2,10,1,H); r(d,5,6,3,14,H); r(d,6,4,2,14,H2)           # veu
    r(d,9,4,9,3,W); r(d,8,6,2,8,W); r(d,9,13,9,3,W); r(d,10,6,8,7,P); r(d,18,8,1,2,P)  # touca e rosto
    r(d,12,8,2,2,INK); r(d,16,8,1,2,INK); r(d,11,10,2,1,(240,150,140)); r(d,14,11,3,1,(170,80,80))
    r(d,13,18,1,5,(240,200,90)); r(d,12,19,3,1,(240,200,90))                       # cruz
    if f==2: r(d,17,14,3,5,H2); r(d,18,10,2,4,P); r(d,17,10,1,2,P)
    else: r(d,14,20,4,2,H2); r(d,17,20,2,2,P)
    return contorno(im)
folha('freira',[freira(0),freira(1),freira(2)])
im,d=novo(18,8); d.ellipse((1,1,16,6),outline=(255,226,110,255),width=2); salva('aureola',im)
im,d=novo(7,7); r(d,3,0,1,7,(255,244,170)); r(d,0,3,7,1,(255,244,170)); r(d,2,2,3,3,(255,255,255)); salva('brilho',im)

MC=dict(camisa=(58,64,84),gravata=None,calca=(70,104,160),fone=True)
folha('sentado',[pessoa('sentado',caneca=True,**MC),pessoa('sentado',gole=True,**MC)])
def recepcao(p):
    im=Image.new('RGBA',(48,44),(0,0,0,0)); m=pessoa(p,pele=(214,156,116),cabelo=(66,38,34),camisa=(52,132,170),gravata=None,calca=(50,50,70),longo=True)
    im.paste(m,(12,2),m); d=ImageDraw.Draw(im)
    r(d,2,24,44,19,(176,122,82)); r(d,1,22,46,4,(224,176,124)); r(d,5,29,38,10,(150,100,68)); r(d,18,31,12,6,(255,206,70)); r(d,34,15,9,7,(50,50,66)); r(d,35,16,7,5,(90,150,230)); r(d,5,19,6,3,(214,60,72))
    return contorno(im)
folha('marcia',[recepcao('idle'),recepcao('idle2'),recepcao('pulo')])
im,d=novo(14,18); r(d,2,3,9,13,(200,80,60)); r(d,3,1,6,3,(150,56,46)); r(d,3,9,7,5,(230,120,80)); r(d,6,10,2,1,(255,220,120)); r(d,11,5,1,9,(120,44,40)); salva('mochila',contorno(im))
im,d=novo(40,56); r(d,2,2,36,54,(108,116,140)); r(d,5,8,30,48,(250,236,200)); r(d,8,12,24,40,(214,200,170)); r(d,5,8,3,48,(178,188,204)); r(d,32,8,3,48,(178,188,204)); r(d,2,2,36,5,(60,64,84)); r(d,11,3,18,3,(255,206,70)); salva('elevador_aberto',contorno(im))
im,d=novo(26,44); r(d,2,2,22,40,(70,60,74)); r(d,4,4,18,10,(120,66,50)); r(d,6,6,8,5,(250,236,200)); r(d,16,6,4,2,(90,230,130)); r(d,16,9,4,2,(240,80,80)); r(d,5,16,16,11,(30,26,36)); r(d,11,16,4,3,(170,170,184)); r(d,10,22,6,5,(240,240,245)); r(d,4,30,18,10,(94,82,98)); salva('cafeteira',contorno(im))
im,d=novo(36,22); r(d,2,2,32,4,(236,196,130)); r(d,2,5,32,1,(180,136,84)); r(d,16,6,4,12,(110,90,90)); r(d,9,18,18,2,(80,66,70)); salva('mesinha',contorno(im))
def puff(c):
    im,d=novo(28,18); d.ellipse((2,3,25,20),fill=c); r(d,2,12,24,5,c); d.ellipse((6,4,18,10),fill=tuple(min(255,int(v*1.25)) for v in c)); return contorno(im)
folha('puff',[puff((236,120,70)),puff((90,170,150))])
im,d=novo(52,66); r(d,2,2,48,63,(90,100,124)); r(d,5,6,20,58,(170,220,240)); r(d,27,6,20,58,(170,220,240)); d.line((8,30,20,10),fill=(230,248,255),width=2); d.line((30,30,42,10),fill=(230,248,255),width=2); r(d,22,32,2,8,INK); r(d,28,32,2,8,INK); salva('porta',contorno(im))

NE=dict(pele=(206,148,108),cabelo=(60,42,40),camisa=(158,160,168),gravata=None,calca=(124,126,136))
def nelci(p):
    im=pessoa(p,**NE); d=ImageDraw.Draw(im); y={'idle2':1}.get(p,0)
    r(d,6,2+y,11,3,(136,138,148)); r(d,5,4+y,13,1,(108,110,120)); r(d,3,5+y,3,4,(60,42,40))   # lenco cinza e coque
    return im
folha('nelci',[nelci(p) for p in('idle','idle2','run1','run3','pulo')])
im,d=novo(32,34); A=(250,204,50); A2=(214,160,30)
r(d,22,2,2,20,(170,120,80)); r(d,19,1,8,4,(110,170,220))                               # esfregao
r(d,5,8,16,17,(70,74,90)); r(d,4,6,18,4,(96,100,118)); r(d,8,3,5,4,(240,240,245)); r(d,14,4,4,3,(150,200,140))   # saco de lixo cheio
r(d,2,12,2,3,A2); r(d,1,10,3,2,INK); r(d,4,14,22,11,A); r(d,4,14,22,2,(255,230,120)); r(d,4,23,22,2,A2); r(d,12,17,6,4,(255,255,255)); r(d,14,18,2,2,(80,170,110))
r(d,6,26,5,5,INK); r(d,19,26,5,5,INK); r(d,8,28,1,1,(200,200,210)); r(d,21,28,1,1,(200,200,210)); salva('carrinho',contorno(im))
def lixo(k):
    im,d=novo(12,12)
    if k==0: d.ellipse((2,3,9,10),fill=(245,245,250)); d.line((4,5,7,7),fill=(170,170,190))
    elif k==1: r(d,3,3,6,8,(240,240,245)); r(d,3,5,6,3,(220,80,80))
    else: d.arc((1,0,10,10),20,170,fill=(250,210,70),width=3); r(d,1,5,2,2,(120,80,40))
    return contorno(im)
folha('lixo',[lixo(k) for k in range(3)])

# ---- inimigos 24x24
def bug(f):
    im,d=novo(24,24); c=(126,200,84); k=1 if f else -1
    for x in(6,11,16): r(d,x+(k if x!=11 else -k),18,2,4,INK)
    d.ellipse((3,6,20,19),fill=c); d.ellipse((5,7,17,13),fill=(160,226,112)); r(d,11,6,1,8,esc(c,.6))
    for x,y in((7,8),(15,8),(6,13),(16,13)): r(d,x,y,2,2,esc(c,.55))
    r(d,6,2+f,1,4,INK); r(d,5,1+f,2,2,(250,90,90)); r(d,16,2+f,1,4,INK); r(d,16,1+f,2,2,(250,90,90))
    for x in(6,13): r(d,x,11,4,4,(255,255,255)); r(d,x,12,2,3,INK)
    d.line((5,10,9,11),fill=INK); d.line((17,10,13,11),fill=INK)
    return contorno(im)
def boleto(f):
    im,d=novo(24,24); k=f*2
    r(d,7-k//2,19,3,3,(60,60,80)); r(d,14+k//2,19,3,3,(60,60,80))
    r(d,5,2+f,14,17,(250,246,230)); r(d,5,2+f,14,3,(220,80,80))
    r(d,6,12+f,6,1,(170,165,180)); r(d,6,14+f,9,1,(170,165,180))
    for x in(6,8,9,11,13,14,16): r(d,x,16+f,1,2,INK)
    for x in(7,13): r(d,x,7+f,4,4,(255,255,255)); r(d,x,8+f,2,3,INK)
    d.line((6,6+f,10,7+f),fill=INK); d.line((17,6+f,13,7+f),fill=INK)
    return contorno(im)
def leao(f):
    im,d=novo(24,24); J=(196,104,40); C=(246,190,92); k=f*2
    r(d,6-k//2,19,4,3,C); r(d,14+k//2,19,4,3,C); r(d,7,14,10,6,C)
    d.ellipse((3,1,20,17),fill=J); d.ellipse((5,0,18,18),fill=J); r(d,6,4,3,3,C); r(d,15,4,3,3,C)
    d.ellipse((6,4,17,15),fill=C)
    for x in(8,13): r(d,x,7,3,3,(255,255,255)); r(d,x,8,2,2,INK)
    r(d,8,6,3,1,INK); r(d,13,6,3,1,INK); r(d,11,10,2,2,(120,50,40)); r(d,9,12,6,2,(130,30,40)); r(d,9,12,1,1,(255,255,255)); r(d,14,12,1,1,(255,255,255))
    r(d,11,16,2,4,(200,50,60))
    return contorno(im)
def telefone(f):
    im,d=novo(24,24); c=(214,60,72); y=0 if f else 1
    r(d,5,11,14,9,c); r(d,3,17,18,4,esc(c)); 
    r(d,8,12,8,5,(250,240,230)); r(d,9,13,2,3,INK); r(d,13,13,2,3,INK)
    a=-3 if f else 0
    r(d,2,6+a+y,20,3,c); r(d,1,7+a+y,5,4,c); r(d,18,7+a+y,5,4,c); r(d,6,6+a+y,12,1,(245,130,130))
    if f: r(d,8,7,1,4,INK); r(d,15,7,1,4,INK)
    return contorno(im)
def email(f):
    im,d=novo(24,24); w=(200,225,255)
    if f: r(d,1,4,5,5,w); r(d,18,4,5,5,w); r(d,3,8,3,3,w); r(d,18,8,3,3,w)
    else: r(d,1,13,5,5,w); r(d,18,13,5,5,w); r(d,3,11,3,3,w); r(d,18,11,3,3,w)
    r(d,5,6,14,11,(255,214,96)); d.line((5,6,12,12),fill=esc((255,214,96),.6)); d.line((18,6,12,12),fill=esc((255,214,96),.6))
    for x in(7,13): r(d,x,10,3,4,(255,255,255)); r(d,x,11,2,2,INK)
    r(d,16,3,5,5,(225,50,60)); r(d,18,4,1,2,(255,255,255)); r(d,18,7,1,1,(255,255,255))
    return contorno(im)
def impressora(f):
    im,d=novo(24,24); c=(196,200,214)
    r(d,7,2,10,6,(255,255,255)); r(d,8,4,7,1,(150,150,170))
    r(d,2,8,20,12,c); r(d,2,16,20,4,esc(c)); r(d,4,20,3,2,INK); r(d,17,20,3,2,INK)
    r(d,3,13,8,3,(60,20,30) if f else (60,60,80))
    for x in(5,11): r(d,x,9,3,3,(255,255,255)); r(d,x,10,2,2,INK)
    r(d,17,10,3,2,(240,60,60) if f else (250,180,60))
    return contorno(im)
for n,fn in(('bug',bug),('boleto',boleto),('leao',leao),('telefone',telefone),('email',email),('impressora',impressora)): folha(n,[fn(0),fn(1)])
im,d=novo(10,10); d.ellipse((1,1,8,8),fill=(245,245,250,255)); d.line((3,3,6,5),fill=(170,170,190)); d.line((3,6,5,7),fill=(170,170,190)); salva('bolinha',contorno(im))

# ---- itens
def doc(f):
    im,d=novo(16,16); w=[10,6,2][f]; x=8-w//2
    r(d,x,2,w,12,(255,255,255)); r(d,x,2,w,3,(80,190,120))
    if w>4:
        for y in(7,9,11): r(d,x+1,y,w-3,1,(130,140,170))
    return contorno(im)
folha('documento',[doc(0),doc(1),doc(2),doc(1)])
def cafe(f):
    im,d=novo(16,16)
    r(d,3,7,8,7,(240,240,245)); r(d,4,7,6,2,(110,66,40)); r(d,11,8,3,1,(240,240,245)); r(d,13,9,1,2,(240,240,245)); r(d,11,11,3,1,(240,240,245)); r(d,3,11,8,1,(220,70,70))
    im=contorno(im); d=ImageDraw.Draw(im)
    for x in(5,8): r(d,x+f,1,1,2,(255,255,255,220)); r(d,x+1-f,3,1,2,(255,255,255,220))
    return im
folha('cafe',[cafe(0),cafe(1)])
def icone_en(on):
    im,d=novo(12,12); c=(250,90,90) if on else (90,84,104)
    r(d,2,2,3,2,c); r(d,7,2,3,2,c); r(d,1,3,10,3,c); r(d,2,6,8,2,c); r(d,3,8,6,1,c); r(d,5,9,2,1,c)
    if on: r(d,3,3,2,2,(255,200,200))
    return contorno(im)
folha('energia',[icone_en(1),icone_en(0)])
def estrela(on):
    im,d=novo(24,24); import math
    p=[(12+(10 if i%2==0 else 4.6)*math.sin(i*math.pi/5),12.5-(10 if i%2==0 else 4.6)*math.cos(i*math.pi/5)) for i in range(10)]
    d.polygon(p,fill=(255,206,70,255) if on else (90,84,104,255)); return contorno(im)
folha('estrela',[estrela(1),estrela(0)])

# ---- tiles 16x16: 0 piso topo,1 piso fundo,2 arquivo,3 prateleira,4 tachinhas
T=Image.new('RGBA',(80,16),(0,0,0,0)); random.seed(4)
def tile(i,fn):
    im,d=novo(16,16); fn(d); T.paste(im,(i*16,0))
def piso(d):
    r(d,0,0,16,16,(74,84,128)); r(d,0,0,16,1,INK); r(d,0,1,16,4,(104,140,190)); r(d,0,1,16,1,(150,186,224)); r(d,0,5,16,1,(56,62,100))
    for x in(2,7,12): r(d,x,3,2,1,(84,116,168))
def fundo(d):
    r(d,0,0,16,16,(74,84,128)); r(d,0,7,16,1,(62,70,110)); r(d,4,0,1,7,(62,70,110)); r(d,12,8,1,8,(62,70,110))
def arq(d):
    r(d,0,0,16,16,INK); r(d,1,1,14,14,(66,74,98)); r(d,1,1,14,1,(120,132,160))
    for y,cs in((3,((90,230,130),(90,230,130),(250,190,70))),(7,((90,230,130),(90,190,250),(90,230,130))),(11,((250,90,90),(90,230,130),(90,190,250)))):
        r(d,2,y,12,3,(40,46,66))
        for i,q in enumerate(cs): r(d,3+i*2,y+1,1,1,q)
        r(d,9,y+1,4,1,(96,106,134))
def prat(d):
    r(d,0,0,16,6,INK); r(d,0,1,16,4,(196,134,82)); r(d,0,1,16,1,(232,178,120)); r(d,3,6,2,3,INK); r(d,11,6,2,3,INK)
def tach(d):
    for x in(1,6,11):
        r(d,x,13,5,3,INK); r(d,x+1,14,3,1,(230,70,80)); r(d,x+2,7,1,6,(220,225,235)); r(d,x+1,10,1,3,INK); r(d,x+3,10,1,3,INK)
for i,f in enumerate((piso,fundo,arq,prat,tach)): tile(i,f)
salva('tiles',T)
def caixa(u):
    im,d=novo(16,16); c=(150,120,96) if u else (214,160,96)
    r(d,0,0,16,16,INK); r(d,1,1,14,14,c); r(d,1,1,14,1,(180,150,124) if u else (246,204,140)); r(d,7,1,2,14,esc(c,.86)); r(d,1,5,14,1,esc(c,.8))
    if not u: r(d,4,7,8,6,(255,250,235)); r(d,7,8,2,3,(210,60,70)); r(d,7,12,2,1,(210,60,70))
    return im
folha('caixa',[caixa(0),caixa(1)])

# ---- moveis
def mesa():
    im,d=novo(48,40)
    r(d,1,16,46,4,(206,148,96)); r(d,1,16,46,1,(238,190,136)); r(d,3,20,3,20,(140,96,66)); r(d,30,20,14,18,(170,118,78)); r(d,32,22,10,6,(190,136,92)); r(d,32,30,10,6,(190,136,92)); r(d,36,24,3,1,INK); r(d,36,32,3,1,INK)
    return im,d
def monitor(d,tela,x=12):
    r(d,x,2,18,11,(50,50,66)); r(d,x+1,3,16,9,tela); r(d,x+7,13,4,3,(50,50,66))
def tarefa_email(ok):
    im,d=mesa(); monitor(d,(70,170,110) if ok else (90,150,230))
    r(d,16,5,10,5,(255,255,255)); d.line((16,5,21,8),fill=(120,120,150)); d.line((25,5,21,8),fill=(120,120,150)); r(d,34,12,5,4,(220,70,70)); return contorno(im)
def tarefa_impressora(ok):
    im,d=mesa(); r(d,10,5,24,11,(206,210,222)); r(d,10,12,24,4,(160,166,184)); r(d,15,0,13,5,(255,255,255)); r(d,28,7,4,2,(80,210,120) if ok else (240,60,60)); r(d,13,9,12,2,INK)
    if not ok: r(d,20,-1,3,3,(150,150,160)); r(d,6,3,3,3,(170,170,180)); r(d,4,0,3,3,(200,200,210))
    return contorno(im)
def tarefa_notas(ok):
    im,d=mesa(); monitor(d,(70,170,110) if ok else (220,70,80))
    if ok: d.line((17,8,20,10),fill=(255,255,255),width=2); d.line((20,10,26,5),fill=(255,255,255),width=2)
    else: r(d,20,4,2,4,(255,255,255)); r(d,20,9,2,2,(255,255,255))
    r(d,34,11,6,5,(60,60,80)); r(d,35,12,4,1,(90,230,130))
    return contorno(im)
def tarefa_boletos(ok):
    im,d=mesa(); n=2 if ok else 6
    for i in range(n): r(d,7+(i*5)%3,14-i*2,14,2,(255,255,255) if i%2 else (240,150,150))
    r(d,27,7,13,9,(70,70,88)); r(d,28,8,11,2,(170,220,170))
    for x in(28,31,34,37): r(d,x,11,2,1,(230,230,230)); r(d,x,13,2,1,(230,230,230))
    return contorno(im)
def tarefa_balanco(ok):
    im,d=mesa(); r(d,6,8,26,8,(150,60,50)); r(d,7,6,12,9,(255,252,238)); r(d,19,6,12,9,(250,244,226)); r(d,18,6,1,10,(150,140,130))
    for y in(8,10,12): r(d,9,y,8,1,(120,130,170)); r(d,21,y,8,1,(80,170,110) if ok else (220,80,80))
    r(d,36,10,5,6,(90,140,200)); r(d,37,6,1,4,(240,190,70)); r(d,39,5,1,5,(220,80,80))
    return contorno(im)
folha('tarefa4',[tarefa_boletos(0),tarefa_boletos(1)]); folha('tarefa5',[tarefa_balanco(0),tarefa_balanco(1)])
im,d=novo(28,32); r(d,2,2,24,26,(96,104,124)); r(d,4,4,20,22,(126,136,156)); d.ellipse((9,9,18,18),fill=(200,206,218)); r(d,13,7,2,14,(70,76,96)); r(d,7,13,14,2,(70,76,96)); r(d,21,8,2,4,INK); r(d,21,18,2,4,INK); r(d,4,28,5,2,INK); r(d,19,28,5,2,INK); salva('cofre',contorno(im))
im,d=novo(40,48); r(d,2,2,36,45,(150,104,70)); r(d,4,4,32,41,(96,66,48)); random.seed(3)
for y in(4,18,32):
    x=5
    while x<33:
        w=random.choice((3,4,4)); h=random.choice((10,11,12)); r(d,x,y+13-h,w,h,random.choice(((200,70,70),(70,120,180),(90,160,110),(220,180,90),(150,100,170)))); r(d,x+1,y+15-h,w-2,2,(255,250,235)); x+=w+1
    r(d,3,y+13,34,1,(180,130,90))
salva('estante',contorno(im))
im,d=novo(40,30); r(d,1,1,38,28,(150,98,64)); r(d,3,3,34,24,(214,170,120))
for x,y,c in((5,5,(255,244,150)),(27,6,(160,220,250)),(6,17,(250,180,200)),(28,17,(180,240,180))): r(d,x,y,7,7,c); r(d,x+1,y+2,5,1,(110,100,110)); r(d,x+1,y+4,4,1,(110,100,110))
r(d,14,6,12,16,(255,255,255)); r(d,17,8,6,6,(240,190,150)); r(d,17,8,6,2,(84,52,38)); r(d,16,16,8,1,INK); d.line((16,19,18,20,23,18),fill=(240,180,50)); salva('mural',contorno(im))
folha('tarefa1',[tarefa_email(0),tarefa_email(1)]); folha('tarefa2',[tarefa_impressora(0),tarefa_impressora(1)]); folha('tarefa3',[tarefa_notas(0),tarefa_notas(1)])
im,d=mesa(); monitor(d,(120,200,190),8); r(d,10,5,8,1,(255,255,255)); r(d,10,7,11,1,(255,255,255)); r(d,30,13,10,3,(250,230,120)); salva('mesa',contorno(im))
def bebedouro(on):
    im,d=novo(16,36); r(d,4,2,8,11,(120,200,250) if on else (170,196,214)); r(d,5,3,2,8,(210,240,255)); r(d,3,13,10,20,(240,240,246)); r(d,3,13,2,20,(206,208,222)); r(d,6,17,2,2,(230,70,70)); r(d,9,17,2,2,(70,120,230)); r(d,5,21,7,4,(90,94,116)); r(d,3,33,10,2,(150,154,176))
    return contorno(im)
folha('bebedouro',[bebedouro(0),bebedouro(1)])
im,d=novo(40,56); r(d,2,2,36,54,(108,116,140)); r(d,5,8,30,48,(178,188,204)); r(d,19,8,2,48,INK); r(d,2,2,36,5,(60,64,84)); r(d,11,3,18,3,(90,230,130)); salva('elevador',contorno(im))
im,d=novo(28,48); r(d,12,22,4,24,(90,94,116)); r(d,7,44,14,3,(60,64,84)); r(d,2,2,24,22,(60,70,100)); r(d,4,4,20,9,(250,250,240)); r(d,13,5,1,5,INK); r(d,13,9,4,1,INK); r(d,6,15,16,2,INK); r(d,8,16,9,5,(255,214,96)); r(d,20,19,3,3,(80,230,120)); salva('ponto',contorno(im))
im,d=novo(20,32)
for x,y,w,h in((8,2,4,18),(3,5,4,10),(13,4,4,11),(1,10,5,6),(14,11,5,6),(6,8,8,9)): d.ellipse((x,y,x+w,y+h),fill=(70,160,96,255))
for x,y in((9,5),(4,8),(15,7),(8,12)): r(d,x,y,2,4,(120,206,130))
r(d,6,21,8,9,(206,110,76)); r(d,5,20,10,3,(228,136,96)); salva('planta',contorno(im))
im,d=novo(24,18); r(d,1,1,22,16,(150,98,64)); r(d,3,3,18,12,(170,220,236)); d.polygon(((3,14),(9,7),(13,12),(16,9),(20,14)),fill=(90,160,110,255)); r(d,15,4,3,3,(255,220,110)); salva('quadro',contorno(im))
im,d=novo(48,30); r(d,1,1,46,28,(170,174,190)); r(d,3,3,42,22,(250,252,255)); d.line((7,20,14,14,20,17,28,8),fill=(220,70,80),width=2); r(d,32,14,3,8,(80,140,220)); r(d,37,10,3,12,(80,140,220)); r(d,7,6,14,1,(90,90,120)); r(d,10,26,6,2,(80,140,220)); salva('lousa',contorno(im))
im,d=novo(48,10); r(d,14,0,1,4,INK); r(d,33,0,1,4,INK); r(d,2,3,44,4,(110,116,140)); r(d,4,7,40,2,(255,250,215)); salva('luminaria',im)

# ---- parede com janela vazada (160x240) e cidade
im,d=novo(160,240); r(d,0,0,160,240,(224,214,196)); r(d,0,0,160,10,(196,186,172)); r(d,0,10,160,2,(168,158,150))
for x in range(0,160,20): r(d,x,12,1,176,(214,203,184))
r(d,0,188,160,52,(190,168,146)); r(d,0,186,160,3,(150,126,108)); r(d,0,236,160,4,(130,108,96))
for x in range(0,160,32): r(d,x,192,1,42,(174,152,130))
r(d,26,44,108,84,(146,122,106)); r(d,30,48,100,76,(0,0,0,0)); r(d,79,48,3,76,(146,122,106)); r(d,24,126,112,5,(168,142,122))
for i in range(3): r(d,30,48+i*5,100,3,(240,236,226)); 
salva('parede',im)
im,d=novo(480,160); random.seed(9)
for cam,c in((0,(255,255,255,90)),(1,(70,80,130,255))):
    x=0
    while x<480:
        w=random.randint(22,44); w=min(w,480-x); h=random.randint(50,120) if cam==0 else random.randint(30,95)
        r(d,x,160-h,w,h,c)
        if cam:
            for yy in range(160-h+5,156,8):
                for xx in range(x+4,x+w-4,7):
                    if random.random()<.6: r(d,xx,yy,3,4,(255,226,150,255))
        x+=w+(random.randint(0,6) if cam==0 else random.randint(0,14))
salva('cidade',im)
ic=pessoa('pulo',camisa=(58,64,84),gravata=None,calca=(70,104,160),fone=True).crop((2,0,24,22)).resize((220,220),Image.NEAREST); b=Image.new('RGBA',(256,256),(104,140,190,255)); b.alpha_composite(ic,(18,20)); b.save(f'{OUT}/icone.png')
