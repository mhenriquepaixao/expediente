"""Gera efeitos e musica originais em WAV."""
import numpy as np, wave, os
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','sons'); SR=22050
def sv(n,a):
    a=np.clip(a,-1,1); w=wave.open(f'{OUT}/{n}.wav','wb'); w.setparams((1,2,SR,0,'NONE','')); w.writeframes((a*32000).astype('<i2').tobytes()); w.close()
def sq(f0,f1,t,v=.3,duty=.5):
    n=int(SR*t); f=np.linspace(f0,f1,n); ph=np.cumsum(f)/SR; return np.where(ph%1<duty,1,-1)*np.linspace(1,0,n)**1.2*v
def tri(f,t,v=.4):
    n=int(SR*t); ph=np.arange(n)*f/SR; e=np.minimum(1,(n-np.arange(n))/400); return (4*abs(ph%1-.5)-1)*v*e
rng=np.random.default_rng(1)
def noi(t,v=.3): n=int(SR*t); return rng.uniform(-1,1,n)*np.linspace(1,0,n)**2*v
c=np.concatenate
sv('pulo',sq(260,620,.16,.22)); sv('documento',c([sq(988,988,.06,.2),sq(1319,1319,.18,.2)])); sv('pisao',sq(300,90,.12,.3)+noi(.12,.25)[:int(SR*.12)])
sv('dano',c([sq(300,200,.1,.3),sq(220,110,.2,.3)])); sv('cafe',c([sq(f,f,.07,.22) for f in(523,659,784,1047)])); sv('caixa',sq(180,140,.09,.3))
sv('tecla',sq(700,700,.05,.18)); sv('erro',sq(140,120,.22,.25)); sv('papo',c([sq(f,f*1.1,.06,.15,.25) for f in(300,360,280,400,330,300)]))
sv('tarefa',c([sq(f,f,.09,.22) for f in(659,784,988,1319)])); sv('agua',c([sq(400,800,.08,.2),sq(500,1000,.12,.2)]))
sv('perdeu',c([sq(f,f*.97,.16,.25) for f in(523,466,415,311)])); sv('vitoria',c([sq(f,f,t,.24) for f,t in((523,.12),(523,.12),(659,.12),(784,.24),(659,.12),(784,.12),(1047,.5))]))
def sino(f,t=1.1,v=.16):
    n=int(SR*t); k=np.arange(n)/SR; return sum(a*np.sin(2*np.pi*f*h*k)*np.exp(-k*q) for h,a,q in((1,1,3),(2.01,.5,5),(3.02,.25,8)))*v
bc=np.zeros(int(SR*1.6))
for i,f in enumerate((784,988,1175,1568)):
    x=sino(f); p0=int(SR*.11*i); bc[p0:p0+len(x)]+=x
sv('bencao',bc)
# toque original de chamada de video: "marimba" macia com eco
def mar(f,t=.55,v=.3):
    n=int(SR*t); k=np.arange(n)/SR; return (np.sin(2*np.pi*f*k)*np.exp(-k*7)+.35*np.sin(2*np.pi*f*4*k)*np.exp(-k*22))*np.minimum(1,k*400)*v
ch=np.zeros(int(SR*1.9))
for b,n in ((0,74),(1,69),(2,78),(3.5,76),(4.5,69),(6,81),(7,78)):
    for eco,g in ((0,1),(.19,.28)):
        x=mar(440*2**((n-69)/12))*g; p0=int(SR*(b*.13+eco)); ch[p0:p0+len(x)]+=x
sv('chamada',ch); sv('desligou',c([sq(620,620,.1,.18,.25),sq(440,440,.16,.18,.25)]))
dg=np.zeros(int(SR*1.3))
for f,p in ((1319,0),(1047,.28)):
    x=sino(f,.95,.22); p0=int(SR*p); dg[p0:p0+len(x)]+=x
sv('ding',dg)
el=np.zeros(int(SR*7.4))                     # musica de elevador original
for i,(n,l) in enumerate([(76,0),(74,0),(71,0),(67,1),(69,0),(72,0),(71,0),(64,1),(65,0),(69,0),(72,0),(76,1),(74,0),(71,0),(67,0),(72,1)]):
    x=mar(440*2**((n-69)/12),.8 if l else .5,.16); p0=int(SR*i*.42); el[p0:p0+len(x)]+=x
    if i%2==0:
        for q in ((48,52,55),(45,48,52),(50,53,57),(43,47,50))[i//4]:
            y=mar(440*2**((q+12-69)/12),.5,.05); el[p0:p0+len(y)]+=y
sv('elevador',el)
B=.2; m=lambda n:440*2**((n-69)/12)
seq=[(48,[72,0,76,79,0,76,72,0]),(45,[69,0,72,76,0,81,79,76]),(50,[74,77,0,81,0,77,74,0]),(43,[71,0,74,79,77,0,74,71]),
     (48,[76,0,79,84,0,79,76,79]),(45,[81,79,76,0,72,0,76,0]),(50,[77,0,74,0,81,77,74,72]),(43,[71,74,79,0,83,79,0,0])]
tot=int(SR*B)*64; mus=np.zeros(tot+SR); s=int(SR*B)
def add(a,i): mus[i:i+len(a)]+=a
for b,(bx,mel) in enumerate(seq):
    for i,n in enumerate(mel):
        p=(b*8+i)*s
        if n: add(sq(m(n),m(n),.24,.10,.25),p)
        add(noi(.04 if i%2==0 else .07,.05 if i%2==0 else .09),p)
        if i%2==0: add(tri(m([bx,bx+7,bx+12,bx+7][i//2]),B*1.6,.22),p)
mus[:SR]+=mus[tot:tot+SR]; sv('musica',mus[:tot])
