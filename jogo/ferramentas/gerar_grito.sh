#!/bin/sh
# Gera sons/rogerio.wav com voz sintetica (espeak-ng + python). Pode trocar por uma gravacao sua em WAV.
cd "$(dirname "$0")"
espeak-ng -v pt-br+f3 -s 130 -p 80 -a 180 -w /tmp/rog.wav "[[x,oZ'E*jo:]]"
python3 - <<'P'
import numpy as np, wave
w=wave.open('/tmp/rog.wav'); sr=w.getframerate(); a=np.frombuffer(w.readframes(w.getnframes()),'<i2').astype(float)/32768
e=np.sqrt(np.convolve(a*a,np.ones(400)/400,'same')); v=np.where(e>.35*e.max())[0]; a=a[max(0,np.where(e>.03*e.max())[0][0]-100):v[-1]]
# estica o "o" final repetindo periodos da voz
t=a[-int(.12*sr):]; c=np.correlate(t,t,'full')[len(t)-1:]; lo,hi=int(sr/450),int(sr/130); P=lo+int(np.argmax(c[lo:hi])); N=P*4
seg=a[-N-P:]; f=np.linspace(0,1,P); loop=seg[P:].copy(); loop[-P:]=seg[-P:]*(1-f)+seg[:P]*f
a[-P:]=a[-P:]*(1-f)+seg[:P]*f
out=np.concatenate([a,np.tile(loop,int(.85*sr/N)+1)])
n=len(out); k=np.arange(n)/sr; T0=len(a)/sr
vel=1.12+np.clip((k-T0+.1)/.25,0,1)*.18+np.where(k>T0,.02*np.sin(2*np.pi*6.5*k),0)-np.clip((k-T0-.65)/.2,0,1)*.3
o=np.interp(np.cumsum(vel),np.arange(n),out,right=0); o=o[:int(np.searchsorted(np.cumsum(vel),n-1))]
o=np.tanh(o/abs(o).max()*2.6)*.9; q=int(.12*sr); o[-q:]*=np.linspace(1,0,q)
x=wave.open('../sons/rogerio.wav','w'); x.setparams((1,2,sr,0,'NONE','')); x.writeframes((o*32000).astype('<i2').tobytes()); x.close(); print('F0',sr/P,'dur',len(o)/sr,'antes',T0)
P
