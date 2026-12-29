import numpy as np, sys
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter as G, distance_transform_edt as EDT, map_coordinates
from scipy.spatial import cKDTree
S=6; K0=S/3; rng=np.random.default_rng(11)
def noise(h,w,s,seed):
    r=np.random.default_rng(seed); n=G(r.standard_normal((h,w)),s*K0,mode='wrap'); return (n-n.min())/(n.max()-n.min())
def ss(a,b,x):
    t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
def bez(p0,p1,p2,p3,n=60):
    t=np.linspace(0,1,n)[:,None]; p0,p1,p2,p3=map(np.array,(p0,p1,p2,p3))
    return (1-t)**3*p0+3*(1-t)**2*t*p1+3*(1-t)*t*t*p2+t**3*p3
def outline(W,H,rt,rb,notch):
    k=.5523; P=[]
    def q(a,c,b): P.append(bez(a,(a[0]+(c[0]-a[0])*k*1.0,a[1]+(c[1]-a[1])*k),(b[0]+(c[0]-b[0])*k,b[1]+(c[1]-b[1])*k),b,30))
    q((0,rt),(0,0),(rt,0))
    if notch:
        m=W/2; q0=.66
        P.append(np.linspace((rt,0),(m-62*q0,0),40)); P.append(bez((m-62*q0,0),(m-38*q0,0),(m-34*q0,24*q0),(m,24*q0))); P.append(bez((m,24*q0),(m+34*q0,24*q0),(m+38*q0,0),(m+62*q0,0))); P.append(np.linspace((m+62*q0,0),(W-rt,0),40))
    else: P.append(np.linspace((rt,0),(W-rt,0),40))
    q((W-rt,0),(W,0),(W,rt)); P.append(np.linspace((W,rt),(W,H-rb),40)); q((W,H-rb),(W,H),(W-rb,H)); P.append(np.linspace((W-rb,H),(rb,H),60)); q((rb,H),(0,H),(0,H-rb)); P.append(np.linspace((0,H-rb),(0,rt),40))
    return np.concatenate(P)
def mask(P,W,H):
    im=Image.new('L',(W*S*4,H*S*4),0); ImageDraw.Draw(im).polygon([tuple(p*S*4) for p in P],fill=255)
    return np.asarray(im.resize((W*S,H*S),Image.LANCZOS))/255.
def make(W,H,rt,rb,notch,front,stamp=None,seed=1):
    h,w=H*S,W*S; P=outline(W,H,rt,rb,notch); A=mask(P,W,H)
    d=EDT(np.pad(A>.5,1))[1:-1,1:-1]/S
    yy,xx=np.mgrid[0:h,0:w].astype(float)
    wx=(noise(h,w,14,seed)-.5)*26*K0; wy=(noise(h,w,14,seed+1)-.5)*26*K0
    # pebbled grain
    def cells(c,sd):
        c=int(c*K0)
        r=np.random.default_rng(sd); gy,gx=np.mgrid[-2:h//c+3,-2:w//c+3]
        pts=np.stack([(gy+r.random(gy.shape))*c,(gx+r.random(gx.shape))*c],-1).reshape(-1,2)
        dd,_=cKDTree(pts).query(np.stack([yy+wy,xx+wx],-1).reshape(-1,2),k=2); return (dd[:,1]-dd[:,0]).reshape(h,w)/c
    g=ss(0,.42,cells(8,seed+2))*.62+ss(0,.36,cells(15,seed+3))*.38
    blot=noise(h,w,34,seed+4); fine=noise(h,w,5,seed+5); fib=noise(h,w,1.1,seed+6)
    edge=np.exp(-d/4.2)
    X,Y=xx/S,yy/S
    def rr(x0,y0,x1,y1,r):
        qx=np.abs(X-(x0+x1)/2)-(x1-x0)/2+r; qy=np.abs(Y-(y0+y1)/2)-(y1-y0)/2+r
        return np.hypot(np.maximum(qx,0),np.maximum(qy,0))+np.minimum(np.maximum(qx,qy),0)-r
    wear=edge*(.35+1.15*ss(.3,.7,fine))
    corner=sum(np.exp(-np.hypot(X-cx,Y-cy)/20) for cx,cy in ((6,H-6),(W-6,H-6)))*(.9 if front else 0)
    wear=wear+corner*(.35+.6*fine)
    press=np.zeros_like(X)
    if front:
        q=rr(20,-40,W-20,H-17,11)+(fine-.5)*2.2
        ring=np.exp(-(q/1.7)**2); keep=.35+.65*ss(.35,.65,noise(h,w,22,seed+7))
        wear=wear+ring*.62*keep; press=ss(5,-7,q)*2.4
        if notch: wear=wear+np.exp(-((X-W/2)/32)**2-((Y-16)/12)**2)*.34
    wear=wear+ss(.58,.95,blot)*.30*(.25+1.3*ss(.35,.75,fine))
    # scratches and creases drawn as strokes
    def strokes(n,ln,wd,sd,bend):
        im=Image.new('L',(w*2,h*2),0); dr=ImageDraw.Draw(im); r=np.random.default_rng(sd)
        for _ in range(n):
            x,y=r.random()*w*2,r.random()*h*2; a=r.uniform(-.5,.5)+(np.pi/2 if r.random()<.3 else 0); L=r.uniform(.4,1)*ln*K0; pts=[(x,y)]
            for _ in range(26):
                a+=r.normal(0,bend); x+=np.cos(a)*L/26; y+=np.sin(a)*L/26; pts.append((x,y))
            dr.line(pts,fill=int(r.uniform(90,255)),width=int(wd*K0))
        return np.asarray(im.resize((w,h),Image.LANCZOS))/255.
    scr=G(strokes(110 if front else 6,170,2,seed+8,.05),.5*K0); cre=G(strokes(30 if front else 5,620,5,seed+9,.11),1.0*K0)
    wear=np.clip(wear+scr*.55,0,1)
    ht=g*1.5*(1-.62*wear)+fine*2.2+press-cre*3.0-scr*.5+fib*.22
    ht=ht+3.0*(1-np.exp(-d/2.2))
    # stitch groove
    N=len(P); seg=np.r_[0,np.cumsum(np.hypot(*np.diff(np.vstack([P,P[:1]]),axis=0).T))]
    t=np.arange(0,seg[-1],.5); C=np.vstack([P,P[:1]]); Q=np.stack([np.interp(t,seg,C[:,0]),np.interp(t,seg,C[:,1])],1)
    T=np.roll(Q,-3,0)-np.roll(Q,3,0); T/=np.linalg.norm(T,axis=1)[:,None]+1e-9; Nn=np.stack([-T[:,1],T[:,0]],1); I=Q+Nn*8.5
    thread=np.zeros((h,w)); hole=np.zeros((h,w)); th=np.zeros((h,w))
    if front:
        s=np.r_[0,np.cumsum(np.hypot(*np.diff(I,axis=0).T))]; K=4
        i1=Image.new('L',(w*K,h*K),0); i2=Image.new('L',(w*K,h*K),0); d1,d2=ImageDraw.Draw(i1),ImageDraw.Draw(i2); r=np.random.default_rng(5)
        n=int(s[-1]/7.2); st=s[-1]/n
        for j in range(n):
            a=[np.interp(j*st+u,s,I[:,0]) for u in (.9,st-1.1)]; b=[np.interp(j*st+u,s,I[:,1]) for u in (.9,st-1.1)]
            tx,ty=a[1]-a[0],b[1]-b[0]; L=np.hypot(tx,ty)+1e-9; o=.45
            p=(a[0]-ty/L*o,b[0]+tx/L*o,a[1]+ty/L*o,b[1]-tx/L*o); p=[v*S*K for v in p]; wd=int(1.75*S*K); v=int(r.uniform(196,255))
            d1.line(p,fill=v,width=wd)
            for q0 in ((p[0],p[1]),(p[2],p[3])):
                d1.ellipse([q0[0]-wd/2,q0[1]-wd/2,q0[0]+wd/2,q0[1]+wd/2],fill=v); e=wd*.72; d2.ellipse([q0[0]-e,q0[1]-e,q0[0]+e,q0[1]+e],fill=255)
        thread=np.asarray(i1.resize((w,h),Image.LANCZOS))/255.; hole=np.asarray(i2.resize((w,h),Image.LANCZOS))/255.
        dl=np.min(np.stack([np.abs(d-8.5)]),0); ht=ht-2.4*np.exp(-(dl/1.9)**2)
    if stamp is not None: ht=ht*(1-.5*stamp)-3.2*G(stamp,.9)
    gy,gx=np.gradient(G(ht,.55*K0)*K0); L=np.array([-.45,-.62,.64]); nz=1/np.sqrt((gx*.62)**2+(gy*.62)**2+1); nx,ny=-gx*.62*nz,-gy*.62*nz
    diff=np.clip(nx*L[0]+ny*L[1]+nz*L[2],0,1)/L[2]
    hv=np.array([-.28,-.42,.86]); spec=np.clip(nx*hv[0]+ny*hv[1]+nz*hv[2],0,1)**26
    c0,c1,c2,c3=[np.array(c,float) for c in ((58,31,18),(104,60,33),(158,103,62),(196,146,98))]
    tone=np.clip(.52+.75*(blot-.5)+.30*(g-.6)-.28*cre,0,1)[...,None]; col=c0+(c1-c0)*tone
    wv=wear[...,None]; col=col*(1-np.clip(wv*1.35,0,1))+c2*np.clip(wv*1.35,0,1); hi=np.clip((wv-.62)/.38,0,1)*.75; col=col*(1-hi)+c3*hi
    col*=np.clip(diff,.35,1.5)[...,None]; col+=spec[...,None]*np.array([30,23,17])*(1-.5*wv)
    col*=(1.10-.26*(Y/H))[...,None]
    col*=(1-.42*np.exp(-(d/.9)**2))[...,None]
    if stamp is not None: col*=(1-.30*stamp)[...,None]
    if front:
        sh=np.roll(np.roll(thread,int(3*K0),0),int(K0),1); col*=(1-.5*G(sh,1.2*K0)*(1-thread))[...,None]; col*=(1-.72*hole*(1-thread))[...,None]
        tw=.86+.14*np.sin((X*1.0+Y*1.6)*5.2); tc=np.array([214,184,138.])*(tw*(.82+.25*noise(h,w,16,77)))[...,None]
        ly=np.clip(1+(np.roll(thread,int(2*K0),0)-np.roll(thread,-int(2*K0),0))*-.28,.6,1.25)[...,None]; tt=np.clip(thread*1.15,0,1)[...,None]; col=col*(1-tt)+tc*ly*tt
    else: col*=.50
    out=np.dstack([np.clip(col,0,255),A*255]).astype('uint8'); return Image.fromarray(out)

W=171; N=1024
def card(im,x,y,w,h,r,c0,c1,extra=None):
    m=Image.new('L',(N*2,N*2),0); ImageDraw.Draw(m).rounded_rectangle([x*2,y*2,(x+w)*2,(y+h)*2],r*2,fill=255); m=m.resize((N,N),Image.LANCZOS)
    sh=Image.fromarray((G(np.roll(np.asarray(m)/255.,-6,0),14)*165).astype('uint8')); im.paste(Image.new('RGB',(N,N),(12,6,3)),(0,0),sh)
    yy,xx=np.mgrid[0:N,0:N]; t=np.clip((xx-x)/w*.85+(yy-y)/h*.15,0,1)[...,None]; a=np.array(c0,float); b=np.array(c1,float); arr=a+(b-a)*t
    if extra is not None: arr=extra(arr,xx,yy)
    gl=np.exp(-(((xx-x)*.8+(yy-y)-w*.42)/90.)**2)[...,None]; arr=arr+(255-arr)*gl*.20
    lip=np.clip(1-np.abs(yy-y-3)/3.,0,1)[...,None]; arr=arr+(255-arr)*lip*.45
    im.paste(Image.fromarray(np.clip(arr,0,255).astype('uint8')),(0,0),m)
back=make(W,W,0,0,False,False,seed=40).convert('RGB').resize((N,N),Image.LANCZOS)
im=back.copy()
def gold(a,xx,yy):
    k=(xx-690-(yy-150)*.48>0)[...,None]; g=np.array([176,130,46.])+np.array([70,64,52.])*np.exp(-((xx-850)/70.)**2)[...,None]; return np.where(k,g,a)
card(im,104,132,816,700,58,(48,33,23),(48,33,23),gold)
card(im,104,232,816,700,58,(27,84,146),(52,148,216))
def sw(a,xx,yy):
    t=np.clip((xx-104)/816,0,1); C=np.array([[226,88,44],[240,140,52],[196,62,96],[84,48,146],[34,66,164]],float); P=[0,.28,.5,.7,1]; return np.stack([np.interp(t,P,C[:,i]) for i in range(3)],-1)
card(im,104,332,816,700,58,(0,0,0),(0,0,0),sw)
H=96; p=make(W,H,10,36,True,True,seed=1).resize((N,H*6),Image.LANCZOS); y=N-H*6
A=np.zeros((N,N)); A[y:]=np.asarray(p.split()[3])/255.
im.paste(Image.new('RGB',(N,N),(10,5,2)),(0,0),Image.fromarray((np.clip(G(np.roll(A,-10,0),16),0,1)*205).astype('uint8')))
im.paste(p.convert('RGB'),(0,y),p.split()[3]); im.save('icon.png')
m=Image.new('L',(N*2,N*2),0); ImageDraw.Draw(m).rounded_rectangle([0,0,N*2-1,N*2-1],int(N*2*.2237),fill=255); m=m.resize((N,N),Image.LANCZOS)
q=im.copy(); q.putalpha(m); q.save('icon-round.png')
S2=Image.new('RGB',(1500,1064),'#DfE3EA'); S2.paste(q,(20,20),q)
yy=20
for z in (360,180,120,87,60,40):
    t=q.resize((z,z),Image.LANCZOS); S2.paste(t,(1080,yy),t); yy+=z+24
S2.save('sheet.png')
