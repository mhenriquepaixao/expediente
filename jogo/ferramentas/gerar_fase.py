"""Monta fases/fase1.txt. O TXT tambem pode ser editado a mao."""
import os
W,H=318,17; O=0; g=[[' ']*W for _ in range(H)]
def p(x,h,c): g[15-h][x+O]=c           # h = altura acima do piso (1 = encostado)
def lin(x0,x1,h,c):
    for x in range(x0,x1+1): p(x,h,c)
def col(x,n):
    for h in range(1,n+1): p(x,h,'C')
for x in range(W): g[15][x]=g[16][x]='#'
def buraco(a,b):
    for x in range(a,b+1): g[15][x+O]=g[16][x+O]=' '
# Recepcao
p(3,1,'S'); p(7,1,'M'); lin(9,12,1,'o'); p(15,4,'B'); p(16,4,'K'); p(17,4,'B'); p(21,1,'b'); p(24,1,'D'); lin(24,26,5,'o'); lin(29,32,4,'='); lin(29,32,5,'o'); p(34,1,'v')
# RH
p(37,1,'v'); p(39,1,'h'); col(44,1); col(47,2); p(47,4,'o'); lin(52,54,4,'o'); buraco(52,54); p(57,1,'D'); p(58,4,'o'); p(62,1,'b'); p(65,1,'t'); lin(59,61,5,'B'); p(70,1,'1'); p(74,1,'v')
# Impressoras
p(77,1,'A'); buraco(81,84); lin(82,83,3,'='); lin(82,83,4,'o'); lin(88,89,1,'^'); lin(88,89,4,'o'); col(93,2); p(93,3,'i'); p(97,5,'e'); p(98,4,'B'); p(99,4,'B'); p(100,4,'K'); p(103,4,'e'); p(107,1,'2'); p(112,1,'b')
# Financeiro (115 a 154)
p(117,1,'s'); p(121,1,'g'); p(126,1,'x'); p(129,1,'D'); lin(129,131,5,'o'); buraco(134,136); lin(134,136,4,'o'); lin(139,141,3,'='); lin(139,141,4,'o'); p(142,1,'x'); lin(143,144,5,'B'); p(145,5,'K'); p(148,1,'4'); p(152,1,'x'); p(154,1,'s')
O=40
# Copa
p(118,1,'P'); lin(122,125,3,'='); lin(127,130,6,'='); lin(132,136,8,'='); lin(127,130,7,'o'); lin(132,136,9,'o'); p(136,9,'c'); buraco(127,130); p(139,1,'t'); p(143,1,'A'); p(147,1,'b'); p(150,1,'b'); lin(145,147,4,'B')
O=0
# Contabilidade (191 a 230)
p(193,1,'w'); p(197,1,'k'); p(202,1,'z'); lin(205,207,3,'='); lin(205,207,4,'o'); buraco(208,210); lin(209,212,5,'='); lin(209,212,6,'o'); p(214,1,'w'); p(217,1,'z'); lin(218,220,5,'B'); lin(222,223,1,'^'); lin(222,223,4,'o'); p(227,1,'5'); p(230,1,'A')
O=80
# Sala dos servidores
col(154,1); col(155,2); col(156,3); col(157,3); col(158,3); col(162,3); buraco(159,161); lin(159,161,5,'o'); col(163,3); col(164,2); lin(168,169,1,'^'); p(171,5,'e'); lin(170,173,4,'='); lin(170,173,5,'o'); lin(174,175,1,'^'); p(178,4,'e'); p(182,1,'i'); p(187,1,'3'); p(192,1,'p')
# Reta final
p(197,1,'A'); buraco(201,214); lin(202,206,2,'='); lin(208,212,3,'='); lin(203,205,3,'o'); lin(208,212,4,'o'); p(210,8,'e'); p(219,1,'t'); p(222,1,'b'); p(221,4,'K'); col(225,2); p(225,3,'i'); lin(227,230,4,'o'); p(233,1,'F'); p(236,1,'v')
# Loira: R = vem por tras, L = vem pela frente
O=0
p(42,1,'R'); p(156,1,'R'); p(212,1,'R'); p(296,1,'L')
# Freiras: passeiam e abencoam
for x in (30,97,138,163,220,274,308): p(x,1,'n')
# Chamadas de video surpresa
for x in (25,130,187,240,285): p(x,2,'u')
# Nelci, da limpeza
for x in (110,176,299): p(x,1,'N')
# decoracao de parede
for i,x in enumerate(range(10,W-4,10)): p(x,10,'q' if i%2 else 'r')
p(50,10,'m')
for x in range(5,W-4,10): g[1][x]='l'
open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','fases','fase1.txt'),'w').write('\n'.join(''.join(r) for r in g)+'\n')
