precision highp float;
#define AL_LN7731 1
float alq(vec2 p){return fract(sin(dot(p,vec2(12.9271,71.3417)))*725530.894);}
uniform vec2 r; uniform float th; uniform int look, finish; uniform vec3 c0, c1, c2, c3; uniform float p1, p2; uniform float tintR, tintG, tintB, tintAmt;
uniform float flow, scale, warp, glow, dark, grain, seed, cyc, amp, reeds, refract, angle, htSize, htAngle, htFill, tlCount, tlGap, tlVary, slDensity, slStrength, slRoll, haSize, haBands, haTilt, haSoft, crW, crArm, crBar, crGlow, crFlick, arN, arW, arH, arBl, arTr, arLit, arCh, arK, pmMo, reedShape, rdMo, rdSs, rdFs, rdAm, meshN, meshSoft, pwDens, pwAmp, pwFreq, pwDot, dgSize, dgDens, dgDot, dgTilt, fx1, fx2, fx3, lx1, lx2, lx3, shift, shiftY, auCount, auSpread, auSoft, flDetail, flContrast, flDrift, rgCount, rgFall, rgSharp, rayCount, rayOrigin, rayLen, elFog, ptShape, irFill, irAngle, arCount, orbIn, lcBright, lcPulse, tpCount; uniform vec3 ir1, ir2;
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float ES(float x){x=fract(x);return x*x*(3.-2.*x);}
float EB(float x){float t=1.-abs(fract(x)*2.-1.);return t*t*(3.-2.*t);}
float EW(float x){return floor(x)+ES(x);}
float EO(float x){return EB(x)*2.-1.;}
mat2 RT(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
float SP(float x){x=fract(x);return 1.-exp(-7.*x)*(cos(9.*x)+.78*sin(9.*x));}
float EWS(float x){return floor(x)+SP(x);}
vec2 CR(float x){float a=6.28318*ES(x);return vec2(cos(a),sin(a));}
float n(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float v=0.,a=.5;mat2 R=mat2(.8,.6,-.6,.8);for(int i=0;i<5;i++){v+=a*n(p);p=R*p*2.03;a*=.5;}return v/.97;}
uniform float inkX, inkY, inkS, inkL, blX, blY, stN, stD;
#define ATH (th*cyc)
#define APH (th*cyc/6.28318)
#define MOV flow
#define MOVC pow(flow,1.8)
#define OBS vec3(.036,.039,.047)
#define AMBER vec3(1.,.62,.22)
#define INDIGO vec3(.3,.34,.95)
#define WARM vec3(1.,.9,.78)
#define INKI vec3(.2,.22,.75)
#define INKA vec3(.9,.45,.1)
#define INKC vec3(.75,.1,.25)
vec3 agx(vec3 x){x=max(x,0.);vec3 t=(x*(2.51*x+.03))/(x*(2.43*x+.59)+.14);float l=dot(t,vec3(.299,.587,.114));return mix(t,vec3(l),smoothstep(.55,1.15,l)*.45);}
float hz(vec2 p,float dr){return .55+.45*fbm(p*1.1+CR(APH)*.06*dr+vec2(0.,EO(APH*2.)*.12*dr));}
vec3 bloom(vec2 p,vec2 c,float R,vec3 tint,float an,float sq){c+=vec2(blX*r.x/r.y,blY);vec2 q=RT(an)*(p-c);q.x/=sq;float d=length(q)/R;float core=exp(-d*d*9.),mid=exp(-d*2.6),wide=exp(-d*.9);return mix(tint,WARM,core*.55+mid*.12)*(core*.9+mid*.55+wide*.25);}
float beam(vec2 p,vec2 src,float ang,float wd,float len,float soft){vec2 d=p-src;float r=length(d);float a=atan(d.y,d.x)-ang;a=atan(sin(a),cos(a));float pen=wd*(.35+soft*r*1.2);float e=smoothstep(wd+pen,wd-pen*.4,abs(a));return e*exp(-r/len)*smoothstep(.0,.25,r);}
float fgrain(vec2 g,float t){return n(g*.9+t*31.7)*.5+n(g*1.9+t*17.3)*.3+h(g+t)*.2;}
vec3 stage(vec3 col,vec2 p,vec2 g,float gr,float vig){float a=r.x/r.y;float v=1.;col=max(col*v,OBS*mix(.75,1.,v));vec3 t=agx(col);float gn=fgrain(g,floor(ATH*8.))-.5;float lum=dot(t,vec3(.299,.587,.114));return t+gn*gr*(.08+.5*(1.-abs(lum*2.-1.)));}
float halft(vec2 g,float v,float cell,float an){vec2 q=RT(an)*g/cell;float d=length(fract(q)-.5);return smoothstep(v*.62+.03,v*.62-.07,d);}
float panel(vec2 p,vec2 ctr,vec2 hf,float rad){vec2 q=abs(p-ctr)-hf+rad;return length(max(q,0.))+min(max(q.x,q.y),0.)-rad;}
float scan(vec2 g,float amt,float pitch){return mix(1.,.55+.45*sin(g.y*pitch),amt*.7);}
float smoke(vec2 p,float roll,float ph0){float t=APH;vec2 j=vec2(0.);if(stN>.5){float k=floor(stN+.5),s=floor(t*k+1e-4);t=s/k;s=mod(s,k);j=(vec2(h(vec2(s,seed+21.)),h(vec2(s,seed+27.)))-.5)*stD*1.6;}p=(p-vec2(inkX*r.x/r.y,inkY))/max(inkS,.05)+j+vec2(7.31,3.17)*inkL;vec2 q=p*1.1;vec2 w=vec2(fbm(q*1.3+CR(t+ph0)*.065*roll+seed),fbm(q*1.3+5.+CR(t*2.+ph0+.05).yx*.032*roll+seed));q+=(w-.5)*1.2;return smoothstep(.32,.78,fbm(q*1.6+seed));}
float smokeLit(vec2 p,float roll,float ph0){float t=APH;vec2 j=vec2(0.);if(stN>.5){float k=floor(stN+.5),s=floor(t*k+1e-4);t=s/k;s=mod(s,k);j=(vec2(h(vec2(s,seed+21.)),h(vec2(s,seed+27.)))-.5)*stD*1.6;}p=(p-vec2(inkX*r.x/r.y,inkY))/max(inkS,.05)+j+vec2(7.31,3.17)*inkL;vec2 q=p*1.1;vec2 w=vec2(fbm(q*1.3+CR(t+ph0)*.065*roll+seed),fbm(q*1.3+5.+CR(t*2.+ph0+.05).yx*.032*roll+seed));q+=(w-.5)*1.2;float f=fbm(q*1.6+seed),f2=fbm(q*1.6+seed+vec2(.03,.02));return clamp((f2-f)*12.,-1.,1.);}
float gfi(float k){float n0=max(floor(cyc*k+.5),1.);return mod(floor(APH*k+1e-4),n0);}
float gst(float k){return floor(APH*k+1e-4)/k;}
vec2 gwv(float fi){return vec2(h(vec2(fi,seed+1.)),h(vec2(fi,seed+2.)))-.5;}
vec2 gbl(vec2 p,float fi,float amt){return p+(vec2(n(p*3.+fi*5.3),n(p*3.+fi*5.3+9.))-.5)*.06*amt;}
float gpap(vec2 g){return .5+.5*(n(g*.35)*.6+n(g*vec2(1.6,.25))*.4);}
float gscr(vec2 p,float fi,float amt){float v=0.;for(int i=0;i<3;i++){float fk=float(i);float r0=h(vec2(fi*3.+fk,seed+9.));if(r0<.5*amt){float x=(h(vec2(fi+fk*7.,seed+11.))-.5)*2.*r.x/r.y;float w=.0015+.003*h(vec2(fk,fi));v+=smoothstep(w,0.,abs(p.x-x+sin(p.y*3.+fi)*.01))*(.4+.6*n(vec2(p.y*8.,fi+fk)));}}return v;}
float gspk(vec2 g,float fi,float amt){vec2 q=g/38.+vec2(fi*13.1,fi*7.7);vec2 i0=floor(q),f0=fract(q);float r0=h(i0+seed);float d=length(f0-vec2(h(i0+3.),h(i0+5.)));return step(r0,.035*amt)*smoothstep(.12+.1*h(i0+8.),0.,d);}
vec3 gfin(vec3 col,vec2 pp,vec2 g,float fi,float gr,float wear,float scr){float ka=h(vec2(fi,seed+61.))*6.28318;vec2 kd=vec2(cos(ka),sin(ka));float rake=clamp(.5+.55*dot(pp,kd)/(.6+length(pp)),0.,1.);float lum=dot(col,vec3(.299,.587,.114));
float m0=n(g*.9),mx=n(g*.9+vec2(.6,0.)),my=n(g*.9+vec2(0.,.6));col*=1.+dot(vec2(m0-mx,m0-my),kd)*.32*smoothstep(.02,.4,lum);
float warm=h(vec2(fi,seed+67.));col*=mix(mix(vec3(.6,.66,1.),vec3(.7,.72,.95),warm),mix(vec3(1.12,1.02,.9),vec3(1.22,1.06,.86),warm),rake);
col+=mix(INDIGO*.035,AMBER*.075,rake)*fbm(pp*1.3+kd*.3+seed+fi*.17)*(1.-smoothstep(.1,.6,lum));col+=vec3(1.,.36,.12)*smoothstep(.4,1.2,lum)*.13;
float l2=dot(col,vec3(.299,.587,.114));col=mix(col,col*vec3(.84,.9,1.28),(1.-smoothstep(0.,.25,l2))*.55);col=mix(col,col*vec3(1.08,1.,.87),smoothstep(.3,.9,l2)*.5);
col*=1.+(h(vec2(fi,seed+5.))-.5)*.16*wear;col*=mix(1.,.84+.28*gpap(g),.5*wear);col+=WARM*gscr(pp,fi,wear)*.14*scr;col=mix(col,col*.25,gspk(g,fi,wear)*.8);return stage(col,pp,g,gr,.6);}
float vh3(vec3 p){return fract(sin(dot(p,vec3(127.1,311.7,74.7)))*43758.5453);}
float vn3(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(mix(vh3(i),vh3(i+vec3(1.,0.,0.)),f.x),mix(vh3(i+vec3(0.,1.,0.)),vh3(i+vec3(1.,1.,0.)),f.x),f.y),mix(mix(vh3(i+vec3(0.,0.,1.)),vh3(i+vec3(1.,0.,1.)),f.x),mix(vh3(i+vec3(0.,1.,1.)),vh3(i+vec3(1.,1.,1.)),f.x),f.y),f.z);}
float vfbm(vec3 p){float v=0.,a=.5;for(int i=0;i<3;i++){v+=a*vn3(p);p=p*2.03+vec3(1.7,9.2,3.1);a*=.5;}return v/.875;}
vec3 vloop(float r0){float t=6.28318*APH;return vec3(cos(t),sin(t),cos(t)*.5+sin(t)*.5)*r0;}
vec2 vrot(vec2 v,float a){float c0=cos(a),s0=sin(a);return vec2(c0*v.x-s0*v.y,s0*v.x+c0*v.y);}
float vseg(vec3 p,vec3 a,vec3 b){vec3 pa=p-a,ba=b-a;float hh=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);return length(pa-ba*hh);}
float xbox(vec2 p,vec2 b){vec2 d=abs(p)-b;return length(max(d,0.))+min(max(d.x,d.y),0.);}
float xcross(vec2 p,float s,float w){return min(xbox(p,vec2(w,s)),xbox(p-vec2(0.,s*.38),vec2(s*.6,w)));}
float BP1,BP2,BP3,BP4,BP5,BP6;   // the shape sliders (px1..px4), copied in by each look: those uniforms are declared after this library
vec2 brot(vec2 v,float a){float c0=cos(a),s0=sin(a);return vec2(c0*v.x-s0*v.y,s0*v.x+c0*v.y);}
float bsmin(float a,float b,float k){float hh=clamp(.5+.5*(b-a)/k,0.,1.);return mix(b,a,hh)-k*hh*(1.-hh);}
vec3 brfr(vec3 I,vec3 N,float eta){float d=dot(N,I);float k=1.-eta*eta*(1.-d*d);return k<0.?reflect(I,N):eta*I-(eta*d+sqrt(k))*N;}
float brectS(vec3 d,vec3 n,vec3 u,vec2 hs){float dn=dot(d,n);if(dn<=0.)return 0.;vec3 v=cross(n,u);vec2 q=vec2(dot(d,u),dot(d,v))/dn;vec2 e=abs(q)-hs;return smoothstep(.22,-.22,max(e.x,e.y))*smoothstep(0.,.2,dn);}   // a softbox with blurred edges, for light seen through glass
float brect(vec3 d,vec3 n,vec3 u,vec2 hs){float dn=dot(d,n);if(dn<=0.)return 0.;vec3 v=cross(n,u);vec2 q=vec2(dot(d,u),dot(d,v))/dn;vec2 e=abs(q)-hs;return smoothstep(.03,-.03,max(e.x,e.y));}
vec3 benv(vec3 d){float up=d.y;vec3 c=mix(vec3(.018,.019,.024),vec3(.11,.11,.13),smoothstep(-.2,.9,up));
c+=mix(INDIGO*.3,AMBER*.3,.5+.5*d.x)*exp(-abs(up-.05)*5.);c*=.5+.5*smoothstep(-.8,0.,up);
c+=WARM*4.*brect(d,normalize(vec3(-.55,.6,-.55)),normalize(vec3(.7,0.,-.7)),vec2(.6,.4));
c+=AMBER*3.*brect(d,normalize(vec3(.9,.15,-.2)),vec3(0.,1.,0.),vec2(.1,.8));
c+=INDIGO*2.6*brect(d,normalize(vec3(-.9,.1,.3)),vec3(0.,1.,0.),vec2(.1,.8));
c+=WARM*1.6*brect(d,normalize(vec3(0.,1.,0.)),vec3(1.,0.,0.),vec2(.5,.5));
c+=mix(INDIGO,WARM,.3)*1.4*brect(d,normalize(vec3(0.,.3,1.)),vec3(1.,0.,0.),vec2(.6,.14));return c;}
vec3 benvS(vec3 d){float up=d.y;vec3 c=mix(vec3(.018,.019,.024),vec3(.11,.11,.13),smoothstep(-.2,.9,up));c+=mix(INDIGO*.3,AMBER*.3,.5+.5*d.x)*exp(-abs(up-.05)*5.);c*=.5+.5*smoothstep(-.8,0.,up);
c+=WARM*3.*brectS(d,normalize(vec3(-.55,.6,-.55)),normalize(vec3(.7,0.,-.7)),vec2(.6,.4));c+=AMBER*2.2*brectS(d,normalize(vec3(.9,.15,-.2)),vec3(0.,1.,0.),vec2(.1,.8));c+=INDIGO*2.*brectS(d,normalize(vec3(-.9,.1,.3)),vec3(0.,1.,0.),vec2(.1,.8));
c+=WARM*1.2*brectS(d,normalize(vec3(0.,1.,0.)),vec3(1.,0.,0.),vec2(.5,.5));c+=mix(INDIGO,WARM,.3)*1.1*brectS(d,normalize(vec3(0.,.3,1.)),vec3(1.,0.,0.),vec2(.6,.14));return c;}
vec3 bkey(){return normalize(vec3(-.55,.6,-.55));}
vec3 bchrome(vec3 rd,vec3 n,vec3 tint){vec3 rf=reflect(rd,n);float cs=max(dot(-rd,n),0.);return mix(benvS(rf),benv(rf),smoothstep(0.,.2,cs))*mix(tint,vec3(1.),pow(1.-cs,5.));}
vec3 bglass(vec3 rd,vec3 n,float disp,vec3 tint){vec3 rf=reflect(rd,n);float cg=max(dot(-rd,n),0.);float F=.04+.96*pow(1.-cg,5.);vec3 tr;
float dsp=disp*3.;tr.r=benvS(brfr(rd,n,1./(1.45-dsp))).r;tr.g=benvS(brfr(rd,n,1./1.45)).g;tr.b=benvS(brfr(rd,n,1./(1.45+dsp))).b;vec3 rb=.5+.5*cos(6.28318*(cg*2.2+vec3(0.,.33,.67)));return mix(tr*tint,mix(benvS(rf),benv(rf),smoothstep(0.,.25,cg)),F)+rb*pow(1.-cg,2.5)*disp*2.5*(.4+.6*dot(benvS(rf),vec3(.33)));}
vec3 birid(vec3 rd,vec3 n,float shift){float cs=max(dot(-rd,n),0.);vec3 film=.5+.5*cos(6.28318*(cs*1.7+shift+vec3(0.,.33,.67)));vec3 rf=reflect(rd,n);float F=.2+.8*pow(1.-cs,3.);return benv(rf)*mix(vec3(.9),film*1.5,.85)*F*.7+film*(.05+.35*max(dot(n,bkey()),0.)+.12*max(dot(n,normalize(vec3(.9,.15,-.2))),0.));}
vec3 bplastic(vec3 rd,vec3 n,vec3 base,float gloss){vec3 lk=bkey();float df=max(dot(n,lk),0.);float rim=pow(1.-max(dot(-rd,n),0.),3.);vec3 rf=reflect(rd,n);float F=.04+.96*pow(1.-max(dot(-rd,n),0.),5.);
return base*(df*WARM*1.1+INDIGO*.12*(.6-.4*n.y)+AMBER*.5*max(dot(n,normalize(vec3(.85,.15,-.2))),0.))+benv(rf)*F*gloss+rim*INDIGO*.15;}
float bm_xcross(vec3 p){float t=6.28318*APH;p.xz=brot(p.xz,.55*BP4*sin(t)+.25);p.yz=brot(p.yz,.1*BP4*sin(t*2.));float s=.7+.5*BP1,w=.07+.12*BP2,dp=.06+.1*BP3,rr=.025+.07*BP6;vec3 q1=abs(p)-vec3(w,s,dp)+rr;vec3 q2=abs(p-vec3(0.,s*.38,0.))-vec3(s*.62,w,dp)+rr;return min(length(max(q1,0.))+min(max(q1.x,max(q1.y,q1.z)),0.),length(max(q2,0.))+min(max(q2.x,max(q2.y,q2.z)),0.))-rr;}
float bocta(vec3 p,float s){p=abs(p);return (p.x+p.y+p.z-s)*.57735;}
float bm_blob(vec3 p){float t=6.28318*APH;float d=1e3;float nb=floor(BP1+.5);for(int i=0;i<7;i++){float fi=float(i);if(fi>=nb)break;vec3 c=vec3(cos(t+fi*6.28318/nb)*.8*(.3+BP3),sin(t*2.+fi*2.1)*.42*(.3+BP3),sin(t+fi*6.28318/nb+1.)*.55*(.3+BP3));d=bsmin(d,length(p-c)-(.25+.45*BP2)*(.85+.15*sin(fi*3.1+t)),.08+.7*BP4);}return d+.05*lx3*sin(p.x*7.+t)*sin(p.y*6.-t*2.)*sin(p.z*6.+t);}
float bm_torus(vec3 p){float t=6.28318*APH;p.yz=brot(p.yz,.65+.12*sin(t));p.xz=brot(p.xz,t);vec2 q=vec2(length(p.xz)-(.55+.9*BP1),p.y);float an=atan(p.z,p.x);q=brot(q,an*floor(BP3+.5)*.5+t);float w=.07+.3*BP2;return (length(max(abs(q)-vec2(w,w*(.2+.8*BP4)),0.))-.05)*.65;}
float bm_folds(vec3 p){float t=6.28318*APH;float A=.2+1.1*BP1,S=.5+1.5*BP2;vec2 q=p.xz*S;float dz=.32*sin(q.x*1.1+t)*cos(q.y*.9-t)+.22*sin(length(q+vec2(.6,.2))*2.2-t*2.)+.2*BP3*sin(q.x*3.1-q.y*2.3+t)+.06*BP3*sin(q.x*7.-q.y*5.+t*2.);return (p.y+.4-dz*A)*.5/(1.+A*S*.35);}
float bm_rings(vec3 p){float t=6.28318*APH;float d=1e3;float nr=floor(BP1+.5);float sp=.2+.14*BP2;for(int i=0;i<10;i++){float fi=float(i);if(fi>=nr)break;vec3 q=p-vec3(0.,(fi-(nr-1.)*.5)*sp,0.);q.yz=brot(q.yz,1.1*BP3*sin(t+fi*.55));q.xy=brot(q.xy,.5*BP3*sin(t*2.+fi*.4));vec2 tq=vec2(length(q.xz)-(.55+.7*BP2+.18*sin(fi*.9+t)),q.y);d=min(d,length(tq)-.085*(.6+.8*BP2)+.009*BP4*sin(atan(q.z,q.x)*64.));}return d*.85;}
float bm_fins(vec3 p){float t=6.28318*APH;float d=1e3;float nf=floor(BP1+.5);for(int i=0;i<13;i++){float fi=float(i);if(fi>=nf)break;vec3 q=p-vec3((fi-(nf-1.)*.5)*(.22+.35*BP4),0.,0.);q.xz=brot(q.xz,t*.5+fi*.38);vec3 hb=vec3(.06+.22*BP2,.4+1.2*BP3,.046);d=min(d,length(max(abs(q)-hb+.042,0.))-.042);}return d*.9;}
float bm_dunes(vec3 p){float t=6.28318*APH;vec2 q=p.xz*(.5+1.*BP2);float A=.3+1.4*BP1;float hh=(.28*sin(q.x*.9+t)*sin(q.y*.7+.5)+.18*sin(q.x*1.7-q.y*1.1-t*2.)+.18*BP3*sin(q.x*3.3+q.y*2.9+t))*A;return (p.y+1.-hh)*.5/(1.+A*.5);}
float bm_pearls(vec3 p){float t=6.28318*APH;float sp=.42+.45*BP2;vec2 id=floor(p.xz/sp+.5);vec2 q=p.xz-id*sp;float y=(.04+.4*BP3)*sin(id.x*.7+id.y*.5-t*2.);return (length(vec3(q.x,p.y-y,q.y))-min(sp*.47,.08+.24*BP1))*.9;}
float bm_crys(vec3 p){float t=6.28318*APH;float d=1e3;float nc=floor(BP1+.5);for(int i=0;i<7;i++){float fi=float(i);if(fi>=nc)break;float ang=fi*6.28318/nc+t;vec3 c=vec3(cos(ang)*(.25+1.2*BP3),(fi-(nc-1.)*.5)*.22*(.3+BP3)+.12*sin(t+fi),sin(ang)*(.2+.7*BP3));vec3 q=p-c;q.xz=brot(q.xz,t+fi);q.xy=brot(q.xy,.4+fi);d=min(d,bocta(q*vec3(1.,1.-.6*BP4,1.),.2+.3*BP2+.03*fi)*.75);}return d;}
vec3 tdirB(vec2 pp,vec3 ro,vec3 ta,float fl){vec3 f=normalize(ta-ro),rr=normalize(cross(vec3(0.,1.,0.),f)),u=cross(f,rr);return normalize(f*fl+rr*pp.x+u*pp.y);}
vec3 acam(vec2 pp,vec3 ro,vec3 ta,float fl){vec3 f=normalize(ta-ro),rr=normalize(cross(vec3(0.,1.,0.),f)),u=cross(f,rr);return normalize(f*fl+rr*pp.x+u*pp.y);}
float abox(vec3 p,vec3 b){vec3 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.);}
float abox2(vec2 p,vec2 b,float rad){vec2 q=abs(p)-b+rad;return length(max(q,0.))+min(max(q.x,q.y),0.)-rad;}
float ah1(float n){return fract(sin(n*127.1+.37)*43758.5453);}
float ah3(vec3 p){return fract(sin(dot(p,vec3(127.1,311.7,74.7))+.21)*43758.5453);}
float am_mono(vec3 q){float t=6.28318*APH;float sp=1.4+2.6*BP2;float d=q.y+1.;float nr=floor(BP4+.5);
for(int k=0;k<4;k++){float fk=float(k);if(fk>=nr)break;vec3 o=q-vec3(fk*.5*sp,0.,2.+fk*3.6);float id=clamp(floor(o.x/sp+.5),-2.,2.);o.x-=id*sp;
float hh=1.5+1.2*BP3*(.5+.5*sin(t+id*.7+fk*1.9))+.25*ah1(id*3.1+fk);float w=.2+.5*BP1;
d=min(d,abox(o-vec3(0.,-1.+hh,0.),vec3(w,hh,.18+.1*ah1(id+fk*7.)))-.012);}
return d*.9;}
vec2 am_kinC(vec3 q){float t=6.28318*APH;float s=.42+.4*BP2;float nh=floor(floor(BP1+.5)*.5);vec2 id=clamp(floor(q.xz/s+.5),vec2(-nh),vec2(nh));vec2 lq=q.xz-id*s;
float wv=mix(sin(length(id)*.75-t),sin(id.x*.55+id.y*.35-t),BP4);float y=.75*BP3*wv;return vec2(length(vec3(lq.x,q.y-y,lq.y))-s*(.16+.14*BP5),wv);}
float am_kin(vec3 q){float t=6.28318*APH;float s=.42+.4*BP2;float nh=floor(floor(BP1+.5)*.5);vec2 id=clamp(floor(q.xz/s+.5),vec2(-nh),vec2(nh));vec2 lq=q.xz-id*s;
float wv=mix(sin(length(id)*.75-t),sin(id.x*.55+id.y*.35-t),BP4);float y=.75*BP3*wv;float ds=length(vec3(lq.x,q.y-y,lq.y))-s*(.16+.14*BP5);float dw=max(length(lq)-.008,y-q.y);return min(ds,dw)*.9;}
float am_corFr(vec3 q){float D=1.3+1.8*BP2;float id=floor(q.z/D+.5);float lz=q.z-id*D;float W=1.5+.6*BP3,H=1.05;float f=abs(abox2(q.xy-vec2(0.,.15),vec2(W,H),min(W,H)*BP1*.98))-.045;return max(f,abs(lz)-.045);}
float am_cor(vec3 q){return min(am_corFr(q),q.y+.9);}
vec3 am_corL(vec3 q,float zc){float t=6.28318*APH;float D=1.3+1.8*BP2;float id=floor(q.z/D+.5)-zc;float e=.15+.85*pow(.5+.5*sin(t*2.-id*.9),3.);return mix(WARM,INDIGO*1.5,.5+.5*sin(id*1.1+t))*e;}
float am_shard(vec3 q){float t=6.28318*APH;float s=1.5-.6*BP2;vec3 id=floor(q/s+.5);vec3 l=q-id*s-(vec3(ah3(id+1.3),ah3(id+2.9),ah3(id+4.1))-.5)*s*.12;float rn=ah3(id+7.1);if(rn>.1+.6*BP1)return s*.15;
float k=(ah3(id+3.)>.5?1.:-1.)*floor(BP3*2.+.5);l.xz=brot(l.xz,rn*6.28318+t*k);l.xy=brot(l.xy,rn*3.1+sin(t+rn*6.)*.5);
vec3 hs=min(vec3(.2+.14*ah3(id+5.),.12+.12*ah3(id+9.),.005)*(.6+.8*BP4),vec3(.4))*s;return (abox(l,hs)-.004)*.6;}
float am_latW(vec3 id){float t=6.28318*APH;return .5+.5*mix(sin(length(id)*.8-t*2.),sin(dot(id,vec3(.5,.3,.4))-t),BP3);}
float am_lat(vec3 q){float s=.9+.9*BP1;vec3 id=floor(q/s+.5);vec3 l=q-id*s;float w=am_latW(id);l.xy=brot(l.xy,w*1.5708*BP4);l.yz=brot(l.yz,w*.8*BP4);float cs=s*(.04+.16*BP2)*(.25+.75*w);return (abox(l,vec3(cs))-cs*.15)*.8;}
float am_topoH(vec2 xz){float Lz=6.+20.*BP4;float an=xz.y*6.28318/Lz;float Rz=Lz/6.28318*.3;return (vfbm(vec3(xz.x*.3,cos(an)*Rz,sin(an)*Rz)+vec3(3.7,1.3,5.1))-.45)*(1.+3.*BP2)+smoothstep(.5,6.,abs(xz.x))*(1.+1.5*BP2);}
float am_topo(vec3 q){return (q.y-am_topoH(q.xz))*.45;}
float am_barS(vec3 q){float s=.35+.5*BP1;float nr=floor(BP2+.5);float hb=.6+1.6*BP4;float d=1e3;for(int k=0;k<4;k++){float fk=float(k);if(fk>=nr)break;vec3 o=q-vec3(fk*s*.5,0.,2.+fk*2.2);o.x-=floor(o.x/s+.5)*s;o.y-=clamp(o.y,-hb,hb);d=min(d,length(o)-.035);}return d;}
float am_bar(vec3 q){return min(am_barS(q),q.y+.85+1.6*BP4);}
float am_barE(vec3 q){float t=6.28318*APH;float s=.35+.5*BP1;float nr=floor(BP2+.5);float hb=.6+1.6*BP4;float pt=floor(BP3+.5);float best=1e3,e=0.;
for(int k=0;k<4;k++){float fk=float(k);if(fk>=nr)break;vec3 o=q-vec3(fk*s*.5,0.,2.+fk*2.2);float id=floor(o.x/s+.5);o.x-=id*s;vec3 o2=o;o2.y-=clamp(o2.y,-hb,hb);float dd=length(o2);
if(dd<best){best=dd;float ee=pt<.5?.5+.5*sin(id*.5-t*2.+fk*.8):pt<1.5?(.5+.5*sin(abs(id)*.8-t*2.+fk))*(.6+.4*sin(o.y*2.5-t*2.)):step(.6,ah3(vec3(id,fk,floor(APH*12.))));e=ee*ee;}}
return e;}
float am_trav(){return APH*floor(BP4+.5);}
float am_archS(vec2 p,float W,float H,float pt){float R=W*(1.+pt*1.5);float top=max(length(p-vec2(R-W,0.))-R,length(p+vec2(R-W,0.))-R);return p.y<0.?abox2(p-vec2(0.,-H*.5),vec2(W,H*.5),0.):top;}
float am_catFr(vec3 q){float D=1.4+2.*BP2;float id=floor(q.z/D+.5);float lz=q.z-id*D;float W=.75+.7*BP3;float f=abs(am_archS(q.xy-vec2(0.,.1),W,1.,BP1))-.04;return max(f,abs(lz)-.05);}
float am_cat(vec3 q){return min(am_catFr(q),q.y+.9);}
vec3 am_catL(vec3 q){float t=6.28318*APH;float D=1.4+2.*BP2;float id=floor(q.z/D+.5)-am_trav();float e=.15+.85*pow(.5+.5*sin(t*2.-id*.7),3.);return mix(WARM,AMBER,.5+.5*sin(id*.9+t))*e;}
float am_ringOne(vec3 q,float id,float D){float t=6.28318*APH;float idr=id-am_trav();vec3 l=q-vec3(0.,0.,id*D);l.yz=brot(l.yz,sin(t-idr*.6)*BP1*.9);l.xz=brot(l.xz,sin(t*2.-idr*.45)*BP1*.4);float Rr=.9+.9*BP3;return length(vec2(length(l.xy)-Rr,l.z))-(.02+.05*BP5);}
float am_ringFr(vec3 q){float D=1.+1.6*BP2;float id=floor(q.z/D+.5);return min(am_ringOne(q,id,D),min(am_ringOne(q,id-1.,D),am_ringOne(q,id+1.,D)));}
vec3 am_ringL(vec3 q){float t=6.28318*APH;float D=1.+1.6*BP2;float id=floor(q.z/D+.5)-am_trav();float e=.15+.85*pow(.5+.5*sin(t*2.-id*.8),3.);return mix(WARM,INDIGO*1.5,.5+.5*sin(id*.7+t))*e;}
float am_ngon(vec2 p,float rr,float n){float an=6.28318/n;float a=atan(p.y,p.x)+an*.5;a=mod(a,an)-an*.5;return length(p)*cos(a)-rr;}
float am_gateFr(vec3 q){float t=6.28318*APH;float D=.8+1.4*BP2;float id=floor(q.z/D+.5);float lz=q.z-id*D;float idr=id-am_trav();vec2 xy=brot(q.xy,idr*(.04+.4*BP1)+.25*sin(t));float f=abs(am_ngon(xy,.9+.8*BP3,floor(BP5+.5)))-.035;return max(f,abs(lz)-.035)*.9;}
vec3 am_gateL(vec3 q){float t=6.28318*APH;float D=.8+1.4*BP2;float id=floor(q.z/D+.5)-am_trav();float e=.15+.85*pow(.5+.5*sin(t*2.-id*.7),3.);return mix(INDIGO*1.5,WARM,.5+.5*sin(id*.45+t))*e;}
vec4 am_doorC(vec3 q){float S=3.+3.*BP4;vec2 id=floor(q.xz/S+.5);return vec4(id*S+(vec2(ah3(vec3(id,2.3)),ah3(vec3(id,3.1)))-.5)*S*.45,ah3(vec3(id,1.7)),ah3(vec3(id,4.7)));}
float am_doorFr(vec3 q){vec4 C=am_doorC(q);float S=3.+3.*BP4;if(C.z>.25+.7*BP1||abs(floor(q.x/S+.5))<.5)return .3;vec3 l=q-vec3(C.x,0.,C.y);l.xz=brot(l.xz,C.w*6.28318);float Hd=.7+.9*BP2*(.6+.4*C.w);float W=Hd*.42;float f=abs(abox2(l.xy-vec2(0.,-.9+Hd),vec2(W,Hd),W*BP3))-.03;return max(f,abs(l.z)-.03)*.8;}
float am_door(vec3 q){return min(am_doorFr(q),q.y+.9);}
vec3 am_doorL(vec3 q){float t=6.28318*APH;vec4 C=am_doorC(q);float S=3.+3.*BP4;if(C.z>.25+.7*BP1||abs(floor(q.x/S+.5))<.5)return vec3(0.);float e=.2+.8*pow(.5+.5*sin(t*(C.w>.5?1.:2.)+C.z*6.28318),3.);return mix(WARM,mix(AMBER,INDIGO*1.5,step(.65,C.z)),C.w*.6)*e;}
float am_stair(vec3 q){float rs=.1+.22*BP1,ru=.35+.6*BP2,W=.8+1.4*BP3;float id=floor(q.z/ru);float lz=q.z-(id+.5)*ru;float d1=max(max(q.y-id*rs,abs(lz)-ru*.5),abs(q.x)-W);float d2=max(max(q.y-(id+1.)*rs,abs(lz-ru)-ru*.5),abs(q.x)-W);return min(d1,d2)*.7;}
float am_stairE(vec3 q){float rs=.1+.22*BP1,ru=.35+.6*BP2,W=.8+1.4*BP3;float id=floor(q.z/ru+.5);return max(length(vec2(q.y-id*rs,q.z-id*ru)),abs(q.x)-W);}
vec3 am_stairL(vec3 q){float t=6.28318*APH;float ru=.35+.6*BP2;float id=floor(q.z/ru+.5)-am_trav();float e=.15+.85*pow(.5+.5*sin(t*2.-id*.6),3.);return mix(WARM,AMBER,.5+.5*sin(id*.5+t))*e;}
float wc_d(vec3 p){float top=-.35+.5*BP1;float prof=smoothstep(-2.,-1.2,p.y)*smoothstep(top+.15,top-.35,p.y);float n0=vfbm(p*vec3(.32,.55,.32)+vloop(.45)+vec3(2.1,0.,5.3));return clamp((n0-(.62-.3*lx2)+(top-p.y)*.15)*(2.5-1.5*BP2),0.,1.)*prof;}
float ws_d(vec3 p){float base=1.1+.8*BP3;return clamp((vfbm(p*vec3(.3,.5,.3)+vloop(.35)+vec3(7.,1.,3.))-.42+(p.y-base)*.25)*2.4,0.,1.)*smoothstep(base-.6,base+.2,p.y);}
float ws_fl(float k){float t=6.28318*APH;return pow(max(sin(t*(1.+k)+k*2.1),0.),24.)*(.6+.4*sin(t*37.*(1.+k)));}
vec3 ws_F(float k){return vec3((ah1(k*3.3+.1)-.5)*6.,1.6+.8*BP3+ah1(k*5.1+.7)*.8,5.+ah1(k*7.9+.3)*5.);}
vec3 wr_bok(vec2 q,float blur){vec3 cc=vec3(0.);float t=6.28318*APH;for(int k=0;k<3;k++){float fk=float(k);vec2 gq=q*(1.6+fk*1.1)*(1.4-.8*BP3)+vec2(fk*7.1,fk*3.3);vec2 id=floor(gq);vec2 f=fract(gq)-.5;vec2 o=(vec2(ah3(vec3(id,fk)),ah3(vec3(id,fk+5.)))-.5)*.5;float rr=.16+.14*ah3(vec3(id,fk+9.));float dd=length(f-o);float on=step(.35,ah3(vec3(id,fk+13.)));vec3 kc=mix(WARM,mix(AMBER,INDIGO*1.6,step(.6,ah3(vec3(id,fk+17.)))),ah3(vec3(id,fk+21.)));cc+=kc*on*smoothstep(rr,rr*(1.-.6*blur)-.01,dd)*(.35+.65*ah3(vec3(id,fk+3.)))*(.75+.25*sin(t*(1.+floor(ah3(vec3(id,fk+7.))*2.))+ah3(vec3(id,fk))*6.28))/(1.+fk*.6);}return cc;}
vec3 wr_drops(vec2 uv){vec2 off=vec2(0.);float m=0.;vec2 gq=uv*(9.-5.*BP2);vec2 id=floor(gq);vec2 f=fract(gq)-.5;vec2 o=(vec2(ah3(vec3(id,1.)),ah3(vec3(id,2.)))-.5)*.6;float on=step(1.-BP1*.8,ah3(vec3(id,3.)));float rr=.1+.15*ah3(vec3(id,4.));vec2 dv=f-o;float dm=smoothstep(rr,rr*.8,length(dv))*on;off+=dv/rr*dm*.35;m=max(m,dm);
float cx=uv.x*(4.-1.5*BP2);float ci=floor(cx);float fx=fract(cx)-.5;if(ah1(ci*1.7+.3)<BP4){float spd=1.+floor(ah1(ci*2.3+.1)*2.);float v=(uv.y+1.)*.5;float vd=fract(ah1(ci*4.1+.9)-APH*spd);vec2 sd=vec2(fx*1.4,(v-vd)*3.);float dr=.13+.06*ah1(ci*5.3);float sm=smoothstep(dr,dr*.75,length(sd));off+=sd/dr*sm*.4;m=max(m,sm);float tr=smoothstep(.06,.0,abs(fx))*step(0.,v-vd)*smoothstep(.3,.0,v-vd);m=max(m,tr*.8);}
return vec3(off,m);}
float wc_win(vec2 w){float Ww=.45+.5*BP1,Hw=.9+.9*BP1;vec2 c=w-vec2(1.2,.35);return c.y<Hw*.5?abox2(c,vec2(Ww,Hw*.5),0.):length(c-vec2(0.,Hw*.5))-Ww;}
vec3 wc_glassS(vec2 w){float sc=3.+7.*BP2;vec2 q=vec2(w.x+w.y,w.x-w.y)*.7071*sc;vec2 id=floor(q);float hh=ah3(vec3(id,9.));return (hh<.3?WARM:hh<.55?AMBER:hh<.8?INDIGO*1.6:mix(WARM,vec3(1.),.6))*.8;}
vec3 wc_glass(vec2 w){float sc=3.+7.*BP2;vec2 q=vec2(w.x+w.y,w.x-w.y)*.7071*sc;vec2 id=floor(q);vec2 f=fract(q)-.5;float lead=smoothstep(.42,.48,max(abs(f.x),abs(f.y)));float hh=ah3(vec3(id,9.));vec3 gc=hh<.3?WARM:hh<.55?AMBER:hh<.8?INDIGO*1.6:mix(WARM,vec3(1.),.6);return gc*(1.-lead)*(.75+.25*ah3(vec3(id,3.)));}
float wm_sp(vec3 p){float zc=APH*floor(BP4+.5)*2.;p.xy=brot(p.xy,(p.z-zc)*.25*BP3);p=mod(p+1.,2.)-1.;float d=abox(p,vec3(1.-.25*BP2));float sc=1.;float it=floor(BP1+.5);for(int i=0;i<4;i++){if(float(i)>=it)break;vec3 a3=mod(p*sc,2.)-1.;sc*=3.;vec3 rr=abs(1.-3.*abs(a3));float da=max(rr.x,rr.y),db=max(rr.y,rr.z),dc=max(rr.z,rr.x);d=max(d,(min(da,min(db,dc))-1.)/sc);}return d*.8;}
vec4 wi_c(vec3 p){float S=1.2+1.6*BP2;vec3 q=abs(mod(p+S,2.*S)-S);float nl=floor(BP1+.5);float bd=1e3,bk=0.;for(int k=0;k<12;k++){float fk=float(k);if(fk>=nl)break;vec3 lp=vec3(ah1(fk*3.1+.2),ah1(fk*5.7+.4),ah1(fk*7.3+.9))*S;float dd=length(q-lp)-(.02+.05*BP4);if(dd<bd){bd=dd;bk=fk;}}vec3 cid=floor((p+S)/(2.*S));return vec4(bd,bk,abs(cid.x)+abs(cid.y)+abs(cid.z),0.);}
float wi_m(vec3 p){return wi_c(p).x;}
vec3 wi_col(float k,float nr){float t=6.28318*APH;float tw=.35+.65*pow(.5+.5*sin(t*(1.+mod(k,3.))+k*2.4),2.);tw=mix(1.,tw,BP3);vec3 kc=mix(WARM,mix(INDIGO*1.6,AMBER,step(.5,ah1(k*9.1))),step(.45,ah1(k*4.3)));return kc*tw*pow(.82-.25*lx3,nr);}
vec3 wi_glow(vec3 q){vec4 C=wi_c(q);return wi_col(C.y,C.z)/(1.+pow(max(C.x,0.),2.)*120.);}
float wl_z(vec2 xy){float t=6.28318*APH;return 3.2+(.05+.6*BP2)*xy.x*xy.x*.35+.25*BP4*sin(xy.y*1.3+xy.x*.7+t)+.1*BP4*sin(xy.x*2.1-t*2.);}
vec3 wl_content(vec2 c){float t=6.28318*APH;float m=floor(BP3+.5);float v;if(m<.5){v=.5+.5*sin(c.x*1.3+sin(c.y*1.1+t)*1.5+t)*cos(c.y*.9-t+c.x*.4);}else if(m<1.5){v=pow(.5+.5*sin(c.y*2.5-t*2.+sin(c.x*.6)*.8),3.);}else{v=pow(.5+.5*sin(length(c-vec2(0.,.2))*3.-t*2.),4.);}return mix(mix(INDIGO*1.3,WARM,v),mix(WARM,vec3(1.),.4),pow(v,4.))*(.12+1.1*v);}
float wl_hit(vec3 ro,vec3 rd){float t=(3.2-ro.z)/rd.z;for(int i=0;i<6;i++){vec3 q=ro+rd*t;float f=q.z-wl_z(q.xy);vec3 q2=ro+rd*(t+.01);float f2=q2.z-wl_z(q2.xy);t-=f/max((f2-f)/.01,.05);}return t;}
vec3 wl_led(vec3 q,float tt){float pit=.05+.1*BP1;vec2 gq=q.xy/pit;vec2 cid=floor(gq)+.5;vec2 f=gq-cid;float pf=tt*2.2/r.y/pit;vec3 cc=wl_content(cid*pit);float dotm=smoothstep(.3+pf,.3-pf,length(f));float dm=mix(dotm,.28,smoothstep(.25,.7,pf));return cc*(dm*3.2+(1.-dm)*.02)+cc*.35*exp(-length(f)*3.)*lx2;}
float wg_ceil(vec2 xz){return .6+.8*BP2+.55*vfbm(vec3(xz*.45,1.3))+.15*vfbm(vec3(xz*1.6,4.1));}
vec3 wg_worms(vec2 xz,float tt){float t=6.28318*APH;float cs=.11;vec2 gq=xz/cs;vec2 id=floor(gq);vec3 acc=vec3(0.);for(int j=-1;j<=1;j++){for(int i=-1;i<=1;i++){vec2 cid=id+vec2(float(i),float(j));if(ah3(vec3(cid,1.))>.15+.8*BP1)continue;vec2 pos=(cid+vec2(ah3(vec3(cid,2.)),ah3(vec3(cid,3.))))*cs;float dd=length(xz-pos);float tw=mix(1.,.3+.7*pow(.5+.5*sin(t*(1.+floor(ah3(vec3(cid,4.))*3.))+ah3(vec3(cid,5.))*6.28),2.),BP3);float pw=max(.018,tt*1.6/r.y);acc+=vec3(.35,.85,.95)*tw*(1.4*exp(-dd*dd/(pw*pw))+.12*exp(-dd*24.));}}return acc;}
float wb_ph(vec2 xz){float t=6.28318*APH;return xz.y*2.6+t*floor(BP3+.5)+.4*sin(xz.x*.5);}
float wb_w(vec2 xz){return (.08+.3*BP1)*sin(wb_ph(xz))*smoothstep(.3,3.5,xz.y)+.03*vfbm(vec3(xz*.8,0.)+vloop(.3));}
float wb_s(vec2 xz){return .1*(-.5-xz.y)+.02*sin(xz.x*.7);}
float wb_h(vec2 xz){return max(wb_w(xz),wb_s(xz));}
float wd_h(vec2 xz){float w=vfbm(vec3(xz*.15,2.));float rid=1.-abs(sin(xz.x*.32+xz.y*.18+w*3.));return (pow(rid,1.5)*.9+w*.6)*(.3+1.4*BP1)-.9;}
float ww_str(vec2 uv){float s0=0.;float spd=floor(BP1+.5);for(int k=0;k<3;k++){float fk=float(k);float nc=40.+60.*BP2+fk*23.;float cx=uv.x*nc;float ci=floor(cx);float fx=fract(cx)-.5;float K=5.+fk;float rate=1.2+fk*.4;float yy=uv.y*rate+APH*K*spd+ah1(ci+fk*31.);float si=mod(floor(yy),K);float fy=fract(yy);float on=ah3(vec3(ci,si,fk));s0+=step(.35,on)*smoothstep(.5,.15,abs(fx))*(.4+.6*on)*smoothstep(0.,.25,fy)*smoothstep(1.,.5,fy)/(1.+fk*.5);}return s0;}
float wk_y(vec2 c){float t=6.28318*APH;return 1.3+(.15+.6*BP2)*mix(sin(length(c)*.9-t),sin(c.x*.6+c.y*.4-t),BP3);}
vec2 wk_id(vec3 q){float s0=.45+.4*BP1;return floor(q.xz/s0+.5)*s0;}
float wk_m(vec3 q){float s0=.45+.4*BP1;vec2 c=wk_id(q);vec2 lq=q.xz-c;float y=wk_y(c);float sl=(wk_y(c+vec2(.05,0.))-wk_y(c-vec2(.05,0.)))/.1;vec3 l=vec3(lq.x,q.y-y,lq.y);l.xy=brot(l.xy,-atan(sl));float hl=s0*(.2+.25*BP4);l.x-=clamp(l.x,-hl,hl);return (length(l)-.02)*.8;}
float wgd_m(vec3 p){float Rg=2.6;float rl=length(p);float shell=(Rg-rl)*.8;float cs=.3+.35*(1.-BP2);vec3 id=floor(p/cs+.5);vec3 cc=id*cs+(vec3(ah3(id+.1),ah3(id+.2),ah3(id+.3))-.5)*cs*.5;float cl=length(cc);if(cl<Rg-1.4*cs||cl>Rg+.6*cs||cl<.01)return min(shell,cs*.4);
vec3 ax=normalize(-cc/cl+(vec3(ah3(id+.4),ah3(id+.5),ah3(id+.6))-.5)*.6);vec3 base=cc/cl*(Rg+.05);float hgt=(.5+.5*ah3(id))*cs*(1.4+1.8*BP1);vec3 v=p-base;float u=dot(v,ax);vec3 perp=v-ax*u;vec3 b1=normalize(cross(ax,vec3(.13,1.,.37)));vec3 b2=cross(ax,b1);vec2 pv=abs(vec2(dot(perp,b1),dot(perp,b2)));float hx=max(pv.x*.866+pv.y*.5,pv.y);float wdt=cs*(.16+.1*ah3(id+.7));float rad=wdt*min(1.,(hgt-u)/(hgt*.35));return min(shell,max(hx-rad,max(-u-.3,u-hgt))*.5);}
vec3 wmb_spot(vec3 dP,vec3 Lb,float rot){vec3 nn=normalize(dP+Lb);nn.xz=brot(nn.xz,-rot);float nf=14.+26.*BP1;float th0=acos(clamp(nn.y,-1.,1.));float ph=atan(nn.z,nn.x);float ti=floor(th0/3.14159*nf)+.5;float th1=ti/nf*3.14159;float np=max(floor(sin(th1)*nf*2.),1.);float pj=(floor(ph/6.28318*np)+.5)/np*6.28318;vec3 nq=vec3(sin(th1)*cos(pj),cos(th1),sin(th1)*sin(pj));nq.xz=brot(nq.xz,rot);vec3 rr=reflect(-Lb,nq);float ca=dot(rr,dP);float sz=.00006+.0007*BP2;return vec3(exp(-(1.-ca)/sz),ah3(vec3(ti,pj,1.)),0.);}
float wsu_h(vec2 xz){float r1=1.-abs(vfbm(vec3(xz*.18,1.))*2.-1.);float r2=1.-abs(vfbm(vec3(xz*.5,3.))*2.-1.);return (pow(r1,1.5+2.*BP4)*1.6+pow(r2,2.)*.35)*(.6+1.8*BP1)-1.2;}
float wf_tr(vec3 q){float S=1.1+1.6*(1.-BP1);vec2 id=floor(q.xz/S+.5);if(abs(id.x)<.5)return min(S*.5-abs(q.x)+.02,q.y+1.);vec2 c=id*S+(vec2(ah3(vec3(id,1.)),ah3(vec3(id,2.)))-.5)*S*.3;vec2 l=q.xz-c;float rr=(.05+.13*BP2)*(.7+.6*ah3(vec3(id,3.)));float bark=.006*sin(atan(l.y,l.x)*9.+q.y*2.);return min((length(l)-rr-bark)*.85,q.y+1.);}
float cl_on(vec2 id,float lay){if(lay<.5)return 1.;if(lay<1.5)return mod(id.x+id.y,2.);if(lay<2.5)return mod(id.y,2.);return step(mod(id.x,3.),.5)*step(mod(id.y,2.),.5);}
float cl_I(vec2 id,float t,float flk,float dead,float lay,float sp,float vr){if(cl_on(id,lay)<.5)return 0.;
float h1=ah1(dot(id,vec2(7.13,3.71))),h2=ah1(dot(id,vec2(2.31,9.17))),h3=ah1(dot(id,vec2(5.7,1.9))),h4=ah1(dot(id,vec2(8.3,6.1)));
float base=h1<dead*.22?.015:(h1<dead*.6?.28+.2*h4:1.-.06*h2);
float kf=floor(1.+h3*2.)*(1.+floor(sp*2.99));float bz=.5+.5*sin(6.28318*(t*kf+h4));bz=bz*bz*(3.-2.*bz);float fade=mix(1.,.18+.82*bz,flk);
if(vr<.5){float rest=mix(1.,.4,flk);float kw=1.+floor(sp*2.99);float wv=.5+.5*sin(6.28318*(t*kw-dot(id,vec2(.09,.055))-h4*.05));wv=wv*wv*(3.-2.*wv);return base*(rest+(1.-rest)*wv);}
if(vr<1.5){float rest=mix(1.,.35,flk);float kw=1.+floor(sp*2.99);float wv=.5+.5*sin(6.28318*(t*kw-h4*.015));wv=wv*wv*(3.-2.*wv);return base*(rest+(1.-rest)*wv);}
if(vr<2.5){float rest=mix(1.,.3,flk);float kw=1.+floor(sp*2.99);float ph=fract(t*kw-(mod(id.x,12.)+mod(id.y,6.)*12.)/72.);float env=smoothstep(0.,.04,ph)*exp(-ph*6.);env=env*env*(3.-2.*env);return base*(rest+(1.-rest)*env);}
if(vr<3.5)return base;
if(vr<4.5){float rest=mix(1.,.58,flk);float pu=0.;float np=1.+floor(h4*(1.+sp*2.));
for(int j=0;j<3;j++){float fj=float(j);if(fj>=np)break;float tj=ah1(h1*31.+fj*7.3);float dd=fract(t-tj+.5)-.5;float wd=.07+.09*ah1(h3*13.+fj*5.7);float amp=.45+.55*ah1(h2*17.+fj*3.1);pu+=amp*exp(-dd*dd/(wd*wd));}
pu=min(pu,1.);pu=pu*pu*(3.-2.*pu);
return base*(rest+(1.-rest)*pu);}
if(vr<5.5)return base*fade;
float s0=.06+.78*h3,du=.03+.13*h4;float ev=step(h2,flk*.55)*step(s0,t)*step(t,s0+du);float k=1.+sp*3.;
float st=step(.48,ah1(floor(t*240.*k)+h1*97.))*mix(.2,1.,ah1(floor(t*70.*k)+h3*31.));float settle=smoothstep(s0+du*.6,s0+du,t);
float I=mix(base,mix(base*st,base,settle),ev);
float s1=.08+.84*h4;I*=1.-step(h2,flk)*step(abs(t-s1),.004+.004*h3)*.8;
I*=1.-.035*flk*ah1(floor(t*900.*k)+h2*13.);return I;}
vec3 cl_sky(vec2 p,float t){float ta=6.28318*t;vec2 o=vec2(cos(ta),sin(ta))*.16;float c1=fbm(p*.8+o+1.3),c2=fbm(p*1.9-o*1.3+5.1);float cl=smoothstep(.42,.78,c1*.72+c2*.34);
vec3 bl=mix(vec3(.2,.44,.9),vec3(.5,.72,1.),smoothstep(-1.2,1.2,p.y+.3*p.x));return mix(bl,vec3(.96,.97,1.),cl);}
vec3 cl_rays(vec2 p,float t,vec3 tint){float ta=6.28318*t;vec2 sc=vec2(.35*cos(ta),.9+.15*sin(ta));vec2 d=p-sc;float an=atan(d.x,-d.y);float dl=length(d);
float ry=fbm(vec2(an*7.,dl*.4)+vec2(cos(ta),sin(ta))*.3);ry=pow(smoothstep(.35,.85,ry),1.6);return vec3(.004,.005,.008)+tint*ry*exp(-dl*.35)*1.1+tint*.03*exp(-dl*1.5);}
vec3 cl_grad(vec2 p,float t){float ta=6.28318*t;float w=.5+.5*sin(dot(p,vec2(.7,.45))*1.6+ta);float w2=.5+.5*sin(dot(p,vec2(-.4,.8))*1.1-ta+1.3);
return mix(mix(vec3(.18,.32,.95),vec3(.95,.32,.55),w),vec3(.45,.25,.9),w2*.45);}
vec3 cl_ceiling(vec2 pp,float t,float k,float lay,float flk,float dead,float warm,float sp,float vr,float glw,float bri){
vec2 q=pp*k*.5;vec2 id=floor(q),f=fract(q)-.5;float gw=.022;float m=max(abs(f.x),abs(f.y));
vec3 tint=vec3(.72,.92,1.);float I=cl_I(id,t,flk,dead,lay,sp,vr);float on=cl_on(id,lay);
float inner=smoothstep(.5-gw,.5-gw-.005,m);float lens=smoothstep(.5-gw-.01,.5-gw-.026,m);
float tubes=exp(-pow((f.y-.16)/.2,2.))+exp(-pow((f.y+.16)/.2,2.));float ctr=1.-dot(f,f)*1.6;float ends=smoothstep(.5,.3,abs(f.x));
float pr=.96+.04*sin(f.x*190.)*sin(f.y*190.);
vec3 off=vec3(.075,.095,.11)*(.9+.2*fbm(q*5.+id));vec3 glowc=tint*(.5+.16*tubes*ends+.38*ctr)*pr*(.55+bri*.65);
vec3 lit=mix(off,glowc,clamp(I,0.,1.))+tint*max(I-1.,0.)*.3;
if(warm>.5){vec3 bh=warm<1.5?mix(cl_sky(pp,t),vec3(.88,.94,1.),.22):warm<2.5?cl_rays(pp,t,tint):mix(cl_grad(pp,t),vec3(.9,.92,1.),.2);float fr=warm>1.5&&warm<2.5?1.:pr;lit=bh*fr*(.5+.6*I)*(.6+bri*.6)+tint*I*(warm>1.5&&warm<2.5?.02:.08);}
vec3 tile=vec3(.05,.064,.075)*(.92+.16*fbm(q*9.+id*1.7))*(1.-.2*smoothstep(.40,.48,m));
float gs=0.,gw2=0.;for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 o=vec2(float(x),float(y));float In=cl_I(id+o,t,flk,dead,lay,sp,vr);vec2 dd=max(abs(f-o)-(.5-gw),0.);float dl=length(dd);gs+=In*exp(-dl*(60.-30.*glw));}
vec3 pan=on>.5?lit*lens+mix(off*.7,tint*.3,I)*(inner-lens):tile*inner*(1.+gs*.6);
vec3 bar=vec3(.016,.019,.023)*(1.-inner)+tint*gs*.1*glw*(1.-inner);return pan+bar;}
vec3 em_c(vec3 h,float I){return 1.-exp(-max(I,0.)*(h*2.6+.015));}
vec3 em_fam(float f,float t){vec3 A,B;f=floor(mod(f+.5,7.));
if(f<.5){A=vec3(1.,.08,.55);B=vec3(.25,.3,1.);}else if(f<1.5){A=vec3(1.,.16,.04);B=vec3(1.,.5,.07);}
else if(f<2.5){A=vec3(.1,1.,.38);B=vec3(.08,.8,1.);}else if(f<3.5){A=vec3(.12,.5,1.);B=vec3(.38,.24,1.);}
else if(f<4.5){A=vec3(1.,.46,.07);B=vec3(1.,.78,.22);}else if(f<5.5){A=vec3(1.,.14,.36);B=vec3(.66,.2,1.);}
else{A=vec3(.62,.75,1.);B=vec3(.9,.86,1.);}return mix(A,B,clamp(t,0.,1.));}
vec3 em_ring(float t,vec3 A,vec3 B){vec3 s0=A*.9,s1=mix(A,vec3(1.),.55),s2=vec3(.97,.96,.94),s3=B*.9,s4=B*.22,s5=vec3(.008);float x=fract(t)*6.;float i=floor(x),f=smoothstep(0.,1.,fract(x));
vec3 c0=i<.5?s0:i<1.5?s1:i<2.5?s2:i<3.5?s3:i<4.5?s4:s5;vec3 c1=i<.5?s1:i<1.5?s2:i<2.5?s3:i<3.5?s4:i<4.5?s5:s0;return mix(c0,c1,f);}
float rg_spin(float id,float v){float m=floor((ah1(id*3.7)-.5)*(2.+4.*v)+.5);return abs(m)<.5?1.:m;}
vec3 rg_core(float rr,float k){return vec3(1.,.97,.93)*exp(-rr*rr*(25.+90.*(1.-k)))*(.25+.9*k);}
vec3 rg_env(vec3 d,float f6,float tA){vec3 A=em_fam(f6,1.),K=em_fam(f6,0.);vec3 e=mix(A*.012,A*.32,smoothstep(-.6,.9,d.y));
vec3 sb=normalize(vec3(-.45+.28*cos(tA),.62,.62+.1*sin(tA)));float s1=dot(d,sb);e+=vec3(1.)*smoothstep(.86,.965,s1)*2.4+A*smoothstep(.45,.9,s1)*.45;
vec3 kk=normalize(vec3(.78,-.22+.2*sin(tA),.58));e+=K*smoothstep(.87,.97,dot(d,kk))*2.2;return e;}
vec3 rg_glass(vec3 n,vec3 refr,float f6,float tA,float film){n=normalize(n);float F=.04+.96*pow(1.-clamp(n.z,0.,1.),5.);vec3 e=rg_env(reflect(vec3(0.,0.,-1.),n),f6,tA);
vec3 tf=.62+.38*cos(6.28318*(film*1.6*(1.25-n.z)*vec3(1.,1.18,1.36)+vec3(0.,.33,.67)));return refr*(1.-F)+e*mix(vec3(1.),tf,clamp(film,0.,1.))*(F+.07);}
vec3 rg_bev(vec2 u,vec2 ax,vec2 ay,float gap,float bw){vec2 q=abs(u);float m=max(q.x,q.y);float sl=smoothstep(.5-gap-bw,.5-gap,m);vec2 dir=q.x>q.y?ax*sign(u.x):ay*sign(u.y);return vec3(dir*sl*1.3,1.);}
#define XRED vec3(.78,.06,.08)
#define XGRN vec3(.04,.30,.15)
#define XGOLD vec3(1.,.70,.28)
#define XSIL vec3(.78,.84,.96)
#define XICE vec3(.42,.62,1.)
float xhz(vec2 p,float sc,float ph){vec2 d=vec2(EO(APH+ph),EO(APH*2.+ph+.3))*.25;return fbm(p*sc+d+seed);}
float xbk(vec2 q,float R,float soft){float d=length(q)/R;return smoothstep(1.+soft,1.-soft*.4,d)*(.82+.22*smoothstep(.6,1.,d));}
float xsnow0(vec2 p,float sc,float K,float dens,float sz,float sway,float sd,float T){vec2 q=p*sc;q.y+=T*K;vec2 i0=floor(q),f0=fract(q);float v=0.;
for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 o=vec2(float(x),float(y));vec2 id=i0+o;float r0=h(id+sd);if(r0>dens)continue;vec2 c=o+vec2(h(id+sd+1.),h(id+sd+2.))+vec2(sin(ATH+r0*30.)*sway,0.);float d=length(f0-c);float s=sz*(.5+h(id+sd+3.));v+=smoothstep(s,s*.15,d);}return v;}
// loops closed (Matthew 2026-11-21): the flakes scroll a whole number of cells, which lands on different flakes, so the last 15% of the loop fades into the start
float xsnow(vec2 p,float sc,float K,float dens,float sz,float sway,float sd){float v=xsnow0(p,sc,K,dens,sz,sway,sd,APH);float w=smoothstep(.85,1.,th/6.28318);if(w>0.)v=mix(v,xsnow0(p,sc,K,dens,sz,sway,sd,APH-cyc),w);return v;}
float xglint(vec2 g,float cell,float dens,float k,float sd){vec2 q=g/cell;vec2 i0=floor(q),f0=fract(q);float r0=h(i0+sd);if(r0>dens)return 0.;vec2 c=vec2(h(i0+sd+1.),h(i0+sd+2.))*.6+.2;float d=length(f0-c);float tw=pow(max(0.,sin(ATH*k+r0*40.)),14.);vec2 e=abs(f0-c);float star=smoothstep(.02,0.,min(e.x,e.y))*smoothstep(.45,0.,d);return (smoothstep(.1,0.,d)+star*.6)*tw;}
vec3 xnrm(vec2 p,float sc,float amp,vec2 fl){float e=.004;float f=fbm(p*sc+fl+seed),fx=fbm((p+vec2(e,0.))*sc+fl+seed),fy=fbm((p+vec2(0.,e))*sc+fl+seed);return normalize(vec3((fx-f)*amp,(fy-f)*amp,e*50.));}
float xrdg(vec2 p){return 1.-abs(fbm(p+seed)*2.-1.);}
vec3 xcrn(vec2 p,float sc,float amp){float e=.003;float f=xrdg(p*sc),fx=xrdg((p+vec2(e,0.))*sc),fy=xrdg((p+vec2(0.,e))*sc);return normalize(vec3((fx-f)*amp,(fy-f)*amp,e*40.));}
vec3 xlights(vec2 p,float n0,float R,float soft,float sd,float drift){vec3 b=vec3(0.);for(int i=0;i<40;i++){float fi=float(i);if(fi>=n0)break;float r0=h(vec2(fi,sd)),r1=h(vec2(fi+3.,sd)),r2=h(vec2(fi+6.,sd)),r3=h(vec2(fi+9.,sd));
vec2 c0=vec2((r0-.5)*2.3*r.x/r.y,(r1-.5)*2.1)+vec2(EO(APH+r3),EO(APH*2.+r3*3.))*vec2(.08,.05)*drift;vec3 t=r2<.33?XRED*1.3:r2<.66?XGOLD:mix(XGRN*2.,XSIL,.35);b+=t*xbk(p-c0,R*(.5+r3),soft)*(.45+.25*sin(ATH*2.+r0*20.));}return b;}
#define XT 6.28318
float xdisc(vec2 q,float R,float soft){float d=length(q)/R;float f=smoothstep(1.,1.-soft,d);return f*(.72+.42*smoothstep(1.-soft*1.8,1.-soft*.3,d));}
float xline(float dx,float w,float b){float s=w*w+b*b;return exp(-dx*dx/s)*w/sqrt(s);}
vec3 xwarm(float r,float w){vec3 c0=r<.25?vec3(1.,.56,.24):r<.5?vec3(1.,.74,.44):r<.75?vec3(1.,.38,.16):vec3(1.,.88,.7);return mix(c0,mix(c0,vec3(.85,.9,1.),.6),1.-w);}
float xseg(vec2 p,vec2 a,vec2 b){vec2 pa=p-a,ba=b-a;float t=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);return length(pa-ba*t);}
#define ALT 6.28318
vec3 alAgx(vec3 c){c=max(mat3(0.4357436,0.1036029,0.0813326,0.3358827,0.6418290,0.1682055,0.0915894,0.1180628,0.6196945)*max(c,vec3(0.)),vec3(1e-10));c=clamp((log2(c)-(-12.526536))/16.399406,0.,1.);c=clamp(0.657957+(c-0.657957)*1.295913,0.,1.);vec3 x2=c*c,x4=x2*x2;c=15.5*x4*x2-40.14*x4*c+31.96*x4-6.868*x2*c+.4298*x2+.1191*c-.00232;c=mat3(2.1147558,-0.2668704,-0.1942583,-1.0265410,1.3087915,-0.2771546,-0.1102426,-0.0669645,1.4464052)*pow(max(c,vec3(0.)),vec3(2.2));return pow(clamp(c,0.,1.),vec3(0.441431));}
vec3 alLook(vec3 c,float k){vec3 s=c*c*(3.-2.*c);return clamp(mix(c,s,k),0.,1.);}
float alLine(float dx,float w,float b,float px){float s=sqrt(b*b+px*px);float hw=w+s*.5;return clamp((hw-abs(dx))/max(s,1e-5)+.5,0.,1.)*w/hw;}
float alWrap(float v,float lo,float span){return lo+mod(v-lo,span);}
float alH(float a,float b){return h(vec2(a,b));}
float alPsf(float r2,float a,float b){return .6*exp(-r2/(a*a))/(a*a)+.4*exp(-r2/(b*b))/(b*b);}
float alPsf1(float x,float a){return exp(-x*x/(a*a))/a;}
void alRay(inout vec3 lin,inout vec3 halo,float rr,float an,vec4 s,float w,float k,vec3 cc,float E,float t,float K,float px,float GA){
float df=mod(s.z+1.-33.*k*t,33.)-1.;if(df<.1)return;float dn=max(df-s.w,.1);float rf=K*s.y/df,rn=K*s.y/dn;if(rr<rf-px*3.||rr>rn+px*3.)return;
float da=an-s.x;float cs=cos(da);if(cs<0.)return;float dp=rr*sin(da);float d=K*s.y/max(rr,1e-5);float v=clamp((df-d)/s.w,0.,1.);float rmp=v<.4?v/.4*.25:.25+.75*(v-.4)/.6;
float ww=K*w/clamp(d,dn,df);float m=alLine(abs(dp),ww,0.,px)*smoothstep(rf-px,rf+px,rr)*smoothstep(rn+px,rn-px,rr);lin+=cc*E*rmp*m;halo+=cc*E*rmp*ww*alPsf1(dp,GA)*.18*smoothstep(rf-GA,rf,rr)*smoothstep(rn+GA,rn,rr);}
void alSeg(inout vec3 lin,inout vec3 halo,vec2 pp,vec3 A,vec3 B,float w,float mode,vec3 cc,float E,float K,float K2,float FOC,float fb,float px,float GA,float nzv){
vec2 sa=K*A.xy/A.z,sb=K*B.xy/B.z,ba=sb-sa;float L2=max(dot(ba,ba),1e-10),Lp=sqrt(L2);float t=dot(pp-sa,ba)/L2;float dpn=(ba.x*(pp.y-sa.y)-ba.y*(pp.x-sa.x))/Lp;
float d=mix(A.z,B.z,clamp(t,0.,1.));float rc=K2*abs(d-FOC)/d*fb;float ww=K*w/d;if(abs(dpn)>ww+rc+GA*2.+px*2.)return;
float em=smoothstep(-rc-px,rc+px,t*Lp)*smoothstep(-rc-px,rc+px,(1.-t)*Lp);float v=clamp(t,0.,1.);float r;
if(mode<.5){r=v<.2?v/.2*.25:.25+.75*clamp((v-.2)/.77,0.,1.);}
else{float uw=clamp(dpn/(2.*ww)+.5,0.,1.);float ru=uw<.5?uw*.5:.25+.75*(uw-.5)/.5;r=mix(.375,ru,clamp(ww/px-1.,0.,1.))*nzv;}
float m=alLine(abs(dpn),ww,rc,px)*em;lin+=cc*E*r*m;halo+=cc*E*r*ww*alPsf1(dpn,GA+rc)*smoothstep(-GA,GA,t*Lp)*smoothstep(-GA,GA,(1.-t)*Lp)*.3;}
#define SF(a,b,c,d,e,f2,w,wz,k) {float dz=mod(wz+7.5-20.*k*APH*mot,20.)-7.5-wz;alSeg(lin,halo,pp,vec3(a,b,c)+AZ*dz,vec3(d,e,f2)+AZ*dz,w,0.,alCC,alEE,K,K2,FOC,fb,px,GA,1.);}
#define TH(a,b,c,d,e,f2,w,amp,ph,k,rw) alSeg(lin,halo,pp,vec3(a,b,c),vec3(d,e,f2)+AX*(sin(ALT*(k*APH+ph))*amp*mot),w,1.,alCC,alEE,K,K2,FOC,fb,px,GA,rw<.5?nz0:rw<1.5?nz1:rw<2.5?nz2:nz3);
#define LS(a,b,c,d,e,k) alRay(lin,halo,rr,an,vec4(a,b,c,d),e,k,alCC,alEE,APH,K,px,GA)
void alOrb(inout vec3 lin,inout vec3 halo,vec2 pp,vec3 P,float R,vec3 cc,float E,float K,float K2,float FOC,float fb,float px,float DSP,float GA,float GB){
float d=P.z;vec2 c0=K*P.xy/d;float ro=K*R/d;float rc=K2*abs(d-FOC)/d*fb;float rd=sqrt(ro*ro+rc*rc+px*px*.25);float dist=length(pp-c0);if(dist>rd+(GB+rd)*2.2)return;
float e=E*ro*ro/(rd*rd);float sf=px*1.2+rd*.05;
lin+=cc*e*vec3(smoothstep(rd*(1.+DSP)+sf,rd*(1.+DSP)-sf,dist),smoothstep(rd+sf,rd-sf,dist),smoothstep(rd*(1.-DSP)+sf,rd*(1.-DSP)-sf,dist))*(.92+.1*smoothstep(rd*.6,rd,dist));
halo+=cc*E*ro*ro*alPsf(dist*dist,GA+rd*.6,GB+rd);}
vec3 alRot(vec3 p,vec3 c,vec3 n,float a){vec3 q=p-c;float cs=cos(a),sn=sin(a);return c+q*cs+cross(n,q)*sn+n*dot(n,q)*(1.-cs);}
float alErf(float x){float x2=x*x;float t=sqrt(1.-exp(-x2*(1.2732+.147*x2)/(1.+.147*x2)));return x<0.?-t:t;}
float alPu(float k,float ph,float dp,float pw){return 1.-dp*pow(.5-.5*cos(ALT*(k*APH+ph)),pw);}
void alO2(inout vec3 lin,inout vec3 halo,vec2 pp,vec3 P,float R,vec3 cc,float E,float K,float K2,float FOC,float fb,float px,float DSP,float GA,float GB,float WA,float WB,float GT,float SK,float W0,float far,float rcut,vec3 SQ){
float d=P.z;if(d<.05)return;vec2 c0=K*P.xy/d;float ro=K*R/d;float rc=K2*abs(d-FOC)/d*fb;float rd=sqrt(ro*ro+rc*rc+px*px*.25);float dist=length(pp-c0);
float a=sqrt(GA*GA+rd*rd);float rn=rd+a*3.;float bf=sqrt(GB*GB+rd*rd);if(dist>max(max(rn,far>0.?rcut:0.),SQ.x>0.?rn+SQ.y*7.:0.))return;float w=E*ro*ro;float e=w/(rd*rd);float gT=max(e-GT,0.)/max(e,1e-6);
if(SQ.x>0.){vec2 q=abs(pp-c0);float sg=max(rd*.8,px*.7);float gS=max(e-SQ.z,0.)/max(e,1e-6);halo+=cc*(w*gS*SQ.x/sg)*(exp(-q.x/SQ.y-q.y*q.y/(sg*sg))+exp(-q.y/SQ.y-q.x*q.x/(sg*sg)));}
w*=gT;
if(dist<rn){float sf=px*1.2+rd*.05;
lin+=cc*e*vec3(smoothstep(rd*(1.+DSP)+sf,rd*(1.+DSP)-sf,dist),smoothstep(rd+sf,rd-sf,dist),smoothstep(rd*(1.-DSP)+sf,rd*(1.-DSP)-sf,dist))*(.92+.1*smoothstep(rd*.6,rd,dist))*(SK+W0*gT);
halo+=cc*w*WA*exp(-dist*dist/(a*a))/(a*a);}
if(far>0.)halo+=cc*w*WB*exp(-dist*dist/(bf*bf))/(bf*bf)*smoothstep(rcut,rcut*.55,dist);}
float alWs(float i,float A,float G){return fract(fract(i*A)+fract(i*i*G));}
float alRmp(float v,vec4 q,vec2 r2){return v<q.y?mix(q.x,r2.x,clamp((v-0.)/max(q.y,1e-4),0.,1.)):mix(r2.x,r2.y,clamp((v-q.y)/max(q.z-q.y,1e-4),0.,1.));}
float alGw(float tl,float Lp,float b,vec4 rq,vec2 rv){float e0=alErf(tl/b),e1=alErf((tl-rq.y*Lp)/b),e2=alErf((tl-rq.z*Lp)/b),e3=alErf((tl-Lp)/b);return .5*((rq.x+rv.x)*.5*(e0-e1)+(rv.x+rv.y)*.5*(e1-e2)+rv.y*(e2-e3));}
void alRb(inout vec3 lin,inout vec3 halo,vec2 pp,vec3 A,vec3 B,float w,vec4 rq,vec2 rv,vec3 cc,float E,float K,float K2,float FOC,float fb,float px,float GA,float GB,float WA,float WB,float GT,float SK,float W0,float far){
vec2 sa=K*A.xy/A.z,sb=K*B.xy/B.z,ba=sb-sa;float L2=max(dot(ba,ba),1e-10),Lp=sqrt(L2);float t=dot(pp-sa,ba)/L2;float dpn=abs(ba.x*(pp.y-sa.y)-ba.y*(pp.x-sa.x))/Lp;
float d=mix(A.z,B.z,clamp(t,0.,1.));float rc=K2*abs(d-FOC)/d*fb;float ww=K*w/d;float bf=sqrt(GB*GB+rc*rc);if(dpn>max(ww+rc+GA*3.+px*2.,far>0.?bf*2.4:0.))return;
float r=alRmp(clamp(t,0.,1.),rq,rv);float vp=E*r*min(1.,2.*ww/px);float gT=max(vp-GT,0.)/max(vp,1e-6);float el=E*r*2.*ww*.3183*gT;float tl=t*Lp,tr=(1.-t)*Lp;float vq=E*max(rq.x,rv.y)*min(1.,2.*ww/px);float eg=E*2.*ww*.3183*max(vq-GT,0.)/max(vq,1e-6);
float m=alLine(dpn,ww,rc,px)*smoothstep(-rc-px,rc+px,tl)*smoothstep(-rc-px,rc+px,tr);lin+=cc*E*r*m*(SK+W0*gT);float a=sqrt(GA*GA+rc*rc);
halo+=cc*eg*WA*1.7725*exp(-dpn*dpn/(a*a))/a*alGw(tl,Lp,a,rq,rv);
if(far>0.)halo+=cc*eg*WB*1.7725*exp(-dpn*dpn/(bf*bf))/bf*alGw(tl,Lp,bf,rq,rv);}
float rvH(float n){return fract(sin(n*127.1)*43758.5453);}
float rvH2(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float rvLine(float d,float w,float px){return smoothstep(w+px,max(w-px,0.),d);}
// distance (world units) to an arch outline: legs from the floor (y=-1) to the spring line (y=.4), then a round, pointed or flat top
float rvArch(vec2 p,float sh,float W){
if(sh<.5){if(p.y<.4)return max(abs(abs(p.x)-W),-1.-p.y);return abs(length(p-vec2(0.,.4))-W);}
if(sh<1.5){if(p.y<.4)return max(abs(abs(p.x)-W),-1.-p.y);float R=1.6*W;vec2 c=vec2(-sign(p.x)*.6*W,.4);float ap=.4+sqrt(R*R-.36*W*W);return p.y>ap?length(p-vec2(0.,ap)):abs(length(p-c)-R);}
float T=.4+W*.8;vec2 c=vec2(0.,(T-1.)*.5);vec2 hb=vec2(W,(T+1.)*.5);vec2 dq=abs(p-c)-hb;return max(abs(length(max(dq,0.))+min(max(dq.x,dq.y),0.)),-1.-p.y);}
// own refraction: the Studio has a uniform called refract (a finish control), which hides the built-in
vec3 srRefr(vec3 I,vec3 N,float eta){float d=dot(N,I);float k=1.-eta*eta*(1.-d*d);if(k<0.)return vec3(0.);return eta*I-(eta*d+sqrt(k))*N;}
float srF(float c,float n){float r0=(1.-n)/(1.+n);r0*=r0;return r0+(1.-r0)*pow(1.-clamp(c,0.,1.),5.);}
// distance to a rounded box (half size b, corner radius rr) and its normal
float srBox(vec3 p,vec3 b,float rr){vec3 q=abs(p)-b+rr;return length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.)-rr;}
vec3 srBoxN(vec3 p,vec3 b,float rr){vec2 e=vec2(.002,0.);return normalize(vec3(srBox(p+e.xyy,b,rr)-srBox(p-e.xyy,b,rr),srBox(p+e.yxy,b,rr)-srBox(p-e.yxy,b,rr),srBox(p+e.yyx,b,rr)-srBox(p-e.yyx,b,rr)));}
// ray / box slab test (box centred at 0): entry and exit distance
vec2 srSlab(vec3 ro,vec3 rd,vec3 b){vec3 m=1./rd;vec3 n=m*ro;vec3 k=abs(m)*b;vec3 t1=-n-k,t2=-n+k;return vec2(max(max(t1.x,t1.y),t1.z),min(min(t2.x,t2.y),t2.z));}
// distance to the nearest edge of a box (b = half size) from a point on its surface: the middle of the three face distances
float srEdge(vec3 p,vec3 b){vec3 q=max(b-abs(p),0.);return q.x+q.y+q.z-min(q.x,min(q.y,q.z))-max(q.x,max(q.y,q.z));}
// a soft glowing card (sigmotion.py soft_card): plane at c with normal n and axes ux/uy, w x h, glowing as a quadratic sphere
// to the power 1.6 that reaches nothing at its edges, so glass mirrors it as a sheen and never as a shape. Both faces glow.
vec3 srCard(vec3 ro,vec3 rd,vec3 c,vec3 n,vec3 ux,vec3 uy,float w,float h,vec3 L){float dn=dot(rd,n);if(abs(dn)<1e-5)return vec3(0.);
float t=dot(c-ro,n)/dn;if(t<0.)return vec3(0.);vec3 p=ro+rd*t-c;float u=dot(p,ux)/(w*.5),v=dot(p,uy)/(h*.5);return L*pow(max(.75-u*u-v*v,0.),1.6);}
vec4 sfT_s0(float k,out float lo){lo=0.;
if(k<4268.5){
if(k<4067.5){
if(k<3884.5){
if(k<3790.5){
if(abs(k-3777.0)<.5){lo=-1.0;return vec4(6.773,3.725,4.402,0.1062);}
if(abs(k-3784.0)<.5){lo=-1.0;return vec4(8.495,2.548,2.973,0.5978);}
if(abs(k-3787.0)<.5){lo=-1.0;return vec4(2.945,11.046,14.727,0.3031);}
}else{
if(k<3874.5){
if(abs(k-3791.0)<.5){lo=-1.0;return vec4(1.982,7.434,9.912,0.5279);}
if(abs(k-3874.0)<.5){lo=-1.0;return vec4(11.832,6.508,7.691,0.7562);}
}else{
if(abs(k-3875.0)<.5){lo=-1.0;return vec4(1.982,7.434,9.912,0.2304);}
if(abs(k-3882.0)<.5){lo=-1.0;return vec4(1.632,6.12,8.161,0.7391);}
}
}
}else{
if(k<3971.5){
if(k<3886.5){
if(abs(k-3885.0)<.5){lo=-1.0;return vec4(10.674,5.871,6.938,0.9548);}
if(abs(k-3886.0)<.5){lo=-1.0;return vec4(2.829,10.608,14.144,0.9008);}
}else{
if(abs(k-3887.0)<.5){lo=-1.0;return vec4(11.39,3.417,3.987,0.4719);}
if(abs(k-3969.0)<.5){lo=-1.0;return vec4(14.222,4.266,4.978,0.7773);}
}
}else{
if(k<3974.5){
if(abs(k-3972.0)<.5){lo=-1.0;return vec4(11.832,6.508,7.691,0.4503);}
if(abs(k-3974.0)<.5){lo=-1.0;return vec4(11.232,3.37,3.931,0.4846);}
}else{
if(abs(k-3975.0)<.5){lo=-1.0;return vec4(6.11,1.833,2.138,0.5151);}
if(abs(k-4067.0)<.5){lo=-1.0;return vec4(8.495,2.548,2.973,0.8988);}
}
}
}
}else{
if(k<4164.5){
if(k<4073.5){
if(abs(k-4068.0)<.5){lo=-1.0;return vec4(1.9,7.126,9.501,0.4284);}
if(abs(k-4071.0)<.5){lo=-1.0;return vec4(2.945,11.046,14.727,0.674);}
if(abs(k-4072.0)<.5){lo=-1.0;return vec4(11.048,3.314,3.867,0.7427);}
}else{
if(k<4077.5){
if(abs(k-4074.0)<.5){lo=-1.0;return vec4(2.208,8.279,11.039,0.8758);}
if(abs(k-4075.0)<.5){lo=-1.0;return vec4(11.048,3.314,3.867,0.8324);}
}else{
if(abs(k-4078.0)<.5){lo=-1.0;return vec4(8.213,2.464,2.874,0.9949);}
if(abs(k-4162.0)<.5){lo=-1.0;return vec4(2.208,8.279,11.039,0.3739);}
}
}
}else{
if(k<4256.5){
if(k<4169.5){
if(abs(k-4165.0)<.5){lo=-1.0;return vec4(10.674,5.871,6.938,0.0141);}
if(abs(k-4166.0)<.5){lo=-1.0;return vec4(1.632,6.12,8.161,0.028);}
}else{
if(abs(k-4170.0)<.5){lo=-1.0;return vec4(6.11,1.833,2.138,0.4304);}
if(abs(k-4172.0)<.5){lo=-1.0;return vec4(1.972,7.396,9.861,0.5557);}
}
}else{
if(k<4261.5){
if(abs(k-4257.0)<.5){lo=-1.0;return vec4(14.222,4.266,4.978,0.3225);}
if(abs(k-4261.0)<.5){lo=-1.0;return vec4(6.915,3.803,4.495,0.0409);}
}else{
if(abs(k-4262.0)<.5){lo=-1.0;return vec4(11.048,3.314,3.867,0.5985);}
if(abs(k-4268.0)<.5){lo=-1.0;return vec4(6.773,3.725,4.402,0.0359);}
}
}
}
}
}else{
if(k<4644.5){
if(k<4460.5){
if(k<4353.5){
if(abs(k-4269.0)<.5){lo=-1.0;return vec4(11.232,3.37,3.931,0.5064);}
if(abs(k-4271.0)<.5){lo=-1.0;return vec4(12.576,3.773,4.401,0.684);}
if(abs(k-4353.0)<.5){lo=-1.0;return vec4(11.048,3.314,3.867,0.9622);}
}else{
if(k<4362.5){
if(abs(k-4354.0)<.5){lo=-1.0;return vec4(6.209,3.415,4.036,0.0089);}
if(abs(k-4362.0)<.5){lo=-1.0;return vec4(2.208,8.279,11.039,0.8712);}
}else{
if(abs(k-4363.0)<.5){lo=-1.0;return vec4(1.329,4.983,6.644,0.9736);}
if(abs(k-4367.0)<.5){lo=-1.0;return vec4(14.222,4.266,4.978,0.3311);}
}
}
}else{
if(k<4550.5){
if(k<4547.5){
if(abs(k-4461.0)<.5){lo=-1.0;return vec4(10.674,5.871,6.938,0.0988);}
if(abs(k-4545.0)<.5){lo=-1.0;return vec4(2.443,9.161,12.215,0.5588);}
}else{
if(abs(k-4548.0)<.5){lo=-1.0;return vec4(8.213,2.464,2.874,0.1308);}
if(abs(k-4550.0)<.5){lo=-1.0;return vec4(2.829,10.608,14.144,0.801);}
}
}else{
if(k<4555.5){
if(abs(k-4551.0)<.5){lo=-1.0;return vec4(13.34,7.337,8.671,0.3194);}
if(abs(k-4553.0)<.5){lo=-1.0;return vec4(8.213,2.464,2.874,0.8951);}
}else{
if(abs(k-4556.0)<.5){lo=-1.0;return vec4(2.829,10.608,14.144,0.1589);}
if(abs(k-4558.0)<.5){lo=-1.0;return vec4(8.213,2.464,2.874,0.2211);}
}
}
}
}else{
if(k<4749.5){
if(k<4738.5){
if(k<4651.5){
if(abs(k-4645.0)<.5){lo=-1.0;return vec4(1.982,7.434,9.912,0.8298);}
if(abs(k-4649.0)<.5){lo=-1.0;return vec4(6.773,3.725,4.402,0.4491);}
}else{
if(abs(k-4652.0)<.5){lo=-1.0;return vec4(6.209,3.415,4.036,0.2151);}
if(abs(k-4738.0)<.5){lo=-1.0;return vec4(1.972,7.396,9.861,0.6087);}
}
}else{
if(k<4745.5){
if(abs(k-4739.0)<.5){lo=-1.0;return vec4(2.443,9.161,12.215,0.2037);}
if(abs(k-4742.0)<.5){lo=-1.0;return vec4(1.329,4.983,6.644,0.4052);}
}else{
if(abs(k-4746.0)<.5){lo=-1.0;return vec4(2.208,8.279,11.039,0.6761);}
if(abs(k-4748.0)<.5){lo=-1.0;return vec4(2.829,10.608,14.144,0.7811);}
}
}
}else{
if(k<4838.5){
if(k<4832.5){
if(abs(k-4750.0)<.5){lo=-1.0;return vec4(6.915,3.803,4.495,0.4787);}
if(abs(k-4751.0)<.5){lo=-1.0;return vec4(1.9,7.126,9.501,0.9856);}
}else{
if(abs(k-4833.0)<.5){lo=-1.0;return vec4(7.668,4.217,4.984,0.0715);}
if(abs(k-4838.0)<.5){lo=-1.0;return vec4(8.213,2.464,2.874,0.9935);}
}
}else{
if(k<4841.5){
if(abs(k-4839.0)<.5){lo=-1.0;return vec4(6.11,1.833,2.138,0.0754);}
if(abs(k-4840.0)<.5){lo=-1.0;return vec4(2.195,8.232,10.976,0.6183);}
}else{
if(abs(k-4842.0)<.5){lo=-1.0;return vec4(2.942,11.033,14.711,0.7648);}
if(abs(k-4845.0)<.5){lo=-1.0;return vec4(11.832,6.508,7.691,0.2974);}
}
}
}
}
}
return vec4(0.);}
vec3 sfP_s0(float k){
if(k<12.5){
if(k<5.5){
if(k<2.5){
if(abs(k-0.0)<.5){return vec3(14.222,4.266,4.978);}
if(abs(k-1.0)<.5){return vec3(11.048,3.314,3.867);}
if(abs(k-2.0)<.5){return vec3(7.668,4.217,4.984);}
}else{
if(abs(k-3.0)<.5){return vec3(11.832,6.508,7.691);}
if(abs(k-4.0)<.5){return vec3(6.209,3.415,4.036);}
if(abs(k-5.0)<.5){return vec3(8.495,2.548,2.973);}
}
}else{
if(k<8.5){
if(abs(k-6.0)<.5){return vec3(2.443,9.161,12.215);}
if(abs(k-7.0)<.5){return vec3(8.213,2.464,2.874);}
if(abs(k-8.0)<.5){return vec3(10.674,5.871,6.938);}
}else{
if(k<10.5){
if(abs(k-9.0)<.5){return vec3(6.915,3.803,4.495);}
if(abs(k-10.0)<.5){return vec3(1.632,6.12,8.161);}
}else{
if(abs(k-11.0)<.5){return vec3(1.329,4.983,6.644);}
if(abs(k-12.0)<.5){return vec3(13.34,7.337,8.671);}
}
}
}
}else{
if(k<18.5){
if(k<15.5){
if(abs(k-13.0)<.5){return vec3(2.195,8.232,10.976);}
if(abs(k-14.0)<.5){return vec3(6.773,3.725,4.402);}
if(abs(k-15.0)<.5){return vec3(6.11,1.833,2.138);}
}else{
if(abs(k-16.0)<.5){return vec3(2.208,8.279,11.039);}
if(abs(k-17.0)<.5){return vec3(2.942,11.033,14.711);}
if(abs(k-18.0)<.5){return vec3(2.945,11.046,14.727);}
}
}else{
if(k<21.5){
if(abs(k-19.0)<.5){return vec3(1.972,7.396,9.861);}
if(abs(k-20.0)<.5){return vec3(2.829,10.608,14.144);}
if(abs(k-21.0)<.5){return vec3(11.232,3.37,3.931);}
}else{
if(k<23.5){
if(abs(k-22.0)<.5){return vec3(1.982,7.434,9.912);}
if(abs(k-23.0)<.5){return vec3(11.39,3.417,3.987);}
}else{
if(abs(k-24.0)<.5){return vec3(12.576,3.773,4.401);}
if(abs(k-25.0)<.5){return vec3(1.9,7.126,9.501);}
}
}
}
}
return vec3(0.);}
vec3 sfE_s0(vec2 c,float T,float BRE,float PM,float AM){float lo;
if(PM>.5){ // Pattern: every tile can light, in the scene's own colours; all of it closes on the loop
if(abs(c.x)>7.0||c.y<-1.0||c.y>10.0)return vec3(0.);
float hh=fract(sin(dot(c,vec2(12.9898,78.233)))*43758.5453);vec3 pc=sfP_s0(floor(hh*26.0));float v;float ph=fract(T/6.28318);
if(PM<1.5){ // dance floor: 8 beats a loop, tiles hop on and off, each beat easing into the next
float bt=ph*8.;float bi=floor(bt),fr=bt-bi;float d=.12+AM*.45;float b0=mod(bi,8.),b1=mod(bi+1.,8.);
float o0=step(fract(sin(dot(c+vec2(b0*7.13,b0*3.71),vec2(12.9898,78.233)))*43758.5453),d),o1=step(fract(sin(dot(c+vec2(b1*7.13,b1*3.71),vec2(12.9898,78.233)))*43758.5453),d);
v=mix(o0,o1,smoothstep(.55,1.,fr));}
else if(PM<2.5){ // pulse: different tiles breathe in and out on their own, once or twice a loop
float k=1.+step(.5,fract(hh*3.7));v=step(fract(hh*7.13),.25+AM*.6)*smoothstep(.35,1.,.5+.5*cos(T*k+hh*18.85));}
else if(PM<3.5){ // waves: the whole floor partly lit, light rolling across it
v=mix(.06+AM*.35,1.,smoothstep(.2,1.,.5+.5*cos(T-c.x*.55-c.y*.35)));}
else{ // ripple: rings of light from the middle of the floor
v=mix(.04+AM*.35,1.,smoothstep(.3,1.,.5+.5*cos(2.*T-length(c-vec2(0.,4.5))*.9)));}
return pc*v*(PM>2.5?.55:.85);}
vec4 e=sfT_s0(c.x+40.+(c.y+40.)*96.,lo);
if(e.r+e.g+e.b<.001)return vec3(0.);float w=.5+.5*cos(T+e.w*6.28318);
if(lo<0.){float x=clamp((w-.4)/.5,0.,1.);return e.rgb*mix(1.,x*x*(3.-2.*x),BRE);}   // swapped floors (sigmotion.py --round6): fully off and on
return e.rgb*mix(1.,lo+(1.-lo)*w,BRE);}
float sfI_s0(vec2 q){float a=r.x/r.y;vec3 ro=vec3(0.0,-4.5,3.2);vec3 rd=normalize(vec3(1.0,0.0,0.0)*(q.x*0.51429/a)+vec3(0.0,0.37139,0.92848)*(q.y*0.51429/a)-vec3(0.0,-0.92848,0.37139));if(rd.z>-.0001)return -1.;
float t0=(.12-ro.z)/rd.z;vec3 p0=ro+rd*t0;float best=1e4;vec2 bc=vec2(0.);vec2 c0=floor(p0.xy/1.05+.5);vec2 st=sign(rd.xy);
for(int k=0;k<4;k++){vec2 c=c0+(k==1?vec2(st.x,0.):k==2?vec2(0.,st.y):k==3?st:vec2(0.));
if(abs(c.x)>7.0+.5||c.y<-1.0-.5||c.y>10.0+.5)continue;vec2 tt=srSlab(ro-vec3(c*1.05,0.),rd,vec3(.48,.48,.12));if(tt.x<tt.y&&tt.x>0.&&tt.x<best){best=tt.x;bc=c;}}
if(best>1e3)return -1.;vec3 hp=(ro+rd*best-vec3(bc*1.05,0.))/vec3(.48,.48,.12);vec3 ah=abs(hp);
float fc=ah.z>max(ah.x,ah.y)?0.:ah.x>ah.y?(hp.x>0.?1.:2.):(hp.y>0.?3.:4.);return (bc.x+bc.y*97.)*8.+fc;}
vec4 sfT_s1(float k,out float lo){lo=0.;
if(k<4363.5){
if(k<4265.5){
if(k<3969.5){
if(abs(k-3777.0)<.5){lo=0.202;return vec4(13.384,6.023,1.338,0.538);}
if(abs(k-3782.0)<.5){lo=0.293;return vec4(8.388,7.129,5.033,0.9395);}
if(abs(k-3887.0)<.5){lo=0.28;return vec4(10.911,4.91,1.091,0.5875);}
}else{
if(k<4163.5){
if(abs(k-3970.0)<.5){lo=0.216;return vec4(13.261,11.272,7.956,0.8133);}
if(abs(k-4073.0)<.5){lo=0.191;return vec4(12.625,7.827,3.156,0.1585);}
}else{
if(abs(k-4164.0)<.5){lo=0.18;return vec4(11.587,9.849,6.952,0.0602);}
if(abs(k-4165.0)<.5){lo=0.152;return vec4(10.199,6.324,2.55,0.9894);}
}
}
}else{
if(k<4356.5){
if(k<4267.5){
if(abs(k-4266.0)<.5){lo=0.163;return vec4(6.701,3.015,0.67,0.4795);}
if(abs(k-4267.0)<.5){lo=0.143;return vec4(7.635,3.436,0.764,0.5404);}
}else{
if(abs(k-4268.0)<.5){lo=0.211;return vec4(6.741,3.033,0.674,0.5805);}
if(abs(k-4355.0)<.5){lo=0.202;return vec4(10.185,8.657,6.111,0.9357);}
}
}else{
if(k<4360.5){
if(abs(k-4357.0)<.5){lo=0.182;return vec4(8.038,6.832,4.823,0.0812);}
if(abs(k-4358.0)<.5){lo=0.292;return vec4(11.947,7.407,2.987,0.1482);}
}else{
if(abs(k-4361.0)<.5){lo=0.222;return vec4(14.407,8.932,3.602,0.4385);}
if(abs(k-4363.0)<.5){lo=0.294;return vec4(8.766,3.945,0.877,0.525);}
}
}
}
}else{
if(k<4640.5){
if(k<4448.5){
if(abs(k-4364.0)<.5){lo=0.226;return vec4(9.239,7.853,5.543,0.5404);}
if(abs(k-4366.0)<.5){lo=0.185;return vec4(11.355,7.04,2.839,0.768);}
if(abs(k-4367.0)<.5){lo=0.165;return vec4(7.498,6.373,4.499,0.7945);}
}else{
if(k<4551.5){
if(abs(k-4449.0)<.5){lo=0.247;return vec4(12.953,5.829,1.295,0.9812);}
if(abs(k-4460.0)<.5){lo=0.182;return vec4(10.716,9.108,6.429,0.6306);}
}else{
if(abs(k-4552.0)<.5){lo=0.149;return vec4(6.412,5.45,3.847,0.478);}
if(abs(k-4555.0)<.5){lo=0.249;return vec4(9.075,4.084,0.908,0.6294);}
}
}
}else{
if(k<4648.5){
if(k<4643.5){
if(abs(k-4641.0)<.5){lo=0.198;return vec4(12.92,8.01,3.23,0.0688);}
if(abs(k-4643.0)<.5){lo=0.288;return vec4(15.662,9.71,3.915,0.0716);}
}else{
if(abs(k-4644.0)<.5){lo=0.258;return vec4(9.097,4.093,0.91,0.1817);}
if(abs(k-4648.0)<.5){lo=0.142;return vec4(15.154,6.819,1.515,0.4947);}
}
}else{
if(k<4745.5){
if(abs(k-4649.0)<.5){lo=0.271;return vec4(7.481,4.638,1.87,0.4757);}
if(abs(k-4743.0)<.5){lo=0.282;return vec4(11.082,6.871,2.77,0.4622);}
}else{
if(abs(k-4746.0)<.5){lo=0.235;return vec4(11.608,9.867,6.965,0.6319);}
if(abs(k-4750.0)<.5){lo=0.257;return vec4(12.685,5.708,1.269,0.8903);}
}
}
}
}
return vec4(0.);}
vec3 sfP_s1(float k){
if(k<14.5){
if(k<6.5){
if(k<2.5){
if(abs(k-0.0)<.5){return vec3(13.384,6.023,1.338);}
if(abs(k-1.0)<.5){return vec3(12.953,5.829,1.295);}
if(abs(k-2.0)<.5){return vec3(12.92,8.01,3.23);}
}else{
if(k<4.5){
if(abs(k-3.0)<.5){return vec3(13.261,11.272,7.956);}
if(abs(k-4.0)<.5){return vec3(10.185,8.657,6.111);}
}else{
if(abs(k-5.0)<.5){return vec3(15.662,9.71,3.915);}
if(abs(k-6.0)<.5){return vec3(11.587,9.849,6.952);}
}
}
}else{
if(k<10.5){
if(k<8.5){
if(abs(k-7.0)<.5){return vec3(9.097,4.093,0.91);}
if(abs(k-8.0)<.5){return vec3(10.199,6.324,2.55);}
}else{
if(abs(k-9.0)<.5){return vec3(8.038,6.832,4.823);}
if(abs(k-10.0)<.5){return vec3(8.388,7.129,5.033);}
}
}else{
if(k<12.5){
if(abs(k-11.0)<.5){return vec3(11.947,7.407,2.987);}
if(abs(k-12.0)<.5){return vec3(11.082,6.871,2.77);}
}else{
if(abs(k-13.0)<.5){return vec3(6.412,5.45,3.847);}
if(abs(k-14.0)<.5){return vec3(15.154,6.819,1.515);}
}
}
}
}else{
if(k<21.5){
if(k<17.5){
if(abs(k-15.0)<.5){return vec3(12.625,7.827,3.156);}
if(abs(k-16.0)<.5){return vec3(14.407,8.932,3.602);}
if(abs(k-17.0)<.5){return vec3(7.481,4.638,1.87);}
}else{
if(k<19.5){
if(abs(k-18.0)<.5){return vec3(6.701,3.015,0.67);}
if(abs(k-19.0)<.5){return vec3(11.608,9.867,6.965);}
}else{
if(abs(k-20.0)<.5){return vec3(7.635,3.436,0.764);}
if(abs(k-21.0)<.5){return vec3(8.766,3.945,0.877);}
}
}
}else{
if(k<25.5){
if(k<23.5){
if(abs(k-22.0)<.5){return vec3(9.075,4.084,0.908);}
if(abs(k-23.0)<.5){return vec3(6.741,3.033,0.674);}
}else{
if(abs(k-24.0)<.5){return vec3(9.239,7.853,5.543);}
if(abs(k-25.0)<.5){return vec3(10.716,9.108,6.429);}
}
}else{
if(k<27.5){
if(abs(k-26.0)<.5){return vec3(11.355,7.04,2.839);}
if(abs(k-27.0)<.5){return vec3(12.685,5.708,1.269);}
}else{
if(abs(k-28.0)<.5){return vec3(10.911,4.91,1.091);}
if(abs(k-29.0)<.5){return vec3(7.498,6.373,4.499);}
}
}
}
}
return vec3(0.);}
vec3 sfE_s1(vec2 c,float T,float BRE,float PM,float AM){float lo;
if(PM>.5){ // Pattern: every tile can light, in the scene's own colours; all of it closes on the loop
if(abs(c.x)>7.0||c.y<-1.0||c.y>10.0)return vec3(0.);
float hh=fract(sin(dot(c,vec2(12.9898,78.233)))*43758.5453);vec3 pc=sfP_s1(floor(hh*30.0));float v;float ph=fract(T/6.28318);
if(PM<1.5){ // dance floor: 8 beats a loop, tiles hop on and off, each beat easing into the next
float bt=ph*8.;float bi=floor(bt),fr=bt-bi;float d=.12+AM*.45;float b0=mod(bi,8.),b1=mod(bi+1.,8.);
float o0=step(fract(sin(dot(c+vec2(b0*7.13,b0*3.71),vec2(12.9898,78.233)))*43758.5453),d),o1=step(fract(sin(dot(c+vec2(b1*7.13,b1*3.71),vec2(12.9898,78.233)))*43758.5453),d);
v=mix(o0,o1,smoothstep(.55,1.,fr));}
else if(PM<2.5){ // pulse: different tiles breathe in and out on their own, once or twice a loop
float k=1.+step(.5,fract(hh*3.7));v=step(fract(hh*7.13),.25+AM*.6)*smoothstep(.35,1.,.5+.5*cos(T*k+hh*18.85));}
else if(PM<3.5){ // waves: the whole floor partly lit, light rolling across it
v=mix(.06+AM*.35,1.,smoothstep(.2,1.,.5+.5*cos(T-c.x*.55-c.y*.35)));}
else{ // ripple: rings of light from the middle of the floor
v=mix(.04+AM*.35,1.,smoothstep(.3,1.,.5+.5*cos(2.*T-length(c-vec2(0.,4.5))*.9)));}
return pc*v*(PM>2.5?.55:.85);}
vec4 e=sfT_s1(c.x+40.+(c.y+40.)*96.,lo);
if(e.r+e.g+e.b<.001)return vec3(0.);float w=.5+.5*cos(T+e.w*6.28318);
if(lo<0.){float x=clamp((w-.4)/.5,0.,1.);return e.rgb*mix(1.,x*x*(3.-2.*x),BRE);}   // swapped floors (sigmotion.py --round6): fully off and on
return e.rgb*mix(1.,lo+(1.-lo)*w,BRE);}
float sfI_s1(vec2 q){float a=r.x/r.y;vec3 ro=vec3(0.0,-3.2,1.6);vec3 rd=normalize(vec3(1.0,0.0,0.0)*(q.x*0.6/a)+vec3(0.0,0.23227,0.97265)*(q.y*0.6/a)-vec3(0.0,-0.97265,0.23227));if(rd.z>-.0001)return -1.;
float t0=(.12-ro.z)/rd.z;vec3 p0=ro+rd*t0;float best=1e4;vec2 bc=vec2(0.);vec2 c0=floor(p0.xy/1.05+.5);vec2 st=sign(rd.xy);
for(int k=0;k<4;k++){vec2 c=c0+(k==1?vec2(st.x,0.):k==2?vec2(0.,st.y):k==3?st:vec2(0.));
if(abs(c.x)>7.0+.5||c.y<-1.0-.5||c.y>10.0+.5)continue;vec2 tt=srSlab(ro-vec3(c*1.05,0.),rd,vec3(.48,.48,.12));if(tt.x<tt.y&&tt.x>0.&&tt.x<best){best=tt.x;bc=c;}}
if(best>1e3)return -1.;vec3 hp=(ro+rd*best-vec3(bc*1.05,0.))/vec3(.48,.48,.12);vec3 ah=abs(hp);
float fc=ah.z>max(ah.x,ah.y)?0.:ah.x>ah.y?(hp.x>0.?1.:2.):(hp.y>0.?3.:4.);return (bc.x+bc.y*97.)*8.+fc;}
vec4 sfT_s3(float k,out float lo){lo=0.;
if(k<4353.5){
if(k<3982.5){
if(k<3882.5){
if(k<3788.5){
if(k<3780.5){
if(abs(k-3777.0)<.5){lo=-1.0;return vec4(9.117,9.623,10.13,0.1084);}
if(abs(k-3780.0)<.5){lo=-1.0;return vec4(4.358,5.81,7.263,0.7641);}
}else{
if(abs(k-3781.0)<.5){lo=-1.0;return vec4(4.537,6.05,7.562,0.3456);}
if(abs(k-3783.0)<.5){lo=-1.0;return vec4(4.537,6.05,7.562,0.5452);}
}
}else{
if(k<3872.5){
if(abs(k-3789.0)<.5){lo=-1.0;return vec4(8.221,10.961,13.701,0.9026);}
if(abs(k-3790.0)<.5){lo=-1.0;return vec4(6.955,9.273,11.591,0.3362);}
}else{
if(abs(k-3873.0)<.5){lo=-1.0;return vec4(6.982,9.31,11.637,0.1778);}
if(abs(k-3875.0)<.5){lo=-1.0;return vec4(4.358,5.81,7.263,0.2043);}
}
}
}else{
if(k<3970.5){
if(k<3968.5){
if(abs(k-3883.0)<.5){lo=-1.0;return vec4(6.473,8.631,10.789,0.2902);}
if(abs(k-3884.0)<.5){lo=-1.0;return vec4(3.865,5.153,6.442,0.3269);}
}else{
if(abs(k-3969.0)<.5){lo=-1.0;return vec4(12.6,13.3,14.0,0.7211);}
if(abs(k-3970.0)<.5){lo=-1.0;return vec4(9.346,9.865,10.384,0.7964);}
}
}else{
if(k<3979.5){
if(abs(k-3971.0)<.5){lo=-1.0;return vec4(8.963,9.461,9.958,0.8414);}
if(abs(k-3972.0)<.5){lo=-1.0;return vec4(8.221,10.961,13.701,0.3972);}
}else{
if(abs(k-3980.0)<.5){lo=-1.0;return vec4(9.885,10.434,10.983,0.311);}
if(abs(k-3981.0)<.5){lo=-1.0;return vec4(9.885,10.434,10.983,0.8668);}
}
}
}
}else{
if(k<4078.5){
if(k<4070.5){
if(k<4068.5){
if(abs(k-3983.0)<.5){lo=-1.0;return vec4(11.722,12.373,13.024,0.0353);}
if(abs(k-4067.0)<.5){lo=-1.0;return vec4(10.788,11.388,11.987,0.3942);}
}else{
if(abs(k-4069.0)<.5){lo=-1.0;return vec4(11.221,11.845,12.468,0.5352);}
if(abs(k-4070.0)<.5){lo=-1.0;return vec4(11.722,12.373,13.024,0.9737);}
}
}else{
if(k<4072.5){
if(abs(k-4071.0)<.5){lo=-1.0;return vec4(6.017,8.023,10.028,0.7106);}
if(abs(k-4072.0)<.5){lo=-1.0;return vec4(11.604,12.249,12.894,0.1247);}
}else{
if(abs(k-4073.0)<.5){lo=-1.0;return vec4(13.141,13.871,14.601,0.7434);}
if(abs(k-4075.0)<.5){lo=-1.0;return vec4(3.865,5.153,6.442,0.7842);}
}
}
}else{
if(k<4173.5){
if(k<4165.5){
if(abs(k-4079.0)<.5){lo=-1.0;return vec4(4.358,5.81,7.263,0.1533);}
if(abs(k-4162.0)<.5){lo=-1.0;return vec4(11.722,12.373,13.024,0.3204);}
}else{
if(abs(k-4166.0)<.5){lo=-1.0;return vec4(9.885,10.434,10.983,0.6203);}
if(abs(k-4171.0)<.5){lo=-1.0;return vec4(11.722,12.373,13.024,0.9865);}
}
}else{
if(k<4262.5){
if(abs(k-4174.0)<.5){lo=-1.0;return vec4(8.221,10.961,13.701,0.5553);}
if(abs(k-4175.0)<.5){lo=-1.0;return vec4(10.081,10.641,11.201,0.7415);}
}else{
if(abs(k-4263.0)<.5){lo=-1.0;return vec4(12.6,13.3,14.0,0.6472);}
if(abs(k-4265.0)<.5){lo=-1.0;return vec4(9.231,12.307,15.384,0.401);}
}
}
}
}
}else{
if(k<4645.5){
if(k<4455.5){
if(k<4365.5){
if(k<4362.5){
if(abs(k-4354.0)<.5){lo=-1.0;return vec4(4.358,5.81,7.263,0.4081);}
if(abs(k-4360.0)<.5){lo=-1.0;return vec4(9.885,10.434,10.983,0.8117);}
}else{
if(abs(k-4363.0)<.5){lo=-1.0;return vec4(13.141,13.871,14.601,0.9669);}
if(abs(k-4364.0)<.5){lo=-1.0;return vec4(6.982,9.31,11.637,0.6002);}
}
}else{
if(k<4452.5){
if(abs(k-4366.0)<.5){lo=-1.0;return vec4(11.722,12.373,13.024,0.1332);}
if(abs(k-4451.0)<.5){lo=-1.0;return vec4(13.106,13.834,14.562,0.5361);}
}else{
if(abs(k-4453.0)<.5){lo=-1.0;return vec4(8.221,10.961,13.701,0.7062);}
if(abs(k-4454.0)<.5){lo=-1.0;return vec4(4.358,5.81,7.263,0.7893);}
}
}
}else{
if(k<4551.5){
if(k<4459.5){
if(abs(k-4456.0)<.5){lo=-1.0;return vec4(4.537,6.05,7.562,0.4461);}
if(abs(k-4458.0)<.5){lo=-1.0;return vec4(13.641,14.398,15.156,0.9479);}
}else{
if(abs(k-4460.0)<.5){lo=-1.0;return vec4(13.106,13.834,14.562,0.5569);}
if(abs(k-4546.0)<.5){lo=-1.0;return vec4(13.141,13.871,14.601,0.1309);}
}
}else{
if(k<4643.5){
if(abs(k-4552.0)<.5){lo=-1.0;return vec4(9.117,9.623,10.13,0.4581);}
if(abs(k-4642.0)<.5){lo=-1.0;return vec4(11.221,11.845,12.468,0.6633);}
}else{
if(abs(k-4644.0)<.5){lo=-1.0;return vec4(13.106,13.834,14.562,0.6723);}
if(abs(k-4645.0)<.5){lo=-1.0;return vec4(4.358,5.81,7.263,0.814);}
}
}
}
}else{
if(k<4744.5){
if(k<4738.5){
if(k<4654.5){
if(abs(k-4646.0)<.5){lo=-1.0;return vec4(6.473,8.631,10.789,0.7849);}
if(abs(k-4650.0)<.5){lo=-1.0;return vec4(8.963,9.461,9.958,0.1648);}
}else{
if(abs(k-4655.0)<.5){lo=-1.0;return vec4(6.017,8.023,10.028,0.9068);}
if(abs(k-4738.0)<.5){lo=-1.0;return vec4(11.722,12.373,13.024,0.5743);}
}
}else{
if(k<4740.5){
if(abs(k-4739.0)<.5){lo=-1.0;return vec4(13.106,13.834,14.562,0.708);}
if(abs(k-4740.0)<.5){lo=-1.0;return vec4(11.221,11.845,12.468,0.2764);}
}else{
if(abs(k-4741.0)<.5){lo=-1.0;return vec4(3.865,5.153,6.442,0.8233);}
if(abs(k-4743.0)<.5){lo=-1.0;return vec4(10.788,11.388,11.987,0.9913);}
}
}
}else{
if(k<4836.5){
if(k<4748.5){
if(abs(k-4745.0)<.5){lo=-1.0;return vec4(6.982,9.31,11.637,0.0716);}
if(abs(k-4747.0)<.5){lo=-1.0;return vec4(8.221,10.961,13.701,0.1777);}
}else{
if(abs(k-4749.0)<.5){lo=-1.0;return vec4(10.788,11.388,11.987,0.8334);}
if(abs(k-4835.0)<.5){lo=-1.0;return vec4(13.641,14.398,15.156,0.2237);}
}
}else{
if(k<4843.5){
if(abs(k-4837.0)<.5){lo=-1.0;return vec4(7.364,9.818,12.273,0.324);}
if(abs(k-4843.0)<.5){lo=-1.0;return vec4(7.364,9.818,12.273,0.1828);}
}else{
if(abs(k-4844.0)<.5){lo=-1.0;return vec4(6.473,8.631,10.789,0.2853);}
if(abs(k-4846.0)<.5){lo=-1.0;return vec4(11.722,12.373,13.024,0.4292);}
}
}
}
}
}
return vec4(0.);}
vec3 sfP_s3(float k){
if(k<10.5){
if(k<4.5){
if(k<1.5){
if(abs(k-0.0)<.5){return vec3(12.6,13.3,14.0);}
if(abs(k-1.0)<.5){return vec3(9.346,9.865,10.384);}
}else{
if(abs(k-2.0)<.5){return vec3(13.141,13.871,14.601);}
if(abs(k-3.0)<.5){return vec3(8.963,9.461,9.958);}
if(abs(k-4.0)<.5){return vec3(13.641,14.398,15.156);}
}
}else{
if(k<7.5){
if(abs(k-5.0)<.5){return vec3(4.358,5.81,7.263);}
if(abs(k-6.0)<.5){return vec3(11.221,11.845,12.468);}
if(abs(k-7.0)<.5){return vec3(7.364,9.818,12.273);}
}else{
if(abs(k-8.0)<.5){return vec3(11.722,12.373,13.024);}
if(abs(k-9.0)<.5){return vec3(11.604,12.249,12.894);}
if(abs(k-10.0)<.5){return vec3(4.537,6.05,7.562);}
}
}
}else{
if(k<16.5){
if(k<13.5){
if(abs(k-11.0)<.5){return vec3(9.117,9.623,10.13);}
if(abs(k-12.0)<.5){return vec3(9.231,12.307,15.384);}
if(abs(k-13.0)<.5){return vec3(6.473,8.631,10.789);}
}else{
if(abs(k-14.0)<.5){return vec3(3.865,5.153,6.442);}
if(abs(k-15.0)<.5){return vec3(9.885,10.434,10.983);}
if(abs(k-16.0)<.5){return vec3(6.982,9.31,11.637);}
}
}else{
if(k<19.5){
if(abs(k-17.0)<.5){return vec3(13.106,13.834,14.562);}
if(abs(k-18.0)<.5){return vec3(10.788,11.388,11.987);}
if(abs(k-19.0)<.5){return vec3(6.955,9.273,11.591);}
}else{
if(abs(k-20.0)<.5){return vec3(8.221,10.961,13.701);}
if(abs(k-21.0)<.5){return vec3(10.081,10.641,11.201);}
if(abs(k-22.0)<.5){return vec3(6.017,8.023,10.028);}
}
}
}
return vec3(0.);}
vec3 sfE_s3(vec2 c,float T,float BRE,float PM,float AM){float lo;
if(PM>.5){ // Pattern: every tile can light, in the scene's own colours; all of it closes on the loop
if(abs(c.x)>7.0||c.y<-1.0||c.y>10.0)return vec3(0.);
float hh=fract(sin(dot(c,vec2(12.9898,78.233)))*43758.5453);vec3 pc=sfP_s3(floor(hh*23.0));float v;float ph=fract(T/6.28318);
if(PM<1.5){ // dance floor: 8 beats a loop, tiles hop on and off, each beat easing into the next
float bt=ph*8.;float bi=floor(bt),fr=bt-bi;float d=.12+AM*.45;float b0=mod(bi,8.),b1=mod(bi+1.,8.);
float o0=step(fract(sin(dot(c+vec2(b0*7.13,b0*3.71),vec2(12.9898,78.233)))*43758.5453),d),o1=step(fract(sin(dot(c+vec2(b1*7.13,b1*3.71),vec2(12.9898,78.233)))*43758.5453),d);
v=mix(o0,o1,smoothstep(.55,1.,fr));}
else if(PM<2.5){ // pulse: different tiles breathe in and out on their own, once or twice a loop
float k=1.+step(.5,fract(hh*3.7));v=step(fract(hh*7.13),.25+AM*.6)*smoothstep(.35,1.,.5+.5*cos(T*k+hh*18.85));}
else if(PM<3.5){ // waves: the whole floor partly lit, light rolling across it
v=mix(.06+AM*.35,1.,smoothstep(.2,1.,.5+.5*cos(T-c.x*.55-c.y*.35)));}
else{ // ripple: rings of light from the middle of the floor
v=mix(.04+AM*.35,1.,smoothstep(.3,1.,.5+.5*cos(2.*T-length(c-vec2(0.,4.5))*.9)));}
return pc*v*(PM>2.5?.55:.85);}
vec4 e=sfT_s3(c.x+40.+(c.y+40.)*96.,lo);
if(e.r+e.g+e.b<.001)return vec3(0.);float w=.5+.5*cos(T+e.w*6.28318);
if(lo<0.){float x=clamp((w-.4)/.5,0.,1.);return e.rgb*mix(1.,x*x*(3.-2.*x),BRE);}   // swapped floors (sigmotion.py --round6): fully off and on
return e.rgb*mix(1.,lo+(1.-lo)*w,BRE);}
float sfI_s3(vec2 q){float a=r.x/r.y;vec3 ro=vec3(0.0,-4.5,2.4);vec3 rd=normalize(vec3(1.0,0.0,0.0)*(q.x*0.51429/a)+vec3(0.0,0.28735,0.95783)*(q.y*0.51429/a)-vec3(0.0,-0.95783,0.28735));if(rd.z>-.0001)return -1.;
float t0=(.12-ro.z)/rd.z;vec3 p0=ro+rd*t0;float best=1e4;vec2 bc=vec2(0.);vec2 c0=floor(p0.xy/1.05+.5);vec2 st=sign(rd.xy);
for(int k=0;k<4;k++){vec2 c=c0+(k==1?vec2(st.x,0.):k==2?vec2(0.,st.y):k==3?st:vec2(0.));
if(abs(c.x)>7.0+.5||c.y<-1.0-.5||c.y>10.0+.5)continue;vec2 tt=srSlab(ro-vec3(c*1.05,0.),rd,vec3(.48,.48,.12));if(tt.x<tt.y&&tt.x>0.&&tt.x<best){best=tt.x;bc=c;}}
if(best>1e3)return -1.;vec3 hp=(ro+rd*best-vec3(bc*1.05,0.))/vec3(.48,.48,.12);vec3 ah=abs(hp);
float fc=ah.z>max(ah.x,ah.y)?0.:ah.x>ah.y?(hp.x>0.?1.:2.):(hp.y>0.?3.:4.);return (bc.x+bc.y*97.)*8.+fc;}
vec4 sfT_s11(float k,out float lo){lo=0.;
if(k<4255.5){
if(k<3967.5){
if(k<3783.5){
if(k<3691.5){
if(k<3685.5){
if(k<3682.5){
if(abs(k-3680.0)<.5){lo=0.136;return vec4(0.012,0.004,0.024,0.4641);}
if(abs(k-3681.0)<.5){lo=0.267;return vec4(7.3,2.19,14.601,0.5491);}
if(abs(k-3682.0)<.5){lo=0.162;return vec4(0.038,0.012,0.077,0.573);}
}else{
if(abs(k-3683.0)<.5){lo=0.176;return vec4(0.051,0.024,0.06,0.6292);}
if(abs(k-3684.0)<.5){lo=0.127;return vec4(0.038,0.012,0.077,0.7346);}
if(abs(k-3685.0)<.5){lo=0.162;return vec4(5.066,1.52,10.131,0.8008);}
}
}else{
if(k<3688.5){
if(abs(k-3686.0)<.5){lo=0.235;return vec4(0.038,0.012,0.077,0.8591);}
if(abs(k-3687.0)<.5){lo=0.174;return vec4(0.012,0.004,0.024,0.9311);}
if(abs(k-3688.0)<.5){lo=0.137;return vec4(6.96,2.088,13.919,0.9551);}
}else{
if(abs(k-3689.0)<.5){lo=0.296;return vec4(1.504,3.51,10.028,0.9803);}
if(abs(k-3690.0)<.5){lo=0.286;return vec4(0.038,0.012,0.077,0.1361);}
if(abs(k-3691.0)<.5){lo=0.229;return vec4(6.583,1.975,13.167,0.1622);}
}
}
}else{
if(k<3776.5){
if(k<3694.5){
if(abs(k-3692.0)<.5){lo=0.201;return vec4(0.051,0.024,0.06,0.3088);}
if(abs(k-3693.0)<.5){lo=0.2;return vec4(5.475,2.576,6.441,0.2643);}
if(abs(k-3694.0)<.5){lo=0.166;return vec4(0.038,0.012,0.077,0.2872);}
}else{
if(abs(k-3695.0)<.5){lo=0.138;return vec4(0.051,0.024,0.06,0.4181);}
if(abs(k-3696.0)<.5){lo=0.294;return vec4(0.012,0.004,0.024,0.4835);}
if(abs(k-3776.0)<.5){lo=0.182;return vec4(0.051,0.024,0.06,0.4513);}
}
}else{
if(k<3779.5){
if(abs(k-3777.0)<.5){lo=0.233;return vec4(0.012,0.004,0.024,0.525);}
if(abs(k-3778.0)<.5){lo=0.222;return vec4(1.891,4.411,12.603,0.6891);}
if(abs(k-3779.0)<.5){lo=0.268;return vec4(0.006,0.015,0.042,0.8013);}
}else{
if(k<3781.5){
if(abs(k-3780.0)<.5){lo=0.148;return vec4(12.101,5.695,14.237,0.8261);}
if(abs(k-3781.0)<.5){lo=0.19;return vec4(0.006,0.015,0.042,0.8204);}
}else{
if(abs(k-3782.0)<.5){lo=0.13;return vec4(0.012,0.004,0.024,0.9047);}
if(abs(k-3783.0)<.5){lo=0.145;return vec4(0.006,0.015,0.042,0.9538);}
}
}
}
}
}else{
if(k<3875.5){
if(k<3789.5){
if(k<3786.5){
if(abs(k-3784.0)<.5){lo=0.161;return vec4(0.051,0.024,0.06,0.1196);}
if(abs(k-3785.0)<.5){lo=0.277;return vec4(0.006,0.015,0.042,0.1688);}
if(abs(k-3786.0)<.5){lo=0.257;return vec4(0.012,0.004,0.024,0.1094);}
}else{
if(abs(k-3787.0)<.5){lo=0.167;return vec4(1.771,4.132,11.806,0.3077);}
if(abs(k-3788.0)<.5){lo=0.164;return vec4(0.038,0.012,0.077,0.3681);}
if(abs(k-3789.0)<.5){lo=0.162;return vec4(0.012,0.004,0.024,0.3123);}
}
}else{
if(k<3871.5){
if(abs(k-3790.0)<.5){lo=0.138;return vec4(0.006,0.015,0.042,0.331);}
if(abs(k-3791.0)<.5){lo=0.144;return vec4(0.006,0.015,0.042,0.548);}
if(abs(k-3792.0)<.5){lo=0.182;return vec4(0.051,0.024,0.06,0.4773);}
}else{
if(k<3873.5){
if(abs(k-3872.0)<.5){lo=0.156;return vec4(4.757,1.427,9.514,0.6494);}
if(abs(k-3873.0)<.5){lo=0.268;return vec4(0.051,0.024,0.06,0.5657);}
}else{
if(abs(k-3874.0)<.5){lo=0.263;return vec4(0.051,0.024,0.06,0.6257);}
if(abs(k-3875.0)<.5){lo=0.25;return vec4(10.388,4.888,12.221,0.7795);}
}
}
}
}else{
if(k<3881.5){
if(k<3878.5){
if(abs(k-3876.0)<.5){lo=0.235;return vec4(0.051,0.024,0.06,0.9151);}
if(abs(k-3877.0)<.5){lo=0.163;return vec4(3.582,1.075,7.165,0.829);}
if(abs(k-3878.0)<.5){lo=0.275;return vec4(0.051,0.024,0.06,0.012);}
}else{
if(abs(k-3879.0)<.5){lo=0.235;return vec4(7.281,2.184,14.562,0.0111);}
if(abs(k-3880.0)<.5){lo=0.126;return vec4(0.006,0.015,0.042,0.0916);}
if(abs(k-3881.0)<.5){lo=0.281;return vec4(0.051,0.024,0.06,0.2427);}
}
}else{
if(k<3884.5){
if(abs(k-3882.0)<.5){lo=0.172;return vec4(0.006,0.015,0.042,0.2205);}
if(abs(k-3883.0)<.5){lo=0.15;return vec4(10.803,5.084,12.71,0.359);}
if(abs(k-3884.0)<.5){lo=0.13;return vec4(7.446,2.234,14.892,0.3065);}
}else{
if(k<3886.5){
if(abs(k-3885.0)<.5){lo=0.175;return vec4(0.012,0.004,0.024,0.4836);}
if(abs(k-3886.0)<.5){lo=0.207;return vec4(0.038,0.012,0.077,0.4185);}
}else{
if(abs(k-3887.0)<.5){lo=0.188;return vec4(9.039,4.254,10.634,0.5289);}
if(abs(k-3888.0)<.5){lo=0.204;return vec4(0.051,0.024,0.06,0.5493);}
}
}
}
}
}
}else{
if(k<4071.5){
if(k<3979.5){
if(k<3973.5){
if(k<3970.5){
if(abs(k-3968.0)<.5){lo=0.211;return vec4(0.038,0.012,0.077,0.5547);}
if(abs(k-3969.0)<.5){lo=0.206;return vec4(6.452,1.936,12.903,0.7474);}
if(abs(k-3970.0)<.5){lo=0.132;return vec4(0.051,0.024,0.06,0.744);}
}else{
if(abs(k-3971.0)<.5){lo=0.146;return vec4(0.012,0.004,0.024,0.7799);}
if(abs(k-3972.0)<.5){lo=0.258;return vec4(0.006,0.015,0.042,0.9251);}
if(abs(k-3973.0)<.5){lo=0.133;return vec4(0.038,0.012,0.077,0.9361);}
}
}else{
if(k<3976.5){
if(abs(k-3974.0)<.5){lo=0.286;return vec4(0.038,0.012,0.077,0.0411);}
if(abs(k-3975.0)<.5){lo=0.294;return vec4(0.006,0.015,0.042,0.065);}
if(abs(k-3976.0)<.5){lo=0.255;return vec4(0.051,0.024,0.06,0.0625);}
}else{
if(abs(k-3977.0)<.5){lo=0.132;return vec4(0.051,0.024,0.06,0.2268);}
if(abs(k-3978.0)<.5){lo=0.179;return vec4(0.038,0.012,0.077,0.2134);}
if(abs(k-3979.0)<.5){lo=0.211;return vec4(7.514,2.254,15.029,0.404);}
}
}
}else{
if(k<4064.5){
if(k<3982.5){
if(abs(k-3980.0)<.5){lo=0.27;return vec4(10.526,4.953,12.383,0.3831);}
if(abs(k-3981.0)<.5){lo=0.227;return vec4(0.012,0.004,0.024,0.3887);}
if(abs(k-3982.0)<.5){lo=0.249;return vec4(0.038,0.012,0.077,0.4374);}
}else{
if(abs(k-3983.0)<.5){lo=0.265;return vec4(0.012,0.004,0.024,0.5001);}
if(abs(k-3984.0)<.5){lo=0.157;return vec4(0.051,0.024,0.06,0.5639);}
if(abs(k-4064.0)<.5){lo=0.194;return vec4(0.051,0.024,0.06,0.6376);}
}
}else{
if(k<4067.5){
if(abs(k-4065.0)<.5){lo=0.126;return vec4(0.012,0.004,0.024,0.7666);}
if(abs(k-4066.0)<.5){lo=0.182;return vec4(0.051,0.024,0.06,0.8311);}
if(abs(k-4067.0)<.5){lo=0.268;return vec4(0.051,0.024,0.06,0.8666);}
}else{
if(k<4069.5){
if(abs(k-4068.0)<.5){lo=0.123;return vec4(0.038,0.012,0.077,0.8841);}
if(abs(k-4069.0)<.5){lo=0.137;return vec4(0.051,0.024,0.06,0.039);}
}else{
if(abs(k-4070.0)<.5){lo=0.277;return vec4(0.006,0.015,0.042,0.1247);}
if(abs(k-4071.0)<.5){lo=0.214;return vec4(0.006,0.015,0.042,0.1022);}
}
}
}
}
}else{
if(k<4163.5){
if(k<4077.5){
if(k<4074.5){
if(abs(k-4072.0)<.5){lo=0.209;return vec4(0.038,0.012,0.077,0.1535);}
if(abs(k-4073.0)<.5){lo=0.232;return vec4(0.012,0.004,0.024,0.2517);}
if(abs(k-4074.0)<.5){lo=0.163;return vec4(0.038,0.012,0.077,0.3665);}
}else{
if(abs(k-4075.0)<.5){lo=0.15;return vec4(0.006,0.015,0.042,0.3643);}
if(abs(k-4076.0)<.5){lo=0.177;return vec4(5.908,1.772,11.817,0.4586);}
if(abs(k-4077.0)<.5){lo=0.197;return vec4(0.051,0.024,0.06,0.4709);}
}
}else{
if(k<4159.5){
if(abs(k-4078.0)<.5){lo=0.172;return vec4(0.038,0.012,0.077,0.5072);}
if(abs(k-4079.0)<.5){lo=0.25;return vec4(0.038,0.012,0.077,0.7065);}
if(abs(k-4080.0)<.5){lo=0.285;return vec4(0.012,0.004,0.024,0.6957);}
}else{
if(k<4161.5){
if(abs(k-4160.0)<.5){lo=0.206;return vec4(0.051,0.024,0.06,0.8084);}
if(abs(k-4161.0)<.5){lo=0.148;return vec4(0.038,0.012,0.077,0.7192);}
}else{
if(abs(k-4162.0)<.5){lo=0.217;return vec4(0.006,0.015,0.042,0.9044);}
if(abs(k-4163.0)<.5){lo=0.256;return vec4(0.038,0.012,0.077,0.9565);}
}
}
}
}else{
if(k<4169.5){
if(k<4166.5){
if(abs(k-4164.0)<.5){lo=0.271;return vec4(0.051,0.024,0.06,0.9084);}
if(abs(k-4165.0)<.5){lo=0.288;return vec4(0.051,0.024,0.06,0.04);}
if(abs(k-4166.0)<.5){lo=0.128;return vec4(10.982,5.168,12.92,0.0311);}
}else{
if(abs(k-4167.0)<.5){lo=0.145;return vec4(0.051,0.024,0.06,0.1432);}
if(abs(k-4168.0)<.5){lo=0.213;return vec4(8.334,3.922,9.805,0.1484);}
if(abs(k-4169.0)<.5){lo=0.192;return vec4(0.006,0.015,0.042,0.3647);}
}
}else{
if(k<4172.5){
if(abs(k-4170.0)<.5){lo=0.152;return vec4(0.051,0.024,0.06,0.3346);}
if(abs(k-4171.0)<.5){lo=0.166;return vec4(0.006,0.015,0.042,0.5083);}
if(abs(k-4172.0)<.5){lo=0.23;return vec4(0.038,0.012,0.077,0.4971);}
}else{
if(k<4174.5){
if(abs(k-4173.0)<.5){lo=0.273;return vec4(0.006,0.015,0.042,0.589);}
if(abs(k-4174.0)<.5){lo=0.245;return vec4(2.387,5.57,15.914,0.5377);}
}else{
if(abs(k-4175.0)<.5){lo=0.216;return vec4(0.968,2.26,6.456,0.6922);}
if(abs(k-4176.0)<.5){lo=0.233;return vec4(0.051,0.024,0.06,0.6777);}
}
}
}
}
}
}
}else{
if(k<4543.5){
if(k<4359.5){
if(k<4267.5){
if(k<4261.5){
if(k<4258.5){
if(abs(k-4256.0)<.5){lo=0.218;return vec4(0.012,0.004,0.024,0.7772);}
if(abs(k-4257.0)<.5){lo=0.272;return vec4(0.006,0.015,0.042,0.9119);}
if(abs(k-4258.0)<.5){lo=0.264;return vec4(0.006,0.015,0.042,0.8252);}
}else{
if(abs(k-4259.0)<.5){lo=0.272;return vec4(0.012,0.004,0.024,0.9619);}
if(abs(k-4260.0)<.5){lo=0.203;return vec4(6.447,1.934,12.894,0.9684);}
if(abs(k-4261.0)<.5){lo=0.281;return vec4(0.051,0.024,0.06,0.018);}
}
}else{
if(k<4264.5){
if(abs(k-4262.0)<.5){lo=0.123;return vec4(0.012,0.004,0.024,0.1685);}
if(abs(k-4263.0)<.5){lo=0.165;return vec4(0.038,0.012,0.077,0.2349);}
if(abs(k-4264.0)<.5){lo=0.209;return vec4(0.006,0.015,0.042,0.2438);}
}else{
if(abs(k-4265.0)<.5){lo=0.186;return vec4(0.051,0.024,0.06,0.2721);}
if(abs(k-4266.0)<.5){lo=0.3;return vec4(0.051,0.024,0.06,0.4797);}
if(abs(k-4267.0)<.5){lo=0.281;return vec4(0.012,0.004,0.024,0.4212);}
}
}
}else{
if(k<4352.5){
if(k<4270.5){
if(abs(k-4268.0)<.5){lo=0.269;return vec4(0.038,0.012,0.077,0.4924);}
if(abs(k-4269.0)<.5){lo=0.178;return vec4(7.227,2.168,14.453,0.5699);}
if(abs(k-4270.0)<.5){lo=0.177;return vec4(0.006,0.015,0.042,0.6811);}
}else{
if(abs(k-4271.0)<.5){lo=0.272;return vec4(0.038,0.012,0.077,0.7905);}
if(abs(k-4272.0)<.5){lo=0.177;return vec4(0.038,0.012,0.077,0.793);}
if(abs(k-4352.0)<.5){lo=0.256;return vec4(0.012,0.004,0.024,0.8885);}
}
}else{
if(k<4355.5){
if(abs(k-4353.0)<.5){lo=0.28;return vec4(0.006,0.015,0.042,0.9402);}
if(abs(k-4354.0)<.5){lo=0.197;return vec4(0.051,0.024,0.06,0.924);}
if(abs(k-4355.0)<.5){lo=0.266;return vec4(0.006,0.015,0.042,0.1009);}
}else{
if(k<4357.5){
if(abs(k-4356.0)<.5){lo=0.249;return vec4(0.038,0.012,0.077,0.0929);}
if(abs(k-4357.0)<.5){lo=0.164;return vec4(0.006,0.015,0.042,0.0962);}
}else{
if(abs(k-4358.0)<.5){lo=0.251;return vec4(0.012,0.004,0.024,0.2112);}
if(abs(k-4359.0)<.5){lo=0.175;return vec4(0.038,0.012,0.077,0.3006);}
}
}
}
}
}else{
if(k<4451.5){
if(k<4365.5){
if(k<4362.5){
if(abs(k-4360.0)<.5){lo=0.246;return vec4(0.038,0.012,0.077,0.2881);}
if(abs(k-4361.0)<.5){lo=0.215;return vec4(0.93,2.17,6.199,0.3632);}
if(abs(k-4362.0)<.5){lo=0.186;return vec4(0.012,0.004,0.024,0.4686);}
}else{
if(abs(k-4363.0)<.5){lo=0.294;return vec4(0.051,0.024,0.06,0.4779);}
if(abs(k-4364.0)<.5){lo=0.197;return vec4(3.509,1.053,7.018,0.6611);}
if(abs(k-4365.0)<.5){lo=0.268;return vec4(0.012,0.004,0.024,0.6974);}
}
}else{
if(k<4447.5){
if(abs(k-4366.0)<.5){lo=0.174;return vec4(0.012,0.004,0.024,0.6639);}
if(abs(k-4367.0)<.5){lo=0.256;return vec4(0.006,0.015,0.042,0.7387);}
if(abs(k-4368.0)<.5){lo=0.16;return vec4(0.038,0.012,0.077,0.7587);}
}else{
if(k<4449.5){
if(abs(k-4448.0)<.5){lo=0.133;return vec4(5.192,1.558,10.384,0.9438);}
if(abs(k-4449.0)<.5){lo=0.215;return vec4(0.038,0.012,0.077,0.0);}
}else{
if(abs(k-4450.0)<.5){lo=0.151;return vec4(0.006,0.015,0.042,0.0311);}
if(abs(k-4451.0)<.5){lo=0.228;return vec4(1.636,3.817,10.906,0.0961);}
}
}
}
}else{
if(k<4457.5){
if(k<4454.5){
if(abs(k-4452.0)<.5){lo=0.236;return vec4(3.088,0.926,6.176,0.1966);}
if(abs(k-4453.0)<.5){lo=0.223;return vec4(2.151,5.018,14.338,0.226);}
if(abs(k-4454.0)<.5){lo=0.195;return vec4(0.038,0.012,0.077,0.3203);}
}else{
if(abs(k-4455.0)<.5){lo=0.177;return vec4(0.038,0.012,0.077,0.3691);}
if(abs(k-4456.0)<.5){lo=0.194;return vec4(0.038,0.012,0.077,0.3971);}
if(abs(k-4457.0)<.5){lo=0.271;return vec4(10.878,5.119,12.798,0.374);}
}
}else{
if(k<4460.5){
if(abs(k-4458.0)<.5){lo=0.163;return vec4(1.645,3.837,10.963,0.4354);}
if(abs(k-4459.0)<.5){lo=0.182;return vec4(2.343,5.467,15.621,0.5112);}
if(abs(k-4460.0)<.5){lo=0.297;return vec4(3.247,0.974,6.493,0.5365);}
}else{
if(k<4462.5){
if(abs(k-4461.0)<.5){lo=0.256;return vec4(0.006,0.015,0.042,0.7335);}
if(abs(k-4462.0)<.5){lo=0.122;return vec4(0.012,0.004,0.024,0.8136);}
}else{
if(abs(k-4463.0)<.5){lo=0.226;return vec4(0.006,0.015,0.042,0.7841);}
if(abs(k-4464.0)<.5){lo=0.256;return vec4(0.012,0.004,0.024,0.9625);}
}
}
}
}
}
}else{
if(k<4647.5){
if(k<4555.5){
if(k<4549.5){
if(k<4546.5){
if(abs(k-4544.0)<.5){lo=0.23;return vec4(0.038,0.012,0.077,0.85);}
if(abs(k-4545.0)<.5){lo=0.283;return vec4(0.038,0.012,0.077,0.0224);}
if(abs(k-4546.0)<.5){lo=0.122;return vec4(0.051,0.024,0.06,0.1097);}
}else{
if(abs(k-4547.0)<.5){lo=0.148;return vec4(0.006,0.015,0.042,0.181);}
if(abs(k-4548.0)<.5){lo=0.194;return vec4(0.051,0.024,0.06,0.1647);}
if(abs(k-4549.0)<.5){lo=0.222;return vec4(0.006,0.015,0.042,0.1497);}
}
}else{
if(k<4552.5){
if(abs(k-4550.0)<.5){lo=0.154;return vec4(0.966,2.255,6.442,0.3662);}
if(abs(k-4551.0)<.5){lo=0.276;return vec4(0.051,0.024,0.06,0.4063);}
if(abs(k-4552.0)<.5){lo=0.239;return vec4(0.006,0.015,0.042,0.5065);}
}else{
if(abs(k-4553.0)<.5){lo=0.258;return vec4(0.012,0.004,0.024,0.4085);}
if(abs(k-4554.0)<.5){lo=0.227;return vec4(0.051,0.024,0.06,0.6269);}
if(abs(k-4555.0)<.5){lo=0.199;return vec4(0.038,0.012,0.077,0.568);}
}
}
}else{
if(k<4640.5){
if(k<4558.5){
if(abs(k-4556.0)<.5){lo=0.135;return vec4(0.051,0.024,0.06,0.6586);}
if(abs(k-4557.0)<.5){lo=0.161;return vec4(0.038,0.012,0.077,0.824);}
if(abs(k-4558.0)<.5){lo=0.159;return vec4(0.051,0.024,0.06,0.8299);}
}else{
if(abs(k-4559.0)<.5){lo=0.277;return vec4(0.051,0.024,0.06,0.8737);}
if(abs(k-4560.0)<.5){lo=0.201;return vec4(0.051,0.024,0.06,0.9848);}
if(abs(k-4640.0)<.5){lo=0.262;return vec4(0.051,0.024,0.06,0.0307);}
}
}else{
if(k<4643.5){
if(abs(k-4641.0)<.5){lo=0.139;return vec4(0.006,0.015,0.042,0.1078);}
if(abs(k-4642.0)<.5){lo=0.239;return vec4(6.134,2.887,7.216,0.0439);}
if(abs(k-4643.0)<.5){lo=0.228;return vec4(0.006,0.015,0.042,0.0962);}
}else{
if(k<4645.5){
if(abs(k-4644.0)<.5){lo=0.155;return vec4(3.652,1.096,7.304,0.2282);}
if(abs(k-4645.0)<.5){lo=0.168;return vec4(0.038,0.012,0.077,0.2622);}
}else{
if(abs(k-4646.0)<.5){lo=0.288;return vec4(5.492,1.648,10.983,0.3639);}
if(abs(k-4647.0)<.5){lo=0.217;return vec4(7.529,2.259,15.058,0.4346);}
}
}
}
}
}else{
if(k<4739.5){
if(k<4653.5){
if(k<4650.5){
if(abs(k-4648.0)<.5){lo=0.187;return vec4(0.006,0.015,0.042,0.3957);}
if(abs(k-4649.0)<.5){lo=0.158;return vec4(0.012,0.004,0.024,0.4637);}
if(abs(k-4650.0)<.5){lo=0.289;return vec4(0.006,0.015,0.042,0.5748);}
}else{
if(abs(k-4651.0)<.5){lo=0.18;return vec4(0.038,0.012,0.077,0.6436);}
if(abs(k-4652.0)<.5){lo=0.188;return vec4(0.038,0.012,0.077,0.7565);}
if(abs(k-4653.0)<.5){lo=0.156;return vec4(0.051,0.024,0.06,0.7016);}
}
}else{
if(k<4735.5){
if(abs(k-4654.0)<.5){lo=0.24;return vec4(0.038,0.012,0.077,0.7977);}
if(abs(k-4655.0)<.5){lo=0.262;return vec4(0.006,0.015,0.042,0.8827);}
if(abs(k-4656.0)<.5){lo=0.225;return vec4(0.006,0.015,0.042,0.995);}
}else{
if(k<4737.5){
if(abs(k-4736.0)<.5){lo=0.137;return vec4(0.038,0.012,0.077,0.0868);}
if(abs(k-4737.0)<.5){lo=0.199;return vec4(5.195,1.558,10.389,0.0984);}
}else{
if(abs(k-4738.0)<.5){lo=0.204;return vec4(0.006,0.015,0.042,0.0846);}
if(abs(k-4739.0)<.5){lo=0.17;return vec4(0.051,0.024,0.06,0.2465);}
}
}
}
}else{
if(k<4745.5){
if(k<4742.5){
if(abs(k-4740.0)<.5){lo=0.284;return vec4(0.006,0.015,0.042,0.2245);}
if(abs(k-4741.0)<.5){lo=0.268;return vec4(5.191,1.557,10.382,0.3839);}
if(abs(k-4742.0)<.5){lo=0.161;return vec4(0.006,0.015,0.042,0.4367);}
}else{
if(abs(k-4743.0)<.5){lo=0.231;return vec4(0.012,0.004,0.024,0.4029);}
if(abs(k-4744.0)<.5){lo=0.232;return vec4(0.006,0.015,0.042,0.5114);}
if(abs(k-4745.0)<.5){lo=0.146;return vec4(13.461,6.335,15.837,0.5573);}
}
}else{
if(k<4748.5){
if(abs(k-4746.0)<.5){lo=0.225;return vec4(0.038,0.012,0.077,0.5685);}
if(abs(k-4747.0)<.5){lo=0.212;return vec4(0.006,0.015,0.042,0.661);}
if(abs(k-4748.0)<.5){lo=0.189;return vec4(7.145,2.143,14.289,0.7945);}
}else{
if(k<4750.5){
if(abs(k-4749.0)<.5){lo=0.219;return vec4(0.006,0.015,0.042,0.8911);}
if(abs(k-4750.0)<.5){lo=0.136;return vec4(0.012,0.004,0.024,0.8389);}
}else{
if(abs(k-4751.0)<.5){lo=0.266;return vec4(0.038,0.012,0.077,0.0133);}
if(abs(k-4752.0)<.5){lo=0.18;return vec4(0.012,0.004,0.024,0.9595);}
}
}
}
}
}
}
}
return vec4(0.);}
vec3 sfP_s11(float k){
if(k<21.5){
if(k<10.5){
if(k<4.5){
if(k<1.5){
if(abs(k-0.0)<.5){return vec3(4.757,1.427,9.514);}
if(abs(k-1.0)<.5){return vec3(5.192,1.558,10.384);}
}else{
if(abs(k-2.0)<.5){return vec3(7.3,2.19,14.601);}
if(abs(k-3.0)<.5){return vec3(6.452,1.936,12.903);}
if(abs(k-4.0)<.5){return vec3(5.195,1.558,10.389);}
}
}else{
if(k<7.5){
if(abs(k-5.0)<.5){return vec3(1.891,4.411,12.603);}
if(abs(k-6.0)<.5){return vec3(6.134,2.887,7.216);}
if(abs(k-7.0)<.5){return vec3(10.388,4.888,12.221);}
}else{
if(abs(k-8.0)<.5){return vec3(1.636,3.817,10.906);}
if(abs(k-9.0)<.5){return vec3(12.101,5.695,14.237);}
if(abs(k-10.0)<.5){return vec3(6.447,1.934,12.894);}
}
}
}else{
if(k<15.5){
if(k<12.5){
if(abs(k-11.0)<.5){return vec3(3.088,0.926,6.176);}
if(abs(k-12.0)<.5){return vec3(3.652,1.096,7.304);}
}else{
if(abs(k-13.0)<.5){return vec3(5.066,1.52,10.131);}
if(abs(k-14.0)<.5){return vec3(3.582,1.075,7.165);}
if(abs(k-15.0)<.5){return vec3(2.151,5.018,14.338);}
}
}else{
if(k<18.5){
if(abs(k-16.0)<.5){return vec3(5.191,1.557,10.382);}
if(abs(k-17.0)<.5){return vec3(10.982,5.168,12.92);}
if(abs(k-18.0)<.5){return vec3(0.966,2.255,6.442);}
}else{
if(abs(k-19.0)<.5){return vec3(5.492,1.648,10.983);}
if(abs(k-20.0)<.5){return vec3(7.281,2.184,14.562);}
if(abs(k-21.0)<.5){return vec3(7.529,2.259,15.058);}
}
}
}
}else{
if(k<32.5){
if(k<26.5){
if(k<23.5){
if(abs(k-22.0)<.5){return vec3(6.96,2.088,13.919);}
if(abs(k-23.0)<.5){return vec3(8.334,3.922,9.805);}
}else{
if(abs(k-24.0)<.5){return vec3(1.504,3.51,10.028);}
if(abs(k-25.0)<.5){return vec3(0.93,2.17,6.199);}
if(abs(k-26.0)<.5){return vec3(10.878,5.119,12.798);}
}
}else{
if(k<29.5){
if(abs(k-27.0)<.5){return vec3(13.461,6.335,15.837);}
if(abs(k-28.0)<.5){return vec3(1.645,3.837,10.963);}
if(abs(k-29.0)<.5){return vec3(6.583,1.975,13.167);}
}else{
if(abs(k-30.0)<.5){return vec3(1.771,4.132,11.806);}
if(abs(k-31.0)<.5){return vec3(10.803,5.084,12.71);}
if(abs(k-32.0)<.5){return vec3(7.514,2.254,15.029);}
}
}
}else{
if(k<38.5){
if(k<35.5){
if(abs(k-33.0)<.5){return vec3(2.343,5.467,15.621);}
if(abs(k-34.0)<.5){return vec3(7.446,2.234,14.892);}
if(abs(k-35.0)<.5){return vec3(10.526,4.953,12.383);}
}else{
if(abs(k-36.0)<.5){return vec3(5.908,1.772,11.817);}
if(abs(k-37.0)<.5){return vec3(3.509,1.053,7.018);}
if(abs(k-38.0)<.5){return vec3(3.247,0.974,6.493);}
}
}else{
if(k<41.5){
if(abs(k-39.0)<.5){return vec3(7.145,2.143,14.289);}
if(abs(k-40.0)<.5){return vec3(5.475,2.576,6.441);}
if(abs(k-41.0)<.5){return vec3(7.227,2.168,14.453);}
}else{
if(abs(k-42.0)<.5){return vec3(2.387,5.57,15.914);}
if(abs(k-43.0)<.5){return vec3(9.039,4.254,10.634);}
if(abs(k-44.0)<.5){return vec3(0.968,2.26,6.456);}
}
}
}
}
return vec3(0.);}
vec3 sfE_s11(vec2 c,float T,float BRE,float PM,float AM){float lo;
if(PM>.5){ // Pattern: every tile can light, in the scene's own colours; all of it closes on the loop
if(abs(c.x)>8.0||c.y<-2.0||c.y>9.0)return vec3(0.);
float hh=fract(sin(dot(c,vec2(12.9898,78.233)))*43758.5453);vec3 pc=sfP_s11(floor(hh*45.0));float v;float ph=fract(T/6.28318);
if(PM<1.5){ // dance floor: 8 beats a loop, tiles hop on and off, each beat easing into the next
float bt=ph*8.;float bi=floor(bt),fr=bt-bi;float d=.12+AM*.45;float b0=mod(bi,8.),b1=mod(bi+1.,8.);
float o0=step(fract(sin(dot(c+vec2(b0*7.13,b0*3.71),vec2(12.9898,78.233)))*43758.5453),d),o1=step(fract(sin(dot(c+vec2(b1*7.13,b1*3.71),vec2(12.9898,78.233)))*43758.5453),d);
v=mix(o0,o1,smoothstep(.55,1.,fr));}
else if(PM<2.5){ // pulse: different tiles breathe in and out on their own, once or twice a loop
float k=1.+step(.5,fract(hh*3.7));v=step(fract(hh*7.13),.25+AM*.6)*smoothstep(.35,1.,.5+.5*cos(T*k+hh*18.85));}
else if(PM<3.5){ // waves: the whole floor partly lit, light rolling across it
v=mix(.06+AM*.35,1.,smoothstep(.2,1.,.5+.5*cos(T-c.x*.55-c.y*.35)));}
else{ // ripple: rings of light from the middle of the floor
v=mix(.04+AM*.35,1.,smoothstep(.3,1.,.5+.5*cos(2.*T-length(c-vec2(0.,3.5))*.9)));}
return pc*v*(PM>2.5?.55:.85);}
vec4 e=sfT_s11(c.x+40.+(c.y+40.)*96.,lo);
if(e.r+e.g+e.b<.001)return vec3(0.);float w=.5+.5*cos(T+e.w*6.28318);
if(lo<0.){float x=clamp((w-.4)/.5,0.,1.);return e.rgb*mix(1.,x*x*(3.-2.*x),BRE);}   // swapped floors (sigmotion.py --round6): fully off and on
return e.rgb*mix(1.,lo+(1.-lo)*w,BRE);}
float sfI_s11(vec2 q){float a=r.x/r.y;vec3 ro=vec3(0.0,3.5,9.0);vec3 rd=normalize(vec3(1.0,0.0,0.0)*(q.x*0.51429/a)+vec3(0.0,1.0,0.0)*(q.y*0.51429/a)-vec3(0.0,0.0,1.0));if(rd.z>-.0001)return -1.;
float t0=(.12-ro.z)/rd.z;vec3 p0=ro+rd*t0;float best=1e4;vec2 bc=vec2(0.);vec2 c0=floor(p0.xy/1.05+.5);vec2 st=sign(rd.xy);
for(int k=0;k<4;k++){vec2 c=c0+(k==1?vec2(st.x,0.):k==2?vec2(0.,st.y):k==3?st:vec2(0.));
if(abs(c.x)>8.0+.5||c.y<-2.0-.5||c.y>9.0+.5)continue;vec2 tt=srSlab(ro-vec3(c*1.05,0.),rd,vec3(.48,.48,.12));if(tt.x<tt.y&&tt.x>0.&&tt.x<best){best=tt.x;bc=c;}}
if(best>1e3)return -1.;vec3 hp=(ro+rd*best-vec3(bc*1.05,0.))/vec3(.48,.48,.12);vec3 ah=abs(hp);
float fc=ah.z>max(ah.x,ah.y)?0.:ah.x>ah.y?(hp.x>0.?1.:2.):(hp.y>0.?3.:4.);return (bc.x+bc.y*97.)*8.+fc;}
// ray / hexagonal prism (centre c on the floor, circumradius R, rotation a, height h): entry, exit, entry normal
vec2 srHex(vec3 ro,vec3 rd,vec2 c,float R,float a,float h,out vec3 nn){float ap=R*.8660254;float tn=-1e4,tf=1e4;nn=vec3(0.);
for(int k=0;k<3;k++){float an=a+.5235988+float(k)*1.0471976;vec3 n=vec3(cos(an),sin(an),0.);float o=dot(ro.xy-c,n.xy);float d=dot(rd,n);
if(abs(d)<1e-6){if(abs(o)>ap)return vec2(1.,-1.);continue;}float t1=(-ap-o)/d,t2=(ap-o)/d;vec3 n1=-n;if(t1>t2){float tt=t1;t1=t2;t2=tt;n1=n;}
if(t1>tn){tn=t1;nn=n1;}tf=min(tf,t2);}
if(abs(rd.z)>1e-6){float t1=(0.-ro.z)/rd.z,t2=(h-ro.z)/rd.z;vec3 n1=vec3(0.,0.,-1.);if(t1>t2){float tt=t1;t1=t2;t2=tt;n1=vec3(0.,0.,1.);}if(t1>tn){tn=t1;nn=n1;}tf=min(tf,t2);}
else if(ro.z<0.||ro.z>h)return vec2(1.,-1.);
return vec2(tn,tf);}
vec4 shT_s17(float k,out vec4 B,out vec4 C){B=vec4(0.);C=vec4(0.);
if(k<9.5){
if(k<4.5){
if(k<1.5){
if(abs(k-0.0)<.5){B=vec4(1.0,0.03,0.12,2.6);C=vec4(0.9562,0.19,2.3226,0.);return vec4(-1.7926,0.0,1.6,0.4891);}
if(abs(k-1.0)<.5){B=vec4(0.06,0.2,1.0,2.6);C=vec4(0.2064,0.206,1.8574,0.);return vec4(1.7646,0.9,2.4,0.4603);}
}else{
if(abs(k-2.0)<.5){B=vec4(0.06,0.2,1.0,2.6);C=vec4(0.0357,0.271,0.321,0.);return vec4(-1.8017,1.9,3.2,0.6086);}
if(abs(k-3.0)<.5){B=vec4(1.0,0.03,0.12,2.6);C=vec4(0.3075,0.183,2.7676,0.);return vec4(1.8024,2.8,3.2,0.5256);}
if(abs(k-4.0)<.5){B=vec4(0.6,0.05,1.0,2.6);C=vec4(0.0926,0.16,0.8332,0.);return vec4(-1.858,3.8,3.2,0.603);}
}
}else{
if(k<6.5){
if(abs(k-5.0)<.5){B=vec4(0.6,0.05,1.0,2.6);C=vec4(0.4133,0.122,3.7198,0.);return vec4(1.8754,4.7,1.6,0.5127);}
if(abs(k-6.0)<.5){B=vec4(0.6,0.05,1.0,2.6);C=vec4(0.1732,0.161,1.559,0.);return vec4(-1.5186,5.7,3.2,0.5357);}
}else{
if(abs(k-7.0)<.5){B=vec4(1.0,0.03,0.12,2.6);C=vec4(0.5279,0.247,4.7507,0.);return vec4(1.581,6.6,4.2,0.1357);}
if(abs(k-8.0)<.5){B=vec4(1.0,0.03,0.12,2.6);C=vec4(0.3103,0.233,2.7923,0.);return vec4(-1.6087,7.6,1.6,0.5442);}
if(abs(k-9.0)<.5){B=vec4(0.06,0.2,1.0,2.6);C=vec4(0.4747,0.157,4.272,0.);return vec4(1.5118,8.5,4.2,0.025);}
}
}
}else{
if(k<14.5){
if(k<11.5){
if(abs(k-10.0)<.5){B=vec4(0.6,0.05,1.0,2.6);C=vec4(0.3578,0.219,3.2199,0.);return vec4(-1.7609,9.5,2.4,0.1573);}
if(abs(k-11.0)<.5){B=vec4(1.0,0.03,0.12,2.6);C=vec4(0.6272,0.294,5.6447,0.);return vec4(1.852,10.4,3.2,0.1509);}
}else{
if(abs(k-12.0)<.5){B=vec4(1.0,0.03,0.12,2.6);C=vec4(0.5631,0.162,5.0675,0.);return vec4(-1.8922,11.4,4.2,0.1725);}
if(abs(k-13.0)<.5){B=vec4(0.6,0.05,1.0,2.6);C=vec4(0.764,0.173,0.5926,0.);return vec4(1.8393,12.3,1.6,0.8747);}
if(abs(k-14.0)<.5){B=vec4(0.06,0.2,1.0,2.6);C=vec4(0.6001,0.126,5.4012,0.);return vec4(-1.6902,13.3,2.4,0.5945);}
}
}else{
if(k<16.5){
if(abs(k-15.0)<.5){B=vec4(1.0,0.03,0.12,2.6);C=vec4(0.8055,0.153,0.9659,0.);return vec4(1.7544,14.2,2.4,0.4359);}
if(abs(k-16.0)<.5){B=vec4(1.0,0.03,0.12,2.6);C=vec4(0.6382,0.226,5.7442,0.);return vec4(-1.654,15.2,3.2,0.3541);}
}else{
if(abs(k-17.0)<.5){B=vec4(0.06,0.2,1.0,2.6);C=vec4(0.9017,0.143,1.8323,0.);return vec4(1.64,16.1,3.2,0.1028);}
if(abs(k-18.0)<.5){B=vec4(0.06,0.2,1.0,2.6);C=vec4(0.6783,0.287,6.1047,0.);return vec4(-1.6142,17.1,3.2,0.8912);}
if(abs(k-19.0)<.5){B=vec4(1.0,0.03,0.12,2.6);C=vec4(0.0299,0.13,0.2688,0.);return vec4(1.6234,18.0,1.6,0.568);}
}
}
}
return vec4(0.);}
float shI_s17(vec2 q){float a=r.x/r.y;vec3 ro=vec3(0.0,-3.0,1.1);vec3 rd=normalize(vec3(1.0,0.0,0.0)*(q.x*0.64286/a)+vec3(0.0,-0.04541,0.99897)*(q.y*0.64286/a)-vec3(0.0,-0.99897,-0.04541));float off=0.;
for(int bounce=0;bounce<2;bounce++){float best=1e4;float id=-1.;
for(int i=0;i<20;i++){vec4 Bi,Ci;vec4 Ai=shT_s17(float(i),Bi,Ci);vec3 nn;vec2 tt=srHex(ro,rd,Ai.xy,.42,Ai.w,Ai.z,nn);if(tt.x<tt.y&&tt.x>.001&&tt.x<best){best=tt.x;id=float(i);}}
float tfl=rd.z<0.?-ro.z/rd.z:1e4;
if(tfl<best&&bounce==0){vec3 hp=ro+rd*tfl;ro=hp;rd=reflect(rd,vec3(0.,0.,1.));rd.xy+=(vec2(sin(hp.x*9.),cos(hp.y*7.))*.004);rd=normalize(rd);off=100.;continue;}
return id+off;}
return -1.+off;}
vec4 shT_s19(float k,out vec4 B,out vec4 C){B=vec4(0.);C=vec4(0.);
if(k<14.5){
if(k<6.5){
if(k<2.5){
if(abs(k-0.0)<.5){B=vec4(1.0,0.03,0.12,2.6);C=vec4(0.9626,0.209,2.38,0.);return vec4(-4.48,2.0,3.0,0.5236);}
if(abs(k-1.0)<.5){B=vec4(0.06,0.2,1.0,2.6);C=vec4(0.9651,0.185,2.4031,0.);return vec4(-3.36,2.0,2.2,0.5236);}
if(abs(k-2.0)<.5){B=vec4(1.0,0.03,0.12,2.6);C=vec4(0.0515,0.193,0.4638,0.);return vec4(-2.24,2.0,3.0,0.5236);}
}else{
if(k<4.5){
if(abs(k-3.0)<.5){B=vec4(0.06,0.2,1.0,2.6);C=vec4(0.114,0.167,1.0257,0.);return vec4(-1.12,2.0,3.8,0.5236);}
if(abs(k-4.0)<.5){B=vec4(1.0,0.03,0.12,2.6);C=vec4(0.1285,0.142,1.1565,0.);return vec4(0.0,2.0,4.6,0.5236);}
}else{
if(abs(k-5.0)<.5){B=vec4(0.06,0.2,1.0,2.6);C=vec4(0.2162,0.21,1.9456,0.);return vec4(1.12,2.0,3.0,0.5236);}
if(abs(k-6.0)<.5){B=vec4(1.0,0.03,0.12,2.6);C=vec4(0.3764,0.276,3.3879,0.);return vec4(2.24,2.0,4.6,0.5236);}
}
}
}else{
if(k<10.5){
if(k<8.5){
if(abs(k-7.0)<.5){B=vec4(0.6,0.05,1.0,2.6);C=vec4(0.4527,0.262,4.0741,0.);return vec4(3.36,2.0,2.2,0.5236);}
if(abs(k-8.0)<.5){B=vec4(1.0,0.03,0.12,2.6);C=vec4(0.4625,0.223,4.1625,0.);return vec4(4.48,2.0,2.2,0.5236);}
}else{
if(abs(k-9.0)<.5){B=vec4(0.06,0.2,1.0,2.21);C=vec4(0.0542,0.232,0.4882,0.);return vec4(-4.49,4.2,4.4,0.5236);}
if(abs(k-10.0)<.5){B=vec4(1.0,0.03,0.12,2.21);C=vec4(0.0065,0.139,0.0581,0.);return vec4(-3.37,4.2,4.4,0.5236);}
}
}else{
if(k<12.5){
if(abs(k-11.0)<.5){B=vec4(0.6,0.05,1.0,2.21);C=vec4(0.057,0.236,0.5127,0.);return vec4(-2.25,4.2,2.8,0.5236);}
if(abs(k-12.0)<.5){B=vec4(1.0,0.03,0.12,2.21);C=vec4(0.1373,0.135,1.2353,0.);return vec4(-1.13,4.2,2.0,0.5236);}
}else{
if(abs(k-13.0)<.5){B=vec4(0.6,0.05,1.0,2.21);C=vec4(0.3068,0.131,2.7615,0.);return vec4(-0.01,4.2,2.8,0.5236);}
if(abs(k-14.0)<.5){B=vec4(1.0,0.03,0.12,2.21);C=vec4(0.3553,0.288,3.1978,0.);return vec4(1.11,4.2,2.8,0.5236);}
}
}
}
}else{
if(k<22.5){
if(k<18.5){
if(k<16.5){
if(abs(k-15.0)<.5){B=vec4(0.6,0.05,1.0,2.21);C=vec4(0.4817,0.276,4.3351,0.);return vec4(2.23,4.2,2.8,0.5236);}
if(abs(k-16.0)<.5){B=vec4(1.0,0.03,0.12,2.21);C=vec4(0.5248,0.142,4.7231,0.);return vec4(3.35,4.2,4.4,0.5236);}
}else{
if(abs(k-17.0)<.5){B=vec4(0.6,0.05,1.0,2.21);C=vec4(0.5834,0.233,5.2507,0.);return vec4(4.47,4.2,2.8,0.5236);}
if(abs(k-18.0)<.5){B=vec4(1.0,0.03,0.12,2.21);C=vec4(0.6594,0.28,5.9348,0.);return vec4(5.59,4.2,2.0,0.5236);}
}
}else{
if(k<20.5){
if(abs(k-19.0)<.5){B=vec4(1.0,0.03,0.12,1.82);C=vec4(0.0917,0.201,0.8253,0.);return vec4(-6.16,7.0,2.6,0.5236);}
if(abs(k-20.0)<.5){B=vec4(0.06,0.2,1.0,1.82);C=vec4(0.0165,0.136,0.1481,0.);return vec4(-5.04,7.0,2.6,0.5236);}
}else{
if(abs(k-21.0)<.5){B=vec4(1.0,0.03,0.12,1.82);C=vec4(0.1569,0.242,1.4119,0.);return vec4(-3.92,7.0,2.6,0.5236);}
if(abs(k-22.0)<.5){B=vec4(0.06,0.2,1.0,1.82);C=vec4(0.1719,0.125,1.5473,0.);return vec4(-2.8,7.0,2.6,0.5236);}
}
}
}else{
if(k<26.5){
if(k<24.5){
if(abs(k-23.0)<.5){B=vec4(1.0,0.03,0.12,1.82);C=vec4(0.371,0.241,3.3392,0.);return vec4(-1.68,7.0,2.6,0.5236);}
if(abs(k-24.0)<.5){B=vec4(0.6,0.05,1.0,1.82);C=vec4(0.3857,0.261,3.4717,0.);return vec4(-0.56,7.0,1.8,0.5236);}
}else{
if(abs(k-25.0)<.5){B=vec4(1.0,0.03,0.12,1.82);C=vec4(0.4652,0.292,4.1871,0.);return vec4(0.56,7.0,3.4,0.5236);}
if(abs(k-26.0)<.5){B=vec4(0.06,0.2,1.0,1.82);C=vec4(0.4988,0.137,4.4893,0.);return vec4(1.68,7.0,2.6,0.5236);}
}
}else{
if(k<28.5){
if(abs(k-27.0)<.5){B=vec4(1.0,0.03,0.12,1.82);C=vec4(0.5831,0.281,5.2479,0.);return vec4(2.8,7.0,1.8,0.5236);}
if(abs(k-28.0)<.5){B=vec4(0.6,0.05,1.0,1.82);C=vec4(0.6187,0.167,5.5679,0.);return vec4(3.92,7.0,2.6,0.5236);}
}else{
if(abs(k-29.0)<.5){B=vec4(0.6,0.05,1.0,1.82);C=vec4(0.7618,0.288,0.5727,0.);return vec4(5.04,7.0,2.6,0.5236);}
if(abs(k-30.0)<.5){B=vec4(0.06,0.2,1.0,1.82);C=vec4(0.8515,0.268,1.3805,0.);return vec4(6.16,7.0,3.4,0.5236);}
}
}
}
}
return vec4(0.);}
float shI_s19(vec2 q){float a=r.x/r.y;vec3 ro=vec3(0.0,-5.5,1.6);vec3 rd=normalize(vec3(1.0,0.0,0.0)*(q.x*0.51429/a)+vec3(0.0,-0.03156,0.9995)*(q.y*0.51429/a)-vec3(0.0,-0.9995,-0.03156));float off=0.;
for(int bounce=0;bounce<2;bounce++){float best=1e4;float id=-1.;
for(int i=0;i<31;i++){vec4 Bi,Ci;vec4 Ai=shT_s19(float(i),Bi,Ci);vec3 nn;vec2 tt=srHex(ro,rd,Ai.xy,.42,Ai.w,Ai.z,nn);if(tt.x<tt.y&&tt.x>.001&&tt.x<best){best=tt.x;id=float(i);}}
float tfl=rd.z<0.?-ro.z/rd.z:1e4;
if(tfl<best&&bounce==0){vec3 hp=ro+rd*tfl;ro=hp;rd=reflect(rd,vec3(0.,0.,1.));rd.xy+=(vec2(sin(hp.x*9.),cos(hp.y*7.))*.004);rd=normalize(rd);off=100.;continue;}
return id+off;}
return -1.+off;}
float srH3(vec3 p){p=fract(p*vec3(.1031,.1030,.0973));p+=dot(p,p.yxz+33.33);return fract((p.x+p.y)*p.z);}
float srN3(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
return mix(mix(mix(srH3(i),srH3(i+vec3(1,0,0)),f.x),mix(srH3(i+vec3(0,1,0)),srH3(i+vec3(1,1,0)),f.x),f.y),mix(mix(srH3(i+vec3(0,0,1)),srH3(i+vec3(1,0,1)),f.x),mix(srH3(i+vec3(0,1,1)),srH3(i+vec3(1,1,1)),f.x),f.y),f.z);}
float srIceH(vec3 p){return srN3(p*13.)*.45+srN3(p*22.)*.12+srN3(p*5.)*.5;}
vec3 srIceBump(vec3 p,vec3 n,float k){vec2 e=vec2(.01,0.);vec3 g=vec3(srIceH(p+e.xyy)-srIceH(p-e.xyy),srIceH(p+e.yxy)-srIceH(p-e.yxy),srIceH(p+e.yyx)-srIceH(p-e.yyx))/.02;return normalize(n-k*(g-n*dot(g,n))*.04);}
vec3 srDisk(vec3 ro,vec3 rd,vec3 c,vec3 nz,float rad,vec3 L,float soft){float dn=dot(rd,nz);if(dn>-.0001)return vec3(0.);
float t=dot(c-ro,nz)/dn;if(t<0.)return vec3(0.);float d=length(ro+rd*t-c);float s=soft*t;return L*smoothstep(rad+s,rad-s,d);}
vec4 siT_s18(float k,out vec4 B,out vec4 R0,out vec4 R1){B=vec4(0.);R0=vec4(1.,0.,0.,0.);R1=vec4(0.,1.,0.,0.);
if(k<43.5){
if(k<21.5){
if(k<10.5){
if(k<4.5){
if(k<1.5){
if(abs(k-0.0)<.5){B=vec4(0.7638,0.6736,0.7273,0.);R0=vec4(0.9928,0.1107,0.0455,0.);R1=vec4(-0.1122,0.9932,0.0307,0.);return vec4(-6.8143,2.1224,0.7273,0.);}
if(abs(k-1.0)<.5){B=vec4(0.6267,0.6197,0.6461,0.);R0=vec4(0.998,-0.0541,0.0321,0.);R1=vec4(0.0546,0.9984,-0.0126,0.);return vec4(-6.6942,1.8437,2.1106,0.);}
}else{
if(abs(k-2.0)<.5){B=vec4(0.5603,0.5418,0.5815,0.);R0=vec4(0.9967,-0.0699,0.0402,0.);R1=vec4(0.0715,0.9967,-0.0389,0.);return vec4(-6.7841,1.9587,3.3482,0.);}
if(abs(k-3.0)<.5){B=vec4(0.7016,0.593,0.6544,0.);R0=vec4(0.9877,-0.1504,-0.0428,0.);R1=vec4(0.1499,0.9886,-0.0149,0.);return vec4(-6.7588,1.8097,4.5942,0.);}
if(abs(k-4.0)<.5){B=vec4(0.5511,0.4251,0.5295,0.);R0=vec4(0.9999,0.008,0.011,0.);R1=vec4(-0.0077,0.9996,-0.0286,0.);return vec4(-5.6735,2.1738,0.5295,0.);}
}
}else{
if(k<7.5){
if(abs(k-5.0)<.5){B=vec4(0.7477,0.6573,0.6991,0.);R0=vec4(0.9992,0.0389,0.0061,0.);R1=vec4(-0.039,0.9992,0.0126,0.);return vec4(-5.5687,1.866,1.7681,0.);}
if(abs(k-6.0)<.5){B=vec4(0.8326,0.6747,0.7374,0.);R0=vec4(0.999,0.0034,-0.0452,0.);R1=vec4(-0.0044,0.9998,-0.0204,0.);return vec4(-5.6096,1.9836,3.2146,0.);}
if(abs(k-7.0)<.5){B=vec4(0.5879,0.4804,0.5661,0.);R0=vec4(0.9908,0.132,0.03,0.);R1=vec4(-0.1331,0.9903,0.0389,0.);return vec4(-5.6545,1.8453,4.5281,0.);}
}else{
if(abs(k-8.0)<.5){B=vec4(0.6332,0.6208,0.6506,0.);R0=vec4(0.9899,-0.1381,-0.0327,0.);R1=vec4(0.1389,0.99,0.023,0.);return vec4(-5.5283,1.9492,5.7549,0.);}
if(abs(k-9.0)<.5){B=vec4(0.6514,0.5055,0.6289,0.);R0=vec4(0.9992,-0.0395,0.0073,0.);R1=vec4(0.0394,0.999,0.0192,0.);return vec4(-5.5808,2.0979,7.0444,0.);}
if(abs(k-10.0)<.5){B=vec4(0.6311,0.5842,0.6223,0.);R0=vec4(0.9739,-0.2226,-0.0454,0.);R1=vec4(0.2221,0.9749,-0.0152,0.);return vec4(-4.424,2.0858,0.6223,0.);}
}
}
}else{
if(k<15.5){
if(k<12.5){
if(abs(k-11.0)<.5){B=vec4(0.517,0.4608,0.5533,0.);R0=vec4(0.9962,0.0767,0.0409,0.);R1=vec4(-0.0758,0.9968,-0.0239,0.);return vec4(-4.5518,2.1511,1.8078,0.);}
if(abs(k-12.0)<.5){B=vec4(0.6568,0.5321,0.5918,0.);R0=vec4(0.9879,-0.1553,-0.0018,0.);R1=vec4(0.1553,0.9878,-0.0117,0.);return vec4(-4.4231,1.879,2.9629,0.);}
}else{
if(abs(k-13.0)<.5){B=vec4(0.7083,0.6001,0.6281,0.);R0=vec4(0.9831,0.1828,0.012,0.);R1=vec4(-0.1822,0.9825,-0.0396,0.);return vec4(-3.4331,2.1765,0.6281,0.);}
if(abs(k-14.0)<.5){B=vec4(0.6845,0.5379,0.6321,0.);R0=vec4(0.9951,0.099,-0.0087,0.);R1=vec4(-0.0984,0.994,0.0486,0.);return vec4(-3.3225,2.0046,1.8983,0.);}
if(abs(k-15.0)<.5){B=vec4(0.5555,0.5151,0.6127,0.);R0=vec4(0.9737,0.2265,0.0258,0.);R1=vec4(-0.2273,0.9733,0.0319,0.);return vec4(-3.4438,2.0137,3.1531,0.);}
}
}else{
if(k<18.5){
if(abs(k-16.0)<.5){B=vec4(0.697,0.5254,0.6114,0.);R0=vec4(0.9825,0.1839,0.0311,0.);R1=vec4(-0.1827,0.9825,-0.0367,0.);return vec4(-3.3675,2.0521,4.3872,0.);}
if(abs(k-17.0)<.5){B=vec4(0.6622,0.62,0.6215,0.);R0=vec4(0.9941,0.1042,-0.0295,0.);R1=vec4(-0.1054,0.9936,-0.0415,0.);return vec4(-3.2702,2.1153,5.6301,0.);}
if(abs(k-18.0)<.5){B=vec4(0.5813,0.5469,0.5479,0.);R0=vec4(0.989,-0.146,0.0215,0.);R1=vec4(0.1454,0.989,0.0278,0.);return vec4(-3.4225,2.0855,6.8095,0.);}
}else{
if(abs(k-19.0)<.5){B=vec4(0.7953,0.6119,0.7297,0.);R0=vec4(0.9985,-0.0464,-0.0303,0.);R1=vec4(0.0471,0.9986,0.0243,0.);return vec4(-2.2026,1.9825,0.7297,0.);}
if(abs(k-20.0)<.5){B=vec4(0.7096,0.6317,0.7315,0.);R0=vec4(0.9915,-0.1261,-0.0307,0.);R1=vec4(0.1266,0.9919,0.0141,0.);return vec4(-2.1979,2.0301,2.2009,0.);}
if(abs(k-21.0)<.5){B=vec4(0.5649,0.5261,0.5362,0.);R0=vec4(0.9811,-0.1922,-0.0243,0.);R1=vec4(0.1923,0.9813,0.0012,0.);return vec4(-2.2956,1.9354,3.4785,0.);}
}
}
}
}else{
if(k<32.5){
if(k<26.5){
if(k<23.5){
if(abs(k-22.0)<.5){B=vec4(0.5955,0.5125,0.6325,0.);R0=vec4(0.9972,0.0749,0.008,0.);R1=vec4(-0.0745,0.9965,-0.0387,0.);return vec4(-2.1756,1.8333,4.6572,0.);}
if(abs(k-23.0)<.5){B=vec4(0.6124,0.5647,0.6284,0.);R0=vec4(0.9912,0.1243,0.0451,0.);R1=vec4(-0.1265,0.9908,0.0491,0.);return vec4(-2.1721,1.8044,5.9282,0.);}
}else{
if(abs(k-24.0)<.5){B=vec4(0.5767,0.4493,0.5154,0.);R0=vec4(0.9866,-0.1631,-0.0088,0.);R1=vec4(0.1632,0.9865,0.0114,0.);return vec4(-2.315,2.0164,7.082,0.);}
if(abs(k-25.0)<.5){B=vec4(0.5612,0.5232,0.6053,0.);R0=vec4(0.977,0.2133,0.0054,0.);R1=vec4(-0.2133,0.9769,0.0156,0.);return vec4(-1.209,1.8775,0.6053,0.);}
if(abs(k-26.0)<.5){B=vec4(0.5539,0.53,0.5355,0.);R0=vec4(0.977,0.2134,-0.0053,0.);R1=vec4(-0.2134,0.9763,-0.0354,0.);return vec4(-1.2076,1.9718,1.756,0.);}
}
}else{
if(k<29.5){
if(abs(k-27.0)<.5){B=vec4(0.7645,0.6818,0.7327,0.);R0=vec4(0.9992,0.0151,-0.0374,0.);R1=vec4(-0.0134,0.9989,0.0442,0.);return vec4(-1.2038,2.1949,3.0342,0.);}
if(abs(k-28.0)<.5){B=vec4(0.5671,0.4709,0.5336,0.);R0=vec4(0.9822,-0.1848,0.0332,0.);R1=vec4(0.1857,0.9822,-0.0269,0.);return vec4(-1.1938,2.029,4.3105,0.);}
if(abs(k-29.0)<.5){B=vec4(0.5894,0.6229,0.6367,0.);R0=vec4(0.9888,0.148,0.0178,0.);R1=vec4(-0.1484,0.9887,0.023,0.);return vec4(0.0853,2.0174,0.6367,0.);}
}else{
if(abs(k-30.0)<.5){B=vec4(0.6198,0.6504,0.6684,0.);R0=vec4(0.9913,0.1223,-0.0476,0.);R1=vec4(-0.124,0.9917,-0.0345,0.);return vec4(0.0361,2.0335,1.9518,0.);}
if(abs(k-31.0)<.5){B=vec4(0.5354,0.4982,0.5902,0.);R0=vec4(0.9869,-0.1591,0.0281,0.);R1=vec4(0.1598,0.9868,-0.0251,0.);return vec4(0.0213,2.1017,3.2204,0.);}
if(abs(k-32.0)<.5){B=vec4(0.6471,0.5214,0.6108,0.);R0=vec4(0.9894,-0.1447,0.0115,0.);R1=vec4(0.1446,0.9895,0.0079,0.);return vec4(0.0779,1.8167,4.4313,0.);}
}
}
}else{
if(k<37.5){
if(k<34.5){
if(abs(k-33.0)<.5){B=vec4(0.7048,0.5948,0.7274,0.);R0=vec4(0.998,0.0408,0.0491,0.);R1=vec4(-0.0383,0.998,-0.0496,0.);return vec4(-0.0182,1.9235,5.7795,0.);}
if(abs(k-34.0)<.5){B=vec4(0.6119,0.5929,0.6743,0.);R0=vec4(0.9981,-0.0485,0.0392,0.);R1=vec4(0.0491,0.9987,-0.013,0.);return vec4(1.1833,1.93,0.6743,0.);}
}else{
if(abs(k-35.0)<.5){B=vec4(0.6914,0.6256,0.6825,0.);R0=vec4(0.9921,-0.1158,0.0486,0.);R1=vec4(0.1148,0.9931,0.0231,0.);return vec4(1.1969,2.0887,2.0411,0.);}
if(abs(k-36.0)<.5){B=vec4(0.6374,0.512,0.6236,0.);R0=vec4(0.9768,0.2126,0.0263,0.);R1=vec4(-0.2128,0.9771,0.0059,0.);return vec4(1.0733,2.1522,3.3571,0.);}
if(abs(k-37.0)<.5){B=vec4(0.552,0.4601,0.5431,0.);R0=vec4(0.985,-0.1678,-0.0399,0.);R1=vec4(0.1683,0.9857,0.0092,0.);return vec4(2.2397,2.1125,0.5431,0.);}
}
}else{
if(k<40.5){
if(abs(k-38.0)<.5){B=vec4(0.6238,0.4435,0.5437,0.);R0=vec4(0.9903,0.1328,-0.0418,0.);R1=vec4(-0.134,0.9906,-0.0289,0.);return vec4(2.2777,2.1542,1.6398,0.);}
if(abs(k-39.0)<.5){B=vec4(0.517,0.4804,0.5041,0.);R0=vec4(0.9743,0.225,-0.0076,0.);R1=vec4(-0.2251,0.9735,-0.0405,0.);return vec4(2.3135,1.822,2.6977,0.);}
if(abs(k-40.0)<.5){B=vec4(0.6158,0.5344,0.5649,0.);R0=vec4(0.9986,-0.0501,-0.0196,0.);R1=vec4(0.0504,0.9986,0.0152,0.);return vec4(2.2576,2.1599,3.7767,0.);}
}else{
if(abs(k-41.0)<.5){B=vec4(0.561,0.5985,0.6051,0.);R0=vec4(0.9885,0.1484,0.0292,0.);R1=vec4(-0.1477,0.9887,-0.0237,0.);return vec4(2.3045,2.1882,4.9567,0.);}
if(abs(k-42.0)<.5){B=vec4(0.5886,0.5117,0.6062,0.);R0=vec4(0.9984,-0.0519,0.0214,0.);R1=vec4(0.0518,0.9987,0.0026,0.);return vec4(3.307,2.0222,0.6062,0.);}
if(abs(k-43.0)<.5){B=vec4(0.6996,0.5203,0.6375,0.);R0=vec4(0.9869,0.1555,0.044,0.);R1=vec4(-0.1566,0.9874,0.0245,0.);return vec4(3.4066,1.9653,1.86,0.);}
}
}
}
}
}else{
if(k<65.5){
if(k<54.5){
if(k<48.5){
if(k<45.5){
if(abs(k-44.0)<.5){B=vec4(0.5225,0.4759,0.554,0.);R0=vec4(0.9872,0.1573,0.0265,0.);R1=vec4(-0.1578,0.9873,0.0173,0.);return vec4(3.4002,2.0248,3.0615,0.);}
if(abs(k-45.0)<.5){B=vec4(0.5029,0.5164,0.5415,0.);R0=vec4(0.9748,-0.2228,0.0134,0.);R1=vec4(0.2229,0.9748,-0.0015,0.);return vec4(3.3955,1.8813,4.1671,0.);}
}else{
if(abs(k-46.0)<.5){B=vec4(0.7729,0.7143,0.7374,0.);R0=vec4(0.981,-0.1939,0.0101,0.);R1=vec4(0.194,0.981,-0.0075,0.);return vec4(4.5742,2.1533,0.7374,0.);}
if(abs(k-47.0)<.5){B=vec4(0.6571,0.652,0.6533,0.);R0=vec4(0.9711,0.236,-0.0348,0.);R1=vec4(-0.2342,0.9709,0.0499,0.);return vec4(4.547,1.8254,2.1381,0.);}
if(abs(k-48.0)<.5){B=vec4(0.7193,0.62,0.7166,0.);R0=vec4(0.9929,-0.1134,0.0359,0.);R1=vec4(0.1134,0.9935,0.0013,0.);return vec4(4.4274,1.8457,3.518,0.);}
}
}else{
if(k<51.5){
if(abs(k-49.0)<.5){B=vec4(0.6321,0.5458,0.5821,0.);R0=vec4(0.9881,-0.1536,-0.0076,0.);R1=vec4(0.153,0.987,-0.0499,0.);return vec4(5.5289,2.0915,0.5821,0.);}
if(abs(k-50.0)<.5){B=vec4(0.6062,0.5931,0.5973,0.);R0=vec4(0.9989,-0.0292,0.0375,0.);R1=vec4(0.0274,0.9984,0.0485,0.);return vec4(5.6147,1.9288,1.7715,0.);}
if(abs(k-51.0)<.5){B=vec4(0.5532,0.5241,0.6021,0.);R0=vec4(0.9963,-0.0863,0.0057,0.);R1=vec4(0.086,0.9953,0.0449,0.);return vec4(5.6427,2.1606,2.9809,0.);}
}else{
if(abs(k-52.0)<.5){B=vec4(0.6653,0.6412,0.6893,0.);R0=vec4(0.9896,-0.1418,-0.0237,0.);R1=vec4(0.1424,0.9894,0.0279,0.);return vec4(5.6641,2.1231,4.2822,0.);}
if(abs(k-53.0)<.5){B=vec4(0.5206,0.5191,0.5586,0.);R0=vec4(0.9966,-0.0751,0.0335,0.);R1=vec4(0.0735,0.9962,0.0461,0.);return vec4(5.6385,1.9952,5.5401,0.);}
if(abs(k-54.0)<.5){B=vec4(0.5022,0.5136,0.5468,0.);R0=vec4(0.9984,-0.0498,-0.0284,0.);R1=vec4(0.0492,0.9986,-0.0213,0.);return vec4(6.7142,1.8298,0.5468,0.);}
}
}
}else{
if(k<59.5){
if(k<56.5){
if(abs(k-55.0)<.5){B=vec4(0.6775,0.5824,0.6795,0.);R0=vec4(0.9799,0.1954,0.0393,0.);R1=vec4(-0.1936,0.98,-0.0458,0.);return vec4(6.6568,1.8506,1.7831,0.);}
if(abs(k-56.0)<.5){B=vec4(0.7954,0.6407,0.7127,0.);R0=vec4(0.9978,0.0643,0.0164,0.);R1=vec4(-0.0642,0.9979,-0.0057,0.);return vec4(6.6906,2.104,3.1853,0.);}
}else{
if(abs(k-57.0)<.5){B=vec4(0.7931,0.6727,0.6964,0.);R0=vec4(0.9855,0.1696,0.0078,0.);R1=vec4(-0.1696,0.9855,-0.0014,0.);return vec4(-3.901,2.693,0.6964,0.);}
if(abs(k-58.0)<.5){B=vec4(0.4906,0.4136,0.508,0.);R0=vec4(0.9986,-0.0406,-0.0349,0.);R1=vec4(0.0406,0.9992,0.0005,0.);return vec4(-3.8514,2.7737,1.9108,0.);}
if(abs(k-59.0)<.5){B=vec4(0.7587,0.623,0.6932,0.);R0=vec4(0.9983,-0.0568,-0.0121,0.);R1=vec4(0.0573,0.9976,0.0382,0.);return vec4(-4.0154,2.6037,3.122,0.);}
}
}else{
if(k<62.5){
if(abs(k-60.0)<.5){B=vec4(0.8202,0.6346,0.7162,0.);R0=vec4(0.9822,-0.1842,-0.0373,0.);R1=vec4(0.1842,0.9829,-0.0044,0.);return vec4(-2.8532,2.9032,0.7162,0.);}
if(abs(k-61.0)<.5){B=vec4(0.6388,0.4925,0.602,0.);R0=vec4(0.9857,-0.168,0.0092,0.);R1=vec4(0.1679,0.9858,0.0102,0.);return vec4(-2.789,2.8026,2.0444,0.);}
if(abs(k-62.0)<.5){B=vec4(0.4985,0.4584,0.503,0.);R0=vec4(0.9757,-0.2188,0.0076,0.);R1=vec4(0.2189,0.9745,-0.0497,0.);return vec4(-2.8972,2.7357,3.1594,0.);}
}else{
if(abs(k-63.0)<.5){B=vec4(0.7342,0.5658,0.6628,0.);R0=vec4(0.9922,-0.1206,0.033,0.);R1=vec4(0.1201,0.9927,0.014,0.);return vec4(-2.8046,2.8167,4.3351,0.);}
if(abs(k-64.0)<.5){B=vec4(0.6597,0.598,0.6175,0.);R0=vec4(0.9745,0.2202,-0.0436,0.);R1=vec4(-0.2214,0.9749,-0.0256,0.);return vec4(-1.6877,2.6316,0.6175,0.);}
if(abs(k-65.0)<.5){B=vec4(0.5135,0.4862,0.5136,0.);R0=vec4(0.9853,0.1674,0.0336,0.);R1=vec4(-0.1677,0.9858,0.0053,0.);return vec4(-1.6278,2.9273,1.7586,0.);}
}
}
}
}else{
if(k<76.5){
if(k<70.5){
if(k<67.5){
if(abs(k-66.0)<.5){B=vec4(0.5819,0.5191,0.6377,0.);R0=vec4(0.9989,0.0268,-0.0387,0.);R1=vec4(-0.0285,0.9987,-0.0423,0.);return vec4(-1.782,2.8739,2.9199,0.);}
if(abs(k-67.0)<.5){B=vec4(0.7537,0.6091,0.6816,0.);R0=vec4(0.9775,0.205,0.0499,0.);R1=vec4(-0.2058,0.9785,0.0115,0.);return vec4(-0.4867,2.7278,0.6816,0.);}
}else{
if(abs(k-68.0)<.5){B=vec4(0.6925,0.6656,0.6783,0.);R0=vec4(0.995,-0.0965,0.0249,0.);R1=vec4(0.0958,0.9949,0.0302,0.);return vec4(-0.5551,2.8694,2.0515,0.);}
if(abs(k-69.0)<.5){B=vec4(0.6183,0.5617,0.6382,0.);R0=vec4(0.9884,0.1512,0.0159,0.);R1=vec4(-0.1518,0.9875,0.0431,0.);return vec4(0.484,2.7591,0.6382,0.);}
if(abs(k-70.0)<.5){B=vec4(0.7083,0.5784,0.6455,0.);R0=vec4(0.9991,0.0375,0.0179,0.);R1=vec4(-0.0374,0.9993,-0.0054,0.);return vec4(0.5265,2.8701,1.9319,0.);}
}
}else{
if(k<73.5){
if(abs(k-71.0)<.5){B=vec4(0.5327,0.5164,0.5882,0.);R0=vec4(0.9988,-0.0447,0.0208,0.);R1=vec4(0.0457,0.9977,-0.0499,0.);return vec4(0.6409,2.9182,3.1755,0.);}
if(abs(k-72.0)<.5){B=vec4(0.4992,0.4453,0.509,0.);R0=vec4(0.9991,-0.0279,-0.0319,0.);R1=vec4(0.0282,0.9995,0.0103,0.);return vec4(1.7413,2.7075,0.509,0.);}
if(abs(k-73.0)<.5){B=vec4(0.6239,0.4632,0.5541,0.);R0=vec4(0.9986,0.0377,-0.038,0.);R1=vec4(-0.0394,0.9982,-0.0446,0.);return vec4(1.6313,2.6719,1.5821,0.);}
}else{
if(abs(k-74.0)<.5){B=vec4(0.6441,0.675,0.6765,0.);R0=vec4(0.9963,-0.0789,0.0347,0.);R1=vec4(0.0777,0.9964,0.0343,0.);return vec4(3.8963,2.8859,0.6765,0.);}
if(abs(k-75.0)<.5){B=vec4(0.7459,0.6509,0.701,0.);R0=vec4(0.9784,0.204,0.0322,0.);R1=vec4(-0.203,0.9786,-0.0324,0.);return vec4(3.8629,2.99,2.0639,0.);}
if(abs(k-76.0)<.5){B=vec4(0.5994,0.5617,0.5693,0.);R0=vec4(0.9984,0.0542,-0.0149,0.);R1=vec4(-0.0541,0.9985,0.0088,0.);return vec4(3.8812,2.8105,3.3442,0.);}
}
}
}else{
if(k<82.5){
if(k<79.5){
if(abs(k-77.0)<.5){B=vec4(0.7143,0.6492,0.7156,0.);R0=vec4(0.9997,0.0182,-0.0168,0.);R1=vec4(-0.0177,0.9994,0.0306,0.);return vec4(3.9086,2.9915,4.6392,0.);}
if(abs(k-78.0)<.5){B=vec4(0.5098,0.4557,0.5612,0.);R0=vec4(0.9941,-0.1072,-0.0143,0.);R1=vec4(0.1077,0.9936,0.0347,0.);return vec4(5.0667,2.7939,0.5612,0.);}
if(abs(k-79.0)<.5){B=vec4(0.5381,0.5569,0.5642,0.);R0=vec4(0.9708,0.2395,0.0144,0.);R1=vec4(-0.2399,0.97,0.0398,0.);return vec4(5.0323,2.9573,1.6965,0.);}
}else{
if(abs(k-80.0)<.5){B=vec4(0.6513,0.6563,0.678,0.);R0=vec4(0.9986,0.02,0.0486,0.);R1=vec4(-0.0202,0.9998,0.0031,0.);return vec4(4.9943,2.7951,2.9487,0.);}
if(abs(k-81.0)<.5){B=vec4(0.7167,0.5175,0.6267,0.);R0=vec4(0.9995,-0.0123,0.0281,0.);R1=vec4(0.0111,0.9991,0.0419,0.);return vec4(6.127,2.9748,0.6267,0.);}
if(abs(k-82.0)<.5){B=vec4(0.7234,0.569,0.6332,0.);R0=vec4(0.9917,-0.1273,-0.0164,0.);R1=vec4(0.1264,0.9907,-0.0498,0.);return vec4(6.1173,2.6949,1.8965,0.);}
}
}else{
if(k<85.5){
if(abs(k-83.0)<.5){B=vec4(0.6207,0.4726,0.5641,0.);R0=vec4(0.9703,-0.2405,0.0244,0.);R1=vec4(0.2414,0.9696,-0.0399,0.);return vec4(6.2426,2.6965,3.1039,0.);}
if(abs(k-84.0)<.5){B=vec4(0.5786,0.5884,0.6357,0.);R0=vec4(0.9992,0.0214,0.0337,0.);R1=vec4(-0.0216,0.9998,0.0046,0.);return vec4(6.1816,2.9443,4.3138,0.);}
if(abs(k-85.0)<.5){B=vec4(0.5983,0.5472,0.584,0.);R0=vec4(0.9743,0.2235,0.0287,0.);R1=vec4(-0.2233,0.9747,-0.0125,0.);return vec4(7.3148,2.785,0.584,0.);}
}else{
if(abs(k-86.0)<.5){B=vec4(0.553,0.5134,0.5646,0.);R0=vec4(0.9934,-0.1124,-0.024,0.);R1=vec4(0.1134,0.9924,0.0472,0.);return vec4(7.2557,2.8232,1.7426,0.);}
if(abs(k-87.0)<.5){B=vec4(0.5818,0.5242,0.613,0.);R0=vec4(0.9823,-0.1844,0.0327,0.);R1=vec4(0.1839,0.9828,0.0191,0.);return vec4(7.335,2.8909,2.9302,0.);}
if(abs(k-88.0)<.5){B=vec4(0.7346,0.5895,0.6982,0.);R0=vec4(0.9839,0.1767,-0.0258,0.);R1=vec4(-0.1761,0.9841,0.0253,0.);return vec4(7.2845,2.6579,4.2514,0.);}
}
}
}
}
}
return vec4(0.);}
float siI_s18(vec2 q){float a=r.x/r.y;vec3 ro=vec3(0.0,-8.5,2.4);vec3 rd=normalize(vec3(1.0,0.0,0.0)*(q.x*0.45/a)+vec3(0.0,0.01904,0.99982)*(q.y*0.45/a)-vec3(0.0,-0.99982,0.01904));float off=0.;
for(int bounce=0;bounce<2;bounce++){float best=1e4;float id=-1.;
for(int i=0;i<89;i++){vec4 B,R0,R1;vec4 Ci=siT_s18(float(i),B,R0,R1);vec3 R2=cross(R0.xyz,R1.xyz);vec3 o=ro-Ci.xyz;
vec2 tt=srSlab(vec3(dot(o,R0.xyz),dot(o,R1.xyz),dot(o,R2)),vec3(dot(rd,R0.xyz),dot(rd,R1.xyz),dot(rd,R2)),B.xyz);if(tt.x<tt.y&&tt.x>.001&&tt.x<best){best=tt.x;id=float(i);}}
float tfl=rd.z<0.?-ro.z/rd.z:1e4;
if(tfl<best)return 500.;   // the floor's reflection: no edge test there (keeps Ice at 60 fps)
return id+off;}
return -1.+off;}
float y3lf(vec2 p,vec2 v){float t=fract(APH);float A=fbm(p+v*t+seed),B=fbm(p+v*(t-1.)+seed);float m=mix(A,B,t);return (m-.5)/sqrt(t*t+(1.-t)*(1.-t))+.5;}
vec3 y3vor(vec2 p){vec2 i0=floor(p),f0=fract(p);float d1=8.,d2=8.;vec2 id=vec2(0.);for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 o=vec2(float(x),float(y));vec2 c=o+vec2(h(i0+o+seed*.1),h(i0+o+seed*.1+7.3))*.85+.075;float d=length(f0-c);if(d<d1){d2=d1;d1=d;id=i0+o;}else if(d<d2){d2=d;}}return vec3(d2-d1,h(id+3.1),h(id+5.7));}
float y3st(vec2 g,float cell,float dens,float tw,float sd){vec2 q=g/cell;vec2 i0=floor(q),f0=fract(q);float r0=h(i0+sd);if(r0>dens)return 0.;vec2 c=vec2(h(i0+sd+1.),h(i0+sd+2.))*.7+.15;float d=length(f0-c)*cell;float br=pow(h(i0+sd+3.),3.);float t=1.-tw*.5+tw*.5*sin(ATH*(1.+floor(h(i0+sd+4.)*3.))+r0*50.);return exp(-d*d/(1.1+br*2.2))*(.25+br*1.6)*t;}
float y3sat(vec2 p,float fq,vec2 dr){return sin(dot(p,vec2(.8,.6))*fq+n(p*.55+dr+seed)*3.4)*.5+sin(dot(p,vec2(-.45,.89))*fq*.55+n(p*.8-dr+seed+3.)*2.4)*.3;}
vec3 y3sg(vec2 id){float q=h(id+seed*.01+.5);return q<.3?vec3(.85,.08,.06):q<.55?vec3(.08,.22,.95):q<.75?vec3(1.,.62,.12):q<.9?vec3(.05,.55,.22):vec3(.5,.12,.7);}
float y3knit(vec2 q){vec2 i=floor(q),f=fract(q);float hh=0.;for(int k=0;k<2;k++){vec2 ff=f+vec2(0.,float(k));float m=k==0?1.:.85;for(int s=0;s<2;s++){float sx=float(s)*2.-1.;vec2 d=RT(sx*.5)*(ff-vec2(.5+sx*.23,.55));d.x/=.25;d.y/=.6;float rr=length(d);hh=max(hh,sqrt(max(1.-rr*rr,0.))*m);}}return hh;}
vec4 y3drop(vec2 p,float dens){vec2 i0=floor(p),f0=fract(p);vec4 best=vec4(0.,0.,1.,9.);for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 o=vec2(float(x),float(y));vec2 id=i0+o;if(h(id+seed+9.)>dens)continue;vec2 c=o+vec2(h(id+seed+1.),h(id+seed+2.));float R=.14+.3*h(id+seed+3.);vec2 d=f0-c;d.y*=1.+.3*smoothstep(0.,-1.,d.y/R);float l=length(d)/R;if(l<best.w){best=vec4(d/R,R,l);}}return best;}
vec3 y3bk(vec2 p,float R,float cm){vec3 b=vec3(0.);float a=r.x/r.y;for(int i=0;i<26;i++){float fi=float(i);vec2 c=vec2((h(vec2(fi,seed+1.))-.5)*2.3*a,(h(vec2(fi,seed+2.))-.5)*2.1)+vec2(cos(ATH+fi),sin(ATH+fi*1.3))*.04;float r2=h(vec2(fi,seed+3.));vec3 t=r2<.33?vec3(1.,.16,.1):r2<.6?vec3(1.,.64,.25):r2<.8?vec3(.12,.8,.32):vec3(1.,.9,.76);t=mix(t,vec3(1.,.68,.34),cm);b+=t*xdisc(p-c,R*(.7+.6*h(vec2(fi,seed+4.))),.3)*(.65+.3*sin(ATH*2.+fi*3.));}return b;}
float y3str0(vec2 p,float sc,float K,float dens,float sd,float T,float tw){vec2 q=vec2(p.x*sc,p.y*sc*.3+T*K);vec2 i0=floor(q),f0=fract(q);float v=0.;for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 o=vec2(float(x),float(y));vec2 id=i0+o;float r0=h(id+sd);if(r0>dens)continue;vec2 c=o+vec2(h(id+sd+1.),h(id+sd+2.)*.6+.2);float dx=(f0.x-c.x)*540./sc;float dy=f0.y-c.y;float tail=smoothstep(-.02,.0,dy)*exp(-dy*7.);float head=exp(-dy*dy*900.);float tk=pow(.5+.5*sin(ATH*(2.+floor(h(id+sd+3.)*3.))+r0*60.),3.);v+=exp(-dx*dx/(1.+h(id+sd+4.)))*(head*1.4+tail*.5)*(1.-tw+tw*tk);}return v;}
float y3str(vec2 p,float sc,float K,float dens,float sd,float tw){float v=y3str0(p,sc,K,dens,sd,APH,tw);float w=smoothstep(.85,1.,th/6.28318);if(w>0.)v=mix(v,y3str0(p,sc,K,dens,sd,APH-cyc,tw),w);return v;}
// one-way travel through noise, two copies a half loop apart, each fading out before it wraps (the Fog Bank technique)
float y3fb(vec2 p,vec2 v,float sd){float t=fract(APH);float tb=fract(t+.5);float wa=1.-abs(2.*t-1.);float wb=1.-wa;float A=fbm(p+v*(t-.5)+seed+sd),B=fbm(p+v*(tb-.5)+seed+sd+17.3);return (wa*A+wb*B-.5)/sqrt(wa*wa+wb*wb)+.5;}
// snowflakes at one depth: radius rp in pixels, defocus sf (fraction of radius), one-way fall, two copies crossfaded, filtered edges
float y3fl(vec2 p,float sc,vec2 v,float dens,float rp,float sf,float sd,float gust){float t=fract(APH);float v0=0.;float px=r.y*.5/sc;for(int k=0;k<2;k++){float tc=k==0?t:fract(t+.5);float w=1.-abs(2.*tc-1.);vec2 q=p*sc+vec2(v.x*tc+gust*sc,v.y*tc)+float(k)*vec2(.37,.71);vec2 i0=floor(q),f0=fract(q);float acc=0.;
for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 o=vec2(float(x),float(y));vec2 id=i0+o+float(k)*31.;float r0=h(id+sd);if(r0>dens)continue;vec2 c=o+vec2(h(id+sd+1.),h(id+sd+2.))*.8+.1+vec2(sin(ATH*(1.+floor(h(id+sd+5.)*2.))+r0*30.)*.05,0.);float d=length(f0-c)*px;float R=rp*(.6+.8*h(id+sd+3.));float s2=max(R*sf,.75);acc+=smoothstep(R+s2,R-s2,d)*(1.+.3*smoothstep(R-s2*1.5,R,d)*step(5.,R))*(.55+.45*h(id+sd+4.));}
v0+=acc*w;}return v0;}
float s2F(float c,float n){float r0=(1.-n)/(1.+n);r0*=r0;return r0+(1.-r0)*pow(1.-clamp(c,0.,1.),5.);}
vec3 s2Rf(vec3 I,vec3 N,float eta){float d=dot(N,I);float k=1.-eta*eta*(1.-d*d);if(k<0.)return vec3(0.);return eta*I-(eta*d+sqrt(k))*N;}
float s2Box(vec3 p,vec3 b,float rr){vec3 q=abs(p)-b+rr;return length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.)-rr;}
float s2Cyl(vec3 p,float ra,float hh,float rr){vec2 d=vec2(length(p.xy)-ra+rr,abs(p.z)-hh+rr);return min(max(d.x,d.y),0.)+length(max(d,0.))-rr;}
float s2H(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float s2H3(vec3 p){p=fract(p*vec3(.1031,.1030,.0973));p+=dot(p,p.yxz+33.33);return fract((p.x+p.y)*p.z);}
float s2N3(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
return mix(mix(mix(s2H3(i),s2H3(i+vec3(1,0,0)),f.x),mix(s2H3(i+vec3(0,1,0)),s2H3(i+vec3(1,1,0)),f.x),f.y),mix(mix(s2H3(i+vec3(0,0,1)),s2H3(i+vec3(1,0,1)),f.x),mix(s2H3(i+vec3(0,1,1)),s2H3(i+vec3(1,1,1)),f.x),f.y),f.z);}
mat2 s2R(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
// breathing as a travelling wave: phase ph along the scene, never fully dark (lo), Breathing slider bre
float s2W(float T,float ph,float lo,float bre){return mix(1.,lo+(1.-lo)*(.5+.5*cos(T-ph)),bre);}
// a hue rising to a white tinted with it as it brightens (the light-colour principle)
vec3 s2Hot(vec3 hue,float v){return hue*v+mix(hue,vec3(1.),.6)*v*v*.35;}
vec3 s2b_RO,s2b_CW,s2b_CU,s2b_CV,s2b_GLD;float s2b_SH,s2b_RM,s2b_E5;
float s2b_r(vec3 p,float i){vec3 q=p-vec3(0.,2.+i*2.4,1.58);return length(vec2(length(q.xz)-1.5,q.y))-.065;}
float s2b_d(vec3 p){float i=clamp(floor((p.y-2.)/2.4+.5),0.,9.);return min(s2b_r(p,i),s2b_r(p,clamp(i+(p.y>2.+i*2.4?1.:-1.),0.,9.)));}
float s2b_m(vec3 p){float i=clamp(floor((p.y-2.)/2.4+.5),0.,9.);return i*8.+3.;}
vec3 s2b_core(vec3 p,float ix,vec4 K){return vec3(0.);}
vec3 s2b_fe(vec2 xy,float bl,vec4 K){float i=clamp(floor((xy.y-2.)/2.4+.5),0.,9.);float w=s2W(K.x,i*.7,.1,K.y);vec2 q=xy-vec2(0.,2.+i*2.4);
float s=mix(1.,2.4,bl);return s2Hot(vec3(.05,.75,.7),K.z*w*.55*exp(-(q.x*q.x/(.35*s)+q.y*q.y/(.12*s))));}
vec3 s2b_env(vec3 p,vec3 d,vec4 K){vec3 e=vec3(.002,.004,.005);float x=d.x;
e+=s2Hot(vec3(.05,.7,.65),K.z*.9*exp(-(x*x/.006+pow(d.z-.03,2.)/.004)))+vec3(.03,.35,.33)*K.z*.12*exp(-(x*x/.05+pow(d.z-.03,2.)/.03));
e+=vec3(1.,.82,.6)*K.w*.35*exp(-pow((abs(d.x)-.9)/.15,2.))*exp(-pow((d.z+.05)/.2,2.));return e;}
vec3 s2b_lit(vec3 p,vec3 nn,vec4 K){return s2b_fe(p.xy,1.,K)*2.*max(-nn.z,0.);}
vec3 s2b_fb(vec2 xy){return vec3(.012);}
float s2b_fg(vec2 xy){return 1.;}
vec3 s2b_fn(vec2 xy,vec4 K){return vec3(0.,0.,1.);}
vec3 s2b_sb(vec3 p){return vec3(.02);}
vec3 s2b_hal(vec3 ro,vec3 rd,float tm,vec4 K,vec4 K2){return vec3(0.);}
vec3 s2b_o(vec2 q){return s2b_RO+s2b_CU*(q.x*0.42447*11.60043*(1.-1.));}
vec3 s2b_r(vec2 q){return normalize(s2b_CW+(q.x*1.*s2b_CU+q.y*s2b_CV)*0.42447);}
float s2b_tr(vec3 ro,vec3 rd,float tmax){float t=.004;float zt=3.3;
if(ro.z>zt){if(rd.z>=0.)return 1e4;t=max(t,(ro.z-zt)/(-rd.z));}
float te=tmax;if(rd.z<0.)te=min(te,-ro.z/rd.z+.01);else if(rd.z>0.)te=min(te,(zt-ro.z)/rd.z+.01);
for(int i=0;i<72;i++){float d=s2b_d(ro+rd*t);if(d<.0003*t+.0004)return t;t+=d*1.;if(t>te)return 1e4;}
return 1e4;}
vec3 s2b_n(vec3 p,float e){vec2 k=vec2(1.,-1.);return normalize(k.xyy*s2b_d(p+k.xyy*e)+k.yyx*s2b_d(p+k.yyx*e)+k.yxy*s2b_d(p+k.yxy*e)+k.xxx*s2b_d(p+k.xxx*e));}
float s2b_in(vec3 p,vec3 rd){float t=.003;for(int i=0;i<48;i++){float d=-s2b_d(p+rd*t);if(d<.0004)break;t+=max(d,.003);}return t;}
vec3 s2b_fl1(vec3 p,vec4 K){return s2b_fe(p.xy,0.,K)+s2b_fb(p.xy)*(.02+s2b_fe(p.xy,1.,K)*.6);}
vec3 s2b_gl(vec3 p,vec3 rr,vec4 K2){vec3 v=p-s2b_RO;float z=max(dot(v,s2b_CW),.05);float sx=dot(v,s2b_CU)/z/0.42447,sy=dot(v,s2b_CV)/z/0.42447;
float GB=K2.y*exp(-pow((sx+.3*sy-K2.x)/.42,2.));return vec3(1.,.92,.82)*GB*(pow(max(dot(rr,s2b_GLD),0.),24.)*.9+.004);}
vec3 s2b_sh1(vec3 p,vec3 rd,vec4 K,vec4 K2){
vec3 nn=s2b_n(p,.0015);float m=s2b_m(p);float kd=mod(floor(m+.5),8.);float ix=floor((m+.5)/8.);
vec3 nb=s2b_n(p,.035);float rim=clamp((1.-dot(nn,nb))*7.,0.,1.);
vec3 rg=reflect(rd,nn);   // the gliding highlight reads the smooth surface: on rippled glass it would break into blotches
if(kd>1.5&&kd<2.5)nn=normalize(nn+(vec3(s2N3(p*5.),s2N3(p*5.+7.1),s2N3(p*5.+13.7))-.5)*.3);
float ci=max(dot(-rd,nn),0.);vec3 rr=reflect(rd,nn);
vec3 RF=s2b_env(p,rr,K);RF+=s2b_gl(p,rg,K2);
if(kd>2.5){vec3 Li=s2b_lit(p,nn,K);
if(kd<3.5){vec3 F0=vec3(.95,.7,.38);vec3 Fm=F0+(1.-F0)*pow(1.-ci,5.);return Fm*RF+F0*Li*.12+rim*F0*(Li*.6+s2b_gl(p,-rd,K2)*.0);}
float Fs=s2F(ci,1.55);return s2b_sb(p)*Li+Fs*RF+rim*Li*.08;}
float Fr=s2F(ci,1.5);vec3 td=s2Rf(rd,nn,1./1.5);vec3 pi=p+td*.004;float Ln=s2b_in(pi,td);vec3 pe=pi+td*Ln;
vec3 core=vec3(0.);for(int k=0;k<8;k++)core+=s2b_core(pi+td*(Ln*(float(k)+.5)*.125),ix,K);core*=Ln*.125;
vec3 ne=-s2b_n(pe,.0015);vec3 od=s2Rf(td,ne,1.5);vec3 BH;
if(dot(od,od)<.5){BH=s2b_fe(p.xy,1.,K)*.45+s2b_env(pe,reflect(td,ne),K)*.3;}else{vec3 po=pe+od*.01;BH=((od.z<-.001&&po.y-od.y*po.z/od.z<1e4)?s2b_fl1(po+od*(-po.z/od.z),K):s2b_env(po,od,K));}
if(kd>.5&&kd<1.5){BH=mix(BH,s2b_fe(p.xy,1.,K)*.5+s2b_core(p,ix,K)*.45,.65);RF*=.4;}
return Fr*RF+(1.-Fr)*(BH*vec3(1.)+core)+rim*(core*.7+s2b_core(p,ix,K)*.12+s2b_lit(p,nn,K));}
vec3 s2b_sec(vec3 p,vec3 d,vec4 K,vec4 K2){float t=s2b_tr(p,d,45.);float tf=d.z<-1e-4?-p.z/d.z:1e4;
if(t<tf&&t<1e3)return s2b_sh1(p+d*t,d,K,K2);if(tf<45.&&p.y+d.y*tf<1e4){vec3 fp=p+d*tf;return s2b_fl1(fp,K)+s2F(-d.z,1.5)*s2b_fg(fp.xy)*K2.w*s2b_env(fp,vec3(d.xy,-d.z),vec4(K.xyz,0.));}return s2b_env(p,d,K);}
vec3 s2b_sh(vec3 p,vec3 rd,vec4 K,vec4 K2){
vec3 nn=s2b_n(p,.0015);float m=s2b_m(p);float kd=mod(floor(m+.5),8.);float ix=floor((m+.5)/8.);
vec3 nb=s2b_n(p,.035);float rim=clamp((1.-dot(nn,nb))*7.,0.,1.);
vec3 rg=reflect(rd,nn);   // the gliding highlight reads the smooth surface: on rippled glass it would break into blotches
if(kd>1.5&&kd<2.5)nn=normalize(nn+(vec3(s2N3(p*5.),s2N3(p*5.+7.1),s2N3(p*5.+13.7))-.5)*.3);
float ci=max(dot(-rd,nn),0.);vec3 rr=reflect(rd,nn);
vec3 RF=(rr.z<-.001?s2b_fl1(p+rr*(-p.z/rr.z),K)+s2b_env(p,vec3(rr.xy,-rr.z),vec4(K.xyz,0.))*s2F(-rr.z,1.5)*K2.w:s2b_env(p,rr,K));RF+=s2b_gl(p,rg,K2);
if(kd>2.5){vec3 Li=s2b_lit(p,nn,K);
if(kd<3.5){vec3 F0=vec3(.95,.7,.38);vec3 Fm=F0+(1.-F0)*pow(1.-ci,5.);return Fm*RF+F0*Li*.12+rim*F0*(Li*.6+s2b_gl(p,-rd,K2)*.0);}
float Fs=s2F(ci,1.55);return s2b_sb(p)*Li+Fs*RF+rim*Li*.08;}
float Fr=s2F(ci,1.5);vec3 td=s2Rf(rd,nn,1./1.5);vec3 pi=p+td*.004;float Ln=s2b_in(pi,td);vec3 pe=pi+td*Ln;
vec3 core=vec3(0.);for(int k=0;k<8;k++)core+=s2b_core(pi+td*(Ln*(float(k)+.5)*.125),ix,K);core*=Ln*.125;
vec3 ne=-s2b_n(pe,.0015);vec3 od=s2Rf(td,ne,1.5);vec3 BH;
if(dot(od,od)<.5){BH=s2b_fe(p.xy,1.,K)*.45+s2b_env(pe,reflect(td,ne),K)*.3;}else{vec3 po=pe+od*.01;BH=s2b_sec(po,od,K,K2);}
if(kd>.5&&kd<1.5){BH=mix(BH,s2b_fe(p.xy,1.,K)*.5+s2b_core(p,ix,K)*.45,.65);RF*=.4;}
return Fr*RF+(1.-Fr)*(BH*vec3(1.)+core)+rim*(core*.7+s2b_core(p,ix,K)*.12+s2b_lit(p,nn,K));}
vec3 s2b_flr(vec3 p,vec3 rd,vec4 K,vec4 K2){vec3 nn=s2b_fn(p.xy,K);float g=s2b_fg(p.xy)*K2.w;float ci=max(dot(-rd,nn),0.);float Fr=s2F(ci,1.5);
vec3 rr=reflect(rd,nn);rr.z=abs(rr.z)+.001;rr=normalize(rr);vec3 RF=s2b_sec(p+vec3(0.,0.,.002),rr,vec4(K.xyz,0.),K2)+s2b_gl(p,rr,K2);return s2b_fl1(p,K)+Fr*g*RF;}
vec3 s2b_px(vec3 ro,vec3 rd,vec4 K,vec4 K2,float HZ){float t=s2b_tr(ro,rd,45.);float tf=rd.z<-1e-4?-ro.z/rd.z:1e4;vec3 acc;float tm;
if(t<tf&&t<1e3){acc=s2b_sh(ro+rd*t,rd,K,K2);tm=t;}else if(tf<45.&&ro.y+rd.y*tf<1e4){acc=s2b_flr(ro+rd*tf,rd,K,K2);tm=tf;}else{acc=s2b_env(ro,rd,vec4(K.xyz,0.));tm=45.;}
acc+=s2b_hal(ro,rd,tm,K,K2);float fg=1.-exp(-tm*0.0075*HZ);return mix(acc,vec3(.004,.03,.03)*(.6+.4*K.z),fg);}
float s2b_id(vec2 q){vec3 ro=s2b_o(q);vec3 rd=s2b_r(q);float t=s2b_tr(ro,rd,45.);if(t>1e3)return rd.z<-1e-4?-1.:-2.;vec3 p=ro+rd*t;vec3 nn=s2b_n(p,.0015);vec3 an=abs(nn);
float fc=an.z>max(an.x,an.y)?(nn.z>0.?0.:1.):an.x>an.y?(nn.x>0.?2.:3.):(nn.y>0.?4.:5.);return floor(s2b_m(p)+.5)*8.+fc;}
vec3 s2c_RO,s2c_CW,s2c_CU,s2c_CV,s2c_GLD;float s2c_SH,s2c_RM,s2c_E5;
float s2c_p(vec3 p,float rw,out float j){float ox=mod(rw,2.)*.75;j=clamp(floor((p.x+3.-ox)/1.5+.5),0.,4.-mod(rw,2.));return s2Box(p-vec3(-3.+ox+j*1.5,2.+rw*1.9,1.62),vec3(.52,.04,1.6),.03);}
float s2c_d(vec3 p){float j;float d=1e4;for(int i=0;i<4;i++)d=min(d,s2c_p(p,float(i),j));return d;}
float s2c_m(vec3 p){float j,b=1e4,ix=0.;for(int i=0;i<4;i++){float d=s2c_p(p,float(i),j);if(d<b){b=d;ix=float(i)*8.+j;}}return ix*8.+1.;}
vec3 s2c_hue(float ix){return mod(ix+floor(ix/8.),2.)<.5?vec3(1.,.07,.5):vec3(.12,.25,1.);}
vec3 s2c_core(vec3 p,float ix,vec4 K){float rw=floor(ix/8.),j=mod(ix,8.);float lx=p.x-(-3.+mod(rw,2.)*.75+j*1.5);
float w=s2W(K.x,s2H(vec2(ix,3.))*6.283,.08,K.y);float s=exp(-lx*lx/.05)*smoothstep(.0,.9,p.z)*smoothstep(3.3,1.6,p.z);return s2Hot(s2c_hue(ix),s*w*K.z*1.6);}
vec3 s2c_fe(vec2 xy,float bl,vec4 K){vec3 e=vec3(0.);for(int i=0;i<4;i++){float rw=float(i);float ox=mod(rw,2.)*.75;float j=clamp(floor((xy.x+3.-ox)/1.5+.5),0.,4.-mod(rw,2.));
vec2 q=xy-vec2(-3.+ox+j*1.5,2.+rw*1.9);float ix=rw*8.+j;float w=s2W(K.x,s2H(vec2(ix,3.))*6.283,.08,K.y);float s=mix(1.,2.5,bl);
e+=s2c_hue(ix)*w*exp(-(q.x*q.x/(.12*s)+q.y*q.y/(.05*s)))*.5;}return e*K.z;}
vec3 s2c_env(vec3 p,vec3 d,vec4 K){return vec3(.004,.002,.006)+vec3(.3,.08,.5)*.03*exp(-pow((d.z-.02)/.12,2.))+vec3(.9,.85,1.)*K.w*.3*exp(-pow((abs(d.x)-.9)/.15,2.))*exp(-pow(d.z/.2,2.));}
vec3 s2c_lit(vec3 p,vec3 nn,vec4 K){return vec3(.85,.8,1.)*K.w*.08*pow(abs(nn.x),2.);}
vec3 s2c_fb(vec2 xy){return vec3(.012);}
float s2c_fg(vec2 xy){return 1.;}
vec3 s2c_fn(vec2 xy,vec4 K){return vec3(0.,0.,1.);}
vec3 s2c_sb(vec3 p){return vec3(.02);}
vec3 s2c_hal(vec3 ro,vec3 rd,float tm,vec4 K,vec4 K2){return vec3(0.);}
vec3 s2c_o(vec2 q){return s2c_RO+s2c_CU*(q.x*0.44523*8.4*(1.-1.));}
vec3 s2c_r(vec2 q){return normalize(s2c_CW+(q.x*1.*s2c_CU+q.y*s2c_CV)*0.44523);}
float s2c_tr(vec3 ro,vec3 rd,float tmax){float t=.004;float zt=3.3;
if(ro.z>zt){if(rd.z>=0.)return 1e4;t=max(t,(ro.z-zt)/(-rd.z));}
float te=tmax;if(rd.z<0.)te=min(te,-ro.z/rd.z+.01);else if(rd.z>0.)te=min(te,(zt-ro.z)/rd.z+.01);
for(int i=0;i<72;i++){float d=s2c_d(ro+rd*t);if(d<.0003*t+.0004)return t;t+=d*1.;if(t>te)return 1e4;}
return 1e4;}
vec3 s2c_n(vec3 p,float e){vec2 k=vec2(1.,-1.);return normalize(k.xyy*s2c_d(p+k.xyy*e)+k.yyx*s2c_d(p+k.yyx*e)+k.yxy*s2c_d(p+k.yxy*e)+k.xxx*s2c_d(p+k.xxx*e));}
float s2c_in(vec3 p,vec3 rd){float t=.003;for(int i=0;i<48;i++){float d=-s2c_d(p+rd*t);if(d<.0004)break;t+=max(d,.003);}return t;}
vec3 s2c_fl1(vec3 p,vec4 K){return s2c_fe(p.xy,0.,K)+s2c_fb(p.xy)*(.02+s2c_fe(p.xy,1.,K)*.6);}
vec3 s2c_gl(vec3 p,vec3 rr,vec4 K2){vec3 v=p-s2c_RO;float z=max(dot(v,s2c_CW),.05);float sx=dot(v,s2c_CU)/z/0.44523,sy=dot(v,s2c_CV)/z/0.44523;
float GB=K2.y*exp(-pow((sx+.3*sy-K2.x)/.42,2.));return vec3(1.,.92,.82)*GB*(pow(max(dot(rr,s2c_GLD),0.),24.)*.9+.004);}
vec3 s2c_sh1(vec3 p,vec3 rd,vec4 K,vec4 K2){
vec3 nn=s2c_n(p,.0015);float m=s2c_m(p);float kd=mod(floor(m+.5),8.);float ix=floor((m+.5)/8.);
vec3 nb=s2c_n(p,.035);float rim=clamp((1.-dot(nn,nb))*7.,0.,1.);
vec3 rg=reflect(rd,nn);   // the gliding highlight reads the smooth surface: on rippled glass it would break into blotches
if(kd>1.5&&kd<2.5)nn=normalize(nn+(vec3(s2N3(p*5.),s2N3(p*5.+7.1),s2N3(p*5.+13.7))-.5)*.3);
float ci=max(dot(-rd,nn),0.);vec3 rr=reflect(rd,nn);
vec3 RF=s2c_env(p,rr,K);RF+=s2c_gl(p,rg,K2);
if(kd>2.5){vec3 Li=s2c_lit(p,nn,K);
if(kd<3.5){vec3 F0=vec3(.95,.7,.38);vec3 Fm=F0+(1.-F0)*pow(1.-ci,5.);return Fm*RF+F0*Li*.12+rim*F0*(Li*.6+s2c_gl(p,-rd,K2)*.0);}
float Fs=s2F(ci,1.55);return s2c_sb(p)*Li+Fs*RF+rim*Li*.08;}
float Fr=s2F(ci,1.5);vec3 td=s2Rf(rd,nn,1./1.5);vec3 pi=p+td*.004;float Ln=s2c_in(pi,td);vec3 pe=pi+td*Ln;
vec3 core=vec3(0.);for(int k=0;k<8;k++)core+=s2c_core(pi+td*(Ln*(float(k)+.5)*.125),ix,K);core*=Ln*.125;
vec3 ne=-s2c_n(pe,.0015);vec3 od=s2Rf(td,ne,1.5);vec3 BH;
if(dot(od,od)<.5){BH=s2c_fe(p.xy,1.,K)*.45+s2c_env(pe,reflect(td,ne),K)*.3;}else{vec3 po=pe+od*.01;BH=((od.z<-.001&&po.y-od.y*po.z/od.z<1e4)?s2c_fl1(po+od*(-po.z/od.z),K):s2c_env(po,od,K));}
if(kd>.5&&kd<1.5){BH=mix(BH,s2c_fe(p.xy,1.,K)*.5+s2c_core(p,ix,K)*.45,.65);RF*=.4;}
return Fr*RF+(1.-Fr)*(BH*vec3(1.)+core)+rim*(core*.7+s2c_core(p,ix,K)*.12+s2c_lit(p,nn,K));}
vec3 s2c_sec(vec3 p,vec3 d,vec4 K,vec4 K2){float t=s2c_tr(p,d,45.);float tf=d.z<-1e-4?-p.z/d.z:1e4;
if(t<tf&&t<1e3)return s2c_sh1(p+d*t,d,K,K2);if(tf<45.&&p.y+d.y*tf<1e4){vec3 fp=p+d*tf;return s2c_fl1(fp,K)+s2F(-d.z,1.5)*s2c_fg(fp.xy)*K2.w*s2c_env(fp,vec3(d.xy,-d.z),vec4(K.xyz,0.));}return s2c_env(p,d,K);}
vec3 s2c_sh(vec3 p,vec3 rd,vec4 K,vec4 K2){
vec3 nn=s2c_n(p,.0015);float m=s2c_m(p);float kd=mod(floor(m+.5),8.);float ix=floor((m+.5)/8.);
vec3 nb=s2c_n(p,.035);float rim=clamp((1.-dot(nn,nb))*7.,0.,1.);
vec3 rg=reflect(rd,nn);   // the gliding highlight reads the smooth surface: on rippled glass it would break into blotches
if(kd>1.5&&kd<2.5)nn=normalize(nn+(vec3(s2N3(p*5.),s2N3(p*5.+7.1),s2N3(p*5.+13.7))-.5)*.3);
float ci=max(dot(-rd,nn),0.);vec3 rr=reflect(rd,nn);
vec3 RF=s2c_sec(p+nn*.01,rr,K,K2);RF+=s2c_gl(p,rg,K2);
if(kd>2.5){vec3 Li=s2c_lit(p,nn,K);
if(kd<3.5){vec3 F0=vec3(.95,.7,.38);vec3 Fm=F0+(1.-F0)*pow(1.-ci,5.);return Fm*RF+F0*Li*.12+rim*F0*(Li*.6+s2c_gl(p,-rd,K2)*.0);}
float Fs=s2F(ci,1.55);return s2c_sb(p)*Li+Fs*RF+rim*Li*.08;}
float Fr=s2F(ci,1.5);vec3 td=s2Rf(rd,nn,1./1.5);vec3 pi=p+td*.004;float Ln=s2c_in(pi,td);vec3 pe=pi+td*Ln;
vec3 core=vec3(0.);for(int k=0;k<8;k++)core+=s2c_core(pi+td*(Ln*(float(k)+.5)*.125),ix,K);core*=Ln*.125;
vec3 ne=-s2c_n(pe,.0015);vec3 od=s2Rf(td,ne,1.5);vec3 BH;
if(dot(od,od)<.5){BH=s2c_fe(p.xy,1.,K)*.45+s2c_env(pe,reflect(td,ne),K)*.3;}else{vec3 po=pe+od*.01;BH=s2c_sec(po,od,K,K2);}
if(kd>.5&&kd<1.5){BH=mix(BH,s2c_fe(p.xy,1.,K)*.5+s2c_core(p,ix,K)*.45,.65);RF*=.4;}
return Fr*RF+(1.-Fr)*(BH*vec3(1.)+core)+rim*(core*.7+s2c_core(p,ix,K)*.12+s2c_lit(p,nn,K));}
vec3 s2c_flr(vec3 p,vec3 rd,vec4 K,vec4 K2){vec3 nn=s2c_fn(p.xy,K);float g=s2c_fg(p.xy)*K2.w;float ci=max(dot(-rd,nn),0.);float Fr=s2F(ci,1.5);
vec3 rr=reflect(rd,nn);rr.z=abs(rr.z)+.001;rr=normalize(rr);vec3 RF=s2c_sec(p+vec3(0.,0.,.002),rr,vec4(K.xyz,0.),K2)+s2c_gl(p,rr,K2);return s2c_fl1(p,K)+Fr*g*RF;}
vec3 s2c_px(vec3 ro,vec3 rd,vec4 K,vec4 K2,float HZ){float t=s2c_tr(ro,rd,45.);float tf=rd.z<-1e-4?-ro.z/rd.z:1e4;vec3 acc;float tm;
if(t<tf&&t<1e3){acc=s2c_sh(ro+rd*t,rd,K,K2);tm=t;}else if(tf<45.&&ro.y+rd.y*tf<1e4){acc=s2c_flr(ro+rd*tf,rd,K,K2);tm=tf;}else{acc=s2c_env(ro,rd,vec4(K.xyz,0.));tm=45.;}
acc+=s2c_hal(ro,rd,tm,K,K2);float fg=1.-exp(-tm*0.006*HZ);return mix(acc,vec3(.02,.006,.03)*(.6+.4*K.z),fg);}
float s2c_id(vec2 q){vec3 ro=s2c_o(q);vec3 rd=s2c_r(q);float t=s2c_tr(ro,rd,45.);if(t>1e3)return rd.z<-1e-4?-1.:-2.;vec3 p=ro+rd*t;vec3 nn=s2c_n(p,.0015);vec3 an=abs(nn);
float fc=an.z>max(an.x,an.y)?(nn.z>0.?0.:1.):an.x>an.y?(nn.x>0.?2.:3.):(nn.y>0.?4.:5.);return floor(s2c_m(p)+.5)*8.+fc;}
vec3 s2d_RO,s2d_CW,s2d_CU,s2d_CV,s2d_GLD;float s2d_SH,s2d_RM,s2d_E5;
vec4 s2d_c(float i){float k=abs(i-3.);return vec4((i-3.)*1.38,4.,0.,.9-k*.22);}
float s2d_b(vec3 p,float i){vec4 c=s2d_c(i);float hh=1.5+c.w;vec3 q=p-vec3(c.xy,hh);return s2Box(q,vec3(.52,.36,hh),.08);}
float s2d_d(vec3 p){float d=1e4;for(int i=0;i<7;i++)d=min(d,s2d_b(p,float(i)));return d;}
float s2d_m(vec3 p){float b=1e4,ix=0.;for(int i=0;i<7;i++){float d=s2d_b(p,float(i));if(d<b){b=d;ix=float(i);}}return ix*8.+2.;}
vec3 s2d_core(vec3 p,float ix,vec4 K){float w=s2W(K.x,abs(ix-3.)*1.1,.15,K.y);vec4 c=s2d_c(ix);float v=pow(s2N3(p*vec3(2.5,2.5,1.2)+ix*7.),4.)*2.2+.06;
float up=exp(-p.z*.6);return s2Hot(vec3(.4,.68,1.),(v*up+exp(-p.z*2.5)*1.2)*w*K.z*1.4);}
vec3 s2d_fe(vec2 xy,float bl,vec4 K){float e=0.;for(int i=0;i<7;i++){float fi=float(i);vec4 c=s2d_c(fi);vec2 q=xy-c.xy;float w=s2W(K.x,abs(fi-3.)*1.1,.15,K.y);float s=mix(1.,2.6,bl);
e+=w*exp(-(q.x*q.x/(.35*s)+q.y*q.y/(.12*s)));}return s2Hot(vec3(.45,.7,1.),e*K.z*.45);}
vec3 s2d_env(vec3 p,vec3 d,vec4 K){return vec3(.001,.0015,.003)+vec3(.2,.35,.6)*.015*exp(-pow((d.z-.02)/.08,2.))+vec3(.8,.9,1.)*K.w*.35*exp(-pow((abs(d.x)-.9)/.15,2.))*exp(-pow(d.z/.22,2.));}
vec3 s2d_lit(vec3 p,vec3 nn,vec4 K){return vec3(.8,.9,1.)*K.w*.1*pow(abs(nn.x),2.);}
vec3 s2d_fb(vec2 xy){return vec3(.012);}
float s2d_fg(vec2 xy){return 1.;}
vec3 s2d_fn(vec2 xy,vec4 K){return vec3(0.,0.,1.);}
vec3 s2d_sb(vec3 p){return vec3(.02);}
vec3 s2d_hal(vec3 ro,vec3 rd,float tm,vec4 K,vec4 K2){return vec3(0.);}
vec3 s2d_o(vec2 q){return s2d_RO+s2d_CU*(q.x*0.42447*7.60411*(1.-1.));}
vec3 s2d_r(vec2 q){return normalize(s2d_CW+(q.x*1.*s2d_CU+q.y*s2d_CV)*0.42447);}
float s2d_tr(vec3 ro,vec3 rd,float tmax){float t=.004;float zt=4.6;
if(ro.z>zt){if(rd.z>=0.)return 1e4;t=max(t,(ro.z-zt)/(-rd.z));}
float te=tmax;if(rd.z<0.)te=min(te,-ro.z/rd.z+.01);else if(rd.z>0.)te=min(te,(zt-ro.z)/rd.z+.01);
for(int i=0;i<72;i++){float d=s2d_d(ro+rd*t);if(d<.0003*t+.0004)return t;t+=d*1.;if(t>te)return 1e4;}
return 1e4;}
vec3 s2d_n(vec3 p,float e){vec2 k=vec2(1.,-1.);return normalize(k.xyy*s2d_d(p+k.xyy*e)+k.yyx*s2d_d(p+k.yyx*e)+k.yxy*s2d_d(p+k.yxy*e)+k.xxx*s2d_d(p+k.xxx*e));}
float s2d_in(vec3 p,vec3 rd){float t=.003;for(int i=0;i<48;i++){float d=-s2d_d(p+rd*t);if(d<.0004)break;t+=max(d,.003);}return t;}
vec3 s2d_fl1(vec3 p,vec4 K){return s2d_fe(p.xy,0.,K)+s2d_fb(p.xy)*(.02+s2d_fe(p.xy,1.,K)*.6);}
vec3 s2d_gl(vec3 p,vec3 rr,vec4 K2){vec3 v=p-s2d_RO;float z=max(dot(v,s2d_CW),.05);float sx=dot(v,s2d_CU)/z/0.42447,sy=dot(v,s2d_CV)/z/0.42447;
float GB=K2.y*exp(-pow((sx+.3*sy-K2.x)/.42,2.));return vec3(1.,.92,.82)*GB*(pow(max(dot(rr,s2d_GLD),0.),24.)*.9+.004);}
vec3 s2d_sh1(vec3 p,vec3 rd,vec4 K,vec4 K2){
vec3 nn=s2d_n(p,.0015);float m=s2d_m(p);float kd=mod(floor(m+.5),8.);float ix=floor((m+.5)/8.);
vec3 nb=s2d_n(p,.035);float rim=clamp((1.-dot(nn,nb))*7.,0.,1.);
vec3 rg=reflect(rd,nn);   // the gliding highlight reads the smooth surface: on rippled glass it would break into blotches
if(kd>1.5&&kd<2.5)nn=normalize(nn+(vec3(s2N3(p*5.),s2N3(p*5.+7.1),s2N3(p*5.+13.7))-.5)*.12);
float ci=max(dot(-rd,nn),0.);vec3 rr=reflect(rd,nn);
vec3 RF=s2d_env(p,rr,K);RF+=s2d_gl(p,rg,K2);
if(kd>2.5){vec3 Li=s2d_lit(p,nn,K);
if(kd<3.5){vec3 F0=vec3(.95,.7,.38);vec3 Fm=F0+(1.-F0)*pow(1.-ci,5.);return Fm*RF+F0*Li*.12+rim*F0*(Li*.6+s2d_gl(p,-rd,K2)*.0);}
float Fs=s2F(ci,1.55);return s2d_sb(p)*Li+Fs*RF+rim*Li*.08;}
float Fr=s2F(ci,1.31);vec3 td=s2Rf(rd,nn,1./1.31);vec3 pi=p+td*.004;float Ln=s2d_in(pi,td);vec3 pe=pi+td*Ln;
vec3 core=vec3(0.);for(int k=0;k<8;k++)core+=s2d_core(pi+td*(Ln*(float(k)+.5)*.125),ix,K);core*=Ln*.125;
vec3 ne=-s2d_n(pe,.0015);vec3 od=s2Rf(td,ne,1.31);vec3 BH;
if(dot(od,od)<.5){BH=s2d_fe(p.xy,1.,K)*.45+s2d_env(pe,reflect(td,ne),K)*.3;}else{vec3 po=pe+od*.01;BH=((od.z<-.001&&po.y-od.y*po.z/od.z<1e4)?s2d_fl1(po+od*(-po.z/od.z),K):s2d_env(po,od,K));}
if(kd>.5&&kd<1.5){BH=mix(BH,s2d_fe(p.xy,1.,K)*.5+s2d_core(p,ix,K)*.45,.65);RF*=.4;}
return Fr*RF+(1.-Fr)*(BH*vec3(.92,.97,1.)+core)+rim*(core*.7+s2d_core(p,ix,K)*.12+s2d_lit(p,nn,K));}
vec3 s2d_sec(vec3 p,vec3 d,vec4 K,vec4 K2){float t=s2d_tr(p,d,45.);float tf=d.z<-1e-4?-p.z/d.z:1e4;
if(t<tf&&t<1e3)return s2d_sh1(p+d*t,d,K,K2);if(tf<45.&&p.y+d.y*tf<1e4){vec3 fp=p+d*tf;return s2d_fl1(fp,K)+s2F(-d.z,1.5)*s2d_fg(fp.xy)*K2.w*s2d_env(fp,vec3(d.xy,-d.z),vec4(K.xyz,0.));}return s2d_env(p,d,K);}
vec3 s2d_sh(vec3 p,vec3 rd,vec4 K,vec4 K2){
vec3 nn=s2d_n(p,.0015);float m=s2d_m(p);float kd=mod(floor(m+.5),8.);float ix=floor((m+.5)/8.);
vec3 nb=s2d_n(p,.035);float rim=clamp((1.-dot(nn,nb))*7.,0.,1.);
vec3 rg=reflect(rd,nn);   // the gliding highlight reads the smooth surface: on rippled glass it would break into blotches
if(kd>1.5&&kd<2.5)nn=normalize(nn+(vec3(s2N3(p*5.),s2N3(p*5.+7.1),s2N3(p*5.+13.7))-.5)*.12);
float ci=max(dot(-rd,nn),0.);vec3 rr=reflect(rd,nn);
vec3 RF=s2d_sec(p+nn*.01,rr,K,K2);RF+=s2d_gl(p,rg,K2);
if(kd>2.5){vec3 Li=s2d_lit(p,nn,K);
if(kd<3.5){vec3 F0=vec3(.95,.7,.38);vec3 Fm=F0+(1.-F0)*pow(1.-ci,5.);return Fm*RF+F0*Li*.12+rim*F0*(Li*.6+s2d_gl(p,-rd,K2)*.0);}
float Fs=s2F(ci,1.55);return s2d_sb(p)*Li+Fs*RF+rim*Li*.08;}
float Fr=s2F(ci,1.31);vec3 td=s2Rf(rd,nn,1./1.31);vec3 pi=p+td*.004;float Ln=s2d_in(pi,td);vec3 pe=pi+td*Ln;
vec3 core=vec3(0.);for(int k=0;k<8;k++)core+=s2d_core(pi+td*(Ln*(float(k)+.5)*.125),ix,K);core*=Ln*.125;
vec3 ne=-s2d_n(pe,.0015);vec3 od=s2Rf(td,ne,1.31);vec3 BH;
if(dot(od,od)<.5){BH=s2d_fe(p.xy,1.,K)*.45+s2d_env(pe,reflect(td,ne),K)*.3;}else{vec3 po=pe+od*.01;BH=s2d_sec(po,od,K,K2);}
if(kd>.5&&kd<1.5){BH=mix(BH,s2d_fe(p.xy,1.,K)*.5+s2d_core(p,ix,K)*.45,.65);RF*=.4;}
return Fr*RF+(1.-Fr)*(BH*vec3(.92,.97,1.)+core)+rim*(core*.7+s2d_core(p,ix,K)*.12+s2d_lit(p,nn,K));}
vec3 s2d_flr(vec3 p,vec3 rd,vec4 K,vec4 K2){vec3 nn=s2d_fn(p.xy,K);float g=s2d_fg(p.xy)*K2.w;float ci=max(dot(-rd,nn),0.);float Fr=s2F(ci,1.5);
vec3 rr=reflect(rd,nn);rr.z=abs(rr.z)+.001;rr=normalize(rr);vec3 RF=s2d_sec(p+vec3(0.,0.,.002),rr,vec4(K.xyz,0.),K2)+s2d_gl(p,rr,K2);return s2d_fl1(p,K)+Fr*g*RF;}
vec3 s2d_px(vec3 ro,vec3 rd,vec4 K,vec4 K2,float HZ){float t=s2d_tr(ro,rd,45.);float tf=rd.z<-1e-4?-ro.z/rd.z:1e4;vec3 acc;float tm;
if(t<tf&&t<1e3){acc=s2d_sh(ro+rd*t,rd,K,K2);tm=t;}else if(tf<45.&&ro.y+rd.y*tf<1e4){acc=s2d_flr(ro+rd*tf,rd,K,K2);tm=tf;}else{acc=s2d_env(ro,rd,vec4(K.xyz,0.));tm=45.;}
acc+=s2d_hal(ro,rd,tm,K,K2);float fg=1.-exp(-tm*0.004*HZ);return mix(acc,vec3(.004,.008,.016)*(.6+.4*K.z),fg);}
float s2d_id(vec2 q){vec3 ro=s2d_o(q);vec3 rd=s2d_r(q);float t=s2d_tr(ro,rd,45.);if(t>1e3)return rd.z<-1e-4?-1.:-2.;vec3 p=ro+rd*t;vec3 nn=s2d_n(p,.0015);vec3 an=abs(nn);
float fc=an.z>max(an.x,an.y)?(nn.z>0.?0.:1.):an.x>an.y?(nn.x>0.?2.:3.):(nn.y>0.?4.:5.);return floor(s2d_m(p)+.5)*8.+fc;}
vec3 s2i_RO,s2i_CW,s2i_CU,s2i_CV,s2i_GLD;float s2i_SH,s2i_RM,s2i_E5;
float s2i_d(vec3 p){float slab=s2Box(p-vec3(0.,.17,2.6),vec3(7.,.14,2.6),.0);float sh=(s2i_RM<.5?(p.z>2.1?1.:-1.):s2i_RM<1.5?1.:0.)*s2i_SH*.39;vec2 f=vec2(mod(p.x-sh+.065,.13)-.065,p.y-.04);return min(slab,max(length(f)-.07,abs(p.z-2.6)-2.6));}
float s2i_m(vec3 p){return s2i_RM<.5&&p.z>2.1?1.:0.;}   // the two halves are different ids, so the split line gets edge supersampling
vec3 s2i_core(vec3 p,float ix,vec4 K){return vec3(0.);}
vec3 s2i_fe(vec2 xy,float bl,vec4 K){return vec3(0.);}
vec3 s2i_env(vec3 p,vec3 d,vec4 K){if(d.y<.01)return vec3(.002);float t=(1.6-p.y)/d.y;vec3 h=p+d*t;
vec2 a1=vec2(-1.35,2.1),a2=vec2(1.35,2.1);   // the lights stay put (Matthew: no circling); amber left, blue right
float b1=exp(-dot(h.xz-a1,h.xz-a1)/.9),b2=exp(-dot(h.xz-a2,h.xz-a2)/.9);
float g1=.5-.5*cos(K.x),g2=1.-g1;g1=g1*g1*(3.-2.*g1);g2=g2*g2*(3.-2.*g2);float w1=mix(1.,.4+.6*g1,K.y),w2=mix(1.,.4+.6*g2,K.y);   // breathing in turn, eased, once a loop: amber swells as blue eases, then they swap
return (s2Hot(vec3(1.,.5,.15),b1*1.3*w1)+s2Hot(vec3(.15,.4,1.),b2*1.3*w2))*K.z+vec3(.004,.004,.007);}
vec3 s2i_lit(vec3 p,vec3 nn,vec4 K){return vec3(.9,.9,1.)*K.w*.05*pow(abs(nn.x),3.);}
vec3 s2i_fb(vec2 xy){return vec3(.012);}
float s2i_fg(vec2 xy){return 1.;}
vec3 s2i_fn(vec2 xy,vec4 K){return vec3(0.,0.,1.);}
vec3 s2i_sb(vec3 p){return vec3(.02);}
vec3 s2i_hal(vec3 ro,vec3 rd,float tm,vec4 K,vec4 K2){return vec3(0.);}
vec3 s2i_o(vec2 q){return s2i_RO+s2i_CU*(q.x*0.40403*3.1*(1.-1.));}
vec3 s2i_r(vec2 q){return normalize(s2i_CW+(q.x*1.*s2i_CU+q.y*s2i_CV)*0.40403);}
float s2i_tr(vec3 ro,vec3 rd,float tmax){float t=.004;float zt=5.3;
if(ro.z>zt){if(rd.z>=0.)return 1e4;t=max(t,(ro.z-zt)/(-rd.z));}
float te=tmax;if(rd.z<0.)te=min(te,-ro.z/rd.z+.01);else if(rd.z>0.)te=min(te,(zt-ro.z)/rd.z+.01);
for(int i=0;i<72;i++){float d=s2i_d(ro+rd*t);if(d<.0003*t+.0004)return t;t+=d*1.;if(t>te)return 1e4;}
return 1e4;}
vec3 s2i_n(vec3 p,float e){vec2 k=vec2(1.,-1.);return normalize(k.xyy*s2i_d(p+k.xyy*e)+k.yyx*s2i_d(p+k.yyx*e)+k.yxy*s2i_d(p+k.yxy*e)+k.xxx*s2i_d(p+k.xxx*e));}
float s2i_in(vec3 p,vec3 rd){float t=.003;for(int i=0;i<48;i++){float d=-s2i_d(p+rd*t);if(d<.0004)break;t+=max(d,.003);}return t;}
vec3 s2i_fl1(vec3 p,vec4 K){return s2i_fe(p.xy,0.,K)+s2i_fb(p.xy)*(.02+s2i_fe(p.xy,1.,K)*.6);}
vec3 s2i_gl(vec3 p,vec3 rr,vec4 K2){vec3 v=p-s2i_RO;float z=max(dot(v,s2i_CW),.05);float sx=dot(v,s2i_CU)/z/0.40403,sy=dot(v,s2i_CV)/z/0.40403;
float GB=K2.y*exp(-pow((sx+.3*sy-K2.x)/.42,2.));return vec3(1.,.92,.82)*GB*(pow(max(dot(rr,s2i_GLD),0.),24.)*.9+.004);}
vec3 s2i_sh1(vec3 p,vec3 rd,vec4 K,vec4 K2){
vec3 nn=s2i_n(p,.0015);float m=s2i_m(p);float kd=mod(floor(m+.5),8.);float ix=floor((m+.5)/8.);
vec3 nb=s2i_n(p,.035);float rim=clamp((1.-dot(nn,nb))*7.,0.,1.);
vec3 rg=reflect(rd,nn);   // the gliding highlight reads the smooth surface: on rippled glass it would break into blotches
if(kd>1.5&&kd<2.5)nn=normalize(nn+(vec3(s2N3(p*5.),s2N3(p*5.+7.1),s2N3(p*5.+13.7))-.5)*.3);
float ci=max(dot(-rd,nn),0.);vec3 rr=reflect(rd,nn);
vec3 RF=s2i_env(p,rr,K);RF+=s2i_gl(p,rg,K2);
if(kd>2.5){vec3 Li=s2i_lit(p,nn,K);
if(kd<3.5){vec3 F0=vec3(.95,.7,.38);vec3 Fm=F0+(1.-F0)*pow(1.-ci,5.);return Fm*RF+F0*Li*.12+rim*F0*(Li*.6+s2i_gl(p,-rd,K2)*.0);}
float Fs=s2F(ci,1.55);return s2i_sb(p)*Li+Fs*RF+rim*Li*.08;}
float Fr=s2F(ci,1.5);vec3 td=s2Rf(rd,nn,1./1.5);vec3 pi=p+td*.004;float Ln=s2i_in(pi,td);vec3 pe=pi+td*Ln;
vec3 core=vec3(0.);for(int k=0;k<8;k++)core+=s2i_core(pi+td*(Ln*(float(k)+.5)*.125),ix,K);core*=Ln*.125;
vec3 ne=-s2i_n(pe,.0015);vec3 od=s2Rf(td,ne,1.5);vec3 BH;
if(dot(od,od)<.5){BH=s2i_fe(p.xy,1.,K)*.45+s2i_env(pe,reflect(td,ne),K)*.3;}else{vec3 po=pe+od*.01;BH=((od.z<-.001&&po.y-od.y*po.z/od.z<1.6)?s2i_fl1(po+od*(-po.z/od.z),K):s2i_env(po,od,K));}
if(kd>.5&&kd<1.5){BH=mix(BH,s2i_fe(p.xy,1.,K)*.5+s2i_core(p,ix,K)*.45,.65);RF*=.4;}
return Fr*RF+(1.-Fr)*(BH*vec3(.96,1.,.98)+core)+rim*(core*.7+s2i_core(p,ix,K)*.12+s2i_lit(p,nn,K));}
vec3 s2i_sec(vec3 p,vec3 d,vec4 K,vec4 K2){float t=s2i_tr(p,d,45.);float tf=d.z<-1e-4?-p.z/d.z:1e4;
if(t<tf&&t<1e3)return s2i_sh1(p+d*t,d,K,K2);if(tf<45.&&p.y+d.y*tf<1.6){vec3 fp=p+d*tf;return s2i_fl1(fp,K)+s2F(-d.z,1.5)*s2i_fg(fp.xy)*K2.w*s2i_env(fp,vec3(d.xy,-d.z),vec4(K.xyz,0.));}return s2i_env(p,d,K);}
vec3 s2i_sh(vec3 p,vec3 rd,vec4 K,vec4 K2){
vec3 nn=s2i_n(p,.0015);float m=s2i_m(p);float kd=mod(floor(m+.5),8.);float ix=floor((m+.5)/8.);
vec3 nb=s2i_n(p,.035);float rim=clamp((1.-dot(nn,nb))*7.,0.,1.);
vec3 rg=reflect(rd,nn);   // the gliding highlight reads the smooth surface: on rippled glass it would break into blotches
if(kd>1.5&&kd<2.5)nn=normalize(nn+(vec3(s2N3(p*5.),s2N3(p*5.+7.1),s2N3(p*5.+13.7))-.5)*.3);
float ci=max(dot(-rd,nn),0.);vec3 rr=reflect(rd,nn);
vec3 RF=s2i_sec(p+nn*.01,rr,K,K2);RF+=s2i_gl(p,rg,K2);
if(kd>2.5){vec3 Li=s2i_lit(p,nn,K);
if(kd<3.5){vec3 F0=vec3(.95,.7,.38);vec3 Fm=F0+(1.-F0)*pow(1.-ci,5.);return Fm*RF+F0*Li*.12+rim*F0*(Li*.6+s2i_gl(p,-rd,K2)*.0);}
float Fs=s2F(ci,1.55);return s2i_sb(p)*Li+Fs*RF+rim*Li*.08;}
float Fr=s2F(ci,1.5);vec3 td=s2Rf(rd,nn,1./1.5);vec3 pi=p+td*.004;float Ln=s2i_in(pi,td);vec3 pe=pi+td*Ln;
vec3 core=vec3(0.);for(int k=0;k<8;k++)core+=s2i_core(pi+td*(Ln*(float(k)+.5)*.125),ix,K);core*=Ln*.125;
vec3 ne=-s2i_n(pe,.0015);vec3 od=s2Rf(td,ne,1.5);vec3 BH;
if(dot(od,od)<.5){BH=s2i_fe(p.xy,1.,K)*.45+s2i_env(pe,reflect(td,ne),K)*.3;}else{vec3 po=pe+od*.01;BH=s2i_sec(po,od,K,K2);}
if(kd>.5&&kd<1.5){BH=mix(BH,s2i_fe(p.xy,1.,K)*.5+s2i_core(p,ix,K)*.45,.65);RF*=.4;}
return Fr*RF+(1.-Fr)*(BH*vec3(.96,1.,.98)+core)+rim*(core*.7+s2i_core(p,ix,K)*.12+s2i_lit(p,nn,K));}
vec3 s2i_flr(vec3 p,vec3 rd,vec4 K,vec4 K2){vec3 nn=s2i_fn(p.xy,K);float g=s2i_fg(p.xy)*K2.w;float ci=max(dot(-rd,nn),0.);float Fr=s2F(ci,1.5);
vec3 rr=reflect(rd,nn);rr.z=abs(rr.z)+.001;rr=normalize(rr);vec3 RF=s2i_sec(p+vec3(0.,0.,.002),rr,vec4(K.xyz,0.),K2)+s2i_gl(p,rr,K2);return s2i_fl1(p,K)+Fr*g*RF;}
vec3 s2i_px(vec3 ro,vec3 rd,vec4 K,vec4 K2,float HZ){float t=s2i_tr(ro,rd,45.);float tf=rd.z<-1e-4?-ro.z/rd.z:1e4;vec3 acc;float tm;
if(t<tf&&t<1e3){acc=s2i_sh(ro+rd*t,rd,K,K2);tm=t;}else if(tf<45.&&ro.y+rd.y*tf<1.6){acc=s2i_flr(ro+rd*tf,rd,K,K2);tm=tf;}else{acc=s2i_env(ro,rd,vec4(K.xyz,0.));tm=45.;}
acc+=s2i_hal(ro,rd,tm,K,K2);float fg=1.-exp(-tm*0.*HZ);return mix(acc,vec3(.01,.01,.014)*(.6+.4*K.z),fg);}
float s2i_id(vec2 q){vec3 ro=s2i_o(q);vec3 rd=s2i_r(q);float t=s2i_tr(ro,rd,45.);if(t>1e3)return rd.z<-1e-4?-1.:-2.;vec3 p=ro+rd*t;vec3 nn=s2i_n(p,.0015);vec3 an=abs(nn);
float fc=an.z>max(an.x,an.y)?(nn.z>0.?0.:1.):an.x>an.y?(nn.x>0.?2.:3.):(nn.y>0.?4.:5.);return floor(s2i_m(p)+.5)*8.+fc;}
vec3 s2l_RO,s2l_CW,s2l_CU,s2l_CV,s2l_GLD;float s2l_SH,s2l_RM,s2l_E5;
float s2l_d(vec3 p){vec2 c=vec2(floor(p.x/.8+.5),clamp(floor((p.z-.4)/.8+.5),0.,8.));   // the blocks repeat forever left and right: no wall edge at 32:9 / 48:9
vec3 q=vec3(p.x-c.x*.8,p.y,p.z-.4-c.y*.8);return s2Box(q,vec3(.375,.13,.375),.07);}
float s2l_m(vec3 p){vec2 c=vec2(floor(p.x/.8+.5),clamp(floor((p.z-.4)/.8+.5),0.,8.));return (mod(c.x,64.)+c.y*64.)*8.+2.;}
float s2l_cr(vec2 xz){float v=exp(-xz.x*xz.x/.45)*smoothstep(-.5,1.2,xz.y)*smoothstep(7.6,6.4,xz.y);float hb=exp(-pow(xz.y-4.9,2.)/.4)*exp(-pow(xz.x/2.4,6.));return max(v,hb);}
vec3 s2l_core(vec3 p,float ix,vec4 K){float ci=mod(ix,64.);ci-=ci>31.5?64.:0.;float cx=ci*.8,cz=floor(ix/64.)*.8+.4;float w=s2W(K.x,0.,.55,K.y);return s2Hot(vec3(1.,.7,.35),(s2l_cr(vec2(cx,cz))*1.1+.04*exp(-cx*cx/40.))*w*K.z*.55);}
vec3 s2l_fe(vec2 xy,float bl,vec4 K){float w=s2W(K.x,0.,.55,K.y);float fr=exp(-xy.x*xy.x/mix(.8,2.,bl))*exp(-max(-xy.y,0.)*mix(1.5,.8,bl))*.25;float bk=(exp(-xy.x*xy.x/1.2)*.6+exp(-xy.x*xy.x/12.)*.25)*(.6+.4*smoothstep(.0,.5,xy.y));return vec3(1.,.7,.35)*K.z*w*(xy.y<.1?fr:bk);}
vec3 s2l_env(vec3 p,vec3 d,vec4 K){vec3 e=vec3(.003,.0025,.002);{float bk=d.y>0.?1.:.3;vec3 dd=vec3(d.x,max(abs(d.y),.06),d.z);float t=(.75-p.y)/dd.y;vec3 h=p+dd*t;float w=s2W(K.x,0.,.55,K.y)*bk;
e+=s2Hot(vec3(1.,.66,.3),(s2l_cr(h.xz)*2.2+.06*exp(-dot(h.xz-vec2(0.,3.8),h.xz-vec2(0.,3.8))/14.)+.02*exp(-h.x*h.x/60.-pow((h.z-3.6)/4.,2.)))*w*K.z);}return e+vec3(1.,.85,.7)*K.w*.25*exp(-pow((abs(d.x)-.9)/.15,2.))*exp(-pow(d.z/.25,2.));}
vec3 s2l_lit(vec3 p,vec3 nn,vec4 K){return vec3(1.,.85,.7)*K.w*.06*pow(abs(nn.x),2.);}
vec3 s2l_fb(vec2 xy){return vec3(.012);}
float s2l_fg(vec2 xy){return 1.;}
vec3 s2l_fn(vec2 xy,vec4 K){return vec3(0.,0.,1.);}
vec3 s2l_sb(vec3 p){return vec3(.02);}
vec3 s2l_hal(vec3 ro,vec3 rd,float tm,vec4 K,vec4 K2){return vec3(0.);}
vec3 s2l_o(vec2 q){return s2l_RO+s2l_CU*(q.x*0.42447*8.4*(1.-.2));}
vec3 s2l_r(vec2 q){return normalize(s2l_CW+(q.x*.2*s2l_CU+q.y*s2l_CV)*0.42447);}
float s2l_tr(vec3 ro,vec3 rd,float tmax){float t=.004;float zt=7.3;
if(ro.z>zt){if(rd.z>=0.)return 1e4;t=max(t,(ro.z-zt)/(-rd.z));}
float te=tmax;if(rd.z<0.)te=min(te,-ro.z/rd.z+.01);else if(rd.z>0.)te=min(te,(zt-ro.z)/rd.z+.01);
for(int i=0;i<140;i++){float d=s2l_d(ro+rd*t);if(d<.0003*t+.0004)return t;t+=d*1.;if(t>te)return 1e4;}
return 1e4;}
vec3 s2l_n(vec3 p,float e){vec2 k=vec2(1.,-1.);return normalize(k.xyy*s2l_d(p+k.xyy*e)+k.yyx*s2l_d(p+k.yyx*e)+k.yxy*s2l_d(p+k.yxy*e)+k.xxx*s2l_d(p+k.xxx*e));}
float s2l_in(vec3 p,vec3 rd){float t=.003;for(int i=0;i<48;i++){float d=-s2l_d(p+rd*t);if(d<.0004)break;t+=max(d,.003);}return t;}
vec3 s2l_fl1(vec3 p,vec4 K){return s2l_fe(p.xy,0.,K)+s2l_fb(p.xy)*(.02+s2l_fe(p.xy,1.,K)*.6);}
vec3 s2l_gl(vec3 p,vec3 rr,vec4 K2){vec3 v=p-s2l_RO;float z=max(dot(v,s2l_CW),.05);float sx=dot(v,s2l_CU)/z/0.42447,sy=dot(v,s2l_CV)/z/0.42447;
float GB=K2.y*exp(-pow((sx+.3*sy-K2.x)/.42,2.));return vec3(1.,.92,.82)*GB*(pow(max(dot(rr,s2l_GLD),0.),24.)*.9+.004);}
vec3 s2l_sh1(vec3 p,vec3 rd,vec4 K,vec4 K2){
vec3 nn=s2l_n(p,.0015);float m=s2l_m(p);float kd=mod(floor(m+.5),8.);float ix=floor((m+.5)/8.);
vec3 nb=s2l_n(p,.035);float rim=clamp((1.-dot(nn,nb))*7.,0.,1.);
vec3 rg=reflect(rd,nn);   // the gliding highlight reads the smooth surface: on rippled glass it would break into blotches
if(kd>1.5&&kd<2.5)nn=normalize(nn+(vec3(s2N3(p*5.),s2N3(p*5.+7.1),s2N3(p*5.+13.7))-.5)*.2);
float ci=max(dot(-rd,nn),0.);vec3 rr=reflect(rd,nn);
vec3 RF=s2l_env(p,rr,K);RF+=s2l_gl(p,rg,K2);
if(kd>2.5){vec3 Li=s2l_lit(p,nn,K);
if(kd<3.5){vec3 F0=vec3(.95,.7,.38);vec3 Fm=F0+(1.-F0)*pow(1.-ci,5.);return Fm*RF+F0*Li*.12+rim*F0*(Li*.6+s2l_gl(p,-rd,K2)*.0);}
float Fs=s2F(ci,1.55);return s2l_sb(p)*Li+Fs*RF+rim*Li*.08;}
float Fr=s2F(ci,1.5);vec3 td=s2Rf(rd,nn,1./1.5);vec3 pi=p+td*.004;float Ln=s2l_in(pi,td);vec3 pe=pi+td*Ln;
vec3 core=vec3(0.);for(int k=0;k<8;k++)core+=s2l_core(pi+td*(Ln*(float(k)+.5)*.125),ix,K);core*=Ln*.125;
vec3 ne=-s2l_n(pe,.0015);vec3 od=s2Rf(td,ne,1.5);vec3 BH;
if(dot(od,od)<.5){BH=s2l_fe(p.xy,1.,K)*.45+s2l_env(pe,reflect(td,ne),K)*.3;}else{vec3 po=pe+od*.01;BH=((od.z<-.001&&po.y-od.y*po.z/od.z<.14)?s2l_fl1(po+od*(-po.z/od.z),K):s2l_env(po,od,K));}
if(kd>.5&&kd<1.5){BH=mix(BH,s2l_fe(p.xy,1.,K)*.5+s2l_core(p,ix,K)*.45,.65);RF*=.4;}
return Fr*RF+(1.-Fr)*(BH*vec3(1.)+core)+rim*(core*.7+s2l_core(p,ix,K)*.12+s2l_lit(p,nn,K));}
vec3 s2l_sec(vec3 p,vec3 d,vec4 K,vec4 K2){float t=s2l_tr(p,d,45.);float tf=d.z<-1e-4?-p.z/d.z:1e4;
if(t<tf&&t<1e3)return s2l_sh1(p+d*t,d,K,K2);if(tf<45.&&p.y+d.y*tf<.14){vec3 fp=p+d*tf;return s2l_fl1(fp,K)+s2F(-d.z,1.5)*s2l_fg(fp.xy)*K2.w*s2l_env(fp,vec3(d.xy,-d.z),vec4(K.xyz,0.));}return s2l_env(p,d,K);}
vec3 s2l_sh(vec3 p,vec3 rd,vec4 K,vec4 K2){
vec3 nn=s2l_n(p,.0015);float m=s2l_m(p);float kd=mod(floor(m+.5),8.);float ix=floor((m+.5)/8.);
vec3 nb=s2l_n(p,.035);float rim=clamp((1.-dot(nn,nb))*7.,0.,1.);
vec3 rg=reflect(rd,nn);   // the gliding highlight reads the smooth surface: on rippled glass it would break into blotches
if(kd>1.5&&kd<2.5)nn=normalize(nn+(vec3(s2N3(p*5.),s2N3(p*5.+7.1),s2N3(p*5.+13.7))-.5)*.2);
float ci=max(dot(-rd,nn),0.);vec3 rr=reflect(rd,nn);
vec3 RF=s2l_sec(p+nn*.01,rr,K,K2);RF+=s2l_gl(p,rg,K2);
if(kd>2.5){vec3 Li=s2l_lit(p,nn,K);
if(kd<3.5){vec3 F0=vec3(.95,.7,.38);vec3 Fm=F0+(1.-F0)*pow(1.-ci,5.);return Fm*RF+F0*Li*.12+rim*F0*(Li*.6+s2l_gl(p,-rd,K2)*.0);}
float Fs=s2F(ci,1.55);return s2l_sb(p)*Li+Fs*RF+rim*Li*.08;}
float Fr=s2F(ci,1.5);vec3 td=s2Rf(rd,nn,1./1.5);vec3 pi=p+td*.004;float Ln=s2l_in(pi,td);vec3 pe=pi+td*Ln;
vec3 core=vec3(0.);for(int k=0;k<8;k++)core+=s2l_core(pi+td*(Ln*(float(k)+.5)*.125),ix,K);core*=Ln*.125;
vec3 ne=-s2l_n(pe,.0015);vec3 od=s2Rf(td,ne,1.5);vec3 BH;
if(dot(od,od)<.5){BH=s2l_fe(p.xy,1.,K)*.45+s2l_env(pe,reflect(td,ne),K)*.3;}else{vec3 po=pe+od*.01;BH=s2l_sec(po,od,K,K2);}
if(kd>.5&&kd<1.5){BH=mix(BH,s2l_fe(p.xy,1.,K)*.5+s2l_core(p,ix,K)*.45,.65);RF*=.4;}
return Fr*RF+(1.-Fr)*(BH*vec3(1.)+core)+rim*(core*.7+s2l_core(p,ix,K)*.12+s2l_lit(p,nn,K));}
vec3 s2l_flr(vec3 p,vec3 rd,vec4 K,vec4 K2){vec3 nn=s2l_fn(p.xy,K);float g=s2l_fg(p.xy)*K2.w;float ci=max(dot(-rd,nn),0.);float Fr=s2F(ci,1.5);
vec3 rr=reflect(rd,nn);rr.z=abs(rr.z)+.001;rr=normalize(rr);vec3 RF=s2l_sec(p+vec3(0.,0.,.002),rr,vec4(K.xyz,0.),K2)+s2l_gl(p,rr,K2);return s2l_fl1(p,K)+Fr*g*RF;}
vec3 s2l_px(vec3 ro,vec3 rd,vec4 K,vec4 K2,float HZ){float t=s2l_tr(ro,rd,45.);float tf=rd.z<-1e-4?-ro.z/rd.z:1e4;vec3 acc;float tm;
if(t<tf&&t<1e3){acc=s2l_sh(ro+rd*t,rd,K,K2);tm=t;}else if(tf<45.&&ro.y+rd.y*tf<.14){acc=s2l_flr(ro+rd*tf,rd,K,K2);tm=tf;}else{acc=s2l_env(ro,rd,vec4(K.xyz,0.));tm=45.;}
acc+=s2l_hal(ro,rd,tm,K,K2);float fg=1.-exp(-tm*0.003*HZ);return mix(acc,vec3(.02,.012,.006)*(.6+.4*K.z),fg);}
float s2l_id(vec2 q){vec3 ro=s2l_o(q);vec3 rd=s2l_r(q);float t=s2l_tr(ro,rd,45.);if(t>1e3)return rd.z<-1e-4?-1.:-2.;vec3 p=ro+rd*t;vec3 nn=s2l_n(p,.0015);vec3 an=abs(nn);
float fc=an.z>max(an.x,an.y)?(nn.z>0.?0.:1.):an.x>an.y?(nn.x>0.?2.:3.):(nn.y>0.?4.:5.);return floor(s2l_m(p)+.5)*8.+fc;}
vec3 s2o_RO,s2o_CW,s2o_CU,s2o_CV,s2o_GLD;float s2o_SH,s2o_RM,s2o_E5;
float s2o_k(vec3 p,float k){float an=k*.15;vec2 c=vec2(0.,7.5)+4.2*vec2(sin(an),-cos(an));float hk=1.4+2.6*s2H(vec2(k,2.));float rk=.17+.09*s2H(vec2(k,3.));return s2Cyl(vec3(p.xy-c,p.z-hk),rk,hk,.012);}
float s2o_kc(vec3 p){vec2 o=p.xy-vec2(0.,7.5);return clamp(floor(atan(o.x,-o.y)/.15+.5),-7.,7.);}   // nearest pipe by angle; only it and its two neighbours are measured (same picture as all 15, a fifth of the cost)
float s2o_d(vec3 p){float k=s2o_kc(p);return min(s2o_k(p,k),min(s2o_k(p,max(k-1.,-7.)),s2o_k(p,min(k+1.,7.))));}
float s2o_m(vec3 p){float k=s2o_kc(p);float b=s2o_k(p,k),ix=k;float d=s2o_k(p,max(k-1.,-7.));if(d<b){b=d;ix=max(k-1.,-7.);}d=s2o_k(p,min(k+1.,7.));if(d<b){ix=min(k+1.,7.);}return (ix+7.)*8.+3.;}
vec3 s2o_core(vec3 p,float ix,vec4 K){return vec3(0.);}
vec3 s2o_fe(vec2 xy,float bl,vec4 K){vec2 q=xy-vec2(0.,4.2);float w=s2W(K.x,0.,.3,K.y);return s2Hot(vec3(.9,.04,.08),K.z*w*.3*exp(-(q.x*q.x/mix(2.5,6.,bl)+q.y*q.y/mix(1.2,3.,bl))));}
vec3 s2o_env(vec3 p,vec3 d,vec4 K){float w=s2W(K.x,1.5,.3,K.y);vec3 e=vec3(.003,.0015,.0015)+s2Hot(vec3(.9,.04,.08),K.z*w*(exp(-(d.x*d.x/.03+pow(d.z-.06,2.)/.006))*.9+exp(-(d.x*d.x/.2+pow(d.z-.08,2.)/.04))*.06));
return e+vec3(1.,.85,.7)*K.w*.3*exp(-pow((abs(d.x)-.9)/.15,2.))*exp(-pow(d.z/.25,2.));}
vec3 s2o_lit(vec3 p,vec3 nn,vec4 K){return s2o_fe(p.xy,1.,K)*.8*max(-nn.z+.3,0.);}
vec3 s2o_fb(vec2 xy){return vec3(.012);}
float s2o_fg(vec2 xy){return 1.;}
vec3 s2o_fn(vec2 xy,vec4 K){return vec3(0.,0.,1.);}
vec3 s2o_sb(vec3 p){return vec3(.02);}
vec3 s2o_hal(vec3 ro,vec3 rd,float tm,vec4 K,vec4 K2){return vec3(0.);}
vec3 s2o_o(vec2 q){return s2o_RO+s2o_CU*(q.x*0.46631*9.21358*(1.-1.));}
vec3 s2o_r(vec2 q){return normalize(s2o_CW+(q.x*1.*s2o_CU+q.y*s2o_CV)*0.46631);}
float s2o_tr(vec3 ro,vec3 rd,float tmax){float t=.004;float zt=8.2;
if(ro.z>zt){if(rd.z>=0.)return 1e4;t=max(t,(ro.z-zt)/(-rd.z));}
float te=tmax;if(rd.z<0.)te=min(te,-ro.z/rd.z+.01);else if(rd.z>0.)te=min(te,(zt-ro.z)/rd.z+.01);
for(int i=0;i<72;i++){float d=s2o_d(ro+rd*t);if(d<.0003*t+.0004)return t;t+=d*1.;if(t>te)return 1e4;}
return 1e4;}
vec3 s2o_n(vec3 p,float e){vec2 k=vec2(1.,-1.);return normalize(k.xyy*s2o_d(p+k.xyy*e)+k.yyx*s2o_d(p+k.yyx*e)+k.yxy*s2o_d(p+k.yxy*e)+k.xxx*s2o_d(p+k.xxx*e));}
float s2o_in(vec3 p,vec3 rd){float t=.003;for(int i=0;i<48;i++){float d=-s2o_d(p+rd*t);if(d<.0004)break;t+=max(d,.003);}return t;}
vec3 s2o_fl1(vec3 p,vec4 K){return s2o_fe(p.xy,0.,K)+s2o_fb(p.xy)*(.02+s2o_fe(p.xy,1.,K)*.6);}
vec3 s2o_gl(vec3 p,vec3 rr,vec4 K2){vec3 v=p-s2o_RO;float z=max(dot(v,s2o_CW),.05);float sx=dot(v,s2o_CU)/z/0.46631,sy=dot(v,s2o_CV)/z/0.46631;
float GB=K2.y*exp(-pow((sx+.3*sy-K2.x)/.42,2.));return vec3(1.,.92,.82)*GB*(pow(max(dot(rr,s2o_GLD),0.),24.)*.9+.004);}
vec3 s2o_sh1(vec3 p,vec3 rd,vec4 K,vec4 K2){
vec3 nn=s2o_n(p,.0015);float m=s2o_m(p);float kd=mod(floor(m+.5),8.);float ix=floor((m+.5)/8.);
vec3 nb=s2o_n(p,.035);float rim=clamp((1.-dot(nn,nb))*7.,0.,1.);
vec3 rg=reflect(rd,nn);   // the gliding highlight reads the smooth surface: on rippled glass it would break into blotches
if(kd>1.5&&kd<2.5)nn=normalize(nn+(vec3(s2N3(p*5.),s2N3(p*5.+7.1),s2N3(p*5.+13.7))-.5)*.3);
float ci=max(dot(-rd,nn),0.);vec3 rr=reflect(rd,nn);
vec3 RF=s2o_env(p,rr,K);RF+=s2o_gl(p,rg,K2);
if(kd>2.5){vec3 Li=s2o_lit(p,nn,K);
if(kd<3.5){vec3 F0=vec3(.97,.74,.42);vec3 Fm=F0+(1.-F0)*pow(1.-ci,5.);return Fm*RF+F0*Li*.12+rim*F0*(Li*.6+s2o_gl(p,-rd,K2)*.0);}
float Fs=s2F(ci,1.55);return s2o_sb(p)*Li+Fs*RF+rim*Li*.08;}
float Fr=s2F(ci,1.5);vec3 td=s2Rf(rd,nn,1./1.5);vec3 pi=p+td*.004;float Ln=s2o_in(pi,td);vec3 pe=pi+td*Ln;
vec3 core=vec3(0.);for(int k=0;k<8;k++)core+=s2o_core(pi+td*(Ln*(float(k)+.5)*.125),ix,K);core*=Ln*.125;
vec3 ne=-s2o_n(pe,.0015);vec3 od=s2Rf(td,ne,1.5);vec3 BH;
if(dot(od,od)<.5){BH=s2o_fe(p.xy,1.,K)*.45+s2o_env(pe,reflect(td,ne),K)*.3;}else{vec3 po=pe+od*.01;BH=((od.z<-.001&&po.y-od.y*po.z/od.z<1e4)?s2o_fl1(po+od*(-po.z/od.z),K):s2o_env(po,od,K));}
if(kd>.5&&kd<1.5){BH=mix(BH,s2o_fe(p.xy,1.,K)*.5+s2o_core(p,ix,K)*.45,.65);RF*=.4;}
return Fr*RF+(1.-Fr)*(BH*vec3(1.)+core)+rim*(core*.7+s2o_core(p,ix,K)*.12+s2o_lit(p,nn,K));}
vec3 s2o_sec(vec3 p,vec3 d,vec4 K,vec4 K2){float t=s2o_tr(p,d,45.);float tf=d.z<-1e-4?-p.z/d.z:1e4;
if(t<tf&&t<1e3)return s2o_sh1(p+d*t,d,K,K2);if(tf<45.&&p.y+d.y*tf<1e4){vec3 fp=p+d*tf;return s2o_fl1(fp,K)+s2F(-d.z,1.5)*s2o_fg(fp.xy)*K2.w*s2o_env(fp,vec3(d.xy,-d.z),vec4(K.xyz,0.));}return s2o_env(p,d,K);}
vec3 s2o_sh(vec3 p,vec3 rd,vec4 K,vec4 K2){
vec3 nn=s2o_n(p,.0015);float m=s2o_m(p);float kd=mod(floor(m+.5),8.);float ix=floor((m+.5)/8.);
vec3 nb=s2o_n(p,.035);float rim=clamp((1.-dot(nn,nb))*7.,0.,1.);
vec3 rg=reflect(rd,nn);   // the gliding highlight reads the smooth surface: on rippled glass it would break into blotches
if(kd>1.5&&kd<2.5)nn=normalize(nn+(vec3(s2N3(p*5.),s2N3(p*5.+7.1),s2N3(p*5.+13.7))-.5)*.3);
float ci=max(dot(-rd,nn),0.);vec3 rr=reflect(rd,nn);
vec3 RF=(rr.z<-.001?s2o_fl1(p+rr*(-p.z/rr.z),K)+s2o_env(p,vec3(rr.xy,-rr.z),vec4(K.xyz,0.))*s2F(-rr.z,1.5)*K2.w:s2o_env(p,rr,K));RF+=s2o_gl(p,rg,K2);
if(kd>2.5){vec3 Li=s2o_lit(p,nn,K);
if(kd<3.5){vec3 F0=vec3(.97,.74,.42);vec3 Fm=F0+(1.-F0)*pow(1.-ci,5.);return Fm*RF+F0*Li*.12+rim*F0*(Li*.6+s2o_gl(p,-rd,K2)*.0);}
float Fs=s2F(ci,1.55);return s2o_sb(p)*Li+Fs*RF+rim*Li*.08;}
float Fr=s2F(ci,1.5);vec3 td=s2Rf(rd,nn,1./1.5);vec3 pi=p+td*.004;float Ln=s2o_in(pi,td);vec3 pe=pi+td*Ln;
vec3 core=vec3(0.);for(int k=0;k<8;k++)core+=s2o_core(pi+td*(Ln*(float(k)+.5)*.125),ix,K);core*=Ln*.125;
vec3 ne=-s2o_n(pe,.0015);vec3 od=s2Rf(td,ne,1.5);vec3 BH;
if(dot(od,od)<.5){BH=s2o_fe(p.xy,1.,K)*.45+s2o_env(pe,reflect(td,ne),K)*.3;}else{vec3 po=pe+od*.01;BH=s2o_sec(po,od,K,K2);}
if(kd>.5&&kd<1.5){BH=mix(BH,s2o_fe(p.xy,1.,K)*.5+s2o_core(p,ix,K)*.45,.65);RF*=.4;}
return Fr*RF+(1.-Fr)*(BH*vec3(1.)+core)+rim*(core*.7+s2o_core(p,ix,K)*.12+s2o_lit(p,nn,K));}
vec3 s2o_flr(vec3 p,vec3 rd,vec4 K,vec4 K2){vec3 nn=s2o_fn(p.xy,K);float g=s2o_fg(p.xy)*K2.w;float ci=max(dot(-rd,nn),0.);float Fr=s2F(ci,1.5);
vec3 rr=reflect(rd,nn);rr.z=abs(rr.z)+.001;rr=normalize(rr);vec3 RF=s2o_sec(p+vec3(0.,0.,.002),rr,vec4(K.xyz,0.),K2)+s2o_gl(p,rr,K2);return s2o_fl1(p,K)+Fr*g*RF;}
vec3 s2o_px(vec3 ro,vec3 rd,vec4 K,vec4 K2,float HZ){float t=s2o_tr(ro,rd,45.);float tf=rd.z<-1e-4?-ro.z/rd.z:1e4;vec3 acc;float tm;
if(t<tf&&t<1e3){acc=s2o_sh(ro+rd*t,rd,K,K2);tm=t;}else if(tf<45.&&ro.y+rd.y*tf<1e4){acc=s2o_flr(ro+rd*tf,rd,K,K2);tm=tf;}else{acc=s2o_env(ro,rd,vec4(K.xyz,0.));tm=45.;}
acc+=s2o_hal(ro,rd,tm,K,K2);float fg=1.-exp(-tm*0.004*HZ);return mix(acc,vec3(.02,.002,.004)*(.6+.4*K.z),fg);}
float s2o_id(vec2 q){vec3 ro=s2o_o(q);vec3 rd=s2o_r(q);float t=s2o_tr(ro,rd,45.);if(t>1e3)return rd.z<-1e-4?-1.:-2.;vec3 p=ro+rd*t;vec3 nn=s2o_n(p,.0015);vec3 an=abs(nn);
float fc=an.z>max(an.x,an.y)?(nn.z>0.?0.:1.):an.x>an.y?(nn.x>0.?2.:3.):(nn.y>0.?4.:5.);return floor(s2o_m(p)+.5)*8.+fc;}
vec3 s2q_RO,s2q_CW,s2q_CU,s2q_CV,s2q_GLD;float s2q_SH,s2q_RM,s2q_E5;
float s2q_R(float i){return arW+i*.42;}
float s2q_NR(){return clamp(floor(arN+.5),1.,8.);}
// Top curve (arK): 1 = round arches, 0 = straight across. Every row is an offset of one shape: corners turn about (arW-c0, arH), c0 = arW*arK
float s2q_c0(){return max(arW*clamp(arK,0.,1.),.2);}   // a small rounding stays on the inner row so its corner blocks never tear
float s2q_D(vec3 p){float c0=s2q_c0();float dx=max(abs(p.x)-(arW-c0),0.),dz=p.z-arH;return dz>0.?(dx>0.?length(vec2(dx,dz)):dz):abs(p.x)-(arW-c0);}
float s2q_ri(vec3 p){return clamp(floor((s2q_D(p)-s2q_c0())/.42+.5),0.,s2q_NR()-1.);}
float s2q_hl(float i){float c=s2q_c0()+i*.42;return (arW-s2q_c0())+c*1.5708+arH;}
float s2q_nb(float i){return max(floor(s2q_hl(i)/arBl+.5),3.);}   // blocks per half arch: a whole number, so the keystone sits on top and a joint meets the floor
vec3 s2q_lc(vec3 p,float i){float c0=s2q_c0();float c=c0+i*.42;float Ts=arW-c0;float dx=max(abs(p.x)-Ts,0.),dz=p.z-arH;float s,D;
if(dz>0.){if(dx>0.){D=length(vec2(dx,dz));s=Ts+c*atan(dx,dz);}else{D=dz;s=abs(p.x);}}else{D=abs(p.x)-Ts;s=Ts+c*1.5708-dz;}
float n=s2q_nb(i);float L=s2q_hl(i)/n;float u=s/L;float j=floor(u+.5);float da=(u-j)*L;return vec3(D-c,da,j*sign(p.x+1e-5));}
float s2q_bk(vec3 p,float i){vec3 c=s2q_lc(p,i);float n=s2q_nb(i);float L=s2q_hl(i)/n;vec3 q=abs(vec3(c.x,c.y,p.y))-vec3(.17,max(L*.5-.03,.04),.2)+.035;float d=length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.)-.035;return max(d,-p.z);}
float s2q_d(vec3 p){float i=s2q_ri(p);float N=s2q_NR();float d=s2q_bk(p,i);if(i>.5)d=min(d,s2q_bk(p,i-1.));if(i<N-1.5)d=min(d,s2q_bk(p,i+1.));return d*.85;}
float s2q_m(vec3 p){float i=s2q_ri(p);float N=s2q_NR();float b=s2q_bk(p,i),ix=i;if(i>.5){float d=s2q_bk(p,i-1.);if(d<b){b=d;ix=i-1.;}}if(i<N-1.5){float d=s2q_bk(p,i+1.);if(d<b){ix=i+1.;}}
vec3 c=s2q_lc(p,ix);return (ix*64.+c.z+32.)*8.;}
vec3 s2q_hue(float i){return i<s2q_NR()*.4?vec3(1.,.5,.1):vec3(1.,.03,.13);}   // two hues only: gold inner rows, ruby outer rows
// Chase (arCh): Packets (bright head, fading tail) | Sparkle (random blocks fade up and down) | Sweep (light climbs from the feet to the keystone) | Marquee (every few blocks on, stepping along)
// Speed (arTr) = whole turns per loop so it always loops; Lit (arLit) = how much of each arch carries light; Light travel (el5) = direction
float s2q_run(float i,float j,vec4 K){float n=s2q_nb(i);float dir=s2q_RM<.5?(mod(i,2.)<.5?1.:-1.):1.;float sp=s2q_RM<1.5?floor(arTr+.5):0.;float ch=floor(arCh+.5);
float u=j*dir/n;float ph=fract(K.x/6.28318)*sp;float w;
if(ch<.5){float f=fract(u*(.5+arLit*5.)+ph+i*.37);w=pow(f,14.)*3.+.02*pow(f,6.);}
else if(ch<1.5){float r=s2H(vec2(i*7.1+3.,j+40.));float on=step(r,arLit);float g=.5-.5*cos(6.28318*(ph+r*5.));w=on*(.15+2.6*g*g*g);}
else if(ch<2.5){float f=fract(abs(j)/n-ph-i*.06*dir);w=pow(f,mix(40.,3.,arLit))*2.6;}
else{float per=4.;float c=mod(j*dir+floor(ph*per),per);w=c<max(1.,floor(arLit*per+.5))?2.:0.;}
float kst=abs(j)<.5?.18:0.;return (1.-K.y)*.5*(.02+w)+K.y*w+kst*.06;}
vec3 s2q_core(vec3 p,float ix,vec4 K){float i=floor(ix/64.);float j=ix-i*64.-32.;vec3 c=s2q_lc(p,i);
float e=exp(-c.x*c.x/.0025)*exp(-p.y*p.y/.01)*smoothstep(.0,.6,1.-abs(c.y)/.17);return s2Hot(s2q_hue(i),s2q_run(i,j,K)*K.z*(.03+e*9.));}
vec3 s2q_fe(vec2 xy,float bl,vec4 K){vec3 e=vec3(0.);float s=mix(1.,2.4,bl);for(int k=0;k<8;k++){float i=float(k);if(i>=s2q_NR())break;float r=s2q_R(i);vec2 q=vec2(abs(xy.x)-r,xy.y);float n=s2q_nb(i);
e+=s2q_hue(i)*s2q_run(i,n-.5,K)*exp(-(q.x*q.x/(.03*s)+q.y*q.y/(.05*s)))*.7;}return e*K.z;}
vec3 s2q_env(vec3 p,vec3 d,vec4 K){float w=s2W(K.x,0.,.6,K.y);vec3 e=vec3(.002,.0012,.0015)+s2Hot(vec3(1.,.2,.25),K.z*w*.02*exp(-(d.x*d.x/.05+pow(d.z-.12,2.)/.02)));
return e+vec3(1.,.85,.75)*K.w*.1*exp(-pow((abs(d.x)-.9)/.15,2.))*exp(-pow(d.z/.25,2.));}
vec3 s2q_lit(vec3 p,vec3 nn,vec4 K){return vec3(1.,.85,.75)*K.w*.025*pow(abs(nn.x),2.);}
vec3 s2q_fb(vec2 xy){return vec3(.012);}
float s2q_fg(vec2 xy){return 1.;}
vec3 s2q_fn(vec2 xy,vec4 K){return vec3(0.,0.,1.);}
vec3 s2q_sb(vec3 p){return vec3(.02);}
vec3 s2q_hal(vec3 ro,vec3 rd,float tm,vec4 K,vec4 K2){return vec3(0.);}
vec3 s2q_o(vec2 q){return s2q_RO+s2q_CU*(q.x*0.42447*7.24431*(1.-1.));}
vec3 s2q_r(vec2 q){return normalize(s2q_CW+(q.x*1.*s2q_CU+q.y*s2q_CV)*0.42447);}
float s2q_tr(vec3 ro,vec3 rd,float tmax){float t=.004;float zt=9.5;
if(ro.z>zt){if(rd.z>=0.)return 1e4;t=max(t,(ro.z-zt)/(-rd.z));}
float te=tmax;if(rd.z<0.)te=min(te,-ro.z/rd.z+.01);else if(rd.z>0.)te=min(te,(zt-ro.z)/rd.z+.01);
for(int i=0;i<120;i++){float d=s2q_d(ro+rd*t);if(d<.0003*t+.0004)return t;t+=d*.9;if(t>te)return 1e4;}
return 1e4;}
vec3 s2q_n(vec3 p,float e){vec2 k=vec2(1.,-1.);return normalize(k.xyy*s2q_d(p+k.xyy*e)+k.yyx*s2q_d(p+k.yyx*e)+k.yxy*s2q_d(p+k.yxy*e)+k.xxx*s2q_d(p+k.xxx*e));}
float s2q_in(vec3 p,vec3 rd){float t=.003;for(int i=0;i<48;i++){float d=-s2q_d(p+rd*t);if(d<.0004)break;t+=max(d,.003);}return t;}
vec3 s2q_fl1(vec3 p,vec4 K){return s2q_fe(p.xy,0.,K)+s2q_fb(p.xy)*(.02+s2q_fe(p.xy,1.,K)*.6);}
vec3 s2q_gl(vec3 p,vec3 rr,vec4 K2){vec3 v=p-s2q_RO;float z=max(dot(v,s2q_CW),.05);float sx=dot(v,s2q_CU)/z/0.42447,sy=dot(v,s2q_CV)/z/0.42447;
float GB=K2.y*exp(-pow((sx+.3*sy-K2.x)/.42,2.));return vec3(1.,.92,.82)*GB*(pow(max(dot(rr,s2q_GLD),0.),24.)*.9+.004);}
vec3 s2q_sh1(vec3 p,vec3 rd,vec4 K,vec4 K2){
vec3 nn=s2q_n(p,.0015);float m=s2q_m(p);float kd=mod(floor(m+.5),8.);float ix=floor((m+.5)/8.);
vec3 nb=s2q_n(p,.035);float rim=clamp((1.-dot(nn,nb))*7.,0.,1.);
vec3 rg=reflect(rd,nn);   // the gliding highlight reads the smooth surface: on rippled glass it would break into blotches
if(kd>1.5&&kd<2.5)nn=normalize(nn+(vec3(s2N3(p*5.),s2N3(p*5.+7.1),s2N3(p*5.+13.7))-.5)*.3);
float ci=max(dot(-rd,nn),0.);vec3 rr=reflect(rd,nn);
vec3 RF=s2q_env(p,rr,K);RF+=s2q_gl(p,rg,K2);
if(kd>2.5){vec3 Li=s2q_lit(p,nn,K);
if(kd<3.5){vec3 F0=vec3(.95,.7,.38);vec3 Fm=F0+(1.-F0)*pow(1.-ci,5.);return Fm*RF+F0*Li*.12+rim*F0*(Li*.6+s2q_gl(p,-rd,K2)*.0);}
float Fs=s2F(ci,1.55);return s2q_sb(p)*Li+Fs*RF+rim*Li*.08;}
float Fr=s2F(ci,1.5);vec3 td=s2Rf(rd,nn,1./1.5);vec3 pi=p+td*.004;float Ln=s2q_in(pi,td);vec3 pe=pi+td*Ln;
vec3 core=vec3(0.);for(int k=0;k<8;k++)core+=s2q_core(pi+td*(Ln*(float(k)+.5)*.125),ix,K);core*=Ln*.125;
vec3 ne=-s2q_n(pe,.0015);vec3 od=s2Rf(td,ne,1.5);vec3 BH;
if(dot(od,od)<.5){BH=s2q_fe(p.xy,1.,K)*.45+s2q_env(pe,reflect(td,ne),K)*.3;}else{vec3 po=pe+od*.01;BH=((od.z<-.001&&po.y-od.y*po.z/od.z<.3)?s2q_fl1(po+od*(-po.z/od.z),K):s2q_env(po,od,K));}
if(kd>.5&&kd<1.5){BH=mix(BH,s2q_fe(p.xy,1.,K)*.5+s2q_core(p,ix,K)*.45,.65);RF*=.4;}
return Fr*RF+(1.-Fr)*(BH*vec3(1.)+core)+rim*(core*.7+s2q_core(p,ix,K)*.12+s2q_lit(p,nn,K));}
vec3 s2q_sec(vec3 p,vec3 d,vec4 K,vec4 K2){float t=s2q_tr(p,d,45.);float tf=d.z<-1e-4?-p.z/d.z:1e4;
if(t<tf&&t<1e3)return s2q_sh1(p+d*t,d,K,K2);if(tf<45.&&p.y+d.y*tf<.3){vec3 fp=p+d*tf;return s2q_fl1(fp,K)+s2F(-d.z,1.5)*s2q_fg(fp.xy)*K2.w*s2q_env(fp,vec3(d.xy,-d.z),vec4(K.xyz,0.));}return s2q_env(p,d,K);}
vec3 s2q_sh(vec3 p,vec3 rd,vec4 K,vec4 K2){
vec3 nn=s2q_n(p,.0015);float m=s2q_m(p);float kd=mod(floor(m+.5),8.);float ix=floor((m+.5)/8.);
vec3 nb=s2q_n(p,.035);float rim=clamp((1.-dot(nn,nb))*7.,0.,1.);
vec3 rg=reflect(rd,nn);   // the gliding highlight reads the smooth surface: on rippled glass it would break into blotches
if(kd>1.5&&kd<2.5)nn=normalize(nn+(vec3(s2N3(p*5.),s2N3(p*5.+7.1),s2N3(p*5.+13.7))-.5)*.3);
float ci=max(dot(-rd,nn),0.);vec3 rr=reflect(rd,nn);
vec3 RF=s2q_sec(p+nn*.01,rr,K,K2);RF+=s2q_gl(p,rg,K2);
if(kd>2.5){vec3 Li=s2q_lit(p,nn,K);
if(kd<3.5){vec3 F0=vec3(.95,.7,.38);vec3 Fm=F0+(1.-F0)*pow(1.-ci,5.);return Fm*RF+F0*Li*.12+rim*F0*(Li*.6+s2q_gl(p,-rd,K2)*.0);}
float Fs=s2F(ci,1.55);return s2q_sb(p)*Li+Fs*RF+rim*Li*.08;}
float Fr=s2F(ci,1.5);vec3 td=s2Rf(rd,nn,1./1.5);vec3 pi=p+td*.004;float Ln=s2q_in(pi,td);vec3 pe=pi+td*Ln;
vec3 core=vec3(0.);for(int k=0;k<8;k++)core+=s2q_core(pi+td*(Ln*(float(k)+.5)*.125),ix,K);core*=Ln*.125;
vec3 ne=-s2q_n(pe,.0015);vec3 od=s2Rf(td,ne,1.5);vec3 BH;
if(dot(od,od)<.5){BH=s2q_fe(p.xy,1.,K)*.45+s2q_env(pe,reflect(td,ne),K)*.3;}else{vec3 po=pe+od*.01;BH=s2q_sec(po,od,K,K2);}
if(kd>.5&&kd<1.5){BH=mix(BH,s2q_fe(p.xy,1.,K)*.5+s2q_core(p,ix,K)*.45,.65);RF*=.4;}
return Fr*RF+(1.-Fr)*(BH*vec3(1.)+core)+rim*(core*.7+s2q_core(p,ix,K)*.12+s2q_lit(p,nn,K));}
vec3 s2q_flr(vec3 p,vec3 rd,vec4 K,vec4 K2){vec3 nn=s2q_fn(p.xy,K);float g=s2q_fg(p.xy)*K2.w;float ci=max(dot(-rd,nn),0.);float Fr=s2F(ci,1.5);
vec3 rr=reflect(rd,nn);rr.z=abs(rr.z)+.001;rr=normalize(rr);vec3 RF=s2q_sec(p+vec3(0.,0.,.002),rr,vec4(K.xyz,0.),K2)+s2q_gl(p,rr,K2);return s2q_fl1(p,K)+Fr*g*RF;}
vec3 s2q_px(vec3 ro,vec3 rd,vec4 K,vec4 K2,float HZ){float t=s2q_tr(ro,rd,45.);float tf=rd.z<-1e-4?-ro.z/rd.z:1e4;vec3 acc;float tm;
if(t<tf&&t<1e3){acc=s2q_sh(ro+rd*t,rd,K,K2);tm=t;}else if(tf<45.&&ro.y+rd.y*tf<.3){acc=s2q_flr(ro+rd*tf,rd,K,K2);tm=tf;}else{acc=s2q_env(ro,rd,vec4(K.xyz,0.));tm=45.;}
acc+=s2q_hal(ro,rd,tm,K,K2);float fg=1.-exp(-tm*0.004*HZ);return mix(acc,vec3(.02,.008,.008)*(.6+.4*K.z),fg);}
float s2q_id(vec2 q){vec3 ro=s2q_o(q);vec3 rd=s2q_r(q);float t=s2q_tr(ro,rd,45.);if(t>1e3)return rd.z<-1e-4?-1.:-2.;vec3 p=ro+rd*t;vec3 nn=s2q_n(p,.0015);vec3 an=abs(nn);
float fc=an.z>max(an.x,an.y)?(nn.z>0.?0.:1.):an.x>an.y?(nn.x>0.?2.:3.):(nn.y>0.?4.:5.);return floor(s2q_m(p)+.5)*8.+fc;}
uniform sampler2D gzE;
float gzH(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float gzN(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(gzH(i),gzH(i+vec2(1.,0.)),f.x),mix(gzH(i+vec2(0.,1.)),gzH(i+vec2(1.,1.)),f.x),f.y);}
float gzF(vec2 p){float v=0.,a=.5;for(int i=0;i<4;i++){v+=a*gzN(p);p=p*2.03+17.1;a*=.5;}return v;}
mat2 gzR(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
float gzA(float d,float px){return clamp(.5-d/px,0.,1.);}   // signed distance -> coverage, one pixel wide
float gzStar(vec2 p,float r,float n,float m){float an=3.141593/n,en=3.141593/m;vec2 acs=vec2(cos(an),sin(an)),ecs=vec2(cos(en),sin(en));
float bn=mod(atan(p.x,p.y),2.*an)-an;p=length(p)*vec2(cos(bn),abs(sin(bn)));p-=r*acs;p+=ecs*clamp(-dot(p,ecs),0.,r*acs.y/ecs.y);return length(p)*sign(p.x);}
float gzHT(float v,vec2 g,float cells,float ang,float px){vec2 q=gzR(ang)*g*cells;vec2 f=fract(q)-.5;float d=gzA(length(f)-sqrt(clamp(v,0.,1.))*.62,px*cells);return mix(clamp(v*1.2076,0.,1.),d,smoothstep(3.,5.,1./(px*cells)));}
float gzEs(vec2 uv,vec4 cb){if(uv.x<0.||uv.y<0.||uv.x>1.||uv.y>1.)return 0.;return texture2D(gzE,cb.xy+uv*cb.zw).r;}
// a ring of thin engraved rays between r0 and r1, n rays, turned by ph (in long+short pairs, so a whole ph loops), alternate rays shorter, line width w
float gzRays(vec2 g,float n,float r0,float r1,float ph,float w,float px){float rr=length(g);float u=atan(g.y,g.x)/6.283185*n+ph*2.;float id=floor(u+.5);float f=abs(u-id)*6.283185/n*rr;
float r1b=mod(id,2.)<.5?r1:r0+(r1-r0)*.62;float t=clamp((rr-r0)/(r1b-r0),0.,1.);return gzA(f-w*(1.-.7*t),px)*gzA(rr-r1b,px)*gzA(r0-rr,px);}
float gzRing(vec2 g,float r,float w,float px){return gzA(abs(length(g)-r)-w,px);}
float gzDots(vec2 g,float r,float n,float w,float ph,float px){float u=atan(g.y,g.x)/6.283185*n+ph;float f=(fract(u)-.5)*6.283185/n*r;return gzA(length(vec2(f,length(g)-r))-w,px);}
void gzCW(float k,out vec3 bg,out vec3 ink){k=floor(k+.5);vec3 cr=vec3(.95,.89,.76);bg=vec3(.84,.24,.15);ink=cr;
if(k>.5){bg=vec3(.09,.26,.17);}if(k>1.5){bg=vec3(.11,.25,.68);}if(k>2.5){bg=vec3(.035,.032,.03);ink=vec3(.86,.67,.32);}
if(k>3.5){bg=vec3(.98,.66,.72);ink=vec3(.84,.1,.17);}if(k>4.5){bg=cr;ink=vec3(.76,.08,.13);}if(k>5.5){bg=vec3(.07,.1,.22);ink=vec3(.94,.71,.22);}}
// print finish: film-rate grain (fr steps a loop), paper mottle and fibres, ring wear and scuffs (wear)
vec3 gzPaper(vec3 c,vec2 g,vec2 Q,float fr,float amt,float wear){float gr=gzH(floor(Q*.7)+vec2(fr*7.13,fr*3.71))-.5;float mo=gzF(g*2.2+11.)-.5;float fb=gzN(g*vec2(5.,70.)+3.)-.5;
c*=1.+(gr*.085+mo*.15+fb*.045)*amt;float rr=length(g);float rw=exp(-pow((rr-.93)/.035,2.))*(.35+.65*gzF(g*12.+2.));
float sc=smoothstep(.93,1.,gzN(vec2(dot(g,vec2(.8,.6))*2.5,dot(g,vec2(-.6,.8))*70.)+7.))*smoothstep(.45,.8,gzF(g*1.3+5.));
return mix(c,mix(c,vec3(1.,.98,.94),.45),clamp((rw*.32+sc*.4)*wear,0.,1.));}
// ink: voids where the ink didn't take (amt = paper texture)
float gzInk(float m,vec2 Q,vec2 g,float amt){return m*(1.-amt*(.42*smoothstep(.62,.9,gzN(Q*.18+40.))+.2*smoothstep(.5,.8,gzF(g*7.+9.))));}
void gz2CW(float k,out vec3 bg,out vec3 ink){k=floor(k+.5);vec3 cr=vec3(.95,.89,.76);bg=vec3(.11,.25,.68);ink=cr;
if(k>.5){bg=vec3(.88,.27,.17);ink=vec3(.98,.74,.79);}if(k>1.5){bg=vec3(.78,.87,.27);ink=vec3(.07,.23,.14);}
if(k>2.5){bg=vec3(.77,.69,.93);ink=vec3(.08,.07,.14);}if(k>3.5){bg=vec3(.92,.69,.17);ink=vec3(.05,.045,.04);}
if(k>4.5){bg=vec3(.04,.04,.04);ink=cr;}if(k>5.5){bg=vec3(.64,.81,.95);ink=vec3(.07,.12,.33);}if(k>6.5){bg=vec3(.96,.48,.14);ink=vec3(.1,.2,.62);}}
float gz2SP(float x){x=clamp(x,0.,1.);return mix(1.-exp(-7.*x)*cos(10.*x),1.,smoothstep(.85,1.,x));}
float gz2E(float x){x=clamp(x,0.,1.);return x*x*(3.-2.*x);}
float gz2EIO(float x){x=clamp(x,0.,1.);return x<.5?4.*x*x*x:1.-pow(2.-2.*x,3.)*.5;}
float gz2Box(vec2 p,vec2 b){vec2 d=abs(p)-b;return length(max(d,0.))+min(max(d.x,d.y),0.);}
float gz2Seg(vec2 p,vec2 a,vec2 b){vec2 pa=p-a,ba=b-a;float h=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);return length(pa-ba*h);}
vec2 gz2Fold(vec2 p,float n){float s=6.283185/n;float an=atan(p.y,p.x);an=mod(an+s*.5,s)-s*.5;return length(p)*vec2(cos(an),abs(sin(an)));}
vec2 gz2Rot(vec2 p,float n){float s=6.283185/n;float an=atan(p.y,p.x);an=mod(an+s*.5,s)-s*.5;return length(p)*vec2(cos(an),sin(an));}
float gz2Flake(vec2 p,float r,float w){p=gz2Fold(p,6.);float d=gz2Seg(p,vec2(0.),vec2(r,0.));d=min(d,gz2Seg(p,vec2(r*.45,0.),vec2(r*.45,0.)+r*.32*vec2(.5,.866)));
d=min(d,gz2Seg(p,vec2(r*.72,0.),vec2(r*.72,0.)+r*.2*vec2(.5,.866)));return min(d-w,length(p)-r*.16);}
float gz2Tri(vec2 p,vec2 q){p.x=abs(p.x);vec2 a=p-q*clamp(dot(p,q)/dot(q,q),0.,1.);vec2 b=p-q*vec2(clamp(p.x/q.x,0.,1.),1.);float s=-sign(q.y);
vec2 d=min(vec2(dot(a,a),s*(p.x*q.y-p.y*q.x)),vec2(dot(b,b),s*(p.y-q.y)));return -sqrt(d.x)*sign(d.y);}
float gz2UC(vec2 p,float r1,float r2,float h){p.x=abs(p.x);float b=(r1-r2)/h;float a2=sqrt(1.-b*b);float k=dot(p,vec2(-b,a2));if(k<0.)return length(p)-r1;if(k>a2*h)return length(p-vec2(0.,h))-r2;return dot(p,vec2(a2,b))-r1;}
float gz2Fd(float cov,float avg,float perPx){return mix(avg,cov,smoothstep(3.,5.,perPx));}
float gz2El(vec2 p,vec2 ab){return (length(p/ab)-1.)*min(ab.x,ab.y);}
float gz2Chk(vec2 q,float cs,float px){float sx=clamp(sin(q.x*3.141593)*cs/(3.141593*px*1.2),-1.,1.),sy=clamp(sin(q.y*3.141593)*cs/(3.141593*px*1.2),-1.,1.);return .5+.5*sx*sy;}
vec2 zcc_f(vec2 g,float T,float S,float M,float I,float E,float px,float a){float R=mix(.45,.95,S);vec2 c=vec2(0.,-.1*R);vec2 p=(g-c)/R;float rr=length(p);float pr=px/R;
float body=gzA(rr-1.,pr);float cap=gzA(gz2Box(p-vec2(0.,1.03),vec2(.16,.065)),pr);float lp=gzRing(p-vec2(0.,1.15),.06,.011,pr);float pat=0.;
if(rr<1.){float lat=asin(clamp(p.y,-1.,1.));float cl=sqrt(max(1.-p.y*p.y,1e-4));float lon=asin(clamp(p.x/cl,-.9999,.9999));
float NB=floor(mix(4.,10.,E)+.5);float bw=3.141593/NB;float bi=floor((lat+1.570796)/bw);float bv=(lat+1.570796)/bw-bi-.5;
float dir=mod(bi,2.)<.5?1.:-1.;float n=floor(5.+NB*.8+mod(bi,3.)*2.);float ph=T/6.283185;float p2=ph*2.;float adv=(ph+floor(p2)+gz2SP((fract(p2)-.06-bi*.04)/.3))*step(.05,M);
float u=lon/6.283185*n+dir*adv;float fu=fract(u)-.5;float sx=6.283185/n*cl*max(cos(lon),.05)/bw;vec2 B=vec2(fu*sx,bv);float pb=pr/(bw*max(cos(lat),.05));float k=mod(bi,4.);
if(k<.5){float tri=.24*(4.*abs(fract(u+.25)-.5)-1.);pat=gzA(abs(bv-tri)*.85-.07-.05*I,pb);}
else if(k<1.5){pat=gzA(length(B)-.2-.06*I,pb);}
else if(k<2.5){pat=gzA(gzStar(B,.3+.06*I,5.,2.3),pb);}
else{pat=gzA(abs(B.x)+abs(B.y)-.28-.06*I,pb);}
pat=max(pat,gzA(abs(abs(bv)-.5)-.035,pb));}
float hl=gzHT(exp(-length(p-vec2(-.42,.45))/.22)*.8,g,46.,.26,px)*step(rr,1.);
return vec2(max(body*(1.-max(pat,hl)),max(cap,lp)),0.);}
vec2 zcd_f(vec2 g,float T,float S,float M,float I,float E,float px,float a){float s=mix(.45,1.1,S);vec2 p=gz2Fold(g/s,6.);float ps=px/s;float lw=mix(.005,.014,I);float ph=T/6.283185*step(.05,M);float NR=floor(mix(3.,8.,E)+.5);
float m=gzA(gz2Seg(p,vec2(0.),vec2(1.02,0.))-lw*1.2,ps);m=max(m,gzA(abs(length(p)-.07)-lw,ps));m=max(m,gzA(length(p)-.03,ps));
for(int k=0;k<8;k++){if(float(k)>=NR)break;float fk=float(k);float e=fract(ph+fk/NR);float rk=.1+e*.95;float wk=lw*1.7*(1.-e)*(1.-e)*smoothstep(0.,.1,e);float l=rk*.42;
vec2 b0=vec2(rk,0.);float d=gz2Seg(p,b0,b0+l*vec2(.5,.866));
if(mod(fk,2.)>.5){d=min(d,length(p-(b0+l*vec2(.5,.866)))-wk*1.6);}else{vec2 dq=p-vec2(rk*.9,0.);d=min(d,abs(abs(dq.x)+abs(dq.y)-l*.16));}
m=max(m,gzA(d-wk,ps)*step(.0001,wk));}
return vec2(m,0.);}
float zck_ly(vec2 g,float cs,float fall,float T,float ph,float th,float sz,float px,float kind){float PR=ceil(2.3/cs);vec2 q=g+vec2(0.,ph*fall*PR*cs);vec2 id=floor(q/cs);vec2 f=q-id*cs;id.y=mod(id.y,PR);float h1=gzH(id+kind*7.),h2=gzH(id+kind*13.+3.);
if(gzH(id+kind*5.+9.)>th)return 0.;vec2 o=cs*(.25+.5*vec2(h1,h2));o.x+=cs*.1*sin(T*floor(1.+h1*2.)+h2*6.283185);vec2 d=f-o;
if(kind<2.5){float rr=max(sz,1.6*px);return gzA(length(d)-rr,px)*sz*sz/(rr*rr);}return gzA(gz2Flake(gzR((h1<.5?1.:-1.)*ph*1.047198)*d,sz,sz*.11),px);}
vec2 zck_f(vec2 g,float T,float S,float M,float I,float E,float px,float a){float s=mix(.6,1.5,S);float ph=T/6.283185*step(.05,M);float th=mix(.25,.9,E);float w=mix(.8,1.3,I);
float m=zck_ly(g,.1*s,1.,T,ph,th,.005*s*w,px,1.);m=max(m,zck_ly(g+vec2(.37,0.),.18*s,1.,T,ph,th,.012*s*w,px,2.));m=max(m,zck_ly(g+vec2(.71,.13),.34*s,2.,T,ph,th*.75,.07*s,px,3.));
float dr=gzHT(smoothstep(-.4,-1.02,g.y+.07*sin(g.x*2.3)+.04*sin(g.x*5.1+1.)),g,42.,.26,px);return vec2(max(m,dr),0.);}
float zcp_k1(vec2 p,float r,float w){vec2 q=gz2Fold(p,6.);float d=gz2Seg(q,vec2(r*.24,0.),vec2(r*.86,0.))-w;d=min(d,length(q-vec2(r*1.,0.))-w*1.5);vec2 b=vec2(r*.5,0.);d=min(d,gz2Seg(q,b,b+r*.26*vec2(.5,.866))-w*.85);
return min(d,abs(length(p)-r*.13)-w*.75);}
float zcp_k2(vec2 p,float r,float w){vec2 q=gz2Rot(p,6.);float d=gz2UC(vec2(q.y,q.x-r*.36),r*.17,r*.03,r*.6);float h=gz2UC(vec2(q.y,q.x-r*.42),r*.065,r*.012,r*.36);d=max(d,-h);
vec2 f=gz2Fold(p,6.);d=min(d,length(f-r*.66*vec2(.866,.5))-r*.065);return min(d,length(p)-r*.12);}
float zcp_k3(vec2 p,float r,float w){vec2 q=gz2Fold(p,6.);vec2 c=q-vec2(r*.56,0.);float dd=(abs(c.x)/(r*.38)+abs(c.y)/(r*.15)-1.)*r*.14;float d=abs(dd)-w*.8;
d=min(d,length(q-vec2(r*1.03,0.))-w*1.3);d=min(d,length(q-vec2(r*.56,0.))-w*1.1);return min(d,abs(length(p)-r*.1)-w*.7);}
float zcp_k4(vec2 p,float r,float w){vec2 q=gz2Fold(p,6.);vec2 u=vec2(.866,.5);float d=min(gz2Seg(q,vec2(r*.2,0.),vec2(r*.88,0.)),gz2Seg(q,u*r*.2,u*r*.52))-w*.7;
d=min(d,min(length(q-vec2(r*.98,0.))-w*1.7,length(q-u*r*.6)-w*1.3));return min(d,length(p)-r*.1);}
float zcp_fk(vec2 p,float k,float r,float w){if(k<.5)return zcp_k1(p,r,w);if(k<1.5)return zcp_k2(p,r,w);if(k<2.5)return zcp_k3(p,r,w);return zcp_k4(p,r,w);}
vec2 zcp_f(vec2 g,float T,float S,float M,float I,float E,float px,float a){float s=mix(.5,1.15,S)*clamp(a/1.5,.5,1.);float ph=T/6.283185;float on=step(.05,M);float w=mix(.024,.052,I);float st=floor(E+.5);float aa=clamp(a,.6,1.78);
float kA=st<.5?0.:st-1.,kB=st<.5?1.:st-1.,kC=st<.5?2.:st-1.,kD=st<.5?3.:st-1.;float fl=floor(ph),fp=fract(ph);
float rA=1.047198*(ph+fl+gz2SP((fp-.1)/.4))*on,rB=-1.047198*(ph+fl+gz2SP((fp-.17)/.4))*on,rC=1.047198*(ph+fl+gz2SP((fp-.24)/.4))*on,rD=-1.047198*(ph+fl+gz2SP((fp-.31)/.4))*on;
float A=gzA(zcp_fk(gzR(rA)*(g-vec2(-.4*aa,.06))/s,kA,.74,w)*s,px),B=gzA(zcp_fk(gzR(rB)*(g-vec2(.42*aa,-.3))/s,kB,.62,w)*s,px);
float C=gzA(zcp_fk(gzR(rC)*(g-vec2(.2*aa,.55))/s,kC,.34,w*.85)*s,px),D=gzA(zcp_fk(gzR(rD)*(g-vec2(-.1*aa,-.6))/s,kD,.3,w*.85)*s,px);
float il=max(A,C),tl=max(B,D);return vec2(il*(1.-tl),-.35*tl*(1.-il));}
vec2 zna_f(vec2 g,float T,float S,float M,float I,float E,float px,float a){float s=mix(.6,1.5,S);vec2 c=vec2(0.,-1.05);vec2 v=(g-c)/s;float rr=length(v);float ps=px/s;float ph=T/6.283185*step(.05,M);float R=.55;
float sun=gzA(rr-R,ps);float u=fract(v.y/.075-ph);float gw=mix(0.,.5,smoothstep(.36,-.05,v.y));float gap=gzA(abs(u-.5)*.075-gw*.075*.5,ps)*step(.001,gw);
float sp=mix(.08,.22,E);float w=.5+.5*cos(6.283185*(rr/sp-ph));w=w*w*(3.-2.*w);float v0=w*exp(-(rr-R)*mix(2.6,1.2,I))*.85*smoothstep(R,R+.04,rr)*smoothstep(1.35,.7,length(g-c));
return vec2(max(sun*(1.-gap),gzHT(v0,g,40.,.26,px)*(1.-sun)),0.);}
vec2 zne_f(vec2 g,float T,float S,float M,float I,float E,float px,float a){float NB=floor(mix(4.,14.,E)+.5);float ph=T/6.283185;float Rm=mix(1.1,2.5,S)*clamp(a/1.78,.6,2.);float bw=Rm/NB;float on=step(.05,M);
float s1=(ph+floor(ph)+gz2SP((fract(ph)-.05)/.35))*on,s2=(ph+floor(ph)+gz2SP((fract(ph)-.12)/.35))*on;
float r1=length(g-vec2(-a,-1.)),r2=length(g-vec2(a,1.));float f1=mix(.72,0.,r1/Rm)*mix(.8,1.15,I),f2=mix(.72,0.,r2/Rm)*mix(.8,1.15,I);
float A=gz2Fd(gzA(abs(fract(r1/bw-s1)-.5)*bw-f1*bw*.5,px),clamp(f1,0.,1.),bw/px)*step(.001,f1),B=gz2Fd(gzA(abs(fract(r2/bw-s2)-.5)*bw-f2*bw*.5,px),clamp(f2,0.,1.),bw/px)*step(.001,f2);
return vec2(A+B-2.*A*B,0.);}
float znf_cr(vec2 p){return min(gz2Box(p-vec2(0.,-.04),vec2(.07,.36)),gz2Box(p-vec2(0.,.15),vec2(.24,.07)));}
vec2 znf_f(vec2 g,float T,float S,float M,float I,float E,float px,float a){float s=mix(.6,1.6,S);vec2 p=g/s;float ps=px/s;float ph=T/6.283185;float NE=floor(mix(1.,8.,E)+.5);float lw=mix(.005,.016,I);
vec2 o=vec2(0.,-.04);float m=gzA(znf_cr(p+o),ps);
for(int k=0;k<8;k++){if(float(k)>=NE)break;float t=(float(k)+fract(ph))/NE;float sc=1.+t*4.8;float d=znf_cr(p/sc+o)*sc;float w=lw*pow(1.-t,1.4)*smoothstep(0.,.08,t);m=max(m,gzA(abs(d)-w,ps)*step(.0002,w)*step(.05,M));}
return vec2(m,0.);}
vec2 znk_f(vec2 g,float T,float S,float M,float I,float E,float px,float a){float s=mix(.6,1.5,S);float cells=mix(40.,16.,E);vec2 q=g*cells;vec2 id=floor(q);vec2 f=fract(q)-.5;vec2 cc=(id+.5)/cells;
vec2 p=cc/s;float d=min(gz2Box(p-vec2(0.,-.1),vec2(.1,.55)),gz2Box(p-vec2(0.,.16),vec2(.36,.1)));float ph=fract(T/6.283185);
float base=d<0.?.78:.3*exp(-d*7.);float bu=cc.y+cc.x*.3,f1=fract(ph*2.),f2=fract(ph*2.+.5);float sw=max(exp(-pow(bu-mix(-2.2,2.2,mix(f1,gz2E(f1),.5)),2.)/.025),exp(-pow(bu-mix(-2.2,2.2,mix(f2,gz2E(f2),.5)),2.)/.025));
float v=clamp(max(base*mix(.8,1.15,I),sw*M*.6*exp(-max(d,0.)*1.2)),0.,1.);return vec2(gz2Fd(gzA(length(f)-.62*sqrt(v),px*cells),clamp(v*1.2076,0.,1.),1./(px*cells)),0.);}
vec2 znn_f(vec2 g,float T,float S,float M,float I,float E,float px,float a){float NS=max(floor(floor(mix(1.,20.,E)+.5)*clamp(a/1.78,.45,1.)+.5),1.);float W=mix(.45,.95,S)*a;float sw=W*2./NS;float xi=floor((g.x+W)/sw);
if(xi<0.||xi>NS-1.)return vec2(0.);float xc=-W+(xi+.5)*sw;float hw=min(sw*.3,.14);float hh=mix(.45,.82,S);vec2 q=vec2(g.x-xc,g.y);float bd=gz2Box(q,vec2(hw,hh)-hw*.0);
float ph=fract(T/6.283185);float yb=mix(-hh-.5,hh+.5,fract(ph-xi/max(NS,1.)*.35));float v=(.12+.25*smoothstep(hh,-hh,g.y)+.7*M*exp(-pow((g.y-yb)/.22,2.)))*mix(.8,1.2,I);
float ht=gzHT(v,g,52.,.26,px)*gzA(bd+.012,px);float ol=gzA(abs(bd)-.0035,px);return vec2(max(ht,ol),0.);}
vec3 ocHSV(vec3 c){vec4 K=vec4(0.,-1./3.,2./3.,-1.);vec4 p=mix(vec4(c.bg,K.wz),vec4(c.gb,K.xy),step(c.b,c.g));vec4 q=mix(vec4(p.xyw,c.r),vec4(c.r,p.yzx),step(p.x,c.r));float d=q.x-min(q.w,q.y);return vec3(abs(q.z+(q.w-q.y)/(6.*d+1e-10)),d/(q.x+1e-10),q.x);}
vec3 ocRGB(vec3 c){vec3 p=abs(fract(c.xxx+vec3(1.,2./3.,1./3.))*6.-3.);return c.z*mix(vec3(1.),clamp(p-1.,0.,1.),c.y);}
float sn(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*f*(f*(f*6.-15.)+10.);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
float fs(vec2 p,int o){float v=0.,a=.5,t=0.;for(int i=0;i<4;i++){if(i>=o)break;v+=a*sn(p);t+=a;p=p*2.+vec2(37.,91.);a*=.5;}return v/t;}
float TH;vec2 C(float k){return vec2(cos(TH*k),sin(TH*k));}
vec2 sgJ(vec2 c){return vec2(h(c),h(c+11.3))*.6+.2;}float sgWin(vec2 p){float wn=.62;float x=p.x-floor(p.x/wn+.5)*wn;float hw=.46*wn,mw=.035*wn,y0=.35,y1=.3;if(p.y<-.45)return -.45-p.y+.01;float dB=max(abs(x)-hw,p.y>y0?max(length(vec2(x+hw,p.y-y0)),length(vec2(x-hw,p.y-y0)))-2.*hw:-1.);float hw2=(hw-mw)*.5,xs=abs(x)-(mw+hw2);float dS=max(abs(xs)-hw2,p.y>y1?max(length(vec2(xs+hw2,p.y-y1)),length(vec2(xs-hw2,p.y-y1)))-2.*hw2:-1.);float dO=length(vec2(x,p.y-(y0+hw)))-hw*.32;float tr=min(abs(dS),abs(dO));return max(dB+mw,mw-tr);}void sgCell(vec2 p,float k,float lay,out vec2 ctr,out vec2 id,out float e,out float dj,out vec2 dir,out float al){vec2 P=p*k;if(lay>3.5&&lay<4.5){vec2 Q=mat2(.7071,-.7071,.7071,.7071)*P*1.15;vec2 ci=floor(Q),f=fract(Q)-.5;id=ci;vec2 a=abs(f);e=.5-max(a.x,a.y);dj=length(vec2(.5)-a);vec2 ax=a.x>a.y?vec2(sign(f.x),0.):vec2(0.,sign(f.y));dir=mat2(.7071,.7071,-.7071,.7071)*ax;al=a.x>a.y?f.y:f.x;ctr=(mat2(.7071,.7071,-.7071,.7071)*((ci+.5)/1.15))/k;return;}if(lay>4.5){float rl=length(P);float rr=rl*.5,an=atan(P.y,P.x);float ring=floor(rr);vec2 rd=rl>1e-4?P/rl:vec2(1.,0.);if(ring<1.){id=vec2(0.);e=(1.-rr)*2.;dj=9.;dir=rd;al=an;ctr=vec2(0.);return;}float N=floor(6.+4.*ring);float as=an/6.2832*N+ring*.5;float si=floor(as),fs=fract(as);id=vec2(si,ring);float fr=fract(rr);float er=min(fr,1.-fr)*2.,es=min(fs,1.-fs)*6.2832/N*rr*2.;e=min(er,es);dj=length(vec2(er,es));vec2 td=vec2(-rd.y,rd.x);dir=er<es?rd*(fr<.5?-1.:1.):td*(fs<.5?-1.:1.);al=er<es?an*rr:rr;float ca=(si+.5-ring*.5)/N*6.2832;ctr=vec2(cos(ca),sin(ca))*(ring+.5)*2./k;return;}if(lay>2.5&&lay<3.5)P+=(vec2(sn(P*.55+seed),sn(P*.55+seed+7.3))-.5)*.7;vec2 n=floor(P),f=fract(P);vec2 mg=vec2(0.),mr=vec2(0.);float md=8.;for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){vec2 g=vec2(float(i),float(j));vec2 r=g+sgJ(n+g)-f;float d=dot(r,r);if(d<md){md=d;mr=r;mg=g;}}md=8.;float md2=8.;dir=vec2(1.,0.);for(int j=-2;j<=2;j++)for(int i=-2;i<=2;i++){vec2 g=mg+vec2(float(i),float(j));vec2 r=g+sgJ(n+g)-f;vec2 dv=r-mr;float l2=dot(dv,dv);if(l2>1e-5){float d=dot(.5*(mr+r),dv)/sqrt(l2);if(d<md){md2=md;md=d;dir=dv/sqrt(l2);}else if(d<md2)md2=d;}}e=md;dj=max(md,md2);id=n+mg;vec2 cc=mg+sgJ(n+mg);ctr=(n+cc)/k;al=dot(f-cc,vec2(-dir.y,dir.x));}
uniform float fcol, fcAng, fcDrift, fcLeak, fcLkX, fcLkY, fcLoR, fcLoG, fcLoB, fcAR, fcAG, fcAB, fcBR, fcBG, fcBB, fcHiR, fcHiG, fcHiB, fcLkR, fcLkG, fcLkB, fcType, fcSoft, fcBal;
vec3 fullc(float v){
v=clamp(v,0.,1.); vec2 p=(gl_FragCoord.xy-.5*r)/r.y;
vec3 fcLo=vec3(fcLoR,fcLoG,fcLoB),fcA=vec3(fcAR,fcAG,fcAB),fcB=vec3(fcBR,fcBG,fcBB),fcHi=vec3(fcHiR,fcHiG,fcHiB),fcLk=vec3(fcLkR,fcLkG,fcLkB);
float a=fcAng+fcDrift*.45*sin(th);
float sd=p.x*cos(a)+p.y*sin(a)+fcDrift*.2*sin(th+2.*p.y+1.3*p.x);
if(fcType>.5){if(fcType<1.5)sd=length(p*vec2(.8,1.))-.62+fcDrift*.06*sin(th);else if(fcType<2.5)sd=(v-.5)*2.4+fcDrift*.12*sin(th);else if(fcType<3.5)sd=sin((p.x*cos(fcAng)+p.y*sin(fcAng))*4.7+fcDrift*.9*sin(th))*.9;else sd=(fbm(p*1.25+vec2(cos(th),sin(th))*fcDrift*.32+3.1)-.5)*3.2;}
float wd=mix(.05,1.55,fcSoft);float w=smoothstep(-wd,wd,sd+fcBal*.9);
vec3 md=mix(fcA,fcB,w);
float hL=dot(fcHi,vec3(.299,.587,.114));vec3 fcH=mix(fcHi,min(md*(hL/max(dot(md,vec3(.299,.587,.114)),.04)),1.),.6);float K=.55;vec3 mm=(fcH-fcLo)*.9,c;if(v<K){float t=v/K,t2=t*t,t3=t2*t;c=(2.*t3-3.*t2+1.)*fcLo+(-2.*t3+3.*t2)*md+(t3-t2)*K*mm;}else{float t=(v-K)/(1.-K),t2=t*t,t3=t2*t;c=(2.*t3-3.*t2+1.)*md+(t3-2.*t2+t)*(1.-K)*mm+(-2.*t3+3.*t2)*fcH+(t3-t2)*(fcH-md)*.6;}c=clamp(c,0.,1.);
c=mix(c,min(fcH*1.06+.02,1.),pow(v,8.)*.3);
c=mix(vec3(.003,.003,.005),c,1.-pow(1.-min(v/.18,1.),2.));
vec2 lp=vec2(fcLkX+.1*sin(th),fcLkY+.07*cos(th)); float lk=exp(-dot(p-lp,p-lp)*2.2)*fcLeak;
c+=fcLk*lk*.45*(.2+.8*v);
return c;}
float xrw(float v,float W){v=max(v,0.);if(W<1.001||v<=.6)return v;float k=.6,x=min((v-k)/(W-k),1.),m=min((W-k)/(1.-k),3.),e=1./m,x2=x*x,x3=x2*x;return k+(1.-k)*((x3-2.*x2+x)*m+(3.*x2-2.*x3)+(x3-x2)*e);}
float xr(float v){return xrw(v,max(glow,1.));}
vec3 xrc(vec3 c,float W){float m=max(max(c.r,c.g),c.b);return m>.6?c*(xrw(m,max(W,1.))/m):c;}
vec3 ramp(float v){v=xr(v);if(fcol>.5)return fullc(v);v=clamp(v,0.,1.);return v<p1?mix(c0,c1,v/p1):v<p2?mix(c1,c2,(v-p1)/(p2-p1)):mix(c2,c3,(v-p2)/(1.-p2));}
uniform sampler2D vid, vid2; uniform float vmix, vasp, vtint;
vec2 vcov(vec2 p){float a=r.x/r.y;vec2 q=vasp>a?vec2(p.x/vasp,p.y):vec2(p.x/a,p.y*a/vasp);return q*.5+.5;}
vec3 vrgb(vec2 q){q=clamp(q,0.,1.);return mix(texture2D(vid2,q).rgb,texture2D(vid,q).rgb,vmix);}
float rbox(vec2 p,vec2 b,float rr){vec2 q=abs(p)-b+rr;return length(max(q,0.))+min(max(q.x,q.y),0.)-rr;}
uniform float ocOn, ocH0, ocS0, ocL0, ocH1, ocS1, ocL1, ocH2, ocS2, ocL2, ocH3, ocS3, ocL3, ocH4, ocS4, ocL4, ocH5, ocS5, ocL5, ocN, ocC0, ocWl0, ocWr0, ocC1, ocWl1, ocWr1, ocC2, ocWl2, ocWr2, ocC3, ocWl3, ocWr3, ocC4, ocWl4, ocWr4, ocC5, ocWl5, ocWr5, ocK0, ocM0, ocK1, ocM1, ocK2, ocM2, ocK3, ocM3, ocK4, ocM4, ocK5, ocM5, el1, el2, el3, el4, el5, lx4, lx5, fx4, fx5, dyRate, dyTurb, dySwirl, dyWave, dyWaveF, dyPulse, dySway, dyDrift, dyStretch, dyLiquid, dyRipple, dyBreathe, dyFlick, dyBeat, dyPunch, dySweep, dyHue, dyHueW, dySplit, dyEcho, dfRate, dfWobble, dfDrift, dfZoom, dfSway, dfAmt, dfPulse, dfMotion, jmpN, jmpD, jcN, jcD;
float PH(){return TH/6.28318;}
vec3 flTw(vec3 c){vec3 q=max(c,0.)+c3*.004+1e-4;float m=max(max(q.r,q.g),q.b);return mix(q/m,vec3(1.),.55);}float flLum(vec3 c){return clamp(dot(c,vec3(.299,.587,.114)),0.,1.);}float flGlide(vec2 p){float u=p.x*r.y/r.x*.85+p.y*.3;float x=mix(-1.7,1.7,fract(PH()+.19));float d=u-x;return exp(-d*d*9.);}vec3 flSat(vec3 c,float k){float L=dot(c,vec3(.299,.587,.114));return max(mix(vec3(L),c,k),0.);}vec3 flLitP(vec3 c,vec3 n,float edge,float amt,float pw,float sk){float a=2.35+6.28318*(PH()-.207);vec3 Ld=normalize(vec3(cos(a),sin(a),1.05));float L=flLum(c);vec3 tw=flTw(c);float df=max(dot(n,Ld),0.);float sp=pow(max(dot(reflect(vec3(0.,0.,-1.),n),Ld),0.),pw)*sk;float fr=pow(1.-clamp(n.z,0.,1.),2.2);return c*mix(1.,.6+.6*df,edge)+tw*(sp*(.05+1.6*L)+fr*(.03+.7*L))*amt;}vec3 flLit(vec3 c,vec3 n,float edge,float amt){return flLitP(c,n,edge,amt,30.,1.);}vec3 flSlabP(vec3 c,vec2 g,vec2 hb,float bw,float rr,float aa,float amt,float pw,float sk,float lk){float d=rbox(g,hb,rr);float e=.002;vec2 gr=vec2(rbox(g+vec2(e,0.),hb,rr)-rbox(g-vec2(e,0.),hb,rr),rbox(g+vec2(0.,e),hb,rr)-rbox(g-vec2(0.,e),hb,rr));gr/=max(length(gr),1e-5);float t=clamp(-d/bw,0.,1.);float sl=1.-t;vec3 n=normalize(vec3(gr*sl*1.7,1.));vec3 o=flLitP(flSat(c,1.25)*(1.+.18*t),n,sl,amt,pw,sk);o+=flTw(c)*exp(d/(aa*1.2/lk))*(.04+.75*flLum(c))*amt*.6*lk;float m=smoothstep(aa,-aa,d);return mix(c*.035*exp(-max(d,0.)/(bw*.6+1e-4)),o,m);}vec3 flSlab(vec3 c,vec2 g,vec2 hb,float bw,float rr,float aa,float amt){return flSlabP(c,g,hb,bw,rr,aa,amt,30.,1.,1.);}vec3 flRod(vec3 c,float f,vec2 ax,float aa,float amt){float x=clamp(f*2.,-1.,1.);vec3 n=normalize(vec3(ax*x*1.15,sqrt(max(1.-x*x*.92,0.))+.04));vec3 o=flLit(flSat(c,1.18),n,x*x,amt);o+=flTw(c)*exp(-(.5-abs(f))/(aa*.9))*(.03+.6*flLum(c))*amt*.5;return o*mix(.3,1.,smoothstep(.5,.5-aa,abs(f)));}
float DTH;
vec2 fogMix(vec2 a,vec2 b,float wa,float wb){return (a*wa+b*wb)/sqrt(wa*wa+wb*wb);}
vec2 dyTurbD(vec2 p,vec2 o){vec2 q=p*1.7;vec2 e=vec2(.05,0.);vec2 d=vec2(0.);for(int i=0;i<2;i++){vec2 tq=q+o*(1.+float(i));float a=sn(tq+e.yx),b=sn(tq-e.yx),cc=sn(tq+e),dd=sn(tq-e);d+=vec2(a-b,dd-cc)/.1*.09/(1.+float(i));q=q*2.1+3.7;}return d;}
vec2 dyLiqD(vec2 p,vec2 o){vec2 q=vec2(fbm(p*1.15+o),fbm(p*1.15+vec2(5.2,1.3)-o));vec2 w=vec2(fbm(p*1.15+q*2.+vec2(1.7,9.2)+o.yx*.5),fbm(p*1.15+q*2.+vec2(8.3,2.8)-o.yx*.5));return w-.5;}
vec2 dyn(vec2 p){
if(jcN>.5){float jk=floor(jcN+.5);float jn=max(floor(cyc*jk+.5),1.);float ji=mod(floor(DTH*cyc/6.28318*jk+1e-4),jn);vec4 jr=fract(sin(vec4(ji*12.9898+seed*78.233,ji*39.346+seed*11.135,ji*73.156+seed*52.235,ji*93.989+seed*27.719))*43758.5453);vec2 jo=fract(sin(vec2(ji*17.23+seed*3.1,ji*61.7+seed*9.4))*43758.5453);if(jcD>.3&&jr.w>.5)p.x=-p.x;float ja=(jr.y-.5)*1.3*jcD;p=mat2(cos(ja),-sin(ja),sin(ja),cos(ja))*p;p*=mix(1.,.6+.95*jr.z,jcD);p+=(jo-.5)*vec2(1.5*r.x/r.y,1.1)*jcD;}   // jump cuts (Motion tab): the look cuts to a new position, size, angle and mirror; looks only, finishes stay put
float R=dyRate*DTH;vec2 c1=vec2(cos(R)*.85+cos(2.*R+1.1)*.15,sin(R)*.85+sin(2.*R+1.1)*.15);float l;
float ff=fract(R/6.28318),ff2=fract(ff+.5);vec2 fdir=vec2(cos(seed*1.7+.9),sin(seed*1.7+.9));vec2 ffo=fdir*ff,ffo2=fdir*ff2;float fwa=sin(3.14159*ff),fwb=sin(3.14159*ff2);fwa*=fwa;fwb*=fwb;
float cm=.5-.5*cos(DTH);vec2 cd=vec2(cos(seed*2.4+.6),sin(seed*2.4+.6));
if(dyDrift>.001)p+=cd*cm*dyDrift*.35;
if(dyPulse>.001)p*=1.-cm*dyPulse*.24;
if(dyStretch>.001)p*=vec2(1.+cm*dyStretch*.32,1.-cm*dyStretch*.32);
if(dySway>.001){l=cm*dySway*.65;p=mat2(cos(l),-sin(l),sin(l),cos(l))*p;}
if(dySwirl>.001){float d=length(p);l=dySwirl*2.4*sin(R+d*2.2)*exp(-d*.45);p=mat2(cos(l),-sin(l),sin(l),cos(l))*p;}
if(dyWave>.001){p.x+=sin(p.y*dyWaveF*2.5+R)*dyWave*.26;p.y+=sin(p.x*dyWaveF*1.9-R)*dyWave*.16;}
if(dyRipple>.001){float d=length(p)+1e-4;p+=p/d*sin(d*11.-R*2.)*dyRipple*.07;}
if(dyTurb>.001){p+=fogMix(dyTurbD(p,ffo*1.5),dyTurbD(p,ffo2*1.5+vec2(17.3,4.1)),fwa,fwb)*dyTurb;}
if(dyLiquid>.001){p+=fogMix(dyLiqD(p,ffo*1.1),dyLiqD(p,ffo2*1.1+vec2(9.7,21.4)),fwa,fwb)*dyLiquid*1.5;}
return p;
}
vec2 finDyn(vec2 p){
float R=dfRate*th;vec2 c1=vec2(cos(R)*.85+cos(2.*R+1.1)*.15,sin(R)*.85+sin(2.*R+1.1)*.15);float l;
float cm=.5-.5*cos(th);vec2 cd=vec2(cos(seed*2.4+2.2),sin(seed*2.4+2.2));
if(dfDrift>.001)p+=cd*cm*dfDrift*.4;
if(dfZoom>.001)p*=1.-cm*dfZoom*.24;
if(dfSway>.001){l=cm*dfSway*.6;p=mat2(cos(l),-sin(l),sin(l),cos(l))*p;}
if(dfWobble>.001){vec2 tq=p*1.3+c1*.7;p+=(vec2(sn(tq+seed),sn(tq.yx+seed+4.))-.5)*dfWobble*.65;}
return p;
}
vec3 hueR(vec3 c,float a){float cs=cos(a),sn0=sin(a);vec3 k=vec3(.57735);return c*cs+cross(k,c)*sn0+k*dot(k,c)*(1.-cs);}
uniform sampler2D pb, pe, pg; uniform float pasp; uniform vec2 pext; uniform float px1, px2, px3, px4, px5, px6, px7, px8, px9, px10, px11;
vec2 pmap(vec2 p){float a=r.x/r.y;float s=mix(min(1.,a/pasp),max(1.,a/pasp),lx1)*scale;p-=vec2(shift*a,shiftY)*2.;p-=vec2(cos((th*cyc)),sin((th*cyc)*2.)*.5)*lx2*flow*.12;return (p/vec2(s*pasp,s))*.5+.5;}
float pin(vec2 q){vec2 e=abs(q-.5)*2.;float m=max(e.x,e.y);return 1.-smoothstep(1.-px5-.002,1.,m);}
float pfl(float x,float N){float i=floor(x),f=fract(x);f=f*f*(3.-2.*f);return mix(h(vec2(mod(i,N),seed*3.1)),h(vec2(mod(i+1.,N),seed*3.1)),f);}
float pflick(){float u=(th*cyc)/6.2831853;float sl=pfl(u*10.,10.),fa=pfl(u*120.,120.);float g=smoothstep(.78,.9,pfl(u*48.,48.))*(.4+.6*pfl(u*200.,200.));return max(.03,1.+((sl-.5)*.5+(fa-.5)*.45)*lx5-g*lx5*1.3);}
vec3 pcol(vec2 p){vec2 q=pmap(p);vec3 b0=texture2D(pb,clamp(q,0.,1.),3.).rgb;float dk=1.-smoothstep(.12,.45,dot(b0,vec3(.299,.587,.114)));
 if(px2>.001){vec2 sf=vec2(cos((th*cyc)),sin((th*cyc)))*.35*flow;vec2 o=(vec2(n(q*5.+sf+seed),n(q*5.+sf+seed+7.3))-.5)*px2*.035*dk;q+=o;}
 vec2 qe=(q-.5)/pext+.5;float ins=pin(q);vec3 base=texture2D(pb,clamp(q,0.,1.)).rgb,ext=texture2D(pe,clamp(qe,0.,1.)).rgb;
 if(abs(px4)>.001){vec3 bl=texture2D(pb,clamp(q,0.,1.),2.5).rgb;base+=(base-bl)*px4*1.5;}
 vec3 c=mix(ext,base,ins);vec2 ee=abs(qe-.5)*2.;float far=smoothstep(.8,1.05,max(ee.x,ee.y));c*=1.-far*.85;c*=1.-(1.-ins)*px7*.5;
 if(px3>.001){vec2 g=gl_FragCoord.xy*(1080./r.y);float w=(sin(g.x*2.1)*sin(g.y*2.1))*.5+.5;float f=n(g*.9+seed);c*=1.+((w-.5)*.22+(f-.5)*.3)*px3;}
 float plm=dot(c,vec3(.299,.587,.114));c*=1.+(pflick()-1.)*smoothstep(.3,.8,plm)*.7;
 return c;}
vec3 plight(vec2 p){vec2 qe=(pmap(p)-.5)/pext+.5;vec3 g=texture2D(pg,clamp(qe,0.,1.),px1*5.+max(px1-.35,0.)*8.).rgb;vec3 t=mix(vec3(1.),vec3(1.,.72,.42),lx4);
 float fl=pflick();return g*t*lx3*1.6*fl;}
vec3 ptreat(vec3 c,vec2 p,vec2 p0){float a=r.x/r.y;
 if(px8>.001){vec2 qe=(pmap(p)-.5)/pext+.5;vec3 bl=texture2D(pe,clamp(qe,0.,1.),3.5).rgb;c+=(max(bl-.35,0.)*1.8+max(bl-.12,0.)*1.6*max(px8-.35,0.)/.65)*px8;}
 if(px9>.001){vec2 lk=vec2(-.75*a+cos((th*cyc))*.12*flow,.55+sin((th*cyc))*.08*flow);float L=exp(-length((p0-lk)*vec2(.55,1.))*1.25)*(.8+.2*sin((th*cyc)+.7));vec3 lc=mix(vec3(1.,.6,.3),c3,px6);c+=lc*L*px9*.55;}
 if(px10>.001){float d=0.;for(int i=0;i<2;i++){float fi=float(i);float cs=5.+fi*4.;vec2 q=p0*cs+vec2(sin((th*cyc)+fi)*.15,-((th*cyc)/6.28318)*(1.+fi)*.9)+fi*3.1;vec2 id=floor(q),f=fract(q)-.5;float r0=h(id+seed+fi);
  vec2 o=(vec2(h(id+seed+1.3),h(id+seed+2.7))-.5)*.8;o+=vec2(sin((th*cyc)*2.+r0*6.28),cos((th*cyc)*2.+r0*4.))*.08;float dd=length(f-o);float w=.03+.04*h(id+seed+5.1);
  d+=exp(-dd*dd/(w*w))*step(.72,r0)*(.45+.55*sin((th*cyc)*3.+r0*6.28)*.5+.5)*(1.-fi*.3);}c+=vec3(1.,.95,.85)*d*px10*.6;}
 if(px11>.001){float lm=dot(c,vec3(.299,.587,.114));vec3 g=c*mix(vec3(.82,.93,1.16),vec3(1.12,1.03,.9),smoothstep(.12,.65,lm));g=mix(g,g*g*(3.-2.*g),.35);c=mix(c,g,px11);}
 return c;}
float pfield(vec2 p){vec2 q=pmap(p);vec2 qe=(q-.5)/pext+.5;float ins=pin(q);vec3 c=mix(texture2D(pe,clamp(qe,0.,1.),1.).rgb,texture2D(pb,clamp(q,0.,1.),1.).rgb,ins);return dot(c+plight(p)*.5,vec3(.299,.587,.114));}
float RFIT(){return (look==49||look==51||look==204||look==205||look==206||look==208||look==209||look==219||look==224||look==225||look==227||look==230||look==235||look==238||look==239||look==240||look==242||look==243||look==245||look==248||look==249||look==250||look==251||look==252||look==253||look==254||look==285||look==286||look==287||look==288||look==289||look==290||look==291||look==292||look==293||look==294||look==295||look==296||look==297||look==298||look==299||look==300||look==301||look==302||look==303||look==304||look==305||look==306||look==307||look==308||look==309||look==310||look==311)?1.:min(1.,r.x/r.y);}
float LTH;float fieldL(vec2 p){ p=dyn(p); float FL=pow(flow,1.8);
 vec2 o=C(1.)*FL*.9*amp, o2=C(2.)*FL*.45*amp; p-=vec2(shift*r.x/r.y,shiftY)*2.; p=p/(scale*RFIT()); vec2 S=vec2(seed,seed*.7); float PXL=2./r.y/(scale*RFIT()); float PXK=540.*PXL;
 if(look==204)return dot(vrgb(vcov(p)),vec3(.299,.587,.114));
 if(look==0){p+=S;o*=.28;o2=vec2(cos(TH+1.7),sin(TH+1.7))*FL*.11*amp;vec2 q=vec2(fbm(p*1.3+o),fbm(p*1.3+vec2(5.2,1.3)-o));vec2 w=vec2(fbm(p*1.5+2.4*warp*q+vec2(1.7,9.2)+o2),fbm(p*1.5+2.4*warp*q+vec2(8.3,2.8)-o2));
   float f=fbm(p*1.1+2.8*warp*w);return smoothstep(.32,.95,f)*.85+pow(1.-abs(sin(f*5.+w.x*2.2)),6.)*.5*smoothstep(.4,.8,f);}
 if(look==1){float a=0.;for(int i=0;i<6;i++){float fi=float(i);if(fi>=auCount)break;vec2 c=vec2(sin(fi*2.1+seed)*.8,cos(fi*1.7+seed)*.4)*auSpread+vec2(cos(TH*(1.+mod(fi,2.))+fi),sin(TH*(1.+mod(fi,2.))+fi*1.3))*vec2(.45,.3)*FL*amp;
   a+=exp(-dot(p-c,p-c)/((.12+.05*fi)*auSoft))*(.55+.12*fi);}return 1.-exp(-1.1*a*(1.+.3*warp*fbm(p*2.+S+o)));}
 if(look==2){p+=S;vec2 P=p*.62*flDetail;vec2 a1=C(1.)*.25*FL*amp*flDrift,a2=vec2(cos(TH+2.1),sin(TH+2.1))*.25*FL*amp*flDrift;
  float qx=fs(P+a1,3),qy=fs(P+vec2(1.73,.43)+a2,3);float v=fs(P+1.6*warp*vec2(qx,qy),4);return smoothstep(.61-.31/flContrast,.61+.31/flContrast,v)*.74;}
 if(look==3){vec2 q=p;   /* rings: no warp, clean circles */float d=length(q);return pow(.5+.5*sin(d*rgCount-TH*3.),rgSharp)*exp(-d*rgFall)*1.3;}
 if(look==5){float R=haSize;vec2 q=mat2(cos(haTilt),sin(haTilt),-sin(haTilt),cos(haTilt))*p;float d=length(p);
  float inside=smoothstep(R*(1.+haSoft*.25),R*(1.-haSoft*.25),d);float sh=sqrt(max(0.,1.-d*d/(R*R)));
  float st=pow(.5+.5*sin(q.y/R*haBands*3.14159+TH*2.+warp*.8*sin(q.x/R*3.+TH)),2.5);
  return inside*(.2+.8*st)*(.35+.65*sh)+exp(-max(d-R,0.)*3.5/(.4+haSoft))*.25;}
 if(look==6){float pl=.5-.5*cos(TH*4.);pl=pl*pl*(3.-2.*pl);float br=.85+.15*cos(TH);
  float ex=p.x/crW;float v=exp(-ex*ex)*smoothstep(-.95,-.7,p.y)*smoothstep(1.05,.75,p.y);
  float ey=(p.y-crBar)/(crW*.85),ea=p.x/crArm;ea*=ea;float hz=exp(-ey*ey)*exp(-ea*ea);
  float dy=p.y-crBar;float gs=.35*crGlow*(1.+crFlick*.9*pl);float g=exp(-(p.x*p.x+dy*dy)/gs)*.35*crGlow*(1.+crFlick*1.3*pl);return max(v,hz)*br+g;}
 if(look==7){float num=0.,den=0.;for(int i=0;i<8;i++){if(float(i)>=meshN)break;float fi=float(i);
  vec2 c=vec2(sin(fi*2.3+seed)*1.3,cos(fi*1.9+seed*1.3)*.75)+vec2(cos(TH+fi*1.7),sin(TH+fi*2.2))*.35*FL*amp;
  float d2=dot(p-c,p-c);float w=1./(d2*d2*4.+meshSoft*.05+.001);num+=w*fract(fi*.618+.15);den+=w;}
  return num/den+warp*.08*(fbm(p*2.+S+o)-.5);}
 if(look==8){float Yd=-p.y,rows=floor(pwDens*2.25),dx=7./(pwDens*4.),r=max(pwDot*.0045,.7*PXL),acc=0.;
  for(int j=0;j<200;j++){float fj=float(j);if(fj>=rows)break;float z=1.+8.*fj/(rows-1.),x0=p.x*z/1.6;
   for(int k=-1;k<=1;k++){float xc=(floor(x0/dx+.5)+float(k))*dx;if(abs(xc)>3.5)continue;
    float y=pwAmp*(.35*sin(xc*1.1*pwFreq+TH)*cos(z*.8*pwFreq-TH)+.15*sin((xc*2.3-z)*pwFreq+2.*TH));
    vec2 d=vec2(p.x-xc/z*1.6,Yd-((y+.8)/z*1.6-.05));float d2=dot(d,d);acc+=exp(-z/5.)*(exp(-d2/(r*r))+.12*exp(-d2/(r*r*16.)));}}
  return 1.-exp(-acc*.38);}
 if(look==9){float R=dgSize;float d=length(p);vec2 q=p/R;float qd=length(q);float z=sqrt(max(0.,1.-qd*qd));float t=dgTilt;vec3 nn=vec3(q.x,q.y*cos(t)-z*sin(t),q.y*sin(t)+z*cos(t));
  float lon=atan(nn.x,nn.z)+TH;float lat=asin(clamp(nn.y,-1.,1.));vec2 f=fract(vec2(lon/6.28318*dgDens*2.,lat/3.14159*dgDens))-.5;f.x*=cos(lat);
  float rr=dgDot*.3;float aa=clamp(PXL/R*dgDens/3.14159/max(z,.08)*1.2,.02,.6);float dots=smoothstep(rr+aa,rr-aa,length(f))*smoothstep(rr*1.4,rr*.5,aa)*smoothstep(1.,.985,qd);
  return dots*(.25+.75*z)*smoothstep(.95,.62,abs(nn.y))+exp(-abs(d-R)*20.)*.15+exp(-max(d-R,0.)*6.)*.12*smoothstep(R*.97,R,d);}
 if(look==10){vec2 c=vec2(0.,lx3)+C(1.)*.03*FL*amp;float br=.85+.15*cos(TH)+.05*sin(TH*3.);float d=length((p-c)*vec2(1.,.8));float hz=fbm(p*1.6+S+o*.5);
  return (exp(-d*d/(lx1*lx1*.5))*br*.95+exp(-d/(lx1*1.6))*.35)*(1.-lx2*.45+lx2*.7*hz);}
 if(look==11){float y=p.y-lx3;float band=exp(-y*y/(lx1*lx1))*(.75+.25*cos(TH));float hz=fs(vec2(p.x*.6,y*3.)+S+o*.4,3);
  return (band*.9+exp(-abs(y)*2.)*.35)*(1.-lx2*.5+lx2*.9*hz)*(y<0.?.55+.45*exp(y*4.):1.);}
 if(look==12){float a=lx3*.0174533;vec2 d=vec2(cos(a),sin(a));float v=0.;for(int i=0;i<3;i++){float fi=float(i);float dir=mod(fi,2.)*2.-1.;
  float w=dot(p,vec2(-d.y,d.x))*lx1*(1.+fi*.6)+fbm(p*.8+S+fi*3.1+o*(.6+fi*.3))*warp*4.+TH*dir;v+=pow(.5+.5*sin(w),1.+(1.-lx2)*6.)*(.45-fi*.1);}
  return v*exp(-length(p)*.35)*1.2;}
 if(look==13){float acc=0.,t=TH/6.28318;for(int L=0;L<2;L++){float fl=float(L);float k=lx1*(1.+fl*.7);vec2 q=p*k+vec2(fl*7.,0.);q.y-=t*(2.+fl);
  vec2 cl=floor(q),f=fract(q)-.5;vec2 jp=(vec2(h(cl+fl),h(cl+fl+3.3))-.5)*.7;float d=length(f-jp);
  acc+=exp(-d*d/(.004*lx2*lx2*(.5+h(cl+5.))))*step(.55,h(cl+1.7))*(.6+.4*sin(TH*3.+h(cl)*6.28))*(1.-fl*.4);}
  float beam=exp(-p.x*p.x*2.5)*smoothstep(-1.4,.8,.2-p.y);return acc*(1.-lx3*.5+lx3*beam)+beam*lx3*.4*(.8+.2*fbm(p*2.+S+o));}
 if(look==14){float a=lx3*.0174533;mat2 R=mat2(cos(a),-sin(a),sin(a),cos(a));vec2 q=R*p*vec2(1.,1.15)+C(1.)*.06*FL*amp;q.x+=q.y*.35;float e=.04+lx2*.3;
  float m=smoothstep(.95+e,.95-e,abs(q.x))*smoothstep(.7+e,.7-e,abs(q.y));vec2 g=fract((q+vec2(.95,.7))*lx1/vec2(1.9,1.4));
  float mul=smoothstep(0.,.04+lx2*.08,min(min(g.x,1.-g.x),min(g.y,1.-g.y)));return m*(.35+.65*mul)*(.75+.35*fbm(p*2.+S+o))+exp(-length(p)*1.2)*.12;}
 if(look==15){float d=length(p)/lx3,v=0.;for(int i=0;i<6;i++){if(float(i)>=lx1)break;float ph=fract(TH/6.28318+float(i)/lx1);float w=.05+lx2*.35;
  float e=(d-ph*1.8)/w;v+=exp(-e*e)*(1.-ph)*sin(ph*3.14159)*1.4;}return v*.8+exp(-d*1.5)*.35*(.8+.2*cos(TH));}
 if(look==16){vec2 q=p*lx1+S;float w1=fbm(q+o*.6),w2=fbm(q*1.7+vec2(w1*2.,0.)+o2);float f=fbm(q+warp*2.*vec2(w1,w2)+vec2(0.,-lx3*sin(TH)*.4));
  float rid=1.-abs(f*2.-1.);return pow(rid,6.-lx2*4.)*(.6+.4*w2)*exp(-length(p)*.3)*1.1;}
 if(look==17){float v=0.;for(int i=0;i<16;i++){if(float(i)>=lx1)break;float fi=float(i);
  vec2 c=vec2(h(vec2(fi,1.)+seed)*3.6-1.8,h(vec2(fi,2.)+seed)*2.-1.)+vec2(cos(TH+fi*1.9),sin(TH+fi*2.7))*.12*FL*amp;float z=.4+.6*h(vec2(fi,3.)+seed);
  float R=lx2*.18*z,d=length(p-c),e=R*(.15+lx3*.9);v+=smoothstep(R+e,R-e,d)*(.35+.65*z)*(.8+.2*cos(TH+fi*2.))*(.55+.45*smoothstep(R,0.,d));}return v*.85+.06;}
 if(look==18){float y=p.y-lx3;float src=exp(-p.x*p.x*1.2);float wv=sin(y*lx1*14.+fbm(vec2(p.x*2.,y*6.)+S+o)*6.+TH*2.);
  float lines=pow(.5+.5*wv,2.+(1.-lx2)*10.);return src*(lines*step(y,0.)*exp(y*1.6)*1.2+exp(-max(y,0.)*3.)*.4*step(0.,y))+exp(-y*y*30.)*src*.5;}
 if(look==19){float x=p.x+p.y*tan(lx3*.0174533);float col=exp(-x*x/(lx1*lx1))*(.75+.25*smoothstep(-1.2,1.,p.y));float hz=fbm(vec2(x*3.,p.y*1.5)+S+o*.5);
  return col*(.6+.4*hz)*(.85+.15*cos(TH))+exp(-x*x*1.5)*.12;}
 if(look==20){vec2 q=p-vec2(0.,lx3);q.x+=(fbm(vec2(q.y*2.5,1.)+S+C(1.)*.4)-.5)*.18*lx2*smoothstep(-.1,.6,q.y);
  float fl=exp(-pow(q.x/(lx1*.22),2.)-pow(max(q.y,0.)/(lx1*.9),2.)-pow(min(q.y,0.)/(lx1*.35),2.));float bl=exp(-length(q*vec2(1.,.8))/(lx1*1.1));
  float fk=.9+.06*sin(TH*7.)*lx2+.04*sin(TH*13.+1.)*lx2;float hz=fbm(p*1.4+S+vec2(0.,sin(TH)*.3)+o*.4);return fl*fk*1.1+bl*.45*fk+hz*bl*.3;}
 if(look==21){float a=lx3*.0174533;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*p;float w1=fs(q*vec2(.6,1.)*.8+S+o*.5,3),w2=fs(q*1.3+vec2(4.,1.)+S-o2*.6,3);
  float u=q.y*lx1*1.6+w1*6.*warp+(w2-.5)*1.5;float sh=pow(1.-abs(sin(u*.5+w2*2.)),10.)*lx2;return ((.5+.5*sin(u))*.45+sh*.7)*(.5+.6*fs(q*.5+S*2.+o2,3))*exp(-length(p)*.25);}
 if(look==22){vec2 q=p*lx1+S;float h0=fs(q+o*.6,4),hx=fs(q+vec2(.02,0.)+o*.6,4),hy=fs(q+vec2(0.,.02)+o*.6,4);vec2 nn=vec2(h0-hx,h0-hy)*50.;
  float rf=smoothstep(.2,.8,.5+.5*sin(nn.y*lx3*.3+nn.x*.8+h0*lx3));return rf*rf*.5*(.35+.65*h0)+pow(max(0.,1.-length(nn-vec2(.4,.6))*.7),8.)*lx2*.85;}
 if(look==23){float y=p.y-lx3-sin(p.x*1.3+TH)*.25*lx2-sin(p.x*.6-TH+1.)*.15;float t=y/lx1;float tw=.5+.5*sin(p.x*2.*lx2+TH*2.);
  float mt=pow(.5+.5*sin(t*6.+tw*4.+p.x*1.5),3.);return smoothstep(1.,.8,abs(t))*(.15+mt*.85)+exp(-pow((abs(t)-.95)*12.,2.))*.6+exp(-abs(y)*3.)*.08;}
 if(look==24){float st=0.;for(int L=0;L<2;L++){float fl=float(L);float k=18.+fl*16.;vec2 q=(p+o*lx3*(.3+fl*.3))*k;vec2 cl=floor(q),f=fract(q)-.5;
   vec2 dd=f-(vec2(h(cl+fl),h(cl+fl+3.1))-.5)*.7;st+=exp(-dot(dd,dd)*240.)*step(.95-lx1*.25,h(cl+fl*2.3))*(.5+.5*sin(TH*3.+h(cl)*6.28));}
  float nb=fbm(p*.9+S+o2*.3);return st*1.2+nb*nb*.6*lx2;}
 if(look==25){vec2 q=p*lx1;float r=length(q);vec2 w=vec2(fbm(q+S+o),fbm(q+S+vec2(3.,1.)-o));float f=fbm(q*1.5+w*lx3*1.5+vec2(r*.5));return f*f*1.2*exp(-r*.5)+exp(-r*r*3.)*lx2*.6;}
 if(look==26){vec2 q=p-vec2(0.,lx3);float a=atan(q.x,max(q.y,.001)),d=length(q);float rr=pow(.5+.5*sin(a*lx1+fbm(vec2(a*3.,0.)+S+o*.4)*2.),1.+(1.-lx2)*4.);
  return rr*exp(-d*.6)*.9*step(0.,q.y)+exp(-abs(q.y)*8.)*.5+exp(-d*1.5)*.4;}
 if(look==27){float tp=smoothstep(-1.2,1.,p.y);float cf=fbm(p*vec2(3.,1.5)+S+o*.8);float ca=pow(1.-abs(sin(cf*9.)),6.)*lx2*tp;
  float ry=pow(.5+.5*sin(p.x*4.+fbm(vec2(p.x*2.,0.)+S+o2)*3.),4.)*lx3*tp*smoothstep(-1.,.8,p.y);return tp*(.25+.3*(1.-lx1))+ca*.5+ry*.35;}
 if(look==28){float v=0.;for(int i=0;i<5;i++){float fi=float(i);if(fi>=lx1)break;vec2 c=vec2(h(vec2(fi,1.)+seed)*2.4-1.2,h(vec2(fi,2.)+seed)*1.4-.7);
   float ph=fract(TH/6.28318+h(vec2(fi,7.)));float e=(length(p-c)-ph*1.6)/(.04+lx2*.12);v+=exp(-e*e)*(1.-ph);}return v*.9+fbm(p+S+o)*.15*(1.-lx3)+.04;}
 if(look==29){float a=lx3*.0174533;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*p;float v=0.;for(int i=0;i<3;i++){float fi=float(i);
   v+=pow(.5+.5*sin(q.y*lx1*(1.+fi*.5)+sin(q.x*(.7+fi*.3)+TH*(1.+fi))*1.2+fi),1.+(1.-lx2)*5.)*(.5-fi*.12);}return v*exp(-length(p)*.3)*1.1;}
 if(look==30){vec2 c=vec2(0.,lx3);float d=length(p-c)-lx1;return exp(-d*d/(lx2*lx2))*(.85+.15*cos(TH+atan(p.x,p.y-lx3)*2.))+exp(-abs(d)*3.)*.2;}
 if(look==31){float v=0.;for(int i=0;i<4;i++){float fi=float(i);if(fi>=lx3)break;for(int j=0;j<8;j++){float fj=float(j);
   float an=TH+fi*6.28318/lx3-fj*.09*lx2;vec2 ps=vec2(cos(an),sin(an)*.55)*lx1;float dd=dot(p-ps,p-ps);v+=exp(-dd*(90.+fj*20.))*(1.-fj/8.)*(fj<.5?1.:.45);}}return v+exp(-length(p)*1.5)*.1;}
 if(look==32){float x=p.x*lx1*.35;float id=floor(x+.5),f=x-id;float br=exp(-f*f/(.02+lx2*.12));return br*(.6+.4*sin(TH*2.+id*1.7)*lx3)*(smoothstep(-1.2,.2,p.y)*.6+.4)*exp(-abs(p.y)*.4);}
 if(look==33){float v=0.;for(int i=0;i<5;i++){float fi=float(i);if(fi>=lx1)break;float x0=(fi-(lx1-1.)*.5)*.9;float an=sin(TH+fi*1.3)*.35*lx2*FL;
   vec2 q=p-vec2(x0,1.1);float ax=q.x*cos(an)-q.y*sin(an),ay=-(q.x*sin(an)+q.y*cos(an));float z=ax/(max(ay,.01)*lx3+.02);v+=exp(-z*z)*step(0.,ay)*exp(-ay*.35)*.55;}
  return v*(.85+.15*fbm(p*2.+S+o))+.03;}
 if(look==34){float y=p.y-lx1;float bank=smoothstep(.4+lx2*.6,-.2,y);vec2 L=vec2(0.,lx1+.3);vec2 tl=normalize(L-p+vec2(0.,1e-3));float fgS=0.,rmS=0.,wS=0.;for(int k=0;k<2;k++){float fk=fract(TH/6.28318+float(k)*.5);float wk=1.-abs(2.*fk-1.);float tt=(fk-.5)*6.28318;vec2 sk=S+float(k)*vec2(5.3,2.1);vec2 d1=vec2(1.,.1)*tt*.75*FL*amp,d2=vec2(1.,-.04)*tt*.5*FL*amp;vec2 w=vec2(fbm(vec2(p.x*.5,y*1.2)+sk*1.3+d1*.25),fbm(vec2(p.x*.5,y*1.2)+sk*2.1+d1*.18))-.5;vec2 q0=vec2(p.x*1.2,y*3.)+sk+d1*.6+w*.9;float f1=fbm(q0);float f2=fbm(vec2(p.x*2.2,y*5.)+sk*3.+d2*.35-w*.5+vec2(0.,d1.y*.2));float f1b=fbm(q0+tl*vec2(1.2,3.)*.08);fgS+=(f1*.65+f2*.35-.5)*wk;rmS+=clamp((f1-f1b)*3.,0.,1.)*wk;wS+=wk*wk;}float fg=clamp(.5+fgS/sqrt(max(wS,.25)),0.,1.)*bank;float rim=rmS*bank;float bk=exp(-length(p-L)*1.2)*lx3;return fg*.75+rim*lx3*.5*fg+bk*.8*(1.-fg*.5);}
 if(look==35){float a=atan(p.y,p.x);float d=length(p)-lx1*(1.+.035*sin(TH));float sw=.55+.45*pow(.5+.5*cos(a-TH),3.);float sh=.8+.4*fbm(vec2(cos(a),sin(a))*1.6+d*4.+S+o*.6);float br=.85+.15*sin(TH*2.);
  return (exp(-d*d/(lx2*lx2))*sw*sh*1.15+exp(-length(p)/lx1*1.5)*lx3*.5*br+exp(-abs(d)*4.)*.15*(.7+.3*sw))*br;}
 if(look==36){float d=length(p)-lx1;vec2 dir=p/max(length(p),1e-4);float dd=max(d,0.);float nz=fbm(dir*1.4+vec2(dd*1.6,0.)+S*.6+o*.5);float cr=exp(-dd*(4.4-lx2*2.6))*(.8+.2*nz)*.88;
  float bd=exp(-dot(p-vec2(cos(2.3),sin(2.3))*lx1,p-vec2(cos(2.3),sin(2.3))*lx1)*400.)*lx3*1.5;return cr*smoothstep(0.,.012*PXK,d)*.9+exp(-d*d/.0004)*.7+bd;}
 if(look==37){vec2 q=mat2(.7071,-.7071,.7071,.7071)*p*lx1;vec2 g=abs(fract(q)-.5);float ln=exp(-min(g.x,g.y)*min(g.x,g.y)/(.002+lx2*.01));
  return ln*(.6+.4*sin(TH+length(p)*2.)*lx3)*exp(-length(p)*.4)*(.7+.3*fbm(p+S+o));}
 if(look==38){float an=sin(TH)*lx1*1.5*FL;float t=dot(p,vec2(cos(an),sin(an)))*.4/lx3+.5;return clamp(mix(smoothstep(.2,.8,t),t,lx2),0.,1.)*.55;}
 if(look==39){vec2 c1=vec2(-lx1,0.)+C(1.)*.15,c2=vec2(lx1,0.)-C(1.)*.15;float s2=lx2*lx2;return exp(-dot(p-c1,p-c1)/s2)*(.5+.4*lx3)+exp(-dot(p-c2,p-c2)/s2)*(.9-.4*lx3);}
 if(look==40){float a=lx3*.0174533;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*p;float d=q.y-sin(TH)*1.1*min(FL,1.6);float vl=cos(TH);
  float tr=exp(-max(-d*sign(vl),0.)/(.1+lx2*.6))*step(0.,-d*sign(vl))*.35*lx2*smoothstep(0.,.3,abs(vl));return exp(-d*d/(lx1*lx1))+tr+exp(-abs(d)*2.)*.08;}
 if(look==41){float a=atan(p.y,p.x)+sin(TH)*.5*lx3,r=length(p);float pt=.5+.5*cos(a*lx1);float e=(r-lx2*(.4+.6*pt))/(.08+.1*pt);
  return exp(-e*e)*.9+exp(-r*2.)*.3+exp(-r/lx2*2.)*pt*.2;}
 if(look==42){float y=p.y-lx3;float g=exp(-max(y,0.)*1.5)*exp(min(y,0.)*2.5);
  float t=g*lx1+sin(p.x*1.1+TH)*.06*FL+(fbm(vec2(p.x*.6,y*2.)+S+o*.3)-.5)*.25;return (floor(t)+smoothstep(1.-max(lx2,.02),1.,fract(t)))/lx1*.9;}
 if(look==43){vec2 sc=vec2(0.,lx3);float v=exp(-length(p-sc)*1.1)*.9;for(int i=0;i<6;i++){float fi=float(i);if(fi>=lx1)break;
  float px=p.x+sin(TH)*.08*(fi+1.)*FL;float hy=lx3-.25-fi*.24+.12*sin(px*(1.1+fi*.4)+fi*2.1+seed)+.05*sin(px*2.7+fi);float cv=smoothstep(.012,-.012,p.y-hy);
  float tone=lx2*.45*(1.-fi/lx1)*exp(-length(p-sc)*.5);v=mix(v,tone,cv)+exp(-abs(p.y-hy)*40.)*.25*exp(-length(p-sc)*.8)*(1.-cv*.5);}return v;}
 if(look==44){float a=lx3*.0174533;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*p;float row=q.y*lx1*.5;float id=floor(row),f=fract(row)-.5;
  float m=1.+floor(h(vec2(id,seed))*3.);float ds=pow(.5+.5*sin(q.x*1.5/(.2+lx2)+TH*m+h(vec2(id,3.))*6.28),6.);
  return exp(-f*f*300.)*ds*(.3+.7*h(vec2(id,5.)))*exp(-length(p)*.35)*1.2+exp(-f*f*20.)*ds*.08;}
 if(look==45){vec2 q=vec2(p.x*.45,p.y*2.2)*lx1+S;float t=TH/6.28318;float t1=fract(t),t2=fract(t+.5);
  float f1=fbm(q-vec2(t1*2.,0.)+o2*.2),f2=fbm(q-vec2(t2*2.,0.)+vec2(3.1,1.7)+o2*.2);float w=abs(t1*2.-1.);float m=mix(f1,f2,w);
  float ca=pow(1.-abs(sin(m*7.)),10.)*lx2;return (.25+.5*smoothstep(.3,.8,m))*(.55+.45*lx3*smoothstep(-1.2,.6,-abs(p.y)*1.2+.2))+ca*.45;}
 if(look==46){float v=exp(-(p.y+1.1)*2.2)*lx3*.6;for(int L=0;L<2;L++){float fl=float(L);float k=lx1*(.5+fl*.4);
  vec2 q=p*k-vec2(0.,TH/6.28318*(2.+fl));vec2 ci=floor(q),f=fract(q)-.5;f.x+=sin(TH+h(ci)*6.28)*.18;vec2 jo=(vec2(h(ci+1.3),h(ci+7.1))-.5)*.5;
  float sz=(90.-lx2*60.)*(1.+fl);v+=exp(-dot(f-jo,f-jo)*sz)*step(h(ci+3.3),.35)*(.6+.4*sin(TH*3.+h(ci)*6.28))*smoothstep(1.3,-.9,p.y)*(1.-fl*.35);}return v;}
 if(look==47){vec2 q=p-vec2(0.,lx3);float d=length(q);float s2=fract(d*lx1*.35-TH/6.28318);
  float sw=pow(.5+.5*cos(atan(q.y,q.x)-TH),24.)*.35;return (pow(s2,8.)*.9+sw)*exp(-d*(.4+lx2*1.4))+exp(-d*d*30.)*.6+exp(-d*1.6)*.12;}
 if(look==48){float a=atan(p.y,p.x),d=length(p);float arm=.5+.5*sin(a*floor(lx1+.5)+log(d+.05)*lx2*4.-TH+(fbm(p*1.5+S+o)-.5)*warp*3.);
  return pow(arm,3.)*exp(-d*.7)*smoothstep(0.,.25,d)*.95+exp(-d*d/(.02+lx3*.12))*lx3*.9+exp(-d*1.4)*.12;}
 if(look==49){float a=lx3*.0174533;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*p+vec2(2.2,0.);float v=0.;
  for(int i=0;i<9;i++){float fi=float(i);if(fi>=lx1)break;float an=(fi-(lx1-1.)*.5)*lx2*.3+sin(TH+fi)*.015*FL;vec2 dr=vec2(cos(an),sin(an));
   float al=dot(q,dr),pd=dot(q,vec2(-dr.y,dr.x));float w=.01+.025*max(al,0.);v+=exp(-pd*pd/(w*w))*step(0.,al)*(.45+.55*fract(fi*.618+.3))*exp(-al*.22);}
  return v*.8+exp(-length(q)*2.)*.6;}
 if(look==50){vec2 L=vec2(0.,lx3);float cl=fbm(p*vec2(1.,1.6)*1.2+S+o*.4);float c2=fbm((p+normalize(L-p+.001)*.08)*vec2(1.,1.6)*1.2+S+o*.4);
  float th0=.68-lx1*.4;float sh=smoothstep(th0,th0+.06+lx2*.35,cl);float lit=clamp((cl-c2)*7.,0.,1.);
  return exp(-length(p-L)*1.1)*(1.-sh*.85)+sh*(.12+.65*lit)*exp(-length(p-L)*.45);}
 if(look==51){vec2 b=vec2(r.x/r.y,1.)/scale;float dd=min(b.x-abs(p.x),b.y-abs(p.y));float th1=lx1*(.5+lx2);
  float v=exp(-max(dd,0.)/th1)*mix(1.,.75+.35*fbm(p*2.+S+o),elFog)*(1.-lx3*.35+lx3*.35*cos(TH));return v*.95+exp(-max(dd,0.)/(th1*4.))*.15;}
 if(look==52){float v=exp(-length(p-vec2(0.,lx3+.35))*1.)*.55;for(int i=0;i<6;i++){float fi=float(i);if(fi>=lx1)break;
  float px=p.x+sin(TH)*.06*(fi+1.)*FL+fi*3.7+seed;float hy=lx3+.25-fi*.22+.42*(1.-abs(2.*n(vec2(px*1.1,fi*7.))-1.))+.14*(1.-abs(2.*n(vec2(px*3.,fi*7.+3.))-1.))+.035*(1.-abs(2.*n(vec2(px*9.,fi*5.))-1.))-.3;
  float dd=p.y-hy;float cv=smoothstep(.003,-.003,dd);float sh=.8+.2*sin(px*2.-TH+fi);
  float rim=(exp(-abs(dd)*(320.-lx2*180.))*.95+exp(-abs(dd)*14.)*.22*lx2)*sh*(1.-fi/lx1*.45);
  v=mix(v,.03+.06*(1.-fi/lx1),cv)+rim*step(-.002,dd)+rim*.35*(1.-step(-.002,dd));}return v;}
 float br=.92+.08*cos(TH);
 if(look==53){float d=rbox(p,vec2(lx1),lx2*lx1);float sky=(.55-p.y*.12+.12*(fbm(p*.7+S+o*.3)-.5))*br;
  float ce=(.06+exp(-max(d,0.)*3.)*.45*lx3)*exp(-length(p)*.15);return mix(ce,sky,smoothstep(.004,-.004,d))+exp(-abs(d)*220.)*.08;}
 if(look==54){return clamp((.3+.4*lx3+.12*cos(TH+p.y*.4)*lx2+.15*(fbm(p*.45+S+o*.25)-.5)*lx2*2.-length(p)*.2*lx1)*br,0.,1.);}
 if(look==55){float a=lx3*.0174533;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*p;float d=max(abs(q.x)*.866+abs(q.y)*.5,abs(q.y))-lx1;
  float an=atan(q.y,q.x);float fc=(an>.5236&&an<2.618)?1.:(an<=.5236&&an>-1.5708)?.62:.8;float m=smoothstep(.01+lx2*.08,-.01,d);
  return (.06+exp(-max(d,0.)*4.)*.18)*(1.-m)+m*fc*.85*br;}
 if(look==56){float d=rbox(p,vec2(lx1*1.3,lx2),.005);float in0=smoothstep(.003,-.003,d);
  return mix(.05+exp(-max(d,0.)*2.2)*.28,(.72-p.y*.05)*br,in0)+exp(-abs(d)*240.)*.35*lx3;}
 if(look==57){float t=tan(lx1*.0174533);float e1=p.x-(lx2+p.y*t),e2=p.x-(lx2+.75+p.y*t*.35);float sf=.005+lx3*.08;
  return (.06+.04*fbm(p+S+o*.3))+smoothstep(-sf,sf,e1)*.42*br+smoothstep(-sf,sf,e2)*.3*br+exp(-abs(e1)*60.)*.25;}
 if(look==58){vec2 q=p/vec2(lx1*1.5,lx1);float l=length(q);float rt=(l-lx3-.05*sin(TH))/.25;float rg=exp(-rt*rt);
  float m=smoothstep(1.,1.-.02-lx2*.3,l);return m*(.3+.45*rg+.2*(1.-l))*br+(1.-m)*exp(-max(l-1.,0.)*3.)*.22;}
 if(look==59){vec2 bx=lx1*vec2(ptShape,1.)/max(1.,ptShape/1.6);float d=rbox(p,bx,min(bx.x,bx.y)*lx2);float m=smoothstep(.01*PXK,-.01*PXK,d);
  float g=.3+.55*smoothstep(bx.y,-bx.y,p.y+sin(TH)*.2*bx.y);return m*g*br+(1.-m)*exp(-max(d,0.)/(.1+lx3*.4))*.45*br;}
 if(look==60){float d=rbox(p,vec2(lx1*1.3,lx1*.8),lx1*.8*lx3);
  return mix(.03,exp(-max(d,0.)/(.05+lx2*.4))*.9*br+exp(-max(d,0.)*.8)*.06,smoothstep(-PXL,PXL,d));}
 if(look==61){float d=length(p)-lx1;float sky=(.58+.22*p.y/lx1+.1*(fbm(p*.9+S+o*.3)-.5))*br;
  return mix(sky,(.05+.35*exp(-max(d,0.)*(2.+lx2*3.)))+exp(-abs(d)*150.)*.3*lx3,smoothstep(-PXL,PXL,d));}
 if(look==62){float y=p.y-lx3;float v=y>0.?exp(-y*(1.+lx2*3.))*.7:exp(y*(1.5+lx1*4.))*.5;
  return (v+exp(-abs(y)*80.)*.35)*br*exp(-abs(p.x)*.22);}
 if(look==63||look==64){vec2 c1=vec2(0.,-lx1*.12),b1=vec2(lx2,lx1),c2=vec2(0.,lx1*.38),b2=vec2(lx1*.62,lx2);
  if(look==64){float d=min(rbox(p-c1,b1,.004),rbox(p-c2,b2,.004));return d<0.?.03:(exp(-d/(.04+lx3*.4))*.9*br+exp(-d*.8)*.06);}
  vec2 e1=abs(p-c1)-b1,e2=abs(p-c2)-b2;float d=min(length(max(e1,0.))+min(max(e1.x,e1.y),0.),length(max(e2,0.))+min(max(e2.x,e2.y),0.));
  vec2 q=p-c2;float rr=length(q),an=atan(q.y,q.x),dd=max(d,0.),body=smoothstep(.014,-.014,d);
  float glow=exp(-dd*dd/pow(.07+lx3*.3,2.))*.32+exp(-dd/(.25+lx3*1.1))*.13;
  float hz=fbm(p*1.3+vec2(cos(TH),sin(TH))*.35);float ry=smoothstep(.3,1.,.5+.5*sin(an*9.+hz*3.))*smoothstep(.35,.75,hz);
  float rays=ry*exp(-rr*(2.2-lx3*1.2)/lx1)*(.08+lx3*.35)*(1.-body);
  return mix(.02+.04*exp(-rr*1.2)*(.6+.8*hz)+(glow+rays)*br,(.9+.1*exp(-rr*3./lx1))*br,body);}
 if(look==65){float mv=1.+.08*sin(TH);vec2 o1=vec2(-lx2*.5,.08)*mv,o2=vec2(lx2*.5,-.08)*mv;float s0=.004+lx3*.15;
  float a1=smoothstep(s0,-s0,rbox(p-o1,vec2(lx1*.7,lx1*.55),.004)),a2=smoothstep(s0,-s0,rbox(p-o2,vec2(lx1*.7,lx1*.55),.004));return .04+(a1+a2)*.42*br;}
 if(look==66){float d=rbox(p,vec2(lx1,lx2),min(lx2,.01));return d<0.?.95*br:.04+exp(-d*(9.-lx3*7.))*.4*br+exp(-abs(d)*300.)*.2;}
 if(look==67){float d=abs(length(p)-lx1)-lx2;return d<0.?.9*br:(.04+exp(-d/(.04+lx3*.35))*.45*br+(length(p)<lx1?.06:0.));}
 if(look==68){float ph=fract(TH/6.28318),v=.03+exp(-length(p)*3./lx1)*.35*br;for(int i=0;i<10;i++){float fi=float(i);if(fi>=lx2)break;float t=fi+ph;float k=pow(.7,t);
  float d=abs(rbox(p,vec2(1.6,.9)*lx1*k,0.))-.004*k;v+=exp(-max(d,0.)/(.008+lx3*.05))*.4*(1.-t/(lx2+1.))*smoothstep(0.,1.,t)*(1.-smoothstep(lx2-1.,lx2,t));}return v;}
 if(look==69){float sp=lx2*2.6,ka=clamp(floor(p.x/sp+(arCount-1.)*.5+.5),0.,arCount-1.);vec2 q=vec2(p.x-(ka-(arCount-1.)*.5)*sp,p.y)+vec2(0.,(lx1-lx2)*.5);float d=q.y>0.?length(q)-lx2:max(abs(q.x)-lx2,-q.y-lx1);
  float sky=(.6-q.y*.1+.1*(fbm(p*.7+S+o*.3)-.5))*br;return mix(.05+exp(-max(d,0.)*3.)*.4*lx3,sky,smoothstep(.004,-.004,d));}
 if(look==70){float y=p.y-lx3;return clamp((.2+.35*lx1+exp(-y*y/(.05+lx2*.6))*.35+.1*(fbm(vec2(p.x*.5,y*2.)+S+o*.4)-.5))*br-length(p)*.08,0.,1.);}
 if(look==71){float x=p.x-lx3;float fl=p.y<-.7?exp(-abs(x)*(2.-lx2)/(1.+(-.7-p.y)*3.))*.25*smoothstep(-.7,-1.,p.y):0.;
  return (exp(-abs(x)/lx1)*.95+exp(-abs(x)/(.15+lx2*.8))*.3+fl)*br+.03;}
 if(look==72){float a=lx2*.0174533+.7854;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*p;float d=rbox(q,vec2(lx1*.7071),.004);
  return mix(.04+exp(-max(d,0.)/(.05+lx3*.45))*.45*br,(.8-p.y*.08)*br,smoothstep(.004,-.004,d));}
 if(look==73){vec2 q=(p-vec2(0.,lx3))/vec2(lx1*1.7,lx1*.32);float l=length(q);float m=smoothstep(1.,1.-.05-lx2*.6,l);
  float wall=p.y>lx3?exp(-(p.y-lx3)*1.6)*exp(-abs(p.x)/(lx1*1.5))*.28:0.;return (m*(.75+.15*(1.-l))+wall+(1.-m)*exp(-max(l-1.,0.)*2.)*.15)*br+.03;}
 if(look==74){float a2=(lx2+sin(TH)*.5*FL)*.0174533;float k=lx1*3.14159;float g1=.5+.5*cos(p.y*k),g2=.5+.5*cos(dot(p,vec2(-sin(a2),cos(a2)))*k);
  return pow(g1*g2,1.+(1.-lx3)*3.)*exp(-length(p)*.3)*.95+.02;}
 if(look==75){vec2 q=p*lx1*.5+vec2(fbm(p*.8+S+o*.5),fbm(p*.8+S+o*.5+3.1))*lx2*2.;float cc=sin(q.x*3.14159)*sin(q.y*3.14159);float sf=.02*PXK+lx3*.6;
  return smoothstep(-sf,sf,cc)*.8*exp(-length(p)*.35)+.03;}
 if(look==76){float a=atan(p.y,p.x)-TH;float b=pow(.5+.5*cos(a*floor(lx1+.5)),2.+(1.-lx2)*40.);float d=length(p);
  return b*exp(-d*.45)*(.75+lx3*.5*fbm(p*1.5+S+o))*.9+exp(-d*6.)*.6+.02;}
 if(look==77){float d=lx2-p.y;if(d<.002)return exp(-(p.y-lx2)*2.)*.18*lx3+exp(-abs(p.y-lx2)*10.)*.5*lx3;float k=lx1*.25;
  float gx=abs(fract(p.x/d*k)-.5),gz=abs(fract(k/d-TH/6.28318)-.5);float g=min(gx,gz);float ln=smoothstep(.05,0.,g)*smoothstep(.02,.45,d);
  return ln*(.35+.6*lx3)+exp(-abs(p.y-lx2)*10.)*.5*lx3+exp(-d*3.)*.08;}
 if(look==78){float v=.02;for(int i=0;i<6;i++){float fi=float(i);if(fi>=lx1)break;vec2 c=vec2(h(vec2(fi,seed))*3.2-1.6,h(vec2(fi,seed+1.))*1.6-.8)+vec2(cos(TH+fi*2.),sin(TH+fi*1.3))*.15*FL;
  float sz=lx2*(.5+.5*h(vec2(fi,seed+2.)));vec2 q=p-c;float ty=mod(fi,3.);float d;if(ty<.5)d=length(q)-sz;else if(ty<1.5){float ra=TH*.25;q=mat2(cos(ra),-sin(ra),sin(ra),cos(ra))*q;d=rbox(q,vec2(sz*.8),.0);}
  else{float ra=TH/3.;q=mat2(cos(ra),-sin(ra),sin(ra),cos(ra))*q;q.x=abs(q.x)-sz;q.y=q.y+sz/1.732;if(q.x+1.732*q.y>0.)q=vec2(q.x-1.732*q.y,-1.732*q.x-q.y)/2.;q.x-=clamp(q.x,-2.*sz,0.);d=-length(q)*sign(q.y);}
  v+=exp(-abs(d)/(lx3*.03+.004))*.8+step(d,0.)*.05;}return v;}
 if(look==79){float v=.03;for(int i=0;i<8;i++){float fi=float(i);if(fi>=lx3)break;vec2 c=(fi-(lx3-1.)*.5)*vec2(.12,-.09)*lx2*3.+vec2(sin(TH+fi*.7),cos(TH+fi*.7))*.03*FL;
  float d=rbox(p-c,vec2(lx1*.8,lx1*.5),.06);v=mix(v,.1+.55*(fi+1.)/lx3,smoothstep(.004,-.004,d)*.75)+exp(-abs(d)*150.)*.3;}return v;}
 if(look==80){float arg=p.x*lx1+sin(p.y*1.3+TH)*lx2*1.5+fbm(p*.6+S+o*.4)*2.;return (.22+.6*pow(.5+.5*sin(arg+1.2),1.5+lx3*3.))*exp(-length(p)*.25);}
 if(look==81){float n0=floor(lx1+.5),sg=6.28318/n0,a=atan(p.y,p.x)+TH/n0,l=length(p);float am=mod(a,sg)-sg*.5;float R=lx2*cos(sg*.5)/cos(am);float d=l-R;
  float id=floor(a/sg);float fc=.3+.55*h(vec2(id,seed))+.1*cos(TH+id);float m=smoothstep(.004,-.004,d);
  return m*fc*(.6+.4*(1.-l/max(R,.01)))+exp(-abs(d)*80.)*.5+m*pow(max(0.,cos(am*n0*.5)),30.)*lx3*.5+exp(-max(d,0.)*3.)*.1;}
 if(look==82){float v=0.;for(int i=0;i<3;i++){float fi=float(i);float a=(lx2+fi*12.)*.0174533;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*p;
  float e=(q.y-(fi-1.)*1.1*lx1-sin(q.x*.8+TH+fi)*.1*FL)/(.05+lx3*.3);v+=exp(-e*e)*(.45+.2*fi);}return v*exp(-length(p)*.2)*.85;}
 if(look==83){vec2 P=p*lx1*.5,ci=floor(P)+.5,f=P-ci;float r0=length(ci/(lx1*.5));float wv=pow(.5+.5*cos(r0*6.-TH*floor(lx2+.5)),3.);
  float rad=(.12+.3*wv)*lx3;return smoothstep(rad,rad-.06,length(f))*(.2+.8*wv)*exp(-r0*.35)+.02;}
 if(look==84){float y=p.y*lx1*.5+sin(p.x*1.2+TH+fbm(p*.5+S)*2.)*lx2+fbm(vec2(p.x*.4,p.y)+S+o*.3)*.6;float l=abs(fract(y)-.5);
  return exp(-l*l*300.)*(.4+.6*lx3)*exp(-abs(p.y)*.5)+exp(-l*l*20.)*.08;}
 if(look==85){float x=p.x+sin(p.x*.7*lx1+TH)*.25+fbm(vec2(p.x*.8,1.)+S+o*.4)*.5;float fo=pow(.5+.5*sin(x*lx1*2.),3.);float top=lx2-.2*fbm(vec2(p.x,0.)+S+o2);
  float hg=smoothstep(top-1.2,top,p.y)*smoothstep(top+.15,top-.05,p.y);return fo*hg*(.6+.4*lx3*fbm(vec2(p.x*4.,p.y*.5)+S+o))*.95+.02;}
 if(look==86){vec2 c=vec2(0.,lx2);float d=length(p-c);float sky=exp(-max(p.y-lx2+.3,0.)*1.2)*.45*smoothstep(-1.2,lx2,p.y);float sun=smoothstep(lx1,lx1-.01,d)*(.9+.1*cos(TH));
  float cut=p.y<lx2?step(.5,fract((lx2-p.y)*12.-TH/6.28318))*step(d,lx1):0.;return max(sky+exp(-d/lx1*1.2)*.35*(1.+lx3),sun*(1.-cut*.85));}
 if(look==87){float hz=.25,d=hz-p.y;if(d<.01)return exp(-(p.y-hz)*2.5)*.25+exp(-abs(p.y-hz)*12.)*.4*lx3;float z=1./d;float w=sin(p.x*z*1.5+TH+z*.3)*lx2*.4;
  float l=abs(fract(z*lx1*.12+w-TH/6.28318)-.5);return smoothstep(.08,0.,l)*smoothstep(0.,.5,d)*(.4+.5*lx3)+exp(-abs(p.y-hz)*12.)*.4*lx3;}
 if(look==88){float a=lx3*.0174533;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*p;float col=floor(q.x*lx1);float f=fract(q.x*lx1)-.5;float sp=1.+floor(h(vec2(col,seed))*3.);
  float y=fract(q.y*.35+TH/6.28318*sp+h(vec2(col,1.)));return exp(-f*f*60.)*smoothstep(1.-lx2*.6-.05,1.,y)*pow(y,4.)*(.4+.6*h(vec2(col,5.)))+.02;}
 if(look==89){float d=length(p);float z=lx2/(d+.05);float l=abs(fract(z*lx1*.25-TH/6.28318)-.5);
  return smoothstep(.06,0.,l)*smoothstep(0.,.3,d)*(.3+.6*lx3)+exp(-d*4.)*.3+.02;}
 if(look==90){float d=length(p);float core=exp(-d*d/(.01+lx1*.05))*.9;float st=exp(-abs(p.y)*(30.-lx2*25.))*exp(-abs(p.x)*.6)*.6*lx2;float g=0.;
  for(int i=1;i<4;i++){float fi=float(i);vec2 gc=vec2(.5,.25)*(fi*.6-1.2);g+=smoothstep(.08*fi,.08*fi-.02,length(p-gc))*.12*lx3;}return (core+st+g+exp(-d*1.5)*.15)*br;}
 if(look==91){float d1=length(p-vec2(-lx2*.5,0.)-C(1.)*.05*FL),d2=length(p-vec2(lx2*.5,0.)-C(1.)*.05*FL);float g=(.5+.5*cos(d1*lx1*6.))*(.5+.5*cos(d2*lx1*6.));
  return pow(g,1.+(1.-lx3)*3.)*exp(-length(p)*.35)*.95+.02;}
 if(look==92){vec2 g=abs(fract(p*lx1*.5)-.5);float ln=smoothstep(.03,0.,min(g.x,g.y));float sy=p.y-sin(TH);float sc=exp(-sy*sy/(.002+lx2*.05));
  return ln*(.08+.8*sc)*(.4+.6*lx3)+sc*.15*lx3+.02;}
 if(look==93){float k=lx1*.5;vec2 P=p*k;float col=floor(P.x);float sp=1.+floor(h(vec2(col,seed))*3.);float y=P.y+TH/6.28318*sp*4.;vec2 g=vec2(fract(P.x),fract(y))-.5;
  float m=smoothstep(.45,.4,max(abs(g.x),abs(g.y)));return pow(h(vec2(col,floor(y))+seed),2.+(1.-lx2)*10.)*m*(.4+.6*lx3)*exp(-length(p)*.2)+.02;}
 if(look==94){float d=length(p)/lx1;if(d>1.)return exp(-(d-1.)*4.)*.15*lx2+.02;float z=sqrt(1.-d*d);vec2 q=p/lx1*(1.+z*.6);float ins=0.;
  if(orbIn<.5)ins=fbm(q*1.5+S+o*.5);else if(orbIn<1.5)ins=.5+.5*sin(length(q)*12.-TH*2.);else if(orbIn<2.5)ins=.5+.5*sin(atan(q.y,q.x)*3.+length(q)*6.-TH);
  else if(orbIn<3.5){vec2 ci=floor(q*8.),f=fract(q*8.)-.5;ins=exp(-dot(f,f)*60.)*step(.7,h(ci+seed))*(.6+.4*sin(TH+h(ci)*6.28))*2.;}else if(orbIn<4.5)ins=fs(q*.8+S+o*.4,4);
  float rim=pow(1.-z,3.)*lx2*.9;float spec=pow(max(0.,dot(p/lx1,normalize(vec2(-.5,.6)))),12.)*.6;return .08+rim+spec+ins*lx3*.6*z;}
 if(look==95){float v=0.;for(int i=0;i<6;i++){float fi=float(i);if(fi>=lx1)break;float y=sin(p.x*(.6+fi*.15)+TH*(1.+mod(fi,2.))+fi*1.7)*(.3+lx3*.4)+(fi-(lx1-1.)*.5)*.25;
  float e=(p.y-y)/(.03+lx2*.12);v+=exp(-e*e)*(.35+.1*fi);}return min(v,1.)*exp(-abs(p.x)*.15)+.02;}
 if(look==96){float v=0.;for(int i=0;i<6;i++){float fi=float(i);if(fi>=lx1)break;vec2 c=vec2(h(vec2(fi,seed))*2.8-1.4,h(vec2(fi,seed+3.))*1.4-.7)+vec2(cos(TH+fi*1.9),sin(TH+fi*2.3))*.3*FL;
  float d=length(p-c)/lx2;v+=exp(-d*d*(1.+(1.-lx3)*3.))*(.3+.7*h(vec2(fi,seed+7.)));}return clamp(v,0.,1.)*.95;}
 if(look==97){float n0=floor(lx1+.5);float a=atan(p.y,p.x)+TH/n0;float d=length(p);float rr=pow(.5+.5*cos(a*n0),40.*(1.-lx3*.9)+2.);
  return rr*exp(-d/(lx2*1.5+.1))*.8+exp(-d*5.)*.5+.02;}
 if(look==98){float a=lx2*.0174533;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*p;float u=q.y+abs(fract(q.x*.8)-.5)*.6;float l=sin((u*lx1-TH/6.28318*2.)*6.28318);
  return smoothstep(-(.05+lx3*.9),.05+lx3*.9,l)*.75*exp(-length(p)*.35)+.03;}
 if(look==99){float x=p.x*lx1*.5;float id=floor(x),f=fract(x)-.5;float wv=sin(p.y*2.+TH+id*1.7)*lx2*.3;float base=fbm((p+vec2(f*.25*lx2+wv*.1,wv*.2))*.8+S+o*.4);
  float t=(f-.3)/.05;return base*.75+exp(-t*t)*.35*lx3+.02;}
 if(look==100){float v=.02;for(int L=0;L<2;L++){float fl=float(L);vec2 q=p*lx1*(.4+fl*.3);vec2 ci=floor(q),f=fract(q)-.5;vec2 jo=vec2(sin(TH+h(ci)*6.28),cos(TH*(1.+fl)+h(ci+1.)*6.28))*.3;
  float sz=(80.-lx2*60.)*(1.+fl*.5);v+=exp(-dot(f-jo,f-jo)*sz)*step(h(ci+2.+fl),.4)*(.5+.5*sin(TH*2.+h(ci+4.)*6.28)*lx3+.5*(1.-lx3));}return v;}
 if(look==101){float d=p.y-lx2;if(d<.01)return .03+exp(d*3.)*.1;float z=1./d;float cl=fbm(vec2(p.x*z,z)*.6*lx1+S+o*.4);
  return smoothstep(.45,.75,cl)*(.3+.6*smoothstep(0.,.6,d))*(.6+.4*lx3)+exp(-abs(d)*6.)*.2;}
 if(look==102){float y=p.y-lx3+p.x*p.x*lx1*.15;float g=smoothstep(-PXL,PXL,y)*exp(-max(y,0.)/(.05+lx2*.3));
  return g*.9*br+exp(-abs(y)*60.)*.4+.02*smoothstep(PXL,-PXL,y)+exp(-length(p))*.05;}
 if(look==103){float d1=rbox(p-vec2(-lx2*.5-lx1*.5,0.),vec2(lx1*.5,lx1*.8),.004),d2=rbox(p-vec2(lx2*.5+lx1*.5,0.),vec2(lx1*.5,lx1*.8),.004);float i1=smoothstep(.004*PXK,-.004*PXK,d1),i2=smoothstep(.004*PXK,-.004*PXK,d2);
  return (.04+exp(-max(min(d1,d2),0.)*(6.-lx3*4.))*.3)*(1.-max(i1,i2))+(i1*.85+i2*.55)*br;}
 if(look==104){float v=0.;for(int i=0;i<6;i++){float fi=float(i);if(fi>=lx1)break;float y0=(fi-(lx1-1.)*.5)*.3;vec2 q=(p-vec2(0.,y0+sin(TH+fi)*.03*FL))/vec2(1.,lx2);
  float e=(length(q)-(.9-fi*.05))/max(.02,.7*PXL);v+=exp(-e*e)*(.4+.1*fi)*(q.y<0.?1.:.45);}return v*(.5+.5*lx3)+.02;}
 if(look==105){float d=rbox(p,vec2(lx1,lx2*.5),lx2*.5);
  return exp(-max(d,0.)/(.03+.25*lx3))*.6*br+smoothstep(.003,-.003,d)*.95+.02;}
 if(look==106){float d=length(p),a=atan(p.y,p.x);float z=lx2/(d+.05);float arm=.5+.5*sin(a*floor(lx3+.5)+z*lx1-TH);float rg=.5+.5*sin(z*3.-TH*2.);
  return pow(arm,3.)*(.5+.5*rg)*smoothstep(0.,.4,d)*exp(-d*.3)*.9+exp(-d*4.)*.3;}
 if(look==107){vec2 q=mat2(.7071,-.7071,.7071,.7071)*p*lx1*.5;vec2 ci=floor(q),f=fract(q)-.5;float wv=.5+.5*cos(length(ci)*.8-TH);float d=max(abs(f.x),abs(f.y))-(.15+.25*wv)*lx2*2.*.5;
  return smoothstep(.02,-.02,d)*(.25+.65*wv)*exp(-length(p)*.35)+exp(-max(d,0.)*20.)*.15*lx3+.02;}
 if(look==108){float v=0.;for(int i=0;i<5;i++){float fi=float(i);if(fi>=lx1)break;float y=sin(p.x*lx3*4.+TH*(1.+fi)+fi)*lx2*.5*exp(-p.x*p.x*.3)*(1.-fi*.12);
  float e=(p.y-y)/(.006+fi*.004);v+=exp(-e*e)*(.8-fi*.12);}return v+.02;}
 if(look==109){float hz=lx3,d=hz-p.y;if(d<.01)return exp(-(p.y-hz)*2.)*.15+exp(-abs(p.y-hz)*12.)*.3;float rr=length(vec2(p.x/d,1./d)-vec2(0.,2.5))*.5;float s2=fract(rr*lx1*.2-TH/6.28318);
  return pow(s2,8.)*exp(-rr*.25)*(.5+.5*lx2)*smoothstep(0.,.3,d)+exp(-abs(p.y-hz)*12.)*.3+.02;}
 if(look==110){float v=.02;for(int i=0;i<8;i++){float fi=float(i);if(fi>=lx1)break;float x0=(fi-(lx1-1.)*.5)*(3.2/lx1);float e=(p.x-x0)/max(lx2*.3+.01,PXL);v+=(exp(-e*e)*.82+exp(-e*e*.2)*.18)*(1.-lcPulse+lcPulse*cos(TH+fi*1.3))*(.6+.4*smoothstep(-1.,1.,p.y));}
  float hz=fbm(p*1.2+S+o*.4);return (v*(1.-lx3*.4+lx3*.6*hz)+lx3*.08*hz)*lcBright;}
 if(look==111){float a=atan(p.y,p.x),rr=length(p),v=0.;float n0=floor(lx1+.5);for(int i=0;i<4;i++){float fi=float(i);if(fi>=lx2)break;float pt=abs(cos((a+fi*3.14159/n0)*n0*.5));float R=lx3*(1.-fi*.18)*(.55+.45*pt);
  float e=(rr-R)/(.03+.02*fi);v+=exp(-e*e)*(.5+.15*fi)+smoothstep(R,R-.02,rr)*.05;}return v*br+exp(-rr*4.)*.3;}
 if(look==112){float x=p.x*lx1*.25;float id=floor(x),f=fract(x)-.5;float hg=(.3+.7*(.5+.5*sin(TH+id*1.1+h(vec2(id,seed))*6.28*lx2)))*1.6-1.;float t=clamp((p.y+1.)/(hg+1.),0.,1.);
  return smoothstep(.45,.4-lx3*.25,abs(f))*step(p.y,hg)*(.2+.7*t)+.02;}
 if(look==113){vec2 c=vec2(0.,lx2);float d=length(p-c);float hz=-.35;float m=smoothstep(lx1,lx1-.006,d)*step(hz,p.y);float gl=exp(-max(d-lx1,0.)*(5.-lx3*4.))*.4*br;float tx=p.x/(lx1*.8);
  float rf=p.y<hz?exp(-tx*tx)*(.5+.5*sin((hz-p.y)*60.+TH*2.))*exp(-(hz-p.y)*3.)*.35:0.;return max(m*.95,gl*step(hz,p.y))+rf+exp(-abs(p.y-hz)*40.)*.2+.02;}
 if(look==114){vec2 q=p-vec2(0.,-1.05);float a=atan(q.x,q.y);float n0=floor(lx1+.5);float sw=sin(TH)*lx3*.5;float wd=lx2*1.4+.05;float f=(a-sw)/wd*n0;float l=abs(fract(f)-.5);
  return exp(-l*l*2000./(length(q)+.2))*step(abs(a-sw),wd*.5+.03)*exp(-length(q)*.35)*.95+exp(-length(q)*3.)*.4+.02;}
 if(look==115){float R=lx1,d=length(p);float outs=exp(-max(d-R,0.)*8.)*.2+.02;if(d>R+PXL)return outs;float z=sqrt(max(R*R-d*d,0.));float t=lx3*.0174533;vec3 nn=vec3(p.x,p.y*cos(t)-z*sin(t),p.y*sin(t)+z*cos(t))/R;float N=floor(lx2+.5);
  float lat=asin(clamp(nn.y,-1.,1.));float gl=abs(fract((atan(nn.x,nn.z)+TH/N)/6.28318*N)-.5)*cos(lat),gt=abs(fract(lat/3.14159*N*.5+.5)-.5);
  return mix(outs,smoothstep(.04*PXK,0.,min(gl,gt))*(.35+.6*z/R)*.9+exp(-abs(d-R)*30.)*.3+.02,smoothstep(-PXL,PXL,R-d));}
 if(look==116){float a=TH*.25,t=.5,dm=9.;for(int k=0;k<3;k++)for(int j=0;j<4;j++){float u=floor(float(j)/2.)*2.-1.,w=mod(float(j),2.)*2.-1.;vec3 A,B;
  if(k==0){A=vec3(-1.,u,w);B=vec3(1.,u,w);}else if(k==1){A=vec3(u,-1.,w);B=vec3(u,1.,w);}else{A=vec3(u,w,-1.);B=vec3(u,w,1.);}
  vec2 PA=vec2(A.x*cos(a)+A.z*sin(a),A.y*cos(t)-(-A.x*sin(a)+A.z*cos(a))*sin(t))*lx1,PB=vec2(B.x*cos(a)+B.z*sin(a),B.y*cos(t)-(-B.x*sin(a)+B.z*cos(a))*sin(t))*lx1;
  vec2 pa=p-PA,ba=PB-PA;dm=min(dm,length(pa-ba*clamp(dot(pa,ba)/dot(ba,ba),0.,1.)));}return exp(-dm/(lx2*.02+.003))*.9+exp(-dm*8.)*.2*lx3+.02;}
 if(look==117){float a=lx2*.0174533;float u=dot(p,vec2(cos(a),sin(a)));float e=(fract(u*.25*lx3-TH/6.28318)-.5)/(.02+lx1*.2);
  return exp(-e*e)*.85*exp(-length(p)*.2)+.03;}
 if(look==118){float v=.02;for(int L=0;L<3;L++){float fl=float(L);vec2 q=p*lx1*(1.+fl*.7)+vec2(0.,TH/6.28318*(1.+fl));vec2 ci=floor(q),f=fract(q)-.5;vec2 jo=(vec2(h(ci+fl),h(ci+fl+3.))-.5)*.7;
  float tw=pow(.5+.5*sin(TH*(2.+fl)+h(ci+9.)*6.28),6.);v+=exp(-dot(f-jo,f-jo)*(400.-lx2*300.))*step(h(ci+5.+fl),.5)*(1.-lx3+lx3*tw);}return v;}
 if(look==119){vec2 q=p-vec2(0.,lx2);float d=length(q),a=atan(q.x,q.y);float up=step(lx2,p.y);float ry=pow(.5+.5*cos(a*floor(lx1+.5)+TH),4.)*up;
  return exp(-d*1.2)*.5*(1.+lx3)+ry*exp(-d*.5)*.35+smoothstep(.25,.24,d)*.6*up+(1.-up)*exp(-d*2.)*.25+.02;}
 if(look==120){float m=max(abs(p.x),abs(p.y));float l=abs(fract(m*lx1*.5-TH/6.28318)-.5);
  return smoothstep(lx2*.3+.02*PXK,0.,l)*exp(-m*.6)*(.4+.5*lx3)+exp(-m*3.)*.2*lx3+.02;}
 if(look==121){float v=0.;for(int i=0;i<24;i++){float fi=float(i);if(fi>=lx1)break;float y=(fi/(lx1-1.)-.5)*1.6+(fbm(vec2(p.x*1.5,fi*.7)+S+o*.4*lx3)-.4)*lx2*.6*exp(-p.x*p.x*1.5);
  float e=(p.y-y)/.006;v+=exp(-e*e)*.7;}return v+.02;}
 if(look==122){vec2 q=p*lx1*.5;vec2 r2=vec2(1.,1.732);vec2 h1=mod(q,r2)-r2*.5,h2=mod(q-r2*.5,r2)-r2*.5;vec2 g=dot(h1,h1)<dot(h2,h2)?h1:h2;vec2 id=q-g;
  float ed=.5-max(abs(g.x),dot(abs(g),vec2(.5,.866)));float wv=.5+.5*cos(length(id)*1.2/lx1*3.-TH);
  return smoothstep(.04*lx2+.01,0.,ed)*(.3+.6*wv)*exp(-length(p)*.3)+wv*.08*lx3+.02;}
 if(look==123){float x=p.x*lx1*.25;float id=floor(x),f=fract(x)-.5;float dens=floor(2.+lx3*8.),k=floor(1.+lx2*3.);float q=p.y*dens*.5-TH/6.28318*k;float cy=floor(q),fy=fract(q)-.5;
  return exp(-f*f*400.)*.15+exp(-(fy*fy*30.+f*f*400.))*step(h(vec2(id,cy)+seed),.35)*.9+.02;}
 if(look==124){float dm=9.,bt=0.;for(int i=0;i<96;i++){float t=float(i)/96.*6.28318;float s2=sin(t);vec2 c=lx1*vec2(cos(t),s2*cos(t))/(1.+s2*s2);float d=length(p-c);if(d<dm){dm=d;bt=t;}}
  float gv=exp(-mod(TH-bt,6.28318)/6.28318*(10.-lx3*8.));return exp(-dm/(lx2*.03+.004))*(.2+.8*gv)+exp(-dm*6.)*.12*gv+.02;}
 if(look==125){float ph=fract(TH/6.28318),v=.03+exp(-length(p)*3./lx2)*.3;for(int i=0;i<10;i++){float fi=float(i);if(fi>=lx1)break;float t=fi+ph;float k=pow(.72,t);float s2=lx2*k;vec2 q=p;q.y+=s2*.25;
  float d=abs(max(abs(q.x)*.866+q.y*.5,-q.y)-s2*.5)-.004*k;v+=exp(-max(d,0.)/(.006+lx3*.04))*.4*(1.-t/(lx1+1.))*smoothstep(0.,1.,t)*(1.-smoothstep(lx1-1.,lx1,t));}return v;}
 if(look==126){vec2 q=p*lx1;float v=sin(q.x+TH)+sin(q.y*.8-TH)+sin((q.x+q.y)*.6+TH)+sin(length(q+C(1.)*lx2*2.)*1.5-TH);
  return pow(v*.125+.5,1.+lx3*2.)*1.1;}
 if(look==127){float d=length(p);float t=(d-lx1)/(.1+lx2*.4);
  return exp(-t*t)*(.4+.6*fbm(p*2.+S+o*.5)*(lx3+.3))+.02;}
 if(look==128){float d=length(p),a=atan(p.y,p.x);float tr=exp(-mod(TH-a,6.28318)/6.28318*(12.-lx2*10.));float l=abs(fract(d*lx1*.5+.5)-.5);vec2 ci=floor(p*3.);vec2 bp=(ci+.25+.5*vec2(h(ci+seed),h(ci+seed+1.)))/3.;
  float blip=exp(-dot(p-bp,p-bp)*900.)*step(h(ci+seed+2.),.35)*exp(-mod(TH-atan(bp.y,bp.x),6.28318)*.6)*lx3;return (tr*.6+smoothstep(.04,0.,l)*.25)*smoothstep(1.4,1.,d)+blip+.02;}
 if(look==129){float v=.02;for(int i=0;i<16;i++){float fi=float(i);if(fi>=lx1)break;float t=(fi/(lx1-1.)-.5)*lx2*2.4;vec2 ps=vec2(sin(t),cos(t))*1.1+vec2(0.,-.75);float b=.6+.4*cos(TH+fi*.8);
  v+=exp(-dot(p-ps,p-ps)*300.)*b+exp(-length(p-ps)*4.)*.08*lx3*b;}return v;}
 if(look==130){vec2 q=p*lx1*.5;vec2 ci=floor(q),f=fract(q)-.5;float o1=h(ci+seed);float d=o1<.5?abs(f.y):abs(f.x);float ln=smoothstep(.04,.01,d)*step(h(ci+seed+4.),.6);
  float along=o1<.5?f.x:f.y;float pt=(fract(along*.5+.5-TH/6.28318*floor(1.+lx2*3.)+h(ci+2.))-.5)/.08;return ln*(.15+.8*exp(-pt*pt)*lx3+.15)+.02;}
 if(look==131){float d=length(p),a=atan(p.y,p.x);float rg=floor(d*lx1*3.);float rr=(rg+.5)/(lx1*3.);float aa=a+TH*floor(1.+2.*h(vec2(rg,seed)));float n0=floor(6.+rg*4.);float ca=aa/6.28318*n0;
  float dx=(fract(ca)-.5)*6.28318*rr/n0,dy=d-rr;return exp(-(dx*dx+dy*dy)*1500.)*step(h(vec2(rg,floor(ca))),.5)*smoothstep(lx2+.2,lx2-.2,d)+exp(-d*5.)*.3*lx3+.02;}
 if(look==132){float v=.02;for(int i=0;i<4;i++){float fi=float(i);if(fi>=lx1)break;vec2 ps=vec2(sin(TH+fi*2.1)*1.2,-.65+.08*sin(TH*2.+fi));vec2 q=(p-ps)/vec2(lx2*1.2,lx2*.35);v+=exp(-dot(q,q)*2.)*.7;
  float t=clamp((1.2-p.y)/(1.2-ps.y),0.,1.);float bx=(p.x-mix(ps.x*.3,ps.x,t))/(.03+.25*lx2*t);v+=exp(-bx*bx)*step(ps.y,p.y)*lx3*.25;}return v;}
 if(look==133){float v=exp(-max(p.y-lx3,0.)*1.)*.5;for(int i=0;i<6;i++){float fi=float(i);if(fi>=lx1)break;float px=p.x+sin(TH)*.05*(fi+1.)*FL;float hy=lx3+.15-fi*.18+.25*fbm(vec2(px*.7+fi*3.1,fi)+S);
  float cv=smoothstep(.004,-.004,p.y-hy);v=mix(v,(1.-fi/lx1)*.5*lx2+.05,cv)+fbm(vec2(px*1.5,p.y*3.)+S+o*.3)*.08*lx2*smoothstep(hy+.2,hy-.1,p.y)*(1.-cv);}return v;}
 if(look==134){float hz=-.1;vec2 sc=vec2(0.,lx1);float sd=length(p-sc);if(p.y>hz)return exp(-(p.y-hz)*1.5)*.35+smoothstep(.16,.15,sd)*.95+exp(-sd*2.)*.4*(1.+lx3);
  float dd=hz-p.y;return .05+exp(-p.x*p.x*6.)*pow(n(vec2(p.x*20.,dd*40.)+C(1.)*3.),6.)*lx2*1.5*exp(-dd*1.5)+exp(-dd*10.)*.15;}
 if(look==135){float d=length(p),a=atan(p.y,p.x);float n0=floor(30.+60.*lx1);float ai=floor(a/6.28318*n0);float z=fract(h(vec2(ai,seed))+TH/6.28318*floor(1.+lx3*2.));float rs=z*z*1.8;
  float da=(fract(a/6.28318*n0)-.5)*6.28318/n0*d;return exp(-da*da*40000.)*smoothstep(rs*(1.-.5*lx2)-.01,rs,d)*step(d,rs)*z*1.2+exp(-d*5.)*.2+.02;}
 if(look==136){float a=lx2*.0174533;vec2 q1=mat2(cos(a),-sin(a),sin(a),cos(a))*p,q2=mat2(cos(-a),-sin(-a),sin(-a),cos(-a))*p;float u1=q1.x*lx1*.5+TH/6.28318,u2=q2.x*lx1*.5-TH/6.28318;
  float w=.02+lx3*.1;float b1=smoothstep(w,0.,abs(fract(u1)-.5)),b2=smoothstep(w,0.,abs(fract(u2)-.5));float ov=step(.5,fract((floor(u1)+floor(u2))*.5));
  return (ov>.5?max(b1,b2*.4):max(b2,b1*.4))*.8*exp(-length(p)*.3)+.02;}
 if(look==137){vec2 off=vec2(cos(TH),sin(TH))*lx1*lx2;float cr=max(length(p)-lx1,-(length(p-off)-lx1));
  return smoothstep(.006,-.006,cr)*.9+exp(-max(cr,0.)*(10.-lx3*8.))*.35+.02;}
 if(look==138){vec2 q=p*lx1*.5;vec2 ci=floor(q),f=fract(q)-.5;float fl=fbm(ci/(lx1*.5)*.8+S+o*.6);
  return smoothstep(.5-lx2*.3,.46-lx2*.3,max(abs(f.x),abs(f.y)))*pow(fl,1.+lx3*3.)*1.3+.02;}
 if(look==139){float n0=floor(lx1+.5),sg=6.28318/n0;float a=abs(mod(atan(p.y,p.x),sg)-sg*.5),d=length(p);
  return fbm(vec2(cos(a),sin(a))*d/lx2*(1.+lx3*2.)+S+o*.5)*exp(-d*.6)*1.2;}
 if(look==140){vec2 e=p/vec2(1.2,.5);float t0=atan(e.y,e.x);float al=mod(TH-t0,6.28318);float dd=(length(e)-1.)*.5;float wd=.01+al*.02*lx2;vec2 hd=vec2(cos(TH)*1.2,sin(TH)*.5);
  return exp(-al*(8.-lx2*7.))*exp(-dd*dd/(wd*wd))*.8+exp(-length(p-hd)*(30.-lx1*20.))*(.6+lx3*.6)+.02;}
 if(look==141){float l=abs(fract(p.y*lx1*.5-TH/6.28318*2.)-.5);
  return smoothstep(lx2*.05+.005,0.,l)*exp(-abs(p.y)*lx3*2.)*exp(-p.x*p.x*.2)*.85+.02;}
 if(look==142){vec2 q=p;q.y+=lx1*.25;float d=max(abs(q.x)*.866+q.y*.5,-q.y)-lx1*.5;float gr=clamp(.5+q.y/lx1*.6,0.,1.);
  return exp(-abs(d)/(lx2*.02+.004))*.9+smoothstep(.004,-.004,d)*gr*lx3*.6*br+exp(-max(d,0.)*6.)*.12+.02;}
 if(look==143){float v=.02;for(int i=0;i<6;i++){float fi=float(i);if(fi>=lx1)break;vec2 c=vec2(h(vec2(fi,seed))*3.-1.5,fract(h(vec2(fi,seed+1.))+TH/6.28318)*2.6-1.3);float al=smoothstep(-1.3,-.9,c.y)*smoothstep(1.3,.9,c.y);
  float d=length(p-c)/lx2;float t=(d-.5)/.05;v+=(exp(-d*d*4.)*.6+exp(-t*t)*lx3*.4)*al;}return v;}
 if(look==144){vec2 q=p+vec2(0.,.15);float w=lx2,ht=.9;float d=q.y>ht-w?length(q-vec2(0.,ht-w))-w:rbox(q-vec2(0.,(ht-w-1.)*.5),vec2(w,(ht-w+1.)*.5),0.);
  float k=lx1*.5;vec2 P=q*k,i0=floor(P),f=fract(P);float d1=9.,d2=9.;vec2 bs=vec2(0.);for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 b=vec2(float(x),float(y));vec2 oo=b+vec2(h(i0+b+.4),h(i0+b+2.7))*.8+.1;float dd=length(f-oo);if(dd<d1){d2=d1;d1=dd;bs=i0+b;}else if(dd<d2)d2=dd;}
  float pane=(.35+.55*h(bs+seed))*(.85+.15*sin(TH+h(bs)*6.28));return smoothstep(.004,-.004,d)*pane*smoothstep(0.,.06,d2-d1)*br+exp(-max(d,0.)*(5.-lx3*3.))*.25*lx3+.02;}
 if(look==145){float d=length(p),a=atan(p.y,p.x);float R=.85;float n0=floor(lx1+.5);float sec=abs(fract(a/6.28318*n0)-.5);float rg=abs(fract(d/R*lx2)-.5);float lead=smoothstep(0.,.05,min(sec*d*n0*.4,rg));
  float pane=.35+.55*h(vec2(floor(a/6.28318*n0)+floor(d/R*lx2)*17.,seed));return smoothstep(R,R-.006,d)*pane*lead*(.85+.15*cos(TH+d*3.))*br+exp(-max(d-R,0.)*(5.-lx3*3.))*.3*lx3+exp(-abs(d-R)*120.)*.4+.02;}
 if(look==146){float a=.5;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*p;float x=q.x*lx1*.4;float id=floor(x),f=fract(x)-.5;float sh=exp(-f*f/(.01+lx2*.06))*(.5+.5*h(vec2(id,seed)))*smoothstep(-1.5,1.,q.y);
  vec2 dq=p*14.+vec2(0.,TH/6.28318*3.);vec2 ci=floor(dq),fd=fract(dq)-.5;float dust=exp(-dot(fd,fd)*180.)*step(.85,h(ci+seed))*(.6+.4*sin(TH*2.+h(ci)*6.28));
  return sh*(.7+.3*fbm(q*1.5+S+o*.3))*.9+dust*sh*lx3*2.+.02;}
 if(look==147){float x=p.x*.5+.5;float t=fract(x*lx1);float e1=(t-.42)/.015,e2=(t-.47)/.012,e3=(t-.52)/.015,e4=(t-.7)/.05;float y=(-.15*exp(-e1*e1)+exp(-e2*e2)-.3*exp(-e3*e3)+.18*exp(-e4*e4))*lx2*.7;
  float e=(p.y-y)/.008;float bb=exp(-mod(fract(TH/6.28318)-x,1.)*4.);return exp(-e*e)*(.15+.85*bb)+exp(-abs(p.y-y)*20.)*.15*lx3*bb+.02;}
 if(look==148){vec2 q=p*lx1+C(1.)*.3;float cs=0.;for(int i=0;i<4;i++){float fi=float(i);q=vec2(q.x+sin(q.y*1.1+TH+fi),q.y+cos(q.x*.9-TH+fi*1.3));cs+=pow(abs(sin(q.x+q.y)),2.+lx2*12.);}
  return cs*.3*(1.-lx3*.4)+lx3*.15*(.5+.5*fbm(p+S+o*.3))+.03;}
 if(look==149){float d=length(p),a=atan(p.y,p.x);float l=abs(fract(d*lx1*2.-a/6.28318-TH/6.28318)-.5);
  return smoothstep(.04+lx2*.15,0.,l)*exp(-d*.6)*(.6+.4*lx3)+exp(-d*5.)*.3*lx3+.02;}
 if(look==150){float d=length(p),a=atan(p.y,p.x);float rg=floor(d*lx1*2.);float fr=fract(d*lx1*2.)-.5;float sp=floor((h(vec2(rg,seed))-.5)*6.*lx3+.5);float ang=fract((a+TH*sp)/6.28318+h(vec2(rg,seed+1.)));
  return smoothstep(.04+lx2*.25,0.,abs(fr))*step(ang,.25+.5*h(vec2(rg,seed+2.)))*step(.5,rg)*exp(-d*.5)*.9+.02;}
 if(look==151){float y=p.y*lx1*.5+fbm(p*.6+S+o*.5)*lx2*3.;float l=abs(fract(y)-.5);
  return smoothstep(.06,0.,l)*(.4+.5*lx3)*exp(-length(p)*.3)+exp(-l*l*30.)*.06+.02;}
 if(look==152){float v=.02;for(int L=0;L<2;L++){float fl=float(L);vec2 q=p*lx1*(.5+fl*.4)-vec2(0.,TH/6.28318*(2.+fl));vec2 ci=floor(q),f=fract(q)-.5;f.x+=sin(TH+h(ci)*6.28)*.1;float R=(.15+.25*h(ci+3.))*lx2*2.;float d=length(f)-R;float rt=d/.02;
  v+=(exp(-rt*rt)*(.4+.6*lx3)+smoothstep(0.,-.02,d)*.08+exp(-length(f-vec2(-R*.4,R*.4))*40.)*.4)*step(h(ci+1.+fl),.45);}return v;}
 if(look==153){vec2 q=p*lx1*.5;vec2 g=vec2(q.x+q.y*.577,q.y*1.155);vec2 ci=floor(g),f=fract(g);float up=step(f.x,f.y);float sh=fbm((ci*2.+up)*.15+S+o*.4);float e=min(min(f.x,f.y),min(1.-max(f.x,f.y),abs(f.x-f.y)));
  return pow(sh,1.+lx2*2.)*1.1*(1.-smoothstep(.04,0.,e)*lx3*.6)+smoothstep(.03,0.,e)*lx3*.1;}
 if(look==154){vec2 q=p*lx1*.5;vec2 ci=floor(q)+.5,f=fract(q)-.5;float w=fbm(ci/(lx1*.5)*.8*(.5+lx2)+S+o*.5);float rad=w*.55*lx3;
  return smoothstep(rad,rad-.05,length(f))*(.3+.7*w)+.02;}
 if(look==155){float v=.02,ph=fract(TH/6.28318);for(int i=0;i<10;i++){float fi=float(i);if(fi>=lx1)break;float t=fi+ph;float z=1.+(lx1-t)*(.4+lx2*.8);float fd=smoothstep(0.,1.,t)*(1.-smoothstep(lx1-1.,lx1,t));
  for(int k=0;k<2;k++){float x0=(float(k)*2.-1.)*1.3/z;float e=(p.x-x0)/(.06/z);v+=exp(-e*e*e*e)*smoothstep(1./z+.02,1./z-.02,abs(p.y))*(.8/z)*fd*(.6+.4*lx3);}}return v+exp(-abs(p.y+.2)*6.)*.05;}
 if(look==156){float v=0.;for(int i=0;i<2;i++){float a=TH*.5+float(i)*1.5708;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*p;float f2=.25+lx2*.75;float dd=abs(length(q/vec2(1.,f2))-lx1)*f2;
  v+=exp(-dd/.006)*.8+exp(-dd*12.)*.2*lx3;}return v+.02;}
 if(look==157){vec2 q=p*lx1;vec2 w1=vec2(fbm(q+S+o*.4),fbm(q+S+3.+o2*.4));float f=fbm(q+w1*lx2*3.);
  return smoothstep(.35,.35+.4*(1.-lx3)+.02,f)*.85*exp(-length(p)*.3)+.02;}
 if(look==158){float d=length(p),a=atan(p.y,p.x);float n0=floor(lx1+.5);float id=floor(a/6.28318*n0+.5);float f=fract(a/6.28318*n0+.5)-.5;float hg=lx2*.5*(.3+.7*(.5+.5*sin(TH*floor(1.+h(vec2(id,seed))*3.)+h(vec2(id,seed+1.))*6.28)));float rr=d-lx3;
  return smoothstep(.3,.2,abs(f))*step(0.,rr)*step(rr,hg)*(.4+.6*rr/max(hg,.01))+exp(-abs(d-lx3)*40.)*.3+.02;}
 if(look==159){float d=length(p);float n0=floor(lx2+.5)*2.;float rays=pow(abs(cos(atan(p.y,p.x)*n0*.5)),60.)*exp(-d/(lx1*.8));
  return (rays*.8+exp(-d*d/(.003+lx1*.01))*.9+exp(-d/(lx1*.4))*.25*lx3)*(.9+.1*cos(TH));}
 if(look==160){float hz=.25;float d0=hz-p.y;if(d0<.01)return exp(-(p.y-hz)*3.)*.15+.02;float z=1./d0;float hg=fbm(vec2(p.x*z*.4,z*.4)+S)*lx2;float d=d0+hg*.5/z;if(d<.01)return .02;z=1./d;float k=lx1*.25;
  float gx=abs(fract(p.x*z*k)-.5),gz=abs(fract(z*k-TH/6.28318)-.5);return smoothstep(.06,0.,min(gx,gz))*smoothstep(0.,.5,d)*(.4+.6*lx3)+exp(-abs(p.y-hz)*12.)*.3*lx3+.02;}
 if(look==161){float v=0.;for(int i=0;i<6;i++){float fi=float(i);if(fi>=lx1)break;vec2 c=vec2(sin(TH+fi*2.4)*1.3,(h(vec2(fi,seed))-.5)*1.2);float d=length(p-c)/lx2;v+=exp(-d*d*6.)*.6+exp(-d*1.5)*.12;}
  float fg=fbm(p*1.3+S+o*.4);return v*(1.-lx3*.5+lx3*.6*fg)+lx3*.12*fg;}
 if(look==162){float a=lx2*.0174533;float u=dot(p,vec2(cos(a),sin(a)))*lx1*.3-TH/6.28318;
  return pow(.5+.5*cos(u*6.28318),1.+(1.-lx3)*6.)*.85*exp(-length(p)*.25)+.03;}
 if(look==163){float v=.02;for(int i=0;i<4;i++){float fi=float(i);if(fi>=lx1)break;float a=fi*3.14159/lx1;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*p;float f2=.15+lx2*.5;float dd=abs(length(q/vec2(1.,f2))-.8)*f2;float t=TH*(1.+mod(fi,2.))+fi;
  vec2 e=mat2(cos(-a),-sin(-a),sin(-a),cos(-a))*vec2(cos(t)*.8,sin(t)*.8*f2);v+=exp(-dd/.005)*.5+exp(-length(p-e)*40.)*.9;}return v+exp(-length(p)*8.)*.5*lx3;}
 if(look==164){vec2 q=p*lx1*.5;vec2 ci=floor(q),f=fract(q)-.5;float bt=fract(h(ci+seed)+TH/6.28318*floor(1.+lx2*3.));float b=exp(-bt*6.)*smoothstep(0.,.03,bt);
  return smoothstep(.5-lx3*.2,.45-lx3*.2,max(abs(f.x),abs(f.y)))*(.08+.85*b)*exp(-length(p)*.25)+.02;}
 if(look==165){float n0=floor(lx1+.5);float d=length(p),a=atan(p.y,p.x)+TH/n0;float sg=6.28318/n0;float am=mod(a,sg)-sg*.5;vec2 lp=vec2(cos(am),sin(am))*d-vec2(lx2,0.);
  return exp(-dot(lp,lp)*400.)*(.8+.2*cos(TH*2.+floor(a/sg)))+exp(-abs(d-lx2)*20.)*.2+exp(-d/lx2*2.)*.3*lx3+.02;}
 if(look==166){float tw=p.x*lx1+TH;float w=lx2*.35*abs(cos(tw))+.02;float y=sin(p.x*1.2+TH)*.25;float e=(p.y-y)/w;
  return exp(-e*e*e*e)*(.3+.6*(.5+.5*sin(tw*2.))*lx3+.3*(1.-lx3))*exp(-abs(p.x)*.25)+.02;}
 if(look==167){vec2 L=vec2(0.,.5);float cl=fbm(p*vec2(1.,1.8)*1.2+S+o*.3);float gap=smoothstep(lx1*.6,lx1*.6+.2,length(p-L));float dens=smoothstep(.65-lx3*.4,.85-lx3*.4,cl)*gap;vec2 q=p-L;float a=atan(q.x,q.y);
  float ry=smoothstep(.4,.9,fbm(vec2(cos(a),sin(a))*4.+S+C(1.)*.2))*exp(-length(q)*.6)*step(q.y,0.)*lx2;return mix(exp(-length(q)*1.2)*.9+ry*.6,.08+.3*cl,dens);}
 if(look==168){float f=fbm(p*lx2+S+o*.2);float l=abs(fract(f*lx1)-.5);
  return smoothstep(.06,0.,l)*(.3+.6*f)*(.5+.5*lx3)+.02;}
 if(look==169){vec2 q=p*lx1*.5;q+=vec2(0.,sin(q.x*.8+TH)*lx2*.8+sin(q.y*.6-TH)*.2*lx2);vec2 g=abs(fract(q)-.5);
  return smoothstep(.04,0.,min(g.x,g.y))*(.6+.4*cos(q.x*.8+TH))*(.4+.6*lx3)*exp(-length(p)*.3)+.02;}
 if(look==170){float v=.02;for(int i=0;i<6;i++){float fi=float(i);if(fi>=lx1)break;vec2 c=vec2(h(vec2(fi,seed))*3.-1.5,h(vec2(fi,seed+1.))*1.6-.8)+vec2(cos(TH+fi),sin(TH+fi*1.7))*.12;float ra=TH/3.*(mod(fi,2.)*2.-1.)+fi;
  vec2 q=mat2(cos(ra),-sin(ra),sin(ra),cos(ra))*(p-c);float s2=lx2*(.5+.5*h(vec2(fi,seed+2.)));float d=max(abs(q.x)*.866+q.y*.5,-q.y)-s2*.5;v+=smoothstep(.004,-.004,d)*(.25+.4*clamp(.5+q.y/s2,0.,1.))+exp(-abs(d)*90.)*.5+exp(-max(d,0.)*8.)*.08*lx3;}return v;}
 if(look==171){vec2 q=p*lx1*.5;vec2 ci=floor(q),f=fract(q)-.5;float ph=fract(length(ci)*.15-TH/6.28318*floor(lx3+.5));float e=(length(f)-ph*.45*lx2*2.)/.02;
  return exp(-e*e)*(1.-ph)*.9+.02;}
 if(look==172){float a=lx1*.0174533+sin(TH)*.2*lx2;float t=dot(p,vec2(cos(a),sin(a)))*.35+.5+fbm(p*.5+S+o*.3)*.2*lx2;
  return clamp(smoothstep(-.1+lx3*.3,1.1-lx3*.3,t),0.,1.)*.95;}
 if(look==173){vec2 c1=vec2(cos(TH),sin(TH))*lx2*.5,c2=-c1;float d1=length(p-c1),d2=length(p-c2);
  return smoothstep(lx1,lx1-.006,d1)*.95+smoothstep(lx1*.8,lx1*.8-.006,d2)*.7+(exp(-d1/(lx1*1.5))+exp(-d2/(lx1*1.5)))*.25*(1.+lx3)+.02;}
 if(look==174){float v=.02;for(int i=0;i<8;i++){float fi=float(i);if(fi>=lx1)break;float x0=(fi-(lx1-1.)*.5)*.5;float a=sin(TH+fi*1.3)*.25*lx3;vec2 q=p-vec2(x0,1.1);vec2 dq=vec2(q.x*cos(a)-q.y*sin(a),q.x*sin(a)+q.y*cos(a));
  float w=.03+lx2*.12*max(-dq.y,0.);v+=exp(-dq.x*dq.x/(w*w+1e-4))*smoothstep(0.,.4,-dq.y)*exp(dq.y*.35)*.35;}return v*(.75+.35*fbm(p*1.4+S+o*.4));}
 if(look==175){float v=.02;for(int i=0;i<8;i++){float fi=float(i);if(fi>=lx1)break;float x0=(fi-(lx1-1.)*.5)*.45;float a=sin(TH*(1.+mod(fi,2.))+fi*2.1)*lx2*.7;vec2 q=p-vec2(x0,-1.1);
  float dx=q.x*cos(a)+q.y*sin(a),dy=-q.x*sin(a)+q.y*cos(a);float w=.012+max(dy,0.)*.03;v+=exp(-dx*dx/(w*w))*step(0.,dy)*exp(-dy*.5)*(.5+.3*lx3);}return v+exp(-abs(p.y+1.)*4.)*.15*lx3;}
 if(look==176){vec2 c=vec2(sin(TH)*.3*lx3,0.);vec2 q=p-c;float st=exp(-abs(q.y)*(40.-lx2*30.))*exp(-abs(q.x)*(.6-lx2*.4))*.7;float core=exp(-dot(q,q)/(.004+lx1*.02));float gh=0.;
  for(int i=1;i<4;i++){float fi=float(i);vec2 g=-c*fi*.6;float dg=length(p-g);gh+=exp(-dg*(12.+fi*6.))*.25+smoothstep(.02,0.,abs(dg-.06*fi))*.1;}return st+core*.9+exp(-length(q)*3.)*.2+gh+.02;}
 if(look==177){float x=p.x*lx1*.4;float y=(fbm(vec2(x,seed))-.5)*lx2*1.8-.1;float d=abs(p.y-y);float tr=fract(p.x*.15-TH/6.28318);
  return exp(-d/.006)*(.5+.5*exp(-pow(tr-.5,2.)*40.)*lx3*2.)+exp(-d*14.)*.12+step(p.y,y)*exp(-(y-p.y)*3.)*.05+.02;}
 if(look==178){vec2 c=vec2(0.,lx2-.5);float d=length(p-c);float hz=fbm(vec2(p.x*.8,p.y*3.)+S+o*.3);
  return smoothstep(lx1,lx1-.15,d)*.75+exp(-d/(lx1*1.5))*.45+hz*lx3*.35*exp(-abs(p.y-c.y)*1.5)-smoothstep(.5,.8,hz)*lx3*.15*smoothstep(lx1+.1,0.,d)+.02;}
 if(look==179){vec2 q=p-vec2(sin(TH)*.15*lx3,0.);q.x-=q.y*.35;vec2 b=vec2(.5,.7)*lx1;float d=rbox(q,b,0.);float mx=abs(q.x),my=abs(fract((q.y+b.y)/(b.y*2.)*3.)-.5)*b.y*2./3.;float mu=smoothstep(.012*lx1,.02*lx1,min(mx,my));
  float soft=.01+lx2*.08;return smoothstep(soft,-soft,d)*mu*(.75+.25*fbm(p*2.+S+o*.2))+exp(-max(d,0.)*4.)*.12+.03;}
 if(look==180){vec2 c=vec2(-1.4+lx1*2.8,-.6);float d=length((p-c)*vec2(.6,1.));float base=exp(-d*(1.2-lx2*.8))*.95;
  vec2 dq=p*10.+C(1.)*.8;vec2 ci=floor(dq),fd=fract(dq)-.5;float dust=exp(-dot(fd,fd)*160.)*step(.88,h(ci+seed))*(.5+.5*sin(TH+h(ci)*6.28));return base+dust*lx3*base*1.5+.02;}
 if(look==181){float v=.02,ph=fract(TH/6.28318);for(int i=0;i<12;i++){float fi=float(i);if(fi>=lx1)break;float z=fract(fi/lx1+ph);float s2=z*z*2.2;float a=lx2*(1.-z)*1.5;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*p;
  float d=abs(rbox(q,vec2(1.6,.9)*s2,0.));v+=exp(-d/(.004+z*.01))*smoothstep(0.,.3,z)*(1.-smoothstep(.8,1.,z))*(.5+.5*lx3);}return v+exp(-length(p)*4.)*.15;}
 if(look==182){float v=.02;for(int L=0;L<3;L++){float fl=float(L);float k=lx1*(1.+fl*.6);float cx=floor(p.x*k);float gx=fract(p.x*k)-.5;for(int j=0;j<2;j++){float fj=float(j);float hh=h(vec2(cx,fl*7.+fj*3.+seed));
  float y=1.2-fract(hh+fract(TH/6.28318)+fj*.5)*2.4;float x=(h(vec2(cx,fl+fj+9.))-.5)*.7+sin(TH+hh*6.28)*.15*lx2;vec2 d=vec2((gx-x)/k,p.y-y);float sz=.004+.006*h(vec2(cx,fj+fl+4.));v+=exp(-dot(d,d)/(sz*sz))*(.3+.5*hh)*(1.-fl*.25);}}return v*(.6+.6*lx3)+exp(-abs(p.y+1.)*2.)*.05;}
 if(look==183){float d=length(p),a=atan(p.y,p.x);float n0=floor(lx1+.5);float f=fract(a/6.28318*n0)-.5;float ln=exp(-abs(f)*d*n0*(2.5-lx2*2.));
  float pu=exp(-pow(fract(d*.5-TH/6.28318)-.5,2.)*30.);return ln*smoothstep(.05,.3,d)*exp(-d*.4)*(.3*(1.-lx3)+.35+.65*pu*lx3)+exp(-d*6.)*.4+.02;}
 if(look==184){float y0=lx1-.5;float d=p.y-y0;float l=exp(-abs(d)/(.003+lx2*.01))*(.6+.4*exp(-p.x*p.x*.3));float sky=exp(-max(d,0.)*3.)*.25;
  float refl=step(d,0.)*exp(d*4.)*.2*(.6+.4*sin(p.y*120.*(1.+fbm(p+S)*.2)+TH*2.))*lx3;return l+sky+refl+.02;}
 if(look==185){float row=floor(p.y*lx1*.5);float fy=fract(p.y*lx1*.5)-.5;float sp0=floor(1.+h(vec2(row,seed))*3.)*(h(vec2(row,seed+1.))>.5?1.:-1.);float x=fract(p.x*.2+h(vec2(row,seed+2.))+TH/6.28318*sp0);
  float len=.2+.6*h(vec2(row,seed+3.))*lx2;return smoothstep(.12,.02,abs(fy))*step(x,len)*(.4+.5*h(vec2(row,seed+4.)))*(.5+.5*lx3)+.02;}
 if(look==186){float d=length(p),a=atan(p.y,p.x)/6.28318+.5;float R=lx1*(1.+(fbm(vec2(cos(a*6.28318),sin(a*6.28318))*1.5+seed)-.5)*.16*lx2);float ph=fract(TH/6.28318);float draw=ph<.5?step(a,ph*2.):step(ph*2.-1.,a);
  float l=abs(d-R);return exp(-l/(.004+lx3*.006))*draw*.9+exp(-l*10.)*.12*draw+.02;}
 if(look==187){float v=.02;for(int i=0;i<5;i++){float fi=float(i);if(fi>=lx1)break;float x0=(fi-(lx1-1.)*.5)*.7;vec2 q=p-vec2(x0,1.);q.x+=q.y*.35;float w=.04+lx2*.08;
  v+=exp(-q.x*q.x/(w*w*(1.+abs(q.y))))*smoothstep(0.,.3,-q.y)*exp(q.y*.4)*.4*(.8+.2*sin(TH+fi));}float hz=fbm(p*1.5+S+o*.4);return v*(.6+.6*hz*lx3+.4*(1.-lx3));}
 if(look==188){float v=.02;for(int L=0;L<2;L++){float fl=float(L);float k=lx1*(1.+fl*.8);vec2 q=p*k+vec2(fl*3.7,0.);vec2 ci=floor(q),f=fract(q)-.5;f+=vec2(sin(TH+h(ci)*6.28),cos(TH*2.+h(ci+1.)*6.28))*.08*lx2;
  float on=step(h(ci+seed+fl),.4)*smoothstep(-.1,-.7,p.y);float R=(.12+.18*h(ci+2.))*(1.-fl*.3);v+=smoothstep(R,R*.6,length(f))*on*(.25+.45*h(ci+3.))*(.7+.3*sin(TH*3.+h(ci)*9.))*(.5+lx3);}return v+exp(-abs(p.y+1.)*2.)*.15;}
 if(look==189){float w=.18*lx1,L=.95*lx1;float cr=min(rbox(p-vec2(0.,-L*.15),vec2(w*.5,L),0.),rbox(p-vec2(0.,L*.35),vec2(L*.6,w*.5),0.));float l=abs(cr);
  return (exp(-l/(.003+lx2*.006))*.9+exp(-l*12.)*.15*lx3+smoothstep(0.,-.05,cr)*.05*lx3)*(.9+.1*cos(TH))+.02;}
 if(look==190){float row=floor((p.y+1.)*lx1*.5);float fy=fract((p.y+1.)*lx1*.5)-.5;float t=fract(TH/6.28318-row/lx1);float bk=3.+lx3*8.;float b=(exp(-t*bk)-exp(-bk))/(1.-exp(-bk))*smoothstep(0.,.03,t);
  float wx=1.2*lx2+.2;return smoothstep(.25,.15,abs(fy))*smoothstep(wx,wx-.05,abs(p.x))*(.06+.9*b)+.02;}
 if(look==191){float v=.02;for(int i=0;i<24;i++){float fi=float(i);if(fi>=lx1)break;float y0=(fi-(lx1-1.)*.5)/lx1*1.8;float y=y0+sin(p.x*(1.5+lx2*3.)+TH+fi*.35)*.08*(1.+lx2);
  float d=abs(p.y-y);v+=exp(-d/.004)*.6*(.5+.5*sin(fi*.5+TH))+exp(-d*30.)*.05*lx3;}return v;}
 if(look==192){vec2 q=vec2(p.x*.5,p.y*lx1);float f=fbm(q+vec2(0.,fbm(p*vec2(.4,3.)+S+o*.3)*lx2*2.)+S);float strk=fbm(vec2(p.x*.3,p.y*lx1*6.)+S+o*.2);
  return smoothstep(.45,.85,f)*(.6+.5*strk)*exp(-abs(p.y)*.4)*(.8+.3*lx3)+.02;}
 if(look==193){float y=p.y+fbm(vec2(p.x*.5,p.y*.2)+S+o*.3)*lx2*.6;float b=floor(y*lx1*.5+.5);float f=fract(y*lx1*.5+.5);
  float base=clamp(.5-y*.35,0.,1.);float lv=clamp(base+(h(vec2(b,seed))-.5)*.25,0.,1.);return mix(lv,base,smoothstep(.5,1.,f)*lx3)*.95;}
 if(look==194){float v=.02;for(int i=0;i<4;i++){float fi=float(i);if(fi>=lx1)break;float a=fi/lx1*6.28318+TH;vec2 c=vec2(cos(a),sin(a))*lx2*.4;float d=length(p-c);
  v+=exp(-abs(d-lx3)/.005)*.6+smoothstep(lx3,lx3-.01,d)*.12;}return v;}
 if(look==195){float y0=-.45;float x=p.x*lx1*.25;float id=floor(x),f=fract(x)-.5;float hg=.3+.9*(.5+.5*sin(TH+h(vec2(id,seed))*6.28))*lx2;float yy=p.y-y0;float ay=yy>0.?yy:-yy*1.6;
  float bar=smoothstep(.3,.2,abs(f))*step(ay,hg)*(1.-ay/hg*.6);return bar*(yy>0.?1.:.3*lx3*(.7+.3*sin(p.y*90.)))+exp(-abs(yy)*30.)*.3+.02;}
 if(look==196){vec2 q=p-vec2(sin(TH)*.3*lx3,1.1);float w=.05+max(-q.y,0.)*lx1*.35;float cone=exp(-q.x*q.x/(w*w))*smoothstep(0.,.2,-q.y);vec2 dq=p*14.+C(1.)*.7;vec2 ci=floor(dq),fd=fract(dq)-.5;
  float dust=exp(-dot(fd,fd)*200.)*step(.82,h(ci+seed));float pool=exp(-pow((p.y+.9)*4.,2.)-q.x*q.x/(w*w))*.4;return cone*(.45+dust*lx2*2.)+pool+.02;}
 if(look==197){float v=0.;for(int i=0;i<4;i++){float fi=float(i);float a=fi*1.7+seed;vec2 c=vec2(cos(a)*1.6,sin(a*1.3)*.9)+C(1.)*.5*vec2(cos(fi),sin(fi*2.))*lx3;float d=length((p-c)*vec2(.7,1.));
  v+=exp(-d*d/(.15+lx1*.5))*(.4+.4*h(vec2(fi,seed)));}float ed=smoothstep(.2,1.3,length(p*vec2(.6,1.)));return v*(1.-lx2*.6+lx2*.6*ed)*.9+.02;}
 if(look==198){float a=lx3*.785398;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*p;float d=max(abs(q.x),abs(q.y));float t=fract(d*lx1*.5-TH/6.28318);
  return exp(-abs(t-.5)*(60.-lx2*50.))*exp(-d*.6)*.9+exp(-d*5.)*.3+.02;}
 if(look==199){float v=.02;for(int i=0;i<3;i++){float fi=float(i);float ta=TH+fi*2.094;float f2=abs(cos(ta))*.9+.05;float rot=fi*1.047;vec2 q=mat2(cos(rot),-sin(rot),sin(rot),cos(rot))*p;
  float R=lx1*(1.-fi*.12);float dd=abs(length(q/vec2(1.,f2))-R)*f2;v+=exp(-dd/(.003+lx2*.01))*(.5+.3*lx3)+exp(-dd*14.)*.08;}return v+exp(-length(p)*6.)*.3*lx3;}
 if(look==200){float R=3.;vec2 c=vec2(0.,-R-.6+lx1);float d=length(p-c)-R;vec2 sq=p*30.;vec2 ci=floor(sq),f2=fract(sq)-.5;float st=exp(-dot(f2,f2)*120.)*step(.93,h(ci+seed))*(.5+.5*sin(TH*2.+h(ci)*6.28))*step(0.,d);
  return exp(-abs(d)/(.004+lx2*.01))*.9+exp(-max(d,0.)*(6.-lx2*4.))*.35+step(d,0.)*.03+st*lx3+.02;}
 if(look==201){float f=fbm(p*.35*lx1+S+o*.25+o2*.1);float g=smoothstep(.2,.8,f);
  return mix(.15,.75,g)*(1.-lx2*.6*smoothstep(.2,.9,abs(p.y)))*(.6+.4*lx3);}
 if(look==202){vec2 c=vec2(0.,lx2-.5);float d=length(p-c);float y=(c.y-p.y)/lx1;float s2=fract(y*lx3*6.-TH/6.28318);float cut=y>0.?step(s2,y*.8):0.;
  return smoothstep(lx1,lx1-.006,d)*(1.-cut)*(.6+.4*(1.-y*.5))+exp(-max(d-lx1,0.)*5.)*.25+.02;}
 if(look==203){float v=.02,ph=fract(TH/6.28318);for(int i=0;i<40;i++){float fi=float(i);if(fi>=lx1)break;float a=fi/lx1*6.28318+h(vec2(fi,seed))*.3;float sp0=.6+.4*h(vec2(fi,seed+1.));float rr=ph*sp0*lx2*1.6;
  vec2 e=vec2(cos(a),sin(a))*rr-vec2(0.,ph*ph*.3);vec2 dd=p-e;v+=exp(-dot(dd,dd)/(.0004+.0012*(1.-ph)))*(1.-ph)*1.2;}return .02+(v-.02+exp(-length(p)/(.05+ph*.3))*(1.-ph)*.6*lx3)*smoothstep(0.,.04,ph);}
 if(look==205){float a=r.x/r.y;vec3 ro=vec3(-.7*el1,-.1,-3.4);vec3 rd=normalize(vec3(p.x*.6,p.y*.6+.03,1.));float yc=cos(.2013*el1),ys=sin(.2013*el1);rd.xz=vec2(rd.x*yc+rd.z*ys,-rd.x*ys+rd.z*yc);rd.xy+=1e-5;
  float cw=2.*a*1.3/max(lx1,1.);float gx=cw*(.04+lx2*.12);float tz0=-ro.z/rd.z;float c=floor((ro.x+rd.x*((-.4-ro.z)/rd.z))/cw);float st=sign(rd.x);float hitT=1e4;float hcol=0.;float hnx=0.;float hd=0.;
  for(int k=0;k<24;k++){float d=.05+.32*lx4*h(vec2(c,seed+7.))+.3*pmMo*(.5+.5*sin(TH+c*.7+h(vec2(c,seed+8.))*1.5));float x0=c*cw+gx*.5,x1=(c+1.)*cw-gx*.5;float tx0=(x0-ro.x)/rd.x,tx1=(x1-ro.x)/rd.x,tz=(-d-ro.z)/rd.z;float ta=min(tx0,tx1),tb=max(tx0,tx1);float tn=max(ta,tz),tf=min(tb,tz0);
  if(tn<tf&&tf>0.){hitT=tn;hcol=c;hnx=ta>tz?-st:0.;hd=d;break;}float tnx=st>0.?tx1:tx0;if(((st>0.?(c+1.)*cw:c*cw)-ro.x)/rd.x>tz0)break;c+=st;}
  if(hitT>1e3)return .006;vec3 hp=ro+rd*hitT;float col=hcol;
  float qy=hp.y+h(vec2(col,seed))*lx4*4.;float tall=1.+floor(h(vec2(col,seed+3.))*3.);float ph=.42*tall;float pid=floor(qy/ph);float fy=fract(qy/ph);float r0=h(vec2(col,pid)+seed);
  float on=smoothstep(1.-lx5-.06,1.-lx5+.06,r0+.22*lx3*sin(TH*(1.+floor(r0*3.))+r0*6.28));float lv=on*(.6+.4*lx3*sin(TH*2.+r0*40.)*sin(TH+r0*9.));
  float sg=.012+lx2*.05;float seam=smoothstep(0.,sg/tall,fy)*smoothstep(1.,1.-sg/tall,fy);
  if(hnx==0.){float ux=(hp.x-(col*cw+gx*.5))/(cw-gx);float e=min(min(ux,1.-ux)*cw,min(fy,1.-fy)*ph);float rim=exp(-e/max(.012,PXL*2.));float inner=1.-pow(clamp(abs(ux-.5)*1.6+abs(fy-.5)*.5,0.,1.),2.);
  return seam*(lv*(.55+.45*inner)+(1.-lv)*(.025+.07*pow(1.-fy,3.)))+rim*(.08+.3*lv)+(1.-seam)*.01;}
  float dz=clamp(-hp.z/max(hd,.01),0.,1.);return seam*(lv*.4*(.3+.7*dz)+.045*(1.-lv))+.01;
  }
 if(look==206){float a=r.x/r.y;vec3 ro=vec3(-.55*el1,-.25,-3.3);vec3 rd=normalize(vec3(p.x*.58,p.y*.58+.06,1.));float yc=cos(.1708*el1),ys=sin(.1708*el1);rd.xz=vec2(rd.x*yc+rd.z*ys,-rd.x*ys+rd.z*yc);rd.xy+=1e-5;
  vec2 cs=vec2(2.*a*1.3/max(lx1,1.),2.7/max(lx2,1.));float gp=.04+lx5*.2;float HA=.06+.08*min(lx3,4.);float HM=.06+HA;float tz0=-ro.z/rd.z;
  float t0=(-HM-ro.z)/rd.z;vec3 q=ro+rd*t0;vec2 c=floor(q.xy/cs);vec2 st=sign(rd.xy);float hitT=1e4;vec3 hn=vec3(0.);vec2 hc=vec2(0.);float hh=0.;
  for(int k=0;k<24;k++){float pz=h(c+seed)*6.28318;float d=.06+HA*(.5+.5*sin(TH*max(1.,floor(lx3))+pz));if(lx3<.5)d=.06+.1*h(c+seed+2.);
  vec3 b0=vec3(c*cs+cs*gp*.5,-d),b1=vec3((c+1.)*cs-cs*gp*.5,0.);vec3 i1=(b0-ro)/rd,i2=(b1-ro)/rd;vec3 tn3=min(i1,i2),tf3=max(i1,i2);float tn=max(max(tn3.x,tn3.y),tn3.z),tf=min(min(tf3.x,tf3.y),tf3.z);
  if(tn<tf&&tf>0.){hitT=tn;hc=c;hh=d;hn=(tn3.z>=tn3.x&&tn3.z>=tn3.y)?vec3(0.,0.,-1.):(tn3.x>tn3.y?vec3(-sign(rd.x),0.,0.):vec3(0.,-sign(rd.y),0.));break;}
  vec2 nb=(c+max(st,0.))*cs;vec2 tt=(nb-ro.xy)/rd.xy;if(min(tt.x,tt.y)>tz0)break;if(tt.x<tt.y)c.x+=st.x;else c.y+=st.y;}
  if(hitT>1e3)return .006;vec3 hp=ro+rd*hitT;float col=hc.x,row=hc.y;
  float w=sn(vec2(col*.22,row*.3)+C(1.)*.9+seed);float on=smoothstep(.62-lx4*.4,.66-lx4*.4,w);float lv=on*(.65+.35*h(hc+seed+1.));
  vec2 uq=((hp.xy-hc*cs)/cs-gp*.5)/(1.-gp);
  if(hn.z<-.5){vec2 ew=min(uq,1.-uq)*cs*(1.-gp);float e=min(ew.x,ew.y);float rim=exp(-e/max(.012,PXL*2.));float inner=1.-pow(clamp(length(uq-.5)*1.3,0.,1.),2.);
  return lv*(.55+.45*inner)+(1.-lv)*(.02+.07*pow(1.-uq.y,3.))+rim*(.09+.32*lv);}
  float dz=clamp(-hp.z/max(hh,.01),0.,1.);return lv*.45*(.3+.7*dz)+(hn.y>.5?.13:hn.y<-.5?.015:.05)*(1.-lv*.5);
  }
 if(look==207){vec2 q=p-vec2(0.,-1.1+lx2*.6);float a=atan(q.x,q.y),d=length(q);float u=a/(lx4*2.2+.01)*lx1;float id=floor(u);float f=fract(u)-.5;float r0=h(vec2(id,seed));
  float t=fract(r0*7.+PH()*(1.+floor(r0*2.)));float head=t*3.2;float tail=lx3*1.6*(.5+r0);float band=smoothstep(head-tail,head,d)*smoothstep(head+.04,head,d);
  float kk=40.+r0*120.;float cpx=d*(lx4*2.2+.01)/lx1*(1./PXL)/sqrt(kk/40.);float w=mix(1.77/sqrt(kk),exp(-f*f*kk),smoothstep(.8,3.,cpx));float mask=smoothstep(1.57*lx4+.3,1.57*lx4,abs(a));
  return mask*band*w*(1.-t*.55)*1.5+mask*exp(-d*1.6)*lx5*.45+.015;
  }
 if(look==208){float a=r.x/r.y,v=.02;for(int i=0;i<14;i++){float fi=float(i);if(fi>=lx1)break;float x=(fi+.5)/lx1*2.*a-a;float r0=h(vec2(fi,seed));vec2 o=vec2(x,1.25);float ang=(x/a)*-.35+sin(TH*(1.+floor(r0*2.))+r0*6.28)*lx3*.5;
  vec2 dir=vec2(sin(ang),-cos(ang));vec2 q=p-o;float t=dot(q,dir);if(t<0.)continue;float d=abs(dot(q,vec2(dir.y,-dir.x)));float w=.015+t*lx2*.13;v+=exp(-d*d/(w*w))*exp(-t*(1.15/lx5))*(.65+.35*sin(TH+r0*20.));}
  float fog=.6+.8*fbm(p*1.3+o*.35+S);return v*mix(1.,fog,lx4)+.02;
  }
 if(look==209){float a=r.x/r.y;float ed=lx1*a+(p.y-lx2)*lx4*.35+sin(TH)*.015*FL;float e=smoothstep(.005+lx5*.25,-.005-lx5*.25,p.x-ed);float wall=clamp((ed-p.x)/(a+ed),0.,1.);
  float g=mix(.25,1.,pow(1.-wall,1.5))*(.65+.35*smoothstep(lx2,1.,p.y)+.1*sin(TH+p.y*2.)*FL);float up=step(lx2,p.y);float fl=(1.-up)*exp((p.y-lx2)*(3.2-lx3*2.))*exp(-abs(p.x-ed*.6)*(1.6-lx3))*e;
  return up*e*g+fl*.9+(1.-e)*up*exp(-(p.x-ed)*(5.-lx3*4.))*lx3*.22+.012;
  }
 if(look==210){vec2 q=p-C(1.)*lx5*.06*FL;float d0=length(q);float d=d0-lx1;vec2 nn=q/max(d0,1e-3);float ang=TH*lx5*.0+1.5708;vec2 L=vec2(cos(ang)+C(1.).x*lx5*.6,sin(ang));L=normalize(L);float top=.5+.5*dot(nn,L);
  float rim=exp(-abs(d)/(.006+lx2*.04))*pow(top,1.+lx3*7.);float outer=exp(-max(d,0.)*(7.-lx4*5.))*(.25+.75*top)*lx4;float inner=step(d,0.)*exp(d*(9.-lx4*6.))*(.15+.85*pow(1.-top,2.))*.55;
  return rim*1.25+outer*.8+inner+.01;
  }
 if(look==211){float cy=lx4+lx2;vec2 q=vec2(p.x,p.y-cy);float dd=rbox(q,vec2(lx1,lx2),.01);float inner=smoothstep(.006,-.006,dd)*(.75+.25*sin(TH+p.y*2.)*FL*.5);float glow0=exp(-max(dd,0.)*(9.-lx3*7.))*lx3*.7+exp(-max(dd,0.)*40.)*.5;
  float refl=0.;if(p.y<lx4){float ry=2.*lx4-p.y;float wob=(sin(p.y*50.+TH*2.)*.01+sn(vec2(p.x*3.,p.y*14.)+C(1.)*.3)*.03)*min(FL,3.);float d2=rbox(vec2(p.x+wob,ry-cy),vec2(lx1,lx2),.01);refl=exp(-max(d2,0.)*(6.-lx3*3.))*exp((p.y-lx4)*4.)*lx5;}
  return p.y<lx4?refl+.012:min(1.2,inner+glow0)+.012;
  }
 if(look==212){vec2 c0_=vec2(0.,lx3+sin(TH)*.02*FL);vec2 q=(p-c0_)/vec2(lx1,lx2);float d=(length(q)-1.)*lx2;float disc=smoothstep(.004,-.004,d);float pool=exp(-max(d,0.)*(8.-lx4*6.))*lx4*.75;
  float hz=-.6;float fl=p.y<hz?exp(-abs(p.x)*1.6/lx1)*exp((p.y-hz)*(2.6-lx5))*lx5*.6:0.;float room=.05+.08*exp(-length(p-c0_)*1.3);
  return disc*.98+(1.-disc)*(pool+room)+fl;
  }
 if(look==213){float v=.02;for(int i=0;i<5;i++){float fi=float(i);if(fi>=lx1)break;float x=(fi-(lx1-1.)*.5)*lx2*2.05;float sk=(fi-(lx1-1.)*.5)*lx3*.55;vec2 q=p-vec2(x,-.12);q.y/=1.+q.x*sk;float dd=rbox(q,vec2(lx2,lx2*1.25),.012);float m=smoothstep(.006,-.006,dd);
  float rr=length(q/vec2(lx2,lx2*1.25));float core=mix(1.,smoothstep(.0,.7,rr+.22*sin(TH+fi*2.)*FL),lx4);float heat=(.45+.55*core)*(.85+.15*sin(TH*2.+fi*4.));v=max(v,m*heat);v+=(1.-m)*exp(-max(dd,0.)*(7.-lx5*5.))*lx5*.14;}
  return v+(p.y<-.72?exp((p.y+.72)*4.)*lx5*.28:0.);
  }
 if(look==214){float gap=(.5+.5*C(1.).x)*lx2*.34*FL;vec2 a1=p-vec2(-lx1-gap,0.),a2=p-vec2(lx1+gap,0.);float d1=rbox(a1,vec2(lx1),.015),d2=rbox(a2,vec2(lx1),.015);float m1=smoothstep(.006,-.006,d1),m2=smoothstep(.006,-.006,d2);
  float g1=exp(-dot(a1,a1)/(lx1*lx1*(.25+lx4))),g2=exp(-dot(a2,a2)/(lx1*lx1*(.25+lx4)));float near=1.-smoothstep(0.,.6,gap/max(lx2*.34,.01));float seam=exp(-abs(p.x)*(30.-lx3*22.))*exp(-p.y*p.y/(lx1*lx1))*(.25+near)*lx3*1.2;
  return (m1*g1+m2*g2)*(.9+near*.2)+.08*(m1+m2)+seam*(m1+m2+.2)+exp(-max(min(d1,d2),0.)*5.)*.14+(p.y<-lx1-.1?exp((p.y+lx1+.1)*5.)*lx5*.5:0.)+.012;
  }
 if(look==215){float v=.015;for(int i=13;i>=0;i--){float fi=float(i);if(fi>=lx1)continue;float dp=fi/max(lx1-1.,1.);float sc=1./(1.+dp*lx2*2.6);float cx=mix(-1.1,.95,dp*.9+.05)*sc+.1;vec2 q=(p-vec2(cx,-.05*sc))/sc;float w=.24+.1*lx2;float dd=rbox(q,vec2(w,lx5),.01);float m=smoothstep(.01,-.01,dd);
  float t=fract(q.y*(1.5+lx3*5.)-PH()*lx4+dp*.8);float st=exp(-pow((t-.5)/(.08+lx3*.18),2.));float lit=.05+st*(.5+.5*sin(TH*lx4+dp*6.28+q.x*1.5))*(1.-dp*.45);v=mix(v,lit,m*.86);v+=m*exp(-abs(abs(q.x)-w)*60.)*.1;}return v;
  }
 if(look==216){float x=p.x+sin(p.y*1.3+TH)*.15*FL;float cen=sin(x*(.7+lx2)+TH+seed)*.42*(.5+lx2)+sin(x*2.3*lx2-TH)*.2*lx2;float wid=lx3*(.55+.45*sin(x*(1.1+lx5*2.)+TH*(lx5>.01?1.:0.)+1.));float t=(p.y-cen)/max(abs(wid),.05);float m=smoothstep(1.03,.97,abs(t));
  float ln=.5+.5*cos(t*lx1*.5+sin(x*2.)*lx5*5.);float sh=pow(1.-t*t*.9,1.2);float spec=exp(-pow((t-.35*sin(x*1.7+TH))*3.,2.))*lx4;
  return m*(.12+.62*sh*(.35+.65*ln)+spec*.75*(.5+.5*ln))+.018;
  }
 if(look==217){float cy=sin(p.x*1.6+TH)*lx3*.6;float wd=cos(p.x*lx2*2.+TH)*lx4;float t=(p.y-cy)/(abs(wd)+.012);float m=smoothstep(1.02,.96,abs(t));float ln=pow(.5+.5*cos(t*lx1*.5+p.x*5.),1.5);float flip=sign(wd);
  float sh=mix(1.,.45+.55*abs(wd)/lx4*(.75+.25*flip),lx5);return m*(.14+.74*ln*sh*(1.-t*t*.35))+exp(-abs(p.y-cy)*3.5)*.06+.012;
  }
 if(look==218){float an=lx3*.0174533+sin(TH)*.07*FL;vec2 q=mat2(cos(an),-sin(an),sin(an),cos(an))*p;q.y/=1.-lx2*.72;vec2 wr=vec2(fbm(p*.9+S+o*.4),fbm(p*.9+S+7.-o*.4))-.5;q+=wr*lx4*.9;float d=length(q)/lx1;
  float ring=exp(-pow((d-1.)*2.1,2.));float bg=mix(.9,.3,smoothstep(.2,1.9,d));float core=smoothstep(.25+lx5*.45,.1,d);return clamp(bg*.85*(1.-ring*.3)+ring*.35,0.,1.)*(1.-core*.97)+exp(-abs(d-(.25+lx5*.45))*30.)*.45+.012;
  }
 if(look==219){float a=r.x/r.y;float v=.03;float sp0=a*1.55/lx1;float W=sp0*(1.+lx4*2.);for(int i=0;i<16;i++){float fi=float(i);if(fi>=lx1)break;float t=fi/max(lx1-1.,1.);float cx=(t-.5)*(a*1.55-W*.0)+sin(TH+fi*.45)*lx5*.05;vec2 q=p-vec2(cx,sin(TH+fi*.45)*lx5*.06);float rd=min(W,lx2)*lx3*.95;float dd=rbox(q,vec2(W*.5,lx2),max(rd,.01));float m=smoothstep(.006*PXK,-.006*PXK,dd);
  float g=mix(.2,1.,t)*(.72+.28*sin(q.y*2.+fi*.6+TH));float sh=1.-.45*smoothstep(0.,W,q.x+W*.5);v=mix(v,g*sh,m*.84);v+=m*exp(-abs(q.x+W*.5)*50.)*.11;}return v;
  }
 if(look==220){vec2 q=p;float d=length(q);float a=atan(q.y,q.x)+TH/lx1;float m0=abs(cos(a*lx1*.5));float pet=pow(m0,mix(.5,4.,lx4));float op=lx3*(.72+.28*sin(TH));float R0=lx2*(.15+.85*op*pet);float e=d-R0;float body=smoothstep(.02,-.02,e);
  float grad=clamp(d/max(R0,.02),0.,1.);float sheen=pow(1.-abs(sin(a*lx1*.5)),4.)*exp(-pow((grad-.62)*3.2,2.));float rimL=exp(-abs(e)*28.);
  return body*(.2+.34*grad+sheen*.72)+rimL*.34+exp(-max(e,0.)*7.)*.28+exp(-d*(14.-lx5*11.))*lx5*.55+.01;
  }
 if(look==221){float a=atan(p.y,p.x);float rr=lx1*(1.+lx3*.42*(sn(vec2(cos(a),sin(a))*1.6+C(1.)*.65+seed)-.5));float d=length(p)/rr;float m=smoothstep(1.005,.985,d);float z=sqrt(max(0.,1.-d*d));vec2 w=vec2(fbm(p*1.4+S+o*lx4),fbm(p*1.4+S+4.-o*lx4));
  float th0=z*1.4+fbm(p*2.+w*2.)*lx4*2.2;float film=.5+.5*sin(th0*lx2+w.x*5.);return m*(.16+.68*film*(.5+.5*z)+pow(z,14.)*.2)+exp(-abs(d-1.)*22.)*lx5*.55+.018;
  }
 if(look==222){float f=0.;vec2 g=vec2(0.);for(int i=0;i<8;i++){float fi=float(i);if(fi>=lx1)break;float r0=h(vec2(fi,seed)),r1=h(vec2(fi,seed+4.));vec2 c_=vec2(cos(TH+r0*6.28)*(.3+r1*.9),sin(TH*(1.+floor(r1*2.))+r1*6.28)*(.2+r0*.5))*lx3*1.2;vec2 q=p-c_;float dd=dot(q,q)+.003;float s2=lx2*lx2*(.45+r1*.6);f+=s2/dd;g+=-2.*q*s2/(dd*dd);}
  float m=smoothstep(.97,1.03,f);vec2 nn=g/max(length(g),1e-3);float rf=clamp(1.-1./max(f,1.),0.,1.);float bd=.5+.5*sin(rf*lx4*6.283+nn.y*2.5+nn.x);return m*(.08+.82*pow(bd,1.5)*(.45+.55*rf))+exp(-abs(f-1.)*7.)*lx5*.42+.015;
  }
 if(look==223){float x=p.x*lx1+sin(p.y*1.2+TH)*.1*FL;float yc=lx4+sin(x*1.8+TH+seed)*.26+sin(x*3.7-TH)*.09;float dy=p.y-yc;float up=exp(-max(dy,0.)*(4.5-lx3*3.8))*smoothstep(-.03,.02,dy);float low=exp(min(dy,0.)*20.);float ry=sn(vec2(x*lx2*.5,seed)+vec2(sin(TH+x)*.5*lx5,0.));float ry2=sn(vec2(x*lx2*1.3,seed+3.)-vec2(cos(TH)*.5*lx5,0.));
  return (up*(.3+.7*pow(ry,1.6)*(.6+.8*ry2))+low*.5*smoothstep(.0,.5,dy+.5))*(.75+.35*fbm(vec2(x*.7,p.y*.3)+S+o*.4))+.012;
  }
 if(look==224){float a=r.x/r.y;float rw=floor((p.y+1.)*.5*lx1);float tq=floor(PH()*lx4*6.)/max(lx4*6.,1.);float r0=h(vec2(rw,seed));float off=(h(vec2(rw,tq*17.+seed))-.5)*lx3*.5;float wob=sin(rw*.32+TH)*.12*lx3;float x=p.x+off+wob;float bd=smoothstep(lx2*a+.05,lx2*a-.05,abs(x));
  float s0=sn(vec2(x*2.2+rw*.03,rw*.02)+C(1.)*.5+seed);s0=smoothstep(.2,.8,s0);float cb=.5+.5*sin(s0*14.*(.3+lx5)+rw*.14);return bd*(.06+.98*mix(s0,cb,lx5))+.012;
  }
 if(look==225){float a=r.x/r.y,v=0.;float env=exp(-p.y*p.y*.55);for(int i=0;i<18;i++){float fi=float(i);if(fi>=lx1)break;float u=(fi+.5)/lx1;
  float cx=(u*2.-1.)*a*.94+sin(TH+u*2.4)*lx3*.35*a/lx1;float x=p.x-cx+sin(p.y*1.5+u*1.8+TH)*lx4*.14;
  float w=(a/lx1)*(.14+lx2*.55);float g=exp(-x*x/(w*w));float core=exp(-x*x/(w*w*.05));float b=.62+.38*sin(TH-u*4.4);
  v+=(g*.62+core*(.15+.75*lx5))*b;}
  v=1.-exp(-v*env*1.35);return v*.95+.012;
  }
 if(look==226){vec2 w=vec2(fbm(p*1.1+S+o*.3),fbm(p*1.1+S+6.-o*.3))-.5;vec2 q=p+w*lx4*1.1;float d1=length(q-vec2(.05,.3)*lx3)-.28*lx3;float d2=rbox(q-vec2(0.,-.45)*lx3,vec2(.52,.5)*lx3+.01,.3*lx3+.01);float f=min(d1,d2)-(.25*sn(q*2.+S))*lx3;float u=f*lx1-PH()*2.;float l=abs(fract(u)-.5);float ln=smoothstep(lx2*.5+.03,lx2*.5-.03,l);
  return ln*exp(-max(f,0.)*(.2+lx5*3.))*(step(0.,f)*.95+.05*step(f,0.))+step(f,0.)*.018+.012;
  }
 if(look==227){float a=r.x/r.y;float nx=p.x/a;float sc=1.-lx2*.55*pow(1.-abs(nx),1.5);float xp=sign(nx)*pow(abs(nx),1.+lx5*.9);vec2 q=vec2(xp*a,p.y/sc);vec2 g=vec2(q.x,q.y)*lx1*.5;vec2 id=floor(g),f=fract(g)-.5;float bar=sn(vec2(id.x/lx1*lx4,seed))*.55+.45*(.5+.5*sin(id.x/lx1*lx4*3.+TH));float vert=exp(-pow((q.y-sin(id.x*.18+TH)*.18)*1.25,4.))*smoothstep(1.32,1.,abs(q.y));float b=clamp(pow(bar,1.1)*1.7,0.,1.)*vert*(1.-.4*lx2*pow(1.-abs(nx),2.));float R0=.5*lx3*(.3+.7*sqrt(clamp(b,0.,1.)));
  return smoothstep(R0+.09*PXK,R0-.09*PXK,length(f))*(.14+.95*b)+.012;
  }
 if(look==228){float yc=-.2;float x=p.x,y=p.y-yc;float ry=max(y,0.);float d=length(vec2(x,ry))-lx2;float ins=smoothstep(.006,-.006,d);float u=d*lx1*.75;float row=floor(u);float rq=lx2+max(row+.5,0.)/(lx1*.75);float along=y>0.?atan(x,y)*rq/.75:sign(x)*rq*2.09+y/.75;float dir=mod(row,2.)<.5?1.:-1.;float L=.12+lx3*.65;float per=floor(6./L);float aa=along/L+PH()*lx4*dir*per;float id=floor(mod(floor(aa),per)+.5);
  float r0=h(vec2(id,row)+seed);float on=step(1.-lx5,r0);float fx=fract(aa),fy=fract(u);float m=smoothstep(0.,.05,fx)*smoothstep(1.,.95,fx)*smoothstep(.1,.18,fy)*smoothstep(.9,.82,fy);return (1.-ins)*m*(.04+on*(.45+.55*r0))*(.72+.28*sin(row*.8+TH))+.01;
  }
 if(look==229){vec2 q=p-vec2(.1,-.25);float d=length(q);float a=atan(q.y,q.x);float rl=log(d+.07);float w=a/6.28318*lx1+sn(vec2(rl*2.,seed))*.45;float sp0=floor(w);float rr=rl*lx2/2.+h(vec2(sp0,seed))*.8;float rg=floor(rr);vec2 ii=vec2(sp0,rg);float r0=h(ii+seed);
  float ex=min(min(fract(w),1.-fract(w))/(d*.55+.06),min(fract(rr),1.-fract(rr)));float crack=exp(-ex*(70.-lx3*50.));float sw=.5+.5*cos(a*2.+r0*2.-TH);return (.06+.42*pow(sw,1.+lx4*5.)*r0)*(1.-crack*.75)+crack*(.45+.55*r0)*lx3*1.4+exp(-d*(9.-lx5*7.))*lx5*.55+.012;
  }
 if(look==230){float an=lx2*.0174533+sin(TH)*lx5*.08;vec2 dr=vec2(cos(an),sin(an)),nr=vec2(-dr.y,dr.x);float u=dot(p,nr),t=dot(p,dr);float k=mix(1.6,.1,lx3);float s0=fbm(vec2(u*lx1*2.,t*k)+S+vec2(0.,o.x*.4));float s1=fbm(vec2(u*lx1*7.,t*k*.6)+S+3.-vec2(0.,o.y*.5));float bl=0.;for(int i=0;i<7;i++){float fi=float(i);if(fi>=lx4)break;float cu=((fi+.5)/lx4*2.-1.)*.95+sin(TH+fi*2.)*lx5*.14;bl+=exp(-pow((u-cu)*(3.2+lx4*.5),2.))*(.65+.35*h(vec2(fi,seed)));}
  return clamp(bl,0.,1.2)*(.2+.65*s0+.45*s1*s1)*exp(-t*t*.12)+.012;
  }
 if(look==231){vec2 q=p-vec2(0.,lx3);float d=length(q);float a=atan(q.y,q.x);float u=a/6.28318*lx1+d*lx2*2.5+PH()*lx5;float f=fract(u);float blade=pow(f,1.+lx4*5.)*smoothstep(1.,.97,f);float falloff=exp(-d*(.5+lx4*.55));return blade*falloff*(.8+.2*sin(a*3.+TH))+exp(-d*12.)*.1+.012;
  }
 if(look==232){float k=lx1*.5;float y=(p.y+1.)*k;float rw=floor(y);float f=fract(y);float ph=sin(p.x*lx2+rw*lx4*.45+TH);float lit=pow(.5+.5*ph,1.+lx5*6.);float gr=mix(.25,1.,f);float m=smoothstep(0.,.04,f-lx3*.45)*smoothstep(1.,.96,f);return m*(.05+.92*lit*gr)+.01;
  }
 if(look==233){float ca=cos(.65),sa=sin(.65);vec2 q=mat2(ca,-sa,sa,ca)*p;q.y/=1.-lx4*.6;float d=length(q);float a=atan(q.y,q.x);float sw=a*lx1+log(d+.03)*lx2*5.-TH*lx1;float s0=pow(.5+.5*cos(sw),1.+(1.-lx5)*7.);float env=smoothstep(.05,.45,d)*exp(-d*.8);float ring=exp(-abs(d-lx3)*120.);float ho=smoothstep(lx3*.92,lx3*.75,d);
  return (s0*env*(1.-ho)+ring*.85+exp(-abs(d-lx3)*10.)*.25*(1.-ho))+.015;
  }
 if(look==234){float v=.01;for(int i=0;i<6;i++){float fi=float(i);if(fi>=lx5)break;float tt=fract(PH()+fi/lx5);float yp=lx1+(tt-.5)*lx2*2.4;float pers=1.+(p.y-yp)*.2;vec2 ff=vec2(p.x/pers*1.2,yp*2.+fi*3.)+S;float nz=fbm(ff+o*.3);float e=p.y-yp-(nz-.5)*lx3*.9;float fade=sin(tt*3.14159);v+=exp(-abs(e)/(.0045+lx4*.05))*fade*(.3+.9*nz)+exp(-abs(e)*5.)*.1*fade*lx3;}return v;
  }
 if(look==235){float a=r.x/r.y;float e=floor(lx5+.5);float d=e<.5?p.y+1.:e<1.5?1.-p.y:e<2.5?(p.x+a)/a:(a-p.x)/a;float u=e<1.5?p.x/a:p.y;
  float br=1.+lx3*.22*sin(TH)*FL;float hgt=lx1*1.5*br;float sw=(sin(TH*2.+u*1.7)*.6+sin(TH+u*3.1)*.4)*lx4*.07*FL;
  float x=(d+sw)/hgt;float f=clamp(1.-x,0.,1.);float v=mix(f,f*f*(3.-2.*f),lx2);
  v*=1.+.05*lx2*(sn(vec2(u*2.+seed,d*2.5+seed))-.5);
  return v*.92+.01;
  }
 if(look==236){float an=radians(lx1)+sin(TH)*lx3*.45*FL;vec2 dir=vec2(cos(an),sin(an));float t=dot(p,dir)/lx2+sin(TH*2.)*lx4*.35*FL;
  float v=clamp(.5+.5*t,0.,1.);v=mix(v,v*v*(3.-2.*v),lx5);
  return v*.72+.02;
  }
 if(look==237){if(jmpN>.5){float jn=floor(jmpN+.5),jt=PH()*jn,js=floor(jt),jq=mod(js-1.+jn,jn),jf=smoothstep(0.,.1,fract(jt));vec3 jo=mix(vec3(h(vec2(jq,seed+3.)),h(vec2(jq,seed+9.)),h(vec2(jq,seed+15.))),vec3(h(vec2(js,seed+3.)),h(vec2(js,seed+9.)),h(vec2(js,seed+15.))),jf)-.5;float jr=jo.z*1.6*jmpD;p=mat2(cos(jr),-sin(jr),sin(jr),cos(jr))*p*(1.+jo.z*.3*jmpD)+jo.xy*2.2*jmpD;}vec2 q=p*1.1;vec2 w=vec2(fbm(q*1.3+MOVC*CR(PH())*.065*lx2+seed),fbm(q*1.3+5.+MOVC*CR(PH()*2.).yx*.032*lx2+seed));q+=(w-.5)*1.2;
  float ink=smoothstep(.35,.75,fbm(q*1.6+seed));return .07+ink*.7*lx1+exp(-length(p-vec2(-.8,.4))*1.5)*lx3*.25;
  }
 if(look==238){float a=r.x/r.y;vec2 hf=vec2(mix(.5,.9,lx1)*a,mix(.3,.55,lx1));float d=length(max(abs(p)-hf+.06,0.))-.06;float pm=smoothstep(.01,-.01,d);
  vec2 g=(p*540.+vec2(r.x/r.y*540.,540.));float sc=mix(1.,.6+.4*sin(g.y*2.2),lx2*.7);float sw=exp(-abs(p.x-MOV*EO(PH())*hf.x*1.2)*2.)*lx3*.3;
  return .06+pm*(.22+sw)*sc+exp(-abs(d)*8.)*lx4*.3;
  }
 if(look==239){float a=r.x/r.y;vec2 hf=vec2(mix(.5,.9,lx1)*a,mix(.3,.55,lx1));float d=length(max(abs(p)-hf+.06,0.))-.06;float pm=smoothstep(.01,-.01,d);
  vec2 q=p*1.1+MOVC*CR(PH())*.05;float ink=smoothstep(.35,.75,fbm(q*1.6+seed));return .06+ink*.5*lx2*(1.-pm*.4)+pm*.15;
  }
 if(look==240){float a=r.x/r.y;float nb=floor(lx1+.5);float v=.04;for(int i=0;i<7;i++){float fi=float(i);if(fi>=nb)break;vec2 src=vec2((fi-(nb-1.)*.5)*.45*a,1.25);float ang=-1.5708+(fi-(nb-1.)*.5)*.22+MOV*EO(PH()+fi*.06)*.25*lx4;
  vec2 d=p-src;float an=atan(d.y,d.x)-ang;an=atan(sin(an),cos(an));v+=smoothstep(.13,.0,abs(an))*exp(-length(d)*.8)*.5;}
  vec2 g=(p*540.+vec2(r.x/r.y*540.,540.));return v*mix(1.,.6+.4*sin(g.y*2.2),lx3*.6)*(1.-smoothstep(.35,.75,fbm(p*1.6+MOVC*CR(PH())*.065+seed))*lx2*.5);
  }
 if(look==241){vec2 q=p*1.1+MOVC*CR(PH())*.05*lx2;float ink=smoothstep(.35,.75,fbm(q*1.6+seed));float ink2=smoothstep(.35,.75,fbm(q*1.5+7.+seed));
  return .07+(ink+ink2)*.4*lx1+exp(-length(p-vec2(0.,.9))*1.4)*lx3*.25;
  }
 if(look==242){vec2 g=(p*540.+vec2(r.x/r.y*540.,540.));float v=.06+exp(-length((p-vec2(0.,.1))*vec2(.8,1.))*1.5)*lx1*1.1;v*=mix(1.,.6+.4*sin(g.y*2.4),lx2*.7);
  float bar=exp(-abs(p.y-((ES(PH()*2.)*2.-1.)*MOV)*1.3)*4.)*lx3*.25;return v+bar;
  }
 if(look==243){float a=r.x/r.y;float nc=floor(lx1+.5);float v=.05;for(int i=0;i<9;i++){float fi=float(i);if(fi>=nc)break;float x=(fi/(nc-1.)-.5)*1.7*a;v+=exp(-abs(p.x-x)/.09)*(.6+.4*EB(PH()*(1.+mod(fi,2.))+fi*.08))*.5;}
  return v*(1.-smoothstep(.35,.75,fbm(p*1.6+MOVC*CR(PH())*.065+seed))*lx2*.5);
  }
 if(look==244){vec2 q=p*1.1+MOVC*CR(PH())*.05;float ink=smoothstep(.35,.75,fbm(q*1.6+seed))*lx1;float L=exp(-length(p-vec2(.3,.3))*1.3)*lx3;
  return .06+ink*.5+L*.4;
  }
 if(look==245){float v=.06;for(int i=0;i<3;i++){float fi=float(i);float y=(fi-1.)*mix(.35,.55,lx1);float bm=smoothstep(.01,-.01,abs(p.y-y)-.1);v+=bm*(.15+exp(-abs(p.x-((ES(PH()+fi*.07)*2.-1.)*MOV)*1.6)*2.)*lx3*.3);}
  vec2 g=(p*540.+vec2(r.x/r.y*540.,540.));return v*mix(1.,.6+.4*sin(g.y*2.2),lx2*.6);
  }
 if(look==246){float R0=mix(.45,.8,lx2);float d=length(p);float ring=exp(-pow((d-R0)*9.,2.))*.6;float v=.05+ring;float nl=floor(lx1+.5);
  for(int i=0;i<4;i++){float fi=float(i);if(fi>=nl)break;float an=1.5708+fi*1.5708+.785;vec2 c0=vec2(cos(an),sin(an))*R0;v+=exp(-length(p-c0)*6.)*.8;}
  return v*(1.-smoothstep(.35,.75,fbm(p*1.6+MOVC*CR(PH())*.05+seed))*lx3*.5);
  }
 if(look==247){float v=.05+exp(-length(p*vec2(.7,1.))*1.6)*lx1*.8;v+=smoothstep(.06,.0,abs(p.y+.62)-.1)*lx3*.2;return v*(1.-smoothstep(.35,.75,fbm(p*1.6+MOVC*CR(PH())*.05+seed))*lx2*.5*smoothstep(.2,.9,length(p)));
  }
 if(look==248){float a=r.x/r.y;vec2 hf=vec2(mix(.45,.8,lx1)*a,mix(.25,.45,lx1));float d=length(max(abs(p)-hf+.05,0.))-.05;float pm=smoothstep(.01,-.01,d);
  float v=.05+exp(-length(p-vec2(-.5*a,.4))*1.4)*.6+exp(-length(p-vec2(.6*a,-.4))*1.4)*.45;return v*(1.-pm*.4)+pm*.18+exp(-abs(d)*10.)*lx4*.3;
  }
 if(look==249){return pfield(p);
  }
 if(look==250){return pfield(p);
  }
 if(look==251){return pfield(p);
  }
 if(look==252){return pfield(p);
  }
 if(look==253){return pfield(p);
  }
 if(look==254){return pfield(p);
  }
 if(look==255){return .06+.55*smoothstep(.3,.85,fbm(p*1.3+seed));
  }
 if(look==256){return .05+.4*smoothstep(-.4,.9,p.y);
  }
 if(look==257){float S0=.42+.35*lx1,W0=.025+.06*lx2;vec2 cp=p-vec2(0.,-.05);float d=xcross(cp,S0,W0);return .03+.7*smoothstep(.006*PXK,-.006*PXK,d)+.25*exp(-max(d,0.)/(.05+lx3*.2))*lx3+.06*exp(-length(cp-vec2(0.,S0*.38))*(2.6-lx4*1.3))*lx4;
  }
 if(look==258){float S0=.42+.35*lx1,W0=.03+.07*lx2;vec2 cp=p-vec2(0.,-.08);float d=xcross(cp,S0,W0);float body=smoothstep(.004*PXK,-.004*PXK,d);vec2 ls=vec2(0.,S0*.38+.04);return .03+(.15+.55*exp(-length(cp-ls)*(2.4-lx3*1.4)))*(1.-body)*(.6+.4*lx3);
  }
 if(look==259){return .05+.6*exp(-length(p)*1.3);
  }
 if(look==260){return .05+.6*smoothstep(.15,0.,abs(length(p)-.6));
  }
 if(look==261){return .1+.5*smoothstep(-.5,.5,sin(p.x*2.)*cos(p.y*1.6));
  }
 if(look==262){return .05+.6*smoothstep(.12,0.,abs(length(p*vec2(.6,1.))-.5));
  }
 if(look==263){return .05+.5*step(abs(p.y),.7);
  }
 if(look==264){return .05+.5*smoothstep(.1,-.5,p.y);
  }
 if(look==265){return .05+.5*smoothstep(.1,-.5,p.y);
  }
 if(look==266){return .05+.6*exp(-length(p)*1.4);
  }
 if(look==267){float tA=6.28318*APH;float yw=sin(tA)*.45*lx4;vec3 ro=vec3(sin(yw)*2.7,.95+sin(tA*2.)*.15*lx4,-cos(yw)*2.7);vec3 rd=tdirB(p,ro,vec3(0.,.2,0.),1.8);float an=.55*px4*sin(tA)+.25;ro.xz=brot(ro.xz,an);rd.xz=brot(rd.xz,an);float tl=.1*px4*sin(tA*2.);ro.yz=brot(ro.yz,tl);rd.yz=brot(rd.yz,tl);float tz=-ro.z/(abs(rd.z)>1e-4?rd.z:1e-4);vec2 hq=(ro+rd*tz).xy;float s0=.7+.5*px1,w0=.07+.12*px2;vec2 e1=abs(hq)-vec2(w0,s0),e2=abs(hq-vec2(0.,s0*.38))-vec2(s0*.62,w0);float d2=min(length(max(e1,0.))+min(max(e1.x,e1.y),0.),length(max(e2,0.))+min(max(e2.x,e2.y),0.));return .03+.65*smoothstep(.02,-.02,d2)*step(0.,tz)+.15*exp(-max(d2,0.)*6.);
  }
 if(look==268){return .05+.5*smoothstep(-.3,.9,p.y);
  }
 if(look==269){return .06+.4*exp(-pow((p.y+.4-sin(p.x*.4)*.15)/.6,2.));
  }
 if(look==270){return .05+.5*exp(-abs(p.y)*2.);
  }
 if(look==271){return .05+.5*smoothstep(.3,.8,fbm(p*1.2+seed));
  }
 if(look==272){float dd=abs(max(abs(p.x)/1.4,abs(p.y))-.55);return .05+.6*exp(-dd*12.)+.2*exp(-length(p)*2.);
  }
 if(look==273){return .05+.5*smoothstep(.3,.9,.5+.5*sin(p.x*9.))*exp(-abs(p.y)*1.5);
  }
 if(look==274){return .05+.6*exp(-abs(length(p-vec2(0.,-2.6))-2.2)*6.);
  }
 if(look==275){return .05+.45*exp(-abs(p.x)*1.5)*smoothstep(-1.,.6,p.y);
  }
 if(look==276){return .05+.4*(.5+.5*sin(p.x*40.))*smoothstep(1.,-.5,abs(p.x))+.2*smoothstep(-.4,-.9,p.y);
  }
 if(look==277){return .05+.5*smoothstep(-.4,.1,p.y)*smoothstep(.5,.0,p.y)+.3*smoothstep(-.1,-.5,p.y);
  }
 if(look==278){return .05+.6*exp(-abs(length(p*vec2(1.,2.2))-.55)*6.)*(1.-smoothstep(.25,.2,length(p)));
  }
 if(look==279){return .05+.5*smoothstep(-.6,.6,p.y)*(.5+.5*sin(p.x*6.));
  }
 if(look==280){return .05+.5*smoothstep(.2,-.3,p.y)*(.6+.4*fbm(p*2.+seed))+.3*exp(-length(p-vec2(.25,.15))*3.);
  }
 if(look==281){return clamp(dot(cl_ceiling(p,APH,2.5+px1*5.,px2,px3,px4,px5,lx4,px6,lx3,lx2),vec3(.3,.59,.11))*.55,0.,1.);
  }
 if(look==282){return clamp(dot(cl_ceiling(p,APH,2.5+px1*5.,px2,px3,px4,px5,lx4,px6,lx3,lx2),vec3(.3,.59,.11))*.55,0.,1.);
  }
 if(look==283){return .1+.5*step(max(abs(p.x),abs(p.y)),.9);
  }
 if(look==284){return .1+.5*(.5+.5*sin(length(p)*30.));
  }
 if(look==285){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==286){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==287){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==288){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==289){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==290){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==291){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==292){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==293){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==294){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==295){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==296){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==297){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==298){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==299){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==300){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==301){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==302){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==303){float a=r.x/r.y;return .06+.45*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(.3*a,.3)));
  }
 if(look==304){float a=r.x/r.y;return .05+.4*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(0.,-.2)));
  }
 if(look==305){float a=r.x/r.y;return .05+.4*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(0.,-.2)));
  }
 if(look==306){float a=r.x/r.y;return .05+.4*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(0.,-.2)));
  }
 if(look==307){float a=r.x/r.y;return .05+.4*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(0.,-.2)));
  }
 if(look==308){float a=r.x/r.y;return .05+.4*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(0.,-.2)));
  }
 if(look==309){float a=r.x/r.y;return .05+.4*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(0.,-.2)));
  }
 if(look==310){float a=r.x/r.y;return .05+.4*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(0.,-.2)));
  }
 if(look==311){float a=r.x/r.y;return .05+.4*fbm(p*1.3+vec2(EO(PH())*.15,0.)+seed)*smoothstep(1.6,.2,length(p-vec2(0.,-.2)));
  }
 if(look==312){return .5+.3*gzF(p*1.5+seed);
  }
 if(look==313){return .5+.3*gzF(p*1.5+seed);
  }
 if(look==314){return .5+.3*gzF(p*1.5+seed);
  }
 if(look==315){return .5+.3*gzF(p*1.5+seed);
  }
 if(look==316){return .5+.3*gzF(p*1.5+seed);
  }
 if(look==317){return .5+.3*gzF(p*1.5+seed);
  }
 if(look==318){return .5+.3*gzF(p*1.5+seed);
  }
 if(look==319){return .5+.3*gzF(p*1.5+seed);
  }
 if(look==320){return .5+.3*gzF(p*1.5+seed);
  }
 vec2 q=p-vec2(0.,rayOrigin);float a=atan(q.x,q.y),d=length(q);float rays=fbm(vec2(a*rayCount,d*.5)+S+o*.6+warp*.3*fbm(p+S+o2));return smoothstep(.35,.85,rays)*exp(-d*rayLen)*1.5+exp(-d*1.3)*.55;
}
float field(vec2 p){float t0=TH;float mv=(look==3||look==5||look==6||look==8||look==9||look==29||look==30||look==32||look==35||look==37||look==44||look==47||look==59||look==60||look==61||look==62||look==63||look==68||look==69||look==73||look==77||look==92||look==102||look==103||look==109||look==115||look==116||look==118||look==120||look==126||look==130||look==205||look==206||look==207||look==211||look==215||look==219||look==225||look==227||look==228||look==232)?flow:1.;TH=LTH*mv;float v0=fieldL(p);if(look==13||look==34||look==46||look==81||look==93||look==118||look==123||look==131||look==152||look==165||look==170||abs(mv-1.)>.001){float k=smoothstep(5.3407,6.28318,th);if(k>0.){TH=(LTH-6.28318*cyc)*mv;v0=mix(v0,fieldL(p),k);}}TH=t0;return v0;}
void main(){
 LTH=th*cyc; DTH=th; TH=dfMotion>.5?LTH*dfMotion:1.3; vec2 uv=gl_FragCoord.xy/r, p=(gl_FragCoord.xy-.5*r)/r.y*2.; vec2 sp=p, p00=p; p=finDyn(p); float loc=0.; vec2 sp2=p;float rw=1.;float rdF=0.,rdE=-1.;
 if(finish==1){vec2 ax=vec2(cos(angle),sin(angle));float u=dot(p,ax);
  if(reedShape>2.5){u=p.x/(1.+(p.y+1.2)*.24);ax=vec2(1.,0.);}else if(reedShape>1.5){vec2 q=p-vec2(0.,-1.15);u=length(q);ax=u>1e-4?q/u:vec2(0.);}else if(reedShape>.5){u=length(p);ax=u>1e-4?p/u:vec2(0.);}if(rdMo>1.5&&abs(reedShape-2.)>.5){float rs=floor(rdSs+.5);float W=rs<4.5?max(rs,1.):rs<5.5?6.:8.;u+=(rdMo>2.5?-1.:1.)*DTH/6.28318*W*2./reeds;}loc=fract(u*reeds*.5+.5)-.5;if(rdMo>.5&&rdMo<1.5&&abs(reedShape-2.)>.5){rdF=(.5-.5*cos(DTH*max(floor(rdFs+.5),1.)+floor(u*reeds*.5+.5)*.45))*rdAm;float cs=max(1.-.6*rdF,.08);rdE=abs(loc)-.5*cs;loc=clamp(loc/cs,-.5,.5);}float rsh=refract*(7./reeds)*1.4;sp+=ax*loc*rsh;sp2=sp-ax*sign(loc)*rsh;rw=clamp(.5+(.5-abs(loc))*r.y/reeds,0.,1.);}
 if(finish==6){float k=fx1*.5;vec2 cl=floor(p*k),g=fract(p*k)-.5;sp=(cl+.5)/k+g/k*(1.-fx3*.7)+(vec2(h(cl),h(cl+7.3))-.5)*fx3*.12;loc=max(abs(g.x),abs(g.y));}
 if(finish==7){float a=fx3*.0174533;float w=dot(p,vec2(cos(a),sin(a)))*fx1*2.+n(p*1.7+seed)*2.5;sp+=vec2(sin(w),cos(w*.8+1.3))*fx2*.13;}
 if(finish==9){float k=fx1*.5;vec2 P=p*k,i0=floor(P),f=fract(P);float d1=9.;vec2 dv=vec2(0.);
  for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 b=vec2(float(x),float(y));vec2 o=b+vec2(h(i0+b),h(i0+b+4.7))*.8+.1;float d=length(f-o);if(d<d1){d1=d;dv=f-o;}}
  sp+=dv/k*fx2*.9;loc=d1;}
 if(finish==10){float k=10./fx2;vec2 P=p*k,ci=floor(P),f=fract(P)-.5;vec2 jo=(vec2(h(ci),h(ci+4.1))-.5)*.5;float R=.18+.22*h(ci+8.);float dd=length(f-jo);
  loc=-1.;if(h(ci+2.2)<fx1&&dd<R){sp=(ci+.5+jo)/k-(f-jo)/k*.8;loc=dd/R;}}
 if(finish==11){float u=p.x+sin(p.y*3.+n(p+seed)*2.)*fx3*.15;loc=fract(u*fx1*.5+.5)-.5;float rsh=fx2*(7./fx1)*1.4;sp.x+=loc*rsh;sp2=vec2(sp.x-sign(loc)*rsh,sp.y);rw=clamp(.5+(.5-abs(loc))*r.y/fx1,0.,1.);}
 if(finish==17){if(fx1<.5)sp.x=abs(sp.x-fx2)+fx2;else if(fx1<1.5)sp=abs(sp);else{float sg=6.28318/max(fx3,2.);float a=mod(atan(sp.y,sp.x),sg);a=abs(a-sg*.5);sp=vec2(cos(a),sin(a))*length(sp);}}
 if(finish==24)sp+=vec2(sin(p.y*fx1*3.+TH*floor(fx3)+n(p*2.)*2.),cos(p.x*fx1*2.5-TH*floor(fx3)))*fx2*.05;
 if(finish==25){float k=fx1*.5;vec2 q=p*k,cl=floor(q),f=fract(q);float tri=step(f.x,f.y);vec2 ct=cl+(tri>.5?vec2(.33,.67):vec2(.67,.33));
  sp=ct/k+(p-ct/k)*(1.-fx2*.7)+(vec2(h(ct),h(ct+3.))-.5)*fx2*.08;loc=min(min(f.x,f.y),min(1.-max(f.x,f.y),abs(f.x-f.y)*.7));}
 if(finish==31){float u=abs(p.x)*tan(fx3*.0174533)+p.y;loc=fract(u*fx1*.5+.5)-.5;float rsh=fx2*(7./fx1)*1.4;sp.y+=loc*rsh;sp2=vec2(sp.x,sp.y-sign(loc)*rsh);rw=clamp(.5+(.5-abs(loc))*r.y/fx1,0.,1.);}
 if(finish==32){float k=8./fx2;vec2 P=p*k,ci=floor(P),f=fract(P)-.5;vec2 jo=(vec2(h(ci+1.3),h(ci+4.7))-.5)*.5;float R=.15+.25*h(ci+8.2);float dd=length(f-jo);
  loc=-1.;if(h(ci+2.9)<fx1&&dd<R){sp=(ci+.5+jo)/k+(f-jo)/k*.75;loc=dd/R;}}
 if(finish==38){float u=p.x/(1.+(p.y+1.2)*fx3*.3);loc=fract(u*fx1*.5+.5)-.5;float rsh=fx2*(7./fx1)*1.4;sp.x+=loc*rsh;sp2=vec2(sp.x-sign(loc)*rsh,sp.y);rw=clamp(.5+(.5-abs(loc))*r.y/fx1,0.,1.);}
 if(finish==39){float k=fx1*.5;vec2 P=p*k;float col=floor(P.x);P.y+=floor(sin(TH+h(vec2(col,seed))*6.28)*fx2*2.+.5);vec2 ci=floor(P),g=fract(P)-.5;sp=(ci+.5)/k;loc=max(abs(g.x),abs(g.y));}
 if(finish==41){float fd=sin(p.x*2.3+n(p*.8+seed)*3.);sp.y+=fd*fx3*.05;loc=fd;}
 if(finish==44){float k=fx1*.5;float id=floor(p.y*k);sp.x+=sin(TH+h(vec2(id,seed))*6.28)*fx2*.15;loc=fract(p.y*k);}
 if(finish==45){float k=10./fx2;vec2 P=p*vec2(k,k*.4),ci=floor(P),f=fract(P)-.5;float t=fract(h(ci)+TH/6.28318*floor(1.+2.*h(ci+5.)));float dy=f.y-(.4-t*.8);
  float dd=length(vec2(f.x*1.4,dy*2.));loc=0.;if(h(ci+2.)<fx1){if(dd<.25){sp-=vec2(f.x,dy)/k*.8;loc=1.;}else if(dy>0.&&abs(f.x)<.04)loc=.5;}}
 if(finish==47)sp+=(vec2(fbm(p*3.+seed),fbm(p*3.+seed+5.))-.5)*fx1*.08;
 if(finish==56){float fy=-1.+fx1;if(p.y<fy){sp.y=2.*fy-p.y;sp.x+=(sin(p.y*40.+TH*2.)*.7+sin(p.y*17.-TH)*.3)*.045*fx3;loc=1.;}}
 if(finish==59){float k=fx1*.5;float f=fract(p.x*k)-.5;float rsh=sin(f*3.14159)*fx2*.25/k;sp.x+=rsh;sp2=vec2(sp.x-2.*rsh,sp.y);rw=clamp(.5+(.5-abs(f))/k*r.y*.5,0.,1.);loc=f;}
 if(finish==60){float k=fx1*.5;float y=p.y*k;float id=floor(y);loc=fract(y);sp+=vec2((loc-.5)*fx2*.3/k+(h(vec2(id,seed))-.5)*fx2*.1,0.);float nd=loc<.5?-1.:1.;sp2=sp+vec2(-nd*fx2*.3/k+(h(vec2(id+nd,seed))-h(vec2(id,seed)))*fx2*.1,0.);rw=clamp(.5+min(loc,1.-loc)/k*r.y*.5,0.,1.);}
 if(finish==61){float row=floor(gl_FragCoord.y*(540./r.y)/(1.+fx1*4.));sp.x+=mod(row,2.)*fx2*.04*sin(TH+row*.05);loc=mod(row,2.);}
 if(finish==62){float k=fx1*.5;vec2 ci=floor(p*k),g=fract(p*k)-.5;sp=(ci+.5)/k;loc=length(g);}
 if(finish==63){sp+=vec2(sin(p.y*fx1*2.+TH)*fx2*.12,sin(p.x*fx1*1.5-TH)*fx3*.08);}
 if(finish==64){float d=length(p);float ang=fx2*3.*exp(-d/(fx1+.05))*(1.+fx3*.3*sin(TH));sp=mat2(cos(ang),-sin(ang),sin(ang),cos(ang))*p;}
 if(finish==65){float R=fx1*(1.+fx3*.1*sin(TH));float d=length(p);if(d<R&&d>0.)sp=p/d*R*pow(d/R,1.+fx2);}
 if(finish==81){float k=2./fx2;vec2 P=p*k,ci=floor(P),f=fract(P)-.5;vec2 jo=(vec2(h(ci+.3),h(ci+5.1))-.5)*.4;float R=.2+.2*h(ci+2.);float dd=length(f-jo);if(h(ci+7.)<fx1&&dd<R){sp=(ci+.5+jo)/k+(f-jo)/k*(.4+.3*fx3);loc=dd/R+.001;}}
 if(finish==88){sp=p*(1.-fx1*.05*sin(TH*floor(fx2+.5)));}
 if(finish==95){float pw=r.x/r.y*2./tpCount;float id=floor((p.x+r.x/r.y)/pw);float cx=-r.x/r.y+(id+.5)*pw;sp=vec2(p.x-cx,p.y)*(1.+fx2)+vec2((id-(tpCount-1.)*.5)*fx1*.5,0.);loc=abs(p.x-cx)/(pw*.5);}
 if(finish==99){vec2 q=p*fx1*.5;vec2 r2=vec2(1.,1.732);vec2 h1=mod(q,r2)-r2*.5,h2=mod(q-r2*.5,r2)-r2*.5;vec2 g=dot(h1,h1)<dot(h2,h2)?h1:h2;sp=(q-g)/(fx1*.5)+g/(fx1*.5)*(1.-fx2*.7);loc=max(abs(g.x),dot(abs(g),vec2(.5,.866)));}
 if(finish==105){sp.y+=sin(p.y*fx1*3.14159)*fx2*.04;loc=cos(p.y*fx1*3.14159);}
 if(finish==106){float d=length(p);loc=sin(d*fx1*6.-TH*floor(fx3+.5));sp+=p/(d+.001)*loc*fx2*.04;}
 if(finish==107){float k=fx1*.5;vec2 P=p*k,i0=floor(P),f=fract(P);float d1=9.,d2=9.;vec2 bs=vec2(0.);for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 b=vec2(float(x),float(y));vec2 oo=b+vec2(h(i0+b+.9),h(i0+b+3.3))*.8+.1;float d=length(f-oo);if(d<d1){d2=d1;d1=d;bs=i0+b;}else if(d<d2)d2=d;}sp=p+(vec2(h(bs),h(bs+1.))-.5)*fx2*.15;loc=d2-d1;}
 if(finish==108){float d=length(p),a=atan(p.y,p.x);sp=mix(p,vec2(cos(a),sin(a))*(1./(d+.15))*fx1*.5,fx2);}
 if(finish==109){sp.x+=sin(p.y*fx1*8.+TH*2.+n(p*3.+seed)*3.)*fx2*.015*mix(1.,smoothstep(1.,-1.,p.y),fx3);}
 if(finish==114){float a=TH*floor(fx1+.5)*(fx2>.5?-1.:1.);sp=mat2(cos(a),-sin(a),sin(a),cos(a))*p*(1.-fx3*.3);}
 if(finish==119){float k=fx1*.5;vec2 ci=floor(p*k),g=fract(p*k)-.5;sp=(ci+.5)/k;loc=rbox(g,vec2(.45-fx2*.15),fx3*.3+.02);}
 if(finish==120){sp=abs(p)+vec2(fx1,fx2)*.8+C(1.)*.1*fx3;}
 if(finish==121){float k=fx1*.5;vec2 ci=floor(p*k),g=fract(p*k)-.5;sp=mix(p,(ci+.5)/k,fx2);loc=length(g);}
 if(finish==124){float k=fx1*.5;vec2 ci=floor(p*k),g=fract(p*k)-.5;sp=(ci+.5)/k+g/k*(1.-fx2*.8);loc=max(abs(g.x),abs(g.y));}
 if(finish==125){vec2 q=p-vec2(0.,fx3);float d=length(q);loc=sin(d*fx1*8.-TH*2.)*exp(-d*1.2);sp+=q/(d+.001)*loc*fx2*.05;}
 if(finish==127){sp+=(vec2(fbm(p*fx1+C(1.)*fx3+seed),fbm(p*fx1+C(1.)*fx3+seed+5.2))-.5)*fx2*.3;}
 if(finish==131){float k=fx1*.5;vec2 f=fract(p*k)-.5;sp+=vec2(sin(f.x*3.14159),sin(f.y*3.14159))*fx2*.2/k;loc=max(abs(f.x),abs(f.y));}
 if(finish==136){float k=fx1*.5;float f=fract(p.x*k+TH/6.28318*floor(fx3+.5))-.5;sp.x+=f*fx2*.5/k;loc=f;}
 if(finish==140){sp+=vec2(sin(p.y*4.+TH*2.+n(p*2.)*2.),cos(p.x*3.-TH*2.))*fx1*.02;}
 if(finish==155){sp+=vec2(sin(TH*7.)+sin(TH*13.)*.5,cos(TH*11.)+cos(TH*5.)*.5)*fx1*.006;}
 if(finish==158){float row=floor(p.y*fx1*.5);float dir=h(vec2(row,3.))>.5?1.:-1.;sp.x+=sin(TH*dir+h(vec2(row,1.))*6.28)*fx2*.4;loc=fract(p.y*fx1*.5);}
 if(finish==165){float n0=floor(fx1+.5)*2.;float sg=6.28318/n0;float a=mod(atan(p.y,p.x)-TH*floor(fx3+.5)/n0,sg);a=abs(a-sg*.5);sp=vec2(cos(a),sin(a))*length(p)*(1.+fx2);}
 if(finish==166){float d=length(p);float A=atan(p.y,p.x)+d*fx2*3.;sp=vec2(cos(A),sin(A))*(fx1*.5/(d+.15));loc=d;}
 if(finish==167){float d=length(p);sp=p*(1.+(fx1-.5)*1.2*exp(-d*d/(.2+fx2*1.5)))+C(1.)*.05*fx3;}
 if(finish==171){sp=vec2(sp.x/(1.+fx1*3.),sp.y*(1.+fx2*2.))+vec2(sin(TH)*fx3*.4,0.);}
 if(finish==175){float col=floor(p.x*fx1*.5);sp.y+=sin(TH+col*fx2*1.5)*fx3*.25;loc=fract(p.x*fx1*.5);}
 if(finish==176){float m=floor(fx1+.5);float l=log2(length(p)+1e-4);float t=fract(l-TH/6.28318*m);sp=normalize(p+1e-5)*exp2(t)*(.5+fx2);loc=t;}
 if(finish==179){float a=fx4*.0174533;vec2 ax=vec2(cos(a),sin(a));float u=dot(p,ax),kk=fx1*.5,am=fx2*.5/kk;for(int i=0;i<4;i++){if(float(i)>=fx3)break;float f=fract(u*kk)-.5;sp+=ax*f*am*(1.+float(i));if(i==0)loc=f;kk*=2.3;am*=.55;}}
 if(finish==180){vec2 q=p-vec2(fx4,-.15);float d=length(q),a=atan(q.y,q.x),rl=log(d+.08);float w=a/6.28318*fx1+sn(vec2(rl*2.,seed))*.4;float id=floor(w);float rr=rl*fx2*.5+h(vec2(id,seed))*.8;vec2 ii=vec2(id,floor(rr));sp+=(vec2(h(ii),h(ii+3.1))-.5)*fx3*.4;loc=min(min(fract(w),1.-fract(w))/(d*.5+.08),min(fract(rr),1.-fract(rr)));}
 if(finish==181){vec2 dq=fx5>45.?p:p.yx;float cl=floor(dq.x*fx1*.5);float r0=h(vec2(cl,seed));float gate=smoothstep(1.-fx3-.04,1.-fx3+.04,sn(vec2(cl*.05,seed)+C(1.)*.6)*.5+r0*.5);float yq=floor(dq.y*fx4)/fx4;float off=fx2*(.15+.85*r0*r0)*(.6+.4*sin(TH+r0*6.28));float ny=mix(dq.y,yq+off*.3,gate);if(fx5>45.)sp=vec2(p.x,ny);else sp=vec2(ny,p.y);loc=gate;}
 if(finish==182){float tq=floor(PH()*fx4);vec2 cl=floor(p*fx1*.5*vec2(.45,1.5)+h(vec2(tq,seed)));float on=step(1.-fx3,h(cl+tq*3.17));sp.x+=(h(cl+tq)-.5)*fx2*on;loc=on;}
 if(finish==183){vec2 cc=p/vec2(r.x/r.y,1.);float bd=dot(cc,cc);vec2 wq=p*(1.+bd*fx3*.16);sp=wq;vec2 ee=abs(wq/vec2(r.x/r.y,1.));loc=max(ee.x,ee.y);}
 if(finish==184){float k=fx1*.5;vec2 cl=floor(p*k),g=fract(p*k)-.5;sp=(cl+.5)/k;loc=length(g);}
 if(finish==185){float a=fx4*.0174533;vec2 u=mat2(cos(a),-sin(a),sin(a),cos(a))*p;float k=fx1*.5;float yy=u.y*k+PH()*fx5;float id=floor(yy);loc=fract(yy);vec2 qq=vec2(fx3>0.5?(floor(u.x*fx3*.5)+.5)/(fx3*.5):u.x,(id-PH()*fx5+.5)/k);sp=vec2(cos(a)*qq.x+sin(a)*qq.y,-sin(a)*qq.x+cos(a)*qq.y);}
 if(finish==191){float k=fx1*.5;vec2 cl=floor(p*k*vec2(.68,1.));sp=(cl+.5)/(k*vec2(.68,1.));}
 if(finish==193){loc=0.;}
 if(finish==196){float a=r.x/r.y;float k=fx1/(2.*a);float id=floor((p.x+a)*k);float f=fract((p.x+a)*k);float cx=(id+.5)/k-a;float r0=h(vec2(id,seed));float dr=mod(id,2.)<.5?1.:1.-2.*step(1.-fx3,r0);sp.x=cx+(f-.5)/k*(1.-fx2*.85)*dr;sp.y=p.y*(1.-fx2*.45*r0)+sin(TH+r0*6.28)*fx4*.4;loc=f;}
 if(finish==197){vec2 ee=vec2(.05,0.);vec2 pf=p*fx1;vec2 cc=C(1.)*fx3;float n0=fs(pf+cc,int(fx4)+1);vec2 gr=vec2(fs(pf+ee+cc,int(fx4)+1)-n0,fs(pf+ee.yx+cc,int(fx4)+1)-n0)/.05;sp+=gr*fx2*.22;loc=length(gr);}
 if(finish==200){if(p.y<fx4){sp.y=2.*fx4-p.y;sp.x+=sin(p.y*40.+TH*2.)*.01;loc=1.;}}
 if(finish==201){vec2 w=p;float yw=fx4+fx2;if(p.y<fx4){w.y=2.*fx4-p.y;}float pp=1.+w.x*fx1*.35;vec2 pl=vec2(w.x/pp,(w.y-yw)/pp);sp=pl/vec2(fx3,fx2);sp.x*=r.x/r.y;loc=max(abs(pl.x)/(fx3*r.x/r.y*.55),abs(pl.y)/fx2);}
 if(finish==202){float a=r.x/r.y;float nx=p.x/(a*fx3);float cv=sqrt(max(1.-nx*nx*.92,.02));float rs=1.+(1.-cv)*fx1*fx5*.55;float y0=p.y-.06;float yy=y0*rs;float ang=asin(clamp(nx*.96,-1.,1.))/1.2857;vec2 wq=vec2(mix(nx,ang,fx1)*a,yy/fx2);sp=wq;loc=max(abs(nx),abs(yy)/fx2);}
 if(finish==203){vec2 a0=vec2(r.x/r.y,1.);vec2 q=p/a0;float dm=max(max(abs(q.x),abs(q.y)),1e-3);float l=log2(dm)+PH()*fx3;float t=fract(l);float dp=clamp(-floor(log2(dm)),0.,fx1);float an=fx4*.6*sin(TH);vec2 s0=(p/dm)*pow(2.,t)*.5;sp=mat2(cos(an),-sin(an),sin(an),cos(an))*s0;loc=t+dp*2.;}
 if(finish==205){vec2 cc=C(1.)*fx5*.5;vec2 q=vec2(fbm(p*fx2+cc+seed),fbm(p*fx2-cc+seed+5.))-.5;vec2 w=vec2(fbm(p*fx2*2.1+q*2.+seed+9.),fbm(p*fx2*2.1-q*2.+seed+2.))-.5;sp+=(q+w*.6)*fx1*.7;loc=fbm(p*fx2+q*3.);}
 if(finish==209){float rw=floor((p.y+1.)*.5*fx1);float tq=floor(PH()*fx4*6.)/max(fx4*6.,1.);float off=(h(vec2(rw,tq*17.+seed))-.5)*fx3*.5;float wob=sin(rw*.32+TH)*.12*fx3;sp.x=p.x+off+wob;sp.y=mix(p.y,(rw+.5)/fx1*2.-1.,fx5);loc=p.x+off+wob;}
 if(finish==217){float k=fx1*.5;vec2 Q=p*k,i0=floor(Q),f=fract(Q);float d1=9.,d2=9.;vec2 bs=vec2(0.);for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 b=vec2(float(x),float(y));vec2 o=vec2(h(i0+b),h(i0+b+11.3))*.8+.1;float d=length(b+o-f);if(d<d1){d2=d1;d1=d;bs=i0+b+o;}else if(d<d2)d2=d;}sp=mix(sp,bs/k,.8);loc=d2-d1;}
 float v=field(sp);float AAN=0.,AA0=0.,AA1=0.,AA2=0.,AA3=0.;if(look==60||look==232||look==9||look==77||look==206||look==207||look==75||look==109||look==62||look==227||look==211||look==47||look==205||look==130||look==102||look==213||look==94||look==116||look==115||look==44){float pz=2./r.y;AA0=field(sp+vec2(.25,.75)*pz);AA1=field(sp+vec2(-.75,.25)*pz);AA2=field(sp+vec2(-.25,-.75)*pz);AA3=field(sp+vec2(.75,-.25)*pz);v=(AA0+AA1+AA2+AA3)*.25;AAN=4.;}v*=glow; float vv0=v;
 if(dyEcho>.001){float T0=LTH,D0=DTH,vm=v;for(int i=1;i<4;i++){float fi=float(i);LTH=T0-fi*.2*dyEcho;DTH=D0-fi*.2*dyEcho;vm=max(vm,field(sp)*glow*(1.-fi*.24));}LTH=T0;DTH=D0;v=vm;}
 float vvC=v;{float R0=dyRate*th;if(dyBreathe>.001)v*=1.-dyBreathe*.25+(.5-.5*cos(th))*dyBreathe*.5;if(dyFlick>.001)v*=1.+(sin(R0*7.)+sin(R0*13.)*.6+sin(R0*23.)*.35)*dyFlick*.2;if(dyBeat>.001){float ph=fract(R0/6.28318*2.);v*=1.+exp(-ph*7.)*smoothstep(0.,.02,ph)*dyBeat*1.4-dyBeat*.25;}if(dySweep>.001){float tt=.5-.5*cos(th);float u0=(uv.x*.8+uv.y*.35);float d0=u0-(tt*2.2-.55);v*=1.+exp(-d0*d0*30.)*dySweep*2.2;}if(dyPunch>.001){float vc=clamp(v,0.,1.5);v=mix(v,pow(vc,1.+dyPunch*2.2)*(1.+dyPunch*.7),1.);}}
 if(finish==10&&loc<0.)v=mix(v,(v+field(sp+vec2(.05,.03))*glow+field(sp-vec2(.04,.05))*glow)/3.,fx3)*(1.-fx3*.25);
 if(finish==14){float k=fx1*.5;vec2 P=p*k,i0=floor(P),f=fract(P);float d1=9.,d2=9.;vec2 bs=vec2(0.);
  for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 b=vec2(float(x),float(y));vec2 o=b+.5+(vec2(h(i0+b),h(i0+b+2.9))-.5)*fx3*.8;vec2 dd=abs(f-o);float d=max(dd.x,dd.y);if(d<d1){d2=d1;d1=d;bs=i0+o;}else if(d<d2)d2=d;}
  v=field(bs/k)*glow*(.85+.3*h(bs*3.1));loc=d2-d1;}
 if(finish==15){vec2 e=vec2(.02*fx3,0.);float dx=field(sp+e)*glow-v,dy=field(sp+e.yx)*glow-v;float a=fx2*.0174533;
  vec3 nr=normalize(vec3(-dx*10.,-dy*10.,.04/(fx1+.05)));loc=dot(nr,normalize(vec3(cos(a),sin(a),.6)));}
 if(finish==18){float b=v;for(int i=0;i<4;i++){float a=float(i)*1.5708+.6;b+=field(sp+vec2(cos(a),sin(a))*fx1*.08)*glow;}v=mix(v,b/5.,.85);}
 if(finish==19){vec2 e=vec2(.015,0.);float dx=field(sp+e)*glow-v,dy=field(sp+e.yx)*glow-v;vec2 nr=vec2(dx,dy)*40.;loc=.5+.5*sin(nr.x*fx2+nr.y*fx2*.6+v*fx2);}
 if(finish==26){float k=fx1*.5;vec2 rr=vec2(1.,1.732),hq=p*k;vec2 a=mod(hq,rr)-rr*.5,b=mod(hq-rr*.5,rr)-rr*.5;vec2 g=dot(a,a)<dot(b,b)?a:b;vec2 id=hq-g;
  v=field(id/k)*glow*(1.-fx3*.5*h(id));loc=.5-max(dot(abs(g),normalize(vec2(1.,1.732))),abs(g.x));}
 if(finish==30){float a=fx3*.0174533;float bd=step(.5,fract(dot(p,vec2(cos(a),sin(a)))*fx1*.25));loc=bd;if(bd>.5){vec2 fq=gl_FragCoord.xy*(540./r.y)/3.;
  vec2 jo=(vec2(h(floor(fq)),h(floor(fq)+5.7))-.5)*fx2*.2;v=(v+field(sp+jo)*glow+field(sp-jo.yx)*glow)/3.*(1.-fx2*.15);}}
 if(finish==32&&loc<0.)v*=.95;
 if(finish==37){vec2 e=vec2(.012,0.);float dx=field(sp+e)*glow-v,dy=field(sp+e.yx)*glow-v;loc=length(vec2(dx,dy))*30.;}
 if(finish==5){vec2 fc=gl_FragCoord.xy*(540./r.y)/(fx2*2.);vec2 jo=(vec2(h(floor(fc)),h(floor(fc)+5.7))-.5)*fx1*.2;float va=field(sp+jo)*glow,vb=field(sp-jo.yx)*glow;loc=abs(va-vb);v=(v+va+vb)/3.;}
 if(finish==8){float lay=floor(fx5+.5);if(lay<1.)lay=1.;float k=fx1*.5*(lay<1.5?1.8:1.);vec2 ctr,id,dir;float e,dj,al;sgCell(p,k,lay,ctr,id,e,dj,dir,al);float pv=h(id*1.7+seed);float vc=field(ctr)*glow;float dc=length(p*k-ctr*k);float su=refract*1.*exp(-length(p-vec2(-1.3,2.1))*.75);float an=pv*6.2832;vec2 dq=mat2(cos(an),-sin(an),sin(an),cos(an))*p*k;float s1=sn(vec2(dq.x*1.1,dq.y*8.)+id*3.);vec2 gq=vec2(sn(vec2(dq.x*1.1+.06,dq.y*8.)+id*3.)-s1,(sn(vec2(dq.x*1.1,dq.y*8.+.5)+id*3.)-s1)*.4);float lw=.008+fx2*.16;vec2 off=(gq.x*vec2(cos(an),sin(an))+gq.y*vec2(-sin(an),cos(an)))*.5+dir*(1.-smoothstep(lw,lw+.3,e))*.02;v=field(sp+off);v=mix(v,vc,.35)*(.86+.28*pv)*(.8+.45*fx3*(1.-smoothstep(0.,1.1,dc)))+su;loc=vc+su;}
 if(finish==3){float k=tlCount*.5;vec2 cell=floor(p*k),g=fract(p*k);float e=tlGap*.5,s=.04+.02*tlGap;
  float m=smoothstep(e,e+s,g.x)*smoothstep(1.-e,1.-e-s,g.x)*smoothstep(e,e+s,g.y)*smoothstep(1.-e,1.-e-s,g.y);
  v=field((cell+.5)/k)*glow*m*(1.-tlVary*.6*h(cell+3.1));loc=e;}
 if(finish==1&&reedShape>1.5&&reedShape<2.5){float sh=smoothstep(-.5,.45,loc);v=mix(v,.03+.97*pow(sh,2.4)*(.75+.35*v),clamp(refract*2.4,0.,1.));}
 if(rw<1.)v=mix(field(sp2),v,rw);vec3 c=ramp(v);if(AAN>.5&&dyEcho<=.001&&!(finish==10&&loc<0.)&&finish!=14&&finish!=18&&finish!=26&&finish!=30&&finish!=5&&finish!=8&&finish!=3&&!(finish==1&&reedShape>1.5&&reedShape<2.5)&&rw>.999){float m=vv0>1e-5?v/vv0:0.;c=(ramp(AA0*glow*m)+ramp(AA1*glow*m)+ramp(AA2*glow*m)+ramp(AA3*glow*m))*.25;}
 if(finish==2){float a=htAngle;vec2 g=fract(mat2(cos(a),-sin(a),sin(a),cos(a))*gl_FragCoord.xy*(540./r.y)/htSize)-.5;float dots=smoothstep(.06,-.06,length(g)-sqrt(clamp(v,0.,1.))*.55*htFill);c=c0+(c-c0)*(.12+.88*dots);}
 if(finish==3){float k=tlCount*.5;vec2 g=fract(p*k)-.5;c=flSlab(ramp(field((floor(p*k)+.5)/k)*glow*(1.-tlVary*.6*h(floor(p*k)+3.1))),g,vec2(.5-loc-.004),.04+.1*(1.-tlGap),.02,3./r.y*k,.7);}
 if(finish==4)c*=1.-slStrength*.5+slStrength*.5*sin(uv.y*slDensity*3.14159+th*slRoll);
 if(finish==1&&(reedShape<1.5||reedShape>2.5)){vec2 ax=reedShape>2.5?vec2(1.,0.):vec2(cos(angle),sin(angle));float aa=3./r.y*reeds*.5;if(rdMo>.5&&rdMo<1.5){float th2=min(rdF*1.15,1.45);float x=clamp(loc*2.,-1.,1.);vec3 n=normalize(vec3(ax*(sin(th2)+x*1.05*cos(th2)),cos(th2)*sqrt(max(1.-x*x*.9,0.))+.05));vec3 o=flLit(flSat(c,1.18),n,min(1.,x*x+rdF*.5),.45+refract*3.5);float L=flLum(c);float fe=.2*min(rdF,1.2)+1e-4;float et=clamp(rdE/fe,0.,1.);vec3 eg=flSat(c,1.2)*(.18+.3*(1.-et))+flTw(c)*(.02+.75*L)*(.35+.65*rdF)*(1.-et)*(1.-et);vec3 gp=c*.42;float mf=smoothstep(aa*.5,-aa*.5,rdE),mg=smoothstep(fe-aa*.5,fe+aa*.5,rdE);c=mix(mix(eg,gp,mg),o,mf);}else c=flRod(c,loc,ax,aa,.45+refract*3.5);}
 if(finish==1&&reedShape>1.5&&reedShape<2.5){float e=(loc-.465)/.035;c+=exp(-e*e)*(.04+refract*.3)*(.3+c);}
 if(finish==5){vec2 fq=gl_FragCoord.xy*(540./r.y);float L=flLum(c);c+=(h(floor(fq/max(fx2,.5)))-.5)*.05*fx1;c+=flTw(c)*smoothstep(.03,.2,loc)*fx3*.35*(.25+1.1*L);c+=flTw(c)*c*fx3*.2*flGlide(p);}
 if(finish==6){float k=fx1*.5;vec2 g=fract(p*k)-.5;c=flSlab(c,g,vec2(.5-.012-fx2*.02),.05+fx2*.2,.02+fx2*.05,3./r.y*k,.6+fx2*.8);}
 if(finish==8){float lay=floor(fx5+.5);if(lay<1.)lay=1.;float k=fx1*.5*(lay<1.5?1.8:1.);vec2 ctr,id,dir;float e,dj,al;sgCell(p,k,lay,ctr,id,e,dj,dir,al);float pv=h(id*1.7+seed),aa=max(.006,6.*k/r.y);float lw=.008+fx2*.16;float ed=floor(fx4+.5);if(ed<1.)ed=1.;vec3 tn=vec3(h(id+2.1),h(id+5.3),h(id+8.7));vec3 g=c*mix(vec3(1.),.78+.44*tn,.5);float L=dot(g,vec3(.299,.587,.114));g=max(mix(vec3(L),g,1.35),0.);float an=pv*6.2832;vec2 dq=mat2(cos(an),-sin(an),sin(an),cos(an))*p*k;float st=sn(vec2(dq.x*1.1,dq.y*8.)+id*3.)*.55+sn(vec2(dq.x*2.5,dq.y*22.)+id*5.)*.25+sn(dq*3.3+id)*.2;g*=.8+.45*st;vec2 sq=p*k*9.;vec2 sc=floor(sq),sf=fract(sq)-.5;vec2 so=(vec2(h(sc+id*.1),h(sc+3.3))-.5)*.6;float sd=length(sf-so)/(.07+.08*h(sc+9.));g*=1.+step(h(sc+1.7),.08)*(.7*smoothstep(.55,1.,sd)*smoothstep(1.25,.95,sd)-.3*(1.-smoothstep(0.,.55,sd)));g*=mix(.78,1.,smoothstep(lw,lw+.3,e));g*=1.-.22*exp(-max(e-lw,0.)/(lw*.6+.01));g+=max(L,.08)*vec3(.9,.95,1.)*.4*exp(-pow((e-lw*1.2)/max(lw*.25,aa*.6),2.));vec3 gl=ramp(clamp(loc,0.,1.));float dc=length(p*k-ctr*k);vec3 halo=gl*(.2+.6*fx3)*(1.-smoothstep(0.,1.8,dc));g=g*(1.+.35*fx3)+gl*(.1+.18*fx3)+halo*.4;float t=clamp(e/lw,0.,1.);float tt=ed<1.5?t:t*t*t;vec3 N=normalize(vec3(-dir*tt*.95,sqrt(max(1.-tt*tt,.02))));vec3 Ld=normalize(vec3(-.45,.62,.64));float df=max(dot(N,Ld),0.);vec3 Hv=normalize(Ld+vec3(0.,0.,1.));float sh=pow(max(dot(N,Hv),0.),ed<1.5?18.:40.);float gr=sn(vec2(al*k*14.,dot(p,dir)*k*2.5)+id)*.72+sn(vec2(al*k*60.,dot(p,dir)*k*7.)+id*2.)*.28;vec3 base=ed<1.5?vec3(.040,.042,.048)*(.8+.4*sn(p*k*30.+id)):ed<2.5?vec3(.14,.08,.045)*(.7+.6*gr):vec3(.50,.38,.25)*(.72+.5*gr);vec3 ln=base*(.3+.9*df)+vec3(1.)*sh*(ed<1.5?.12:.2);ln+=halo*.6*(1.-t*.5)+g*.08;if(ed<1.5){float tj=clamp(dj/(lw*1.3),0.,1.);float jm=1.-smoothstep(lw*1.1,lw*1.1+aa,dj);vec3 sol=vec3(.11,.115,.13)*(.6+.7*(1.-tj*tj))+vec3(.3)*pow(1.-tj,2.5)*.35;ln=mix(ln,sol,jm*.85);}g+=vec3(.5,.62,.85)*.028*smoothstep(-1.6,1.6,p.x*.6+p.y);float m=1.-smoothstep(lw-aa*.5,lw+aa*.5,e);vec3 cg=mix(g,ln,m);float wd=lay<1.5?sgWin(p):-1.;float aw=3./r.y;float stm=lay<1.5?smoothstep(-aw,aw,wd):0.;float fl=lay<1.5?smoothstep(-.45+aw,-.45-aw,p.y):0.;vec3 stone=vec3(.07,.06,.052)*(.6+.5*sn(p*16.+seed)+.25*sn(p*70.+seed))+g*.3*exp(-max(wd,0.)/.012);vec3 proj=vec3(0.);if(lay<1.5&&fl>.001){vec2 pw=vec2(p.x-(-.45-p.y)*.55,-.45+(-.45-p.y)*2.3);pw+=(vec2(sn(pw*9.+seed),sn(pw*9.+5.3+seed))-.5)*.035;float gm=1.-smoothstep(-.01,.02,sgWin(pw));vec2 ctr2,id2,dir2;float e2,dj2,al2;sgCell(pw,k,lay,ctr2,id2,e2,dj2,dir2,al2);float lm=smoothstep(lw*.7,lw*1.6,e2);vec3 pc=ramp(clamp(field(pw)*glow+refract*1.*exp(-length(pw-vec2(-1.3,2.1))*.75),0.,1.));vec3 tn2=vec3(h(id2+2.1),h(id2+5.3),h(id2+8.7));pc*=mix(vec3(1.),.78+.44*tn2,.5);proj=pc*gm*lm*(.35+.65*exp(-(-.45-p.y)*1.8))*(.75+.25*sn(vec2(p.x*30.,p.y*6.)+seed))*(.4+refract*1.3);}vec3 flr=vec3(.05,.045,.04)*(.6+.5*sn(p*14.+seed))+proj+g*.25*exp(-pow((p.y+.45)/.008,2.));c=mix(mix(cg,stone,stm),flr,fl);vec2 D=normalize(p-vec2(-1.3,2.1));vec3 ray=vec3(0.);float jit=h(floor(p*400.))*.16;float ns=r.y<700.?3.:6.;for(int i=0;i<6;i++){if(float(i)>=ns)break;float t=.06+float(i)*.25*(6./ns)+jit;vec2 q=p-D*t;float wm=lay<1.5?1.-smoothstep(-.012,.012,sgWin(q)):1.;ray+=ramp(clamp(field(q)*glow+refract*1.*exp(-length(q-vec2(-1.3,2.1))*.75),0.,1.))*wm*(1.-float(i)*.13);}ray*=refract*.7;c+=ray*(.4+.6*max(stm,max(m,fl)))+halo*.18*(1.-max(stm,fl));}
 if(finish==9){c*=.8+.35*(1.-smoothstep(.2,.55,loc));c+=c3*fx3*.12*exp(-pow((loc-.12)/.05,2.));}
 if(finish==10&&loc>=0.){c*=1.25;c=mix(c,c*.3,smoothstep(.75,1.,loc));c+=vec3(.1)*exp(-pow((loc-.6)/.1,2.))*.6;}
 if(finish==11){float e=(loc+.44)/.04;c+=exp(-e*e)*.06*(.5+fx2*4.);}
 if(finish==12){float a=fx3*.0174533;float sl=fract(dot(p,vec2(-sin(a),cos(a)))*fx1*.5);float m=smoothstep(fx2+.03,fx2-.03,sl);c=c*(.12+.88*m)+ramp(v*.4)*(1.-m)*.25;}
 if(finish==13){float a=fx2*.0174533;float sp2=1080./fx1;float u=dot(gl_FragCoord.xy*(540./r.y),vec2(cos(a),sin(a)))/sp2*2.;float l=abs(fract(u)-.5)*2.;
  float t=clamp(v,0.,1.)*.95;c=mix(c0,ramp(v)*(1.+fx3*.4),smoothstep(t+.12,t-.12,l));}
 if(finish==14){float gw=.02+fx2*.12;c=mix(c,c0*.3,1.-smoothstep(gw,gw+.02,loc));}
 if(finish==15)c*=.25+1.3*clamp(loc,0.,1.);
 if(finish==16){float q=floor(v*5.)/5.;float vq=mix(v,q+.2*smoothstep(0.,.2,v-q),fx1);float ed=1.-smoothstep(0.,.03,abs(fract(v*5.)-.02));
  vec2 fq=gl_FragCoord.xy*(540./r.y);c=ramp(vq)*(1.-fx3*.35*ed)*(1.+((n(fq*.35)-.5)*.12+(fbm(fq*.008)-.5)*.18)*fx2);}
 if(finish==18){float bn=3.+(1.-fx2)*5.;vec2 bp=p*bn,bi=floor(bp),bf=fract(bp)-.5;c+=c*fx3*smoothstep(.3,1.,v)*.7;
  c+=c3*smoothstep(.35,.3,length(bf+(vec2(h(bi),h(bi+2.))-.5)*.3))*smoothstep(.3,.9,field((bi+.5)/bn)*glow)*h(bi+9.)*fx2*.45;}
 if(finish==19){float m=smoothstep(.5-.5*fx3,.5+.5*fx3,loc);c=ramp(.15+.85*m)*(.55+.45*clamp(v,0.,1.))+c3*pow(m,12.)*fx1*.6;}
 if(finish==20){float a=fx2*.0174533;vec2 u=mat2(cos(a),-sin(a),sin(a),cos(a))*(gl_FragCoord.xy*(540./r.y));float st=n(vec2(u.x*.02,u.y*1.5))*.6+n(vec2(u.x*.05,u.y*4.))*.4;
  float L0=flLum(c);vec3 mc=flSat(c,.78);float s1=n(vec2(u.x*.0035,u.y*.95)),s2=n(vec2(u.x*.012,u.y*2.6)),s3=n(vec2(u.x*.0011,u.y*.33));float rid=floor(u.y*1.3);float sc=step(.93,h(vec2(rid,floor(u.x*.006+h(vec2(rid,7.))*40.))))*(.5+.5*h(vec2(rid,3.)));float mic=s1*.45+s2*.3+s3*.25;float big=n(u*.0016+seed)*.5+n(u*.0041)*.5;mc*=(1.-fx1*.3+fx1*.6*mic)*(.88+.24*big)*(1.+sc*fx1*.35);float ux=u.x/(540.*r.x/r.y)*2.-1.;float x0=mix(-1.6,1.6,fract(PH()+.19));float dx=ux-x0;float an=exp(-dx*dx/.05)*.7+exp(-dx*dx/.6)*.3;c=mc+flTw(c)*fx3*(.03+.95*L0)*an*(.45+.9*mic+sc*.6)*.85;}
 if(finish==21){float k=fx1*.5;vec2 P=p*k,i0=floor(P),f=fract(P);float d1=9.;vec2 dv=vec2(0.);for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 b=vec2(float(x),float(y));
  vec2 o=b+vec2(h(i0+b),h(i0+b+4.7))*.8+.1;float d=length(f-o);if(d<d1){d1=d;dv=f-o;}}float lt=dot(normalize(vec3(-dv*fx2*3.,1.)),normalize(vec3(-.5,.6,.6)));
  c*=.5+.7*lt;c+=c3*pow(max(lt,0.),20.)*fx3*.35;}
 if(finish==22){float k=fx1*.5;vec2 P=p*k,i0=floor(P),f=fract(P);float d1=9.,d2=9.;vec2 bs=vec2(0.);for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 b=vec2(float(x),float(y));
  vec2 o=b+vec2(h(i0+b),h(i0+b+2.9))*.8+.1;float d=length(f-o);if(d<d2){if(d<d1){d2=d1;d1=d;bs=i0+o;}else d2=d;}}
  c=mix(c,c*vec3(1.15,.95,.55)+vec3(.08,.05,0.)*v,fx2*.6)*(.85+.3*h(bs));c=mix(c,c0*.3,(1.-smoothstep(.0,.04,d2-d1))*fx3);}
 if(finish==23){float t=fbm(p*fx2*2.+v*2.+seed);vec3 pl=mix(c2,c3,.5+.5*sin(t*6.+v*4.));c=mix(c,c*.6+pl*.5*clamp(v,0.,1.)*(1.-fx3*.4),fx1*.7);}
 if(finish==24)c+=c3*pow(.5+.5*sin(p.y*fx1*6.+TH*floor(fx3)*2.+n(p*3.)*3.),12.)*fx2*.12*clamp(v,0.,1.);
 if(finish==25)c+=c3*smoothstep(.04,.0,loc)*fx3*.18;
 if(finish==26)c=mix(c,c0*.35,1.-smoothstep(fx2*.12,fx2*.12+.03,loc));
 if(finish==27){float lk=exp(-length((uv-vec2(fx3,1.)+C(1.)*.08)*vec2(1.2,2.))*2.);c+=mix(c3,vec3(1.,.55,.25),fx2)*lk*fx1*.6;}
 if(finish==28){float d=mix(length(p),max(abs(p.x)/1.6,abs(p.y)),fx3);float m=smoothstep(fx1,fx1-.05-fx2*.6,d);float ia=irAngle*.0174533;vec3 bg=mix(ir1,ir2,clamp(dot(uv-.5,vec2(cos(ia),sin(ia)))+.5,0.,1.));c=c*m+bg*irFill*(1.-m);}
 if(finish==29){vec2 fq=gl_FragCoord.xy*(540./r.y)/fx2;float w=.5+.25*(sin(fq.x*3.14159)+sin(fq.y*3.14159));c*=1.+(w-.5)*.25*fx1+(n(fq*.5)-.5)*.1*fx1;c=mix(c,floor(c*8.)/8.,fx3*.5);}
 if(finish==30&&loc>.5){vec2 fq=gl_FragCoord.xy*(540./r.y);c+=(h(floor(fq/1.5))-.5)*.04*fx2;}
 if(finish==31||finish==38){float e=(loc+.44)/.04;c+=exp(-e*e)*.06*(.5+fx2*4.);}
 if(finish==32&&loc>=0.){c*=1.12;c+=c3*exp(-pow((loc-.85)/.08,2.))*fx3*.35+vec3(.2)*exp(-pow((loc-.4)/.06,2.))*fx3*.1;}
 if(finish==33){float l=abs(fract(length(p-vec2(fx3,0.))*fx1*.5)-.5);c*=1.-fx2*.35*smoothstep(.12,.0,l);c+=c3*.05*fx2*smoothstep(.16,.06,abs(l-.18));}
 if(finish==34){float l=abs(fract(v*fx1+.5)-.5)*2.;float w=(1.-clamp(v,0.,1.))*fx2;c=mix(ramp(v)*1.1,c0*.2,step(l,w*.6)*fx3);}
 if(finish==35){vec2 cl=floor(gl_FragCoord.xy*(540./r.y)/fx1);c=mix(c0,mix(ramp(v),c3,fx3),step(h(cl),clamp(v*fx2,0.,1.)));}
 if(finish==36){float v2=pow(clamp(v,0.,1.),.5+fx3);float q=floor(v2*fx1)/fx1;c=mix(c0,c3,mix(q,v2,fx2*.6));}
 if(finish==37)c=ramp(v)*fx3+c3*smoothstep(.0,.3+fx1,loc)*fx2*.6+c2*smoothstep(.0,.6+fx1,loc)*fx2*.25;
 if(finish==39&&fx3>0.)c*=1.-fx3*.85*smoothstep(.5-fx3*.15-.01,.5-fx3*.15+.01,loc);
 if(finish==40){vec2 d=vec2(cos(fx2*.0174533),sin(fx2*.0174533))*fx1*.05;float vr=field(sp+d)*glow,vb=field(sp-d)*glow;c=vec3(ramp(vr).r,c.g,ramp(vb).b)+c3*abs(vr-vb)*fx3*.4;}
 if(finish==41){vec2 fq=gl_FragCoord.xy*(540./r.y)/fx1;vec2 ci=floor(fq),f=fract(fq);float ov=mod(ci.x+ci.y,2.);float t=mix(sin(f.y*3.14159),sin(f.x*3.14159),ov);
  c*=1.-fx2*.3+fx2*.35*t+(n(fq*vec2(.3,.05))-.5)*fx2*.12;c*=1.+loc*fx3*.18;}
 if(finish==42){float k=fx1*.5;vec2 P=p*k,i0=floor(P),f=fract(P);float d1=9.,d2=9.;for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 b=vec2(float(x),float(y));
  vec2 o=b+vec2(h(i0+b+.7),h(i0+b+6.1))*.8+.1;float d=length(f-o);if(d<d1){d2=d1;d1=d;}else if(d<d2)d2=d;}float ck=smoothstep(.035,0.,d2-d1);
  c+=c3*ck*fx3*.35*(.4+.6*n(p*9.));float fr=fbm(p*5.+seed)*smoothstep(.4,1.4,length(p));c=mix(c,mix(c,c3,.3)*1.1,fr*fx2*.5);}
 if(finish==43){float sk=0.;for(int i=0;i<3;i++){float fi=float(i);float xo=(fi+1.)*fx1*.14;sk+=(max(field(sp+vec2(xo,0.))*glow-.5,0.)+max(field(sp-vec2(xo,0.))*glow-.5,0.))*(1.-fi*.28);}
  c+=mix(c3,vec3(.55,.75,1.),fx3)*sk*fx2*.45+mix(c3,vec3(.55,.75,1.),fx3)*max(v-.6,0.)*fx2*.3;}
 if(finish==44&&fx3>0.)c*=1.-fx3*.8*(1.-smoothstep(0.,.07,min(loc,1.-loc)));
 if(finish==45){c*=1.+(loc>.9?.12:loc>.4?.05:0.);c+=c3*fx3*.12*step(.9,loc)*smoothstep(.1,.25,v);}
 if(finish==46){float fi=floor(TH*4.);vec2 fq=gl_FragCoord.xy*(540./r.y);c*=1.+(h(vec2(fi,seed))-.5)*fx1*.18;
  for(int i=0;i<2;i++){float sx=h(vec2(fi,float(i)*7.+1.));c+=c3*.08*fx2*exp(-pow((uv.x-sx)*r.x*.6,2.))*step(h(vec2(fi,float(i)+3.)),.5);}
  float ds=h(floor(fq/2.)+fi*13.1);c=mix(c,c0,step(.9985,ds)*fx2*.8);c=mix(c,vec3(dot(c,vec3(.3,.59,.11)))*vec3(1.06,.97,.82),fx3);}
 if(finish==47){vec2 fq=gl_FragCoord.xy*(540./r.y);c*=1.-fx2*.25*((n(fq*.6)*.6+fbm(fq*.05)*.4)-.5)*2.;float ed=abs(fract(v*3.)-.5);c*=1.-fx3*.3*smoothstep(.42,.5,ed);}
 if(finish==48){float k=fx1*.5;vec2 P=p*k+C(1.)*.25,ci=floor(P),f=fract(P)-.5;vec2 jo=(vec2(h(ci+.5),h(ci+3.7))-.5)*.4;float R=.18+.22*h(ci+1.9)*fx3*2.;float dd=length(f-jo);
  float ds=smoothstep(R,R-.03,dd)*(.6+.4*smoothstep(R-.08,R,dd));c+=mix(c2,c3,h(ci+9.))*ds*step(h(ci+3.),.45)*fx2*.35*(.3+.7*clamp(v,0.,1.));}
 if(finish==49){vec3 hz=mix(c1,c3,fx2)*.55;float dp=mix(1.,smoothstep(1.6,0.,length(p)),fx3);c=mix(c,hz,fx1*.6*dp*(1.-clamp(v,0.,1.)*.5));}
 if(finish==50){float e=(v-fx1)/(.01+fx2*.06);c+=c3*exp(-e*e)*fx3*.8;}
 if(finish==51){vec2 q=p+vec2(0.,(fx2-fx1)*.5);float d=q.y>0.?length(q)-fx1:rbox(q-vec2(0.,-fx2*.5),vec2(fx1,fx2*.5),0.);
  c=mix(c0*.5+c2*.5*exp(-max(d,0.)*3.)*fx3,c,smoothstep(.006,-.006,d));}
 if(finish==52){float ph=TH/6.28318*floor(fx3+.5);vec3 ws=ramp(abs(fract(clamp(v,0.,1.)*.5+ph+uv.y*.2*fx2)-.5)*2.);c=mix(c,ws*(.4+.6*clamp(v*1.5,0.,1.)),fx1*.6);}
 if(finish==53){vec2 e2=abs(uv-.5)*2.;float cl=pow(smoothstep(1.-fx2*.8-.05,1.,max(e2.x,e2.y)),2.)*(.6+.4*e2.x*e2.y);c+=mix(c2,c3,fx3)*cl*fx1*.7;}
 if(finish==54){float y=uv.y-fx1;c=mix(mix(c1*.6,c2*.8,step(0.,y)),c,fx2)+c3*exp(-abs(y)*r.y/(4.+fx3*40.))*fx3*.7;}
 if(finish==55){float vd=0.;for(int i=0;i<4;i++){float a=float(i)*1.5708+.4;vd+=field(sp+vec2(cos(a),sin(a))*fx1*.25)*glow;}vd=(vd*.25+v)*.5;c=ramp(mix(mix(v,vd,fx2),.5,fx3*.3));}
 if(finish==56&&loc>.5){float dd=(-1.+fx1)-p.y;c*=exp(-dd*(1.+fx2*4.))*(.44+.53*exp(-dd*7.));c+=flTw(c)*c*exp(-dd*dd*900.)*.6;}
 if(finish==57){float x=uv.x-fx1;c*=x<0.?mix(vec3(1.),c1*2.,fx3*.5):mix(vec3(1.),c3,fx3*.5);c+=c3*exp(-abs(x)*r.x/(3.+fx2*30.))*.8;}
 if(finish==58){float a=fx2*.0174533;float t=clamp(dot(uv-.5,vec2(sin(a),cos(a)))+.5,0.,1.);vec3 g=mix(c1,c3,t);c=mix(c,c+g*.35,fx1)*(1.-fx3*.3)+g*fx3*.12;}
 if(finish==59){float t=(loc-.25)/.05;c*=.8+.35*cos(loc*3.14159);c+=c3*exp(-t*t)*fx3*.25;}
 if(finish==60){c*=.85+.3*loc;c+=c3*smoothstep(.95,1.,loc)*fx3*.3;}
 if(finish==61){c*=1.-fx3*.3*loc;}
 if(finish==62){float R=.48-fx2*.2;c=mix(c0*.5,c,smoothstep(R,R-.02-fx3*.1,loc));}
 if(finish==66){float l=abs(fract(v*fx1)-.5);c=mix(c*(1.-fx3*.6),c+c3*.4,smoothstep(.04+fx2*.08,0.,l)*(.3+.7*clamp(v,0.,1.)));}
 if(finish==67){float q=floor(clamp(v,0.,1.)*fx1)/fx1;c=mix(c,ramp(q+.5/fx1),fx2);c*=1.-fx3*.15*fract(v*fx1);}
 if(finish==68){vec2 fq=gl_FragCoord.xy*(540./r.y);c*=1.+(h(floor(fq/max(fx2*3.,.5)))-.5)*fx3*.25;c+=flTw(c)*step(1.-fx1*.04,h(floor(fq)+floor(TH*4.)))*clamp(v,0.,1.)*.8;}
 if(finish==69){float d=rbox(p,vec2(r.x/r.y,1.)*(1.-fx1*.3),fx2*.4);c=mix(c,c0*.3,smoothstep(-.004,.004,d))+c3*exp(-abs(d)*(80.-fx3*70.))*fx3*.4;}
 if(finish==70){vec2 q=p-vec2(fx3*2.-1.,1.3);float a=atan(q.x,-q.y);float ry=smoothstep(.4,.9,fbm(vec2(a*fx1*4.,length(q)*.3)+seed+C(1.)*.3))*exp(-length(q)*.5);c+=mix(c2,c3,.6)*ry*fx2*.6;}
 if(finish==71){float a=-.35;vec2 q=mat2(cos(a),-sin(a),sin(a),cos(a))*(p+vec2(.3,0.))*fx1*.5;q.x+=q.y*.35;vec2 g=abs(fract(q)-.5);c*=mix(1.,.35+.65*smoothstep(.02+fx2*.04,.05+fx2*.05,min(g.x,g.y)),fx3);}
 if(finish==72){vec2 q=p*fx1+C(1.)*.3;float cs=0.;for(int i=0;i<3;i++){float fi=float(i);q=vec2(q.x+sin(q.y+TH+fi),q.y+cos(q.x-TH+fi*1.3));cs+=pow(abs(sin(q.x+q.y)),8.);}c+=mix(c2,c3,.7)*cs*fx2*.15*mix(1.,clamp(v,0.,1.)*1.5,fx3);}
 if(finish==73){float m=fbm(p*vec2(.8,1.6)*fx1+C(1.)*.4+seed);c=mix(c,mix(c1,c3,.5)*.6,smoothstep(.4,.9,m)*fx2*mix(1.,smoothstep(.6,-1.,p.y),fx3));}
 if(finish==74){float y=fx3>.5?1.-uv.y:uv.y;c*=1.-fx2*smoothstep(fx1,0.,y);}
 if(finish==75){c*=1.-fx2*smoothstep(fx1,fx1*.3,abs(uv.y-fx3));}
 if(finish==76){float l=dot(c,vec3(.3,.59,.11));c=mix(c,vec3(l),fx2*.5);c=c*(1.-fx1*.4)+mix(c2,c3,.5)*fx1*.3+fx3*.06;}
 if(finish==77){float v2=field(sp+vec2(fx1*.02,-fx1*.015))*glow;c=mix(c,vec3(ramp(v).r,ramp(v2).g,c.b),.7)*(1.-fx2*.2*h(floor(gl_FragCoord.xy*(540./r.y))))+fx3*.04;}
 if(finish==78){float mx=v;for(int i=1;i<5;i++){mx=max(mx,field(sp+vec2(0.,float(i)*fx1*.06))*glow*(1.-float(i)*.15*fx2));}c=mix(c,ramp(mx),fx3);}
 if(finish==79){float bl=smoothstep(fx2*.3,fx2*.3+.3,abs(uv.y-fx1));if(bl>.01){float vb=0.;for(int i=0;i<4;i++){float a=float(i)*1.5708+.3;vb+=field(sp+vec2(cos(a),sin(a))*bl*fx3*.15)*glow;}c=ramp(mix(v,vb*.25,bl));}}
 if(finish==80){vec2 ci=floor(gl_FragCoord.xy*(540./r.y)/(1.+fx2*2.));c+=c3*step(1.-fx1*.01,h(ci+seed))*(.5+.5*sin(TH*3.+h(ci)*6.28))*(1.-clamp(v*1.5,0.,1.))*(.5+fx3);}
 if(finish==81){if(loc>0.){float t=(loc-.85)/.06;c*=1.+.15*(1.-loc);c+=c3*exp(-t*t)*.15;}}
 if(finish==82){float d=rbox(p,vec2(fx1*1.6,fx2),.004);c=mix(c0*.5+c2*.4*exp(-max(d,0.)*3.)*fx3,c,smoothstep(.004,-.004,d));}
 if(finish==83){float l=dot(c,vec3(.3,.59,.11));c=mix(c,mix(c1,c3,smoothstep(.1,.7,l))*l*2.2,fx1*.5)*(1.+fx2*.2)+(fx3-.5)*.05;}
 if(finish==84){float w=.01+fx3*.06;float cr=min(rbox(p-vec2(0.,-fx1*.12),vec2(w,fx1),0.),rbox(p-vec2(0.,fx1*.38),vec2(fx1*.62,w),0.));c+=mix(c2,c3,.7)*exp(-max(cr,0.)/(.03+.2*fx2))*fx2*.6*(.92+.08*cos(TH));}
 if(finish==85){float d=abs(length(p-vec2(0.,fx3))-fx1);c+=c3*exp(-d/(.01+fx2*.08))*fx2*.6*(.92+.08*cos(TH));}
 if(finish==86){float fg=fbm(vec2(p.x*1.2,p.y*3.)+C(1.)*.4+seed);float top=-1.+fx1;c=mix(c,mix(c1,c3,fx3)*(.5+.5*fg)*.8,smoothstep(top,top-.5,p.y)*fx2*(.4+.6*fg));}
 if(finish==87){float bm=0.;for(int i=0;i<2;i++){float fi=float(i),s2=fi*2.-1.;vec2 q=p-vec2(s2*r.x/r.y*.8,1.05);float t0=-1.5708-s2*(.35+fx3*.4)+.08*sin(TH+fi);float al=dot(q,vec2(cos(t0),sin(t0))),pd=dot(q,vec2(-sin(t0),cos(t0)));float w=(.02+fx1*.12)*max(al,0.)+.02;bm+=exp(-pd*pd/(w*w))*step(0.,al)*exp(-al*.3);}c+=mix(c2,c3,.6)*bm*fx2*.5;}
 if(finish==88){c*=1.+fx3*.15*sin(TH*floor(fx2+.5));}
 if(finish==89){vec2 g=abs(fract(uv*vec2(r.x/r.y,1.)*fx1)-.5);c*=1.-fx2*.7*smoothstep(.5-fx3*.02-.002,.5,max(g.x,g.y));}
 if(finish==90){float a=fx3*.0174533;float e=(dot(uv-.5,vec2(cos(a),sin(a)))-(fract(TH/6.28318)-.5)*1.6)/(.01+fx1*.08);c+=c3*exp(-e*e)*fx2*.7;}
 if(finish==91){float l=abs(fract(uv.y*fx1+TH/6.28318*2.)-.5);c+=mix(c2,c3,.6)*smoothstep(.005+fx3*.03,0.,l)*fx2*.6*(.5+.5*sin(uv.x*6.+TH));}
 if(finish==92){float d=fx3-uv.y;if(d>0.){float gx=abs(fract((uv.x-.5)/d*fx1*.3)-.5),gz=abs(fract(fx1*.15/d-TH/6.28318)-.5);c+=mix(c2,c3,.5)*smoothstep(.04,0.,min(gx,gz))*smoothstep(0.,.3,d)*fx2*.5;}}
 if(finish==93){vec2 ci=floor(gl_FragCoord.xy*(540./r.y)/(1.+fx2*2.));c+=c3*step(1.-fx1*.03,h(ci+seed+1.))*pow(.5+.5*sin(TH*3.+h(ci)*6.28),8.)*clamp(v*1.5,0.,1.)*(.6+fx3);}
 if(finish==94){vec2 dr=vec2(cos(fx3*.0174533),sin(fx3*.0174533))*fx1;float e1=field(sp+dr*.08)*glow,e2=field(sp+dr*.16)*glow;c=max(c,max(ramp(e1)*fx2*.6,ramp(e2)*fx2*.3));}
 if(finish==95){c*=1.-smoothstep(1.-fx3*.06-.005,1.,loc)*.9;}
 if(finish==96){float d=abs(length(p)-fx1)-fx2*.5;c=mix(c,c0*.4,smoothstep(-.005-fx3*.1,.005,d));}
 if(finish==97){float l=abs(fract(gl_FragCoord.y*(540./r.y)/fx1)-.5)*2.;float t=clamp(v,0.,1.);c=mix(c,mix(c0,c*(1.+fx3*.3),smoothstep(t+.1,t-.1,l)),fx2);}
 if(finish==98){c*=mix(1.,smoothstep(0.,fx1*.5,min(uv.x,1.-uv.x)),fx2)*mix(1.,smoothstep(0.,fx1*.5,min(uv.y,1.-uv.y)),fx3);}
 if(finish==99){c*=1.-smoothstep(.44-fx3*.04,.5,loc)*.5;c+=c3*smoothstep(.4,.46,loc)*(1.-smoothstep(.46,.5,loc))*fx3*.2;}
 if(finish==100){vec2 q=p*fx2*3.+1.7;vec2 ci=floor(q),f=fract(q)-.5;float st=(exp(-abs(f.x)*80.)*exp(-abs(f.y)*6.)+exp(-abs(f.y)*80.)*exp(-abs(f.x)*6.))*step(h(ci+seed),.25)*(.6+.4*sin(TH*2.+h(ci)*6.28));c+=c3*st*fx1*clamp(v,0.,1.)*1.2*(.5+fx3);}
 if(finish==101){vec2 q=p*fx1+C(1.)*.5;float sm=fbm(q+fbm(q*1.5+C(2.)*.3+seed)*2.);c=mix(c,c+mix(c1,c3,.5)*.5,smoothstep(.5,.85,sm)*fx2)*(1.-fx3*.2*sm);}
 if(finish==102){float e=(dot(uv-.5,vec2(cos(.7),sin(.7)))-(fract(TH/6.28318*floor(fx3+.5))*2.-1.)*(.8+(.05+fx1*.3)*2.5))/(.05+fx1*.3);c*=1.+exp(-e*e)*fx2*.8;}
 if(finish==103){vec2 g=abs(fract(p*fx1*.5)-.5);c+=c3*smoothstep(.01+fx3*.02,0.,min(g.x,g.y))*fx2*.2;}
 if(finish==104){vec2 g=fract(gl_FragCoord.xy*(540./r.y)/fx1)-.5;c*=mix(1.,smoothstep(.5,.2-fx3*.2,length(g))*1.2,fx2);}
 if(finish==105){c*=1.+loc*fx3*.25;}
 if(finish==106){c*=1.+loc*fx2*.12;}
 if(finish==107){c*=1.-smoothstep(.04,0.,loc)*fx3*.7;c+=c3*smoothstep(.02,0.,loc)*fx3*.15;}
 if(finish==108){c*=mix(1.,smoothstep(0.,.5,length(p)),fx3);}
 if(finish==110){float e=pow(length(uv-.5)*1.4,2.+(1.-fx2)*3.);c=mix(c,mix(c1,c3,fx3)*.8,clamp(e*fx1*1.5,0.,1.));}
 if(finish==111){vec2 sc=vec2(sin(TH)*fx3*.8*r.x/r.y,cos(TH)*fx3*.3);float d=length(p-sc);c*=mix(1.,.04+.96*exp(-d*d/(fx1*fx1+.01))+.35*exp(-d*d/(fx1*fx1*.18+.003)),fx2);}
 if(finish==112){float b=fx1*.25,y=min(uv.y,1.-uv.y),xb=fx3*.25,x=min(uv.x,1.-uv.x);c=mix(c0*.3,c,smoothstep(b-.002,b+.002,y)*smoothstep(xb-.002,xb+.002,x))+c3*exp(-abs(y-b)*r.y/(2.+fx2*20.))*fx2*.4*step(.001,b);}
 if(finish==113){c*=1.+pow(.5+.5*cos(TH*floor(fx2+.5)),2.+fx3*6.)*fx1*.6;}
 if(finish==115){float a=fx3*.0174533;c*=1.-fx2*.5+fx2*.5*smoothstep(-.3,.3,sin(dot(p,vec2(cos(a),sin(a)))*fx1*3.14159+TH));}
 if(finish==116){float st=h(floor(gl_FragCoord.xy*(540./r.y)/(1.+fx2*3.))+floor(TH*12.)*7.1);c=max(mix(c,c*(.7+.6*st),fx1*.5)+(st-.5)*fx3*.05*(.25+flLum(c)*2.),0.);}
 if(finish==117){float d=abs(rbox(p,vec2(r.x/r.y,1.)*(1.-fx1*.25),.02));c+=mix(c2,c3,.6)*exp(-d/(.004+fx2*.05))*fx3*.8*(.9+.1*cos(TH));}
 if(finish==118){float bl=smoothstep(fx2*.6,fx2*.6+.6,length(p));if(bl>.01){float vb=0.;for(int i=0;i<4;i++){float a=float(i)*1.5708+.6;vb+=field(sp+vec2(cos(a),sin(a))*bl*fx1*.15)*glow;}c=ramp(mix(v,vb*.25,bl))*(1.-fx3*.4*bl);}}
 if(finish==119){c=mix(c0*.4,c,smoothstep(.01,-.01,loc));}
 if(finish==121){c*=1.-fx3*.5*smoothstep(.3,.7,loc);}
 if(finish==122){vec2 fq=gl_FragCoord.xy*(540./r.y)/fx1;float a=fx2*.0174533;float l1=abs(fract(dot(fq,vec2(cos(a),sin(a))))-.5),l2=abs(fract(dot(fq,vec2(-sin(a),cos(a))))-.5);float t=clamp(v,0.,1.);c=mix(c,c0,max(step(l1,.5-t*.5)*step(t,.85),step(l2,.4-t*.5)*step(t,.5))*fx3*.8);}
 if(finish==123){float u=abs(fract(clamp(v,0.,1.)*.5+fx2*.5)-.5)*2.;c=mix(c,ramp(pow(u,1.+fx3)),fx1);}
 if(finish==124){c*=1.-smoothstep(.42,.5,loc)*fx3*.6;c+=c3*smoothstep(.44,.48,loc)*(1.-smoothstep(.48,.5,loc))*fx3*.15;}
 if(finish==125){c*=1.+loc*fx2*.15;}
 if(finish==126){float f=fract(uv.x*fx1);float op=fx2*(1.-fx3*.5+fx3*.5*sin(TH));c*=mix(1.,.08,smoothstep(op*.5,op*.5+.02,abs(f-.5)));}
 if(finish==128){float d=length(p)/fx1;c+=mix(c3,vec3(1.),fx3)*exp(-d*d*2.)*fx2*.5;}
 if(finish==129){vec2 q=p*(6.+fx2*10.)+C(1.)*.8;vec2 ci=floor(q),f=fract(q)-.5;vec2 jo=(vec2(h(ci+.7),h(ci+2.9))-.5)*.6+vec2(sin(TH+h(ci)*6.28),cos(TH+h(ci+1.)*6.28))*.1*fx3;c+=c3*exp(-dot(f-jo,f-jo)*260.)*step(h(ci+seed+4.),fx1*.5)*.6;}
 if(finish==130){for(int i=0;i<5;i++){float fi=float(i);if(fi>=fx1)break;vec2 cc=vec2(sin(TH+fi*2.3)*1.2,cos(TH+fi*1.7)*.6);float d=length(p-cc)/fx2;c+=mix(c2,c3,h(vec2(fi,seed)))*exp(-d*d*3.)*fx3*.35;}}
 if(finish==131){c+=c3*smoothstep(.42,.5,loc)*fx3*.2;c*=.85+.3*(1.-loc);}
 if(finish==132){vec2 ctr=vec2(0.,fx2);float vb=v;for(int i=1;i<5;i++){vb+=field(ctr+(sp-ctr)*(1.-float(i)*fx1*.04))*glow;}c=mix(c,ramp(vb*.2),fx3);}
 if(finish==133){vec2 dr=vec2(cos(fx2*.0174533),sin(fx2*.0174533))*fx1*.05;float vb=v;for(int i=1;i<5;i++){vb+=field(sp+dr*float(i))*glow;}c=mix(c,ramp(vb*.2),fx3);}
 if(finish==134){c=mix(c0,mix(c3,ramp(v),fx3),smoothstep(fx1-fx2*.2-.005,fx1+fx2*.2+.005,v));}
 if(finish==135){float d=length(p)-fx1;c=mix(c,c0*.3,smoothstep(-.01-fx2*.2,.01,d))+c3*exp(-abs(d)*(60.-fx3*50.))*fx3*.5;}
 if(finish==136){float e=(loc+.44)/.04;c+=exp(-e*e)*.06*(.5+fx2*4.);}
 if(finish==137){vec2 fq=gl_FragCoord.xy*(540./r.y);c*=1.-fx1*.15+fx1*.25*(fbm(fq*.02)*.6+n(fq*.4)*.4);c*=1.+(n(fq*vec2(.05,.8))-.5)*fx2*.12;c=mix(c,c*vec3(1.06,1.,.9),fx3);}
 if(finish==138){vec2 fq=gl_FragCoord.xy*(540./r.y)*(.5+fx1);float g=n(fq*vec2(.15+.85*(1.-fx2),1.2)+seed)*.5+n(fq*.8)*.5;float t=clamp(v,0.,1.);c*=mix(1.,smoothstep(.7-t*.7,.8-t*.7,g)*1.25,fx3);}
 if(finish==139){float t=pow(clamp(uv.y,0.,1.),1.+(1.-fx2)*3.);c=c*(1.-fx1*.5*(1.-t))+mix(c3,vec3(1.),fx3)*t*fx1*.15;}
 if(finish==140){vec2 q=p*3.+C(1.)*.3;float cs=0.;for(int i=0;i<2;i++){q=vec2(q.x+sin(q.y+TH),q.y+cos(q.x-TH));cs+=pow(abs(sin(q.x+q.y)),6.);}c=mix(c,c*vec3(.6,.9,1.2),fx3)+c3*cs*fx2*.08;}
 if(finish==141){float a=fx2*.0174533+sin(TH)*.05;float vg=field(mat2(cos(a),-sin(a),sin(a),cos(a))*sp*(1.+fx1*.5))*glow;c=max(c,ramp(vg)*fx3*.7);}
 if(finish==142){float a=fx3*.0174533;float f=fract(dot(p,vec2(-sin(a),cos(a)))*fx1*.5);c=mix(c0*.3,c,smoothstep(fx2+.02,fx2,abs(f-.5)*2.));}
 if(finish==143){vec2 f=fract(p*fx1*.5)-.5;c=mix(c0*.3,c,smoothstep(fx2*.5+.01+fx3*.1,fx2*.5,length(f)));}
 if(finish==144){float w=fx2*.5;float cr=min(rbox(p-vec2(0.,-fx1*.12),vec2(w*fx1,fx1),0.),rbox(p-vec2(0.,fx1*.38),vec2(fx1*.62,w*fx1),0.));c=mix(c0*.4+c2*.4*exp(-max(cr,0.)*4.)*fx3,c,smoothstep(.005,-.005,cr));}
 if(finish==145){float d=(abs(p.x)+abs(p.y))*.7071-fx1;c=mix(c0*.4+c2*.4*exp(-max(d,0.)*4.)*fx3,c,smoothstep(.005+fx2*.1,-.005,d));}
 if(finish==146){vec2 fq=gl_FragCoord.xy*(540./r.y)/(1.+fx2*4.);c*=1.+(n(fq*.5+C(floor(fx3+.5))*3.)-.5)*fx1*.6*clamp(v*1.5,0.,1.);}
 if(finish==147){vec2 b=vec2(r.x/r.y,1.)*(1.-fx1*.2);float d1=abs(rbox(p,b,0.)),d2=abs(rbox(p,b-fx2*.08,0.));c+=c3*(smoothstep(.006,0.,d1)+smoothstep(.006,0.,d2)*.6)*fx3*.5;}
 if(finish==148){float l=pow(clamp(dot(c,vec3(.3,.59,.11)),0.,1.),1.+fx3);c=mix(c,mix(c0,mix(c2,c3,fx2),l*1.4),fx1);}
 if(finish==149){float bm=0.;for(int i=0;i<6;i++){float fi=float(i);float x0=(fi-2.5)*.6*(r.x/r.y)/1.8;float a=sin(TH+fi*1.7)*.3*fx3;vec2 q=p-vec2(x0,1.05);float dx=q.x*cos(a)+q.y*sin(a),dy=-q.x*sin(a)+q.y*cos(a);float w=.02+max(-dy,0.)*.12*fx2;bm+=exp(-dx*dx/(w*w))*step(dy,0.)*exp(dy*.6);}c+=c3*bm*fx1*.25;}
 if(finish==150){float st=0.;for(int i=1;i<3;i++){float fi=float(i);st+=(field(sp+vec2(fi*.15*fx2,0.))+field(sp-vec2(fi*.15*fx2,0.)))*glow*(1.-fi*.3);}st=max(st/2.8-.4,0.);c+=mix(c3,vec3(.5,.7,1.),fx3)*st*fx1;}
 if(finish==151){float fl=1.+(h(vec2(floor(TH*4.),3.))-.5)*.06*fx3;c=mix(c,c*vec3(1.08,.98,.85)+vec3(.03,.02,.01),fx1)*fl;c=c*(1.-fx2*.15)+fx2*.06;vec2 dq=gl_FragCoord.xy/r.y*40.;c=mix(c,vec3(.9,.85,.75)*.5,step(.9985,h(floor(dq)+floor(TH*4.)))*fx3);}
 if(finish==152){vec2 L=vec2(cos(TH)*.6,.45+sin(TH)*.1)*fx2*1.5;float f=exp(-length(p-L)*8.)*.8+exp(-abs(p.y-L.y)*60.)*exp(-abs(p.x-L.x)*1.5)*.4;for(int i=1;i<4;i++){float fi=float(i);vec2 g=-L*(fi*.5-.2);float dg=length(p-g);f+=smoothstep(.06*fi,.05*fi,dg)*.06+exp(-abs(dg-.08*fi)*80.)*.08;}c+=mix(c3,vec3(.6,.8,1.),fx3)*f*fx1;}
 if(finish==153){float e=v-fx2;float l=exp(-e*e/(.0004+fx3*.004));c=c*(1.-fx1*.7)+c3*l*fx1*1.2;}
 if(finish==154){float l=dot(c,vec3(.3,.59,.11))*(1.+fx2);c*=1.+fx2;c=mix(c,mix(vec3(1.),c3*1.2,fx3),smoothstep(.9-fx1*.6,1.1-fx1*.6,l));}
 if(finish==155){c*=1.+(sin(TH*23.)*.5+sin(TH*37.)*.5)*fx2*.04;c=mix(c,c*smoothstep(1.2,.2,length((uv-.5)*vec2(r.x/r.y,1.))),fx3*.6);}
 if(finish==156){float hz=fbm(p*1.2+C(1.)*.3+vec2(seed));c=c+mix(c1,c2,.4)*hz*fx1*.35*(1.-clamp(dot(c,vec3(.33)),0.,1.)*fx3);c=mix(c,c*.9+.05,fx2*.3);}
 if(finish==157){float b=max(v-(.7-fx2*.4),0.);c+=ramp(min(v+.2,1.))*b*fx1*1.2+c3*pow(max(v-.8,0.),2.)*fx3*2.;}
 if(finish==158){c*=1.-fx3*.6*(1.-smoothstep(0.,.06,loc)*smoothstep(1.,.94,loc));}
 if(finish==159){float d=rbox(p,vec2(fx1*.35,fx1),fx1*.35);c=mix(c0*.4+c2*.4*exp(-max(d,0.)*4.)*fx3,c,smoothstep(.005+fx2*.1,-.005,d));}
 if(finish==160){vec2 b=vec2(r.x/r.y,1.)*(1.-fx1*.25);vec2 dq=b-abs(p);float L=.15+fx2*.3;float l=min(max(abs(dq.y),max(-dq.x,dq.x-L)),max(abs(dq.x),max(-dq.y,dq.y-L)));c+=c3*smoothstep(.006,0.,l)*fx3;}
 if(finish==161){float t=fract(TH/6.28318*floor(fx3+.5))*3.-1.;float d=(p.x*.6+p.y)/(r.x/r.y*.6+1.)-t;float s2=exp(-d*d/(.002+fx2*.02));c+=c3*s2*fx1*.6*clamp(v*1.5,0.,1.)+vec3(1.)*s2*fx1*.1;}
 if(finish==162){float w=1./fx1;float id=floor(p.x/w);float hh=h(vec2(id,seed+5.));vec2 hc=vec2((id+.5+(hh-.5)*.3)*w,-1.+fx2*.35+hh*.06);float R=w*.28;float d=length(p-hc)-R;d=min(d,rbox(p-vec2(hc.x,-1.2),vec2(w*.48,hc.y+1.2-R*1.2),w*.2));if(h(vec2(id,seed+9.))<fx3){float sw=sin(TH+hh*6.28)*.15;vec2 ap=p-vec2(hc.x+w*.4,hc.y);ap=mat2(cos(sw),-sin(sw),sin(sw),cos(sw))*ap;d=min(d,rbox(ap-vec2(0.,R*3.),vec2(w*.07,R*3.),w*.05));d=min(d,length(ap-vec2(0.,R*6.2))-w*.1);}c=mix(c0*.15,c,smoothstep(-.004,.004,d));}
 if(finish==163){float ph=fract(TH/6.28318*floor(fx2*8.+1.));c*=1.+exp(-ph*30.)*fx1*1.5;c+=c3*exp(-ph*20.)*fx3*.3;}
 if(finish==164){float R=mix(2.2,.25,fx1*(.5-.5*cos(TH)));float d=length(p)-R;c=mix(c0*.2,c,smoothstep(.01+fx2*.2,-.01,d))+c3*exp(-abs(d)*60.)*fx3*.5;}
 if(finish==166){c*=mix(1.,smoothstep(0.,.5,loc),fx3);}
 if(finish==168){vec2 q=abs(p);float d=max(q.x*.866+q.y*.5,q.y)-fx1;c=mix(c0*.4+c2*.4*exp(-max(d,0.)*4.)*fx3,c,smoothstep(.005+fx2*.1,-.005,d));}
 if(finish==169){vec2 q=p-vec2(0.,-.15*fx1);float d=max(abs(q.x)*.866+q.y*.5,-q.y)-fx1*.5;c=mix(c0*.4+c2*.4*exp(-max(d,0.)*4.)*fx3,c,smoothstep(.005+fx2*.1,-.005,d));}
 if(finish==170){c=mix(c,ramp(abs(fract(clamp(v,0.,2.)*(.5+fx2*1.5))*2.-1.)),fx1);c=mix(c,c*c*1.6,fx3*.5);}
 if(finish==172){float v2=field(sp*(1.+fx2)+vec2(1.3,-.4)*fx2+C(1.)*.15*fx3)*glow;c=1.-(1.-c)*(1.-ramp(v2)*fx1*.8);}
 if(finish==173){float x0=.3*(fx2*2.-1.);float f1=abs(p.x-x0),f2=abs(p.y+p.x*.3-.2);c*=1.+(-step(p.x,x0)*.08+step(p.y+p.x*.3,.2)*.05)*fx1*2.-exp(-f1*60.)*.15*fx1-exp(-f2*60.)*.1*fx1;c*=1.+(n(gl_FragCoord.xy/r.y*300.)-.5)*fx3*.12;}
 if(finish==174){float aa=0.;for(int L=0;L<2;L++){float fl=float(L);float k=(4.+fl*4.)*(.5+fx2);float cx=floor(p.x*k);float gx=fract(p.x*k)-.5;float hh=h(vec2(cx,fl*7.+seed));float y=1.2-fract(hh+fract(TH/6.28318))*2.4;float x=(h(vec2(cx,fl+9.))-.5)*.6+sin(TH+hh*6.28)*.12;vec2 d=vec2((gx-x)/k,p.y-y);float sz=.003+.005*h(vec2(cx,fl+4.));aa+=exp(-dot(d,d)/(sz*sz))*(.4+.6*hh)*(1.-fl*.3);}c+=mix(c3,vec3(1.),fx3)*aa*fx1;}
 if(finish==175){c*=.9+.1*sin(loc*3.14159);}
 if(finish==176){c*=1.-fx3*.5*(1.-smoothstep(0.,.08,loc));}
 if(finish==177){vec2 g=abs(fract(p*fx1*.5)-.5);float l=smoothstep(.02+fx2*.04,0.,min(g.x,g.y));c+=c*l*fx3*1.5+c3*l*fx3*.05;}
 if(finish==178){float m=0.;for(int i=0;i<4;i++){float fi=float(i);vec2 cp=vec2((fi-1.5)*.9*fx2+sin(TH+fi*1.7)*.2*fx3,-.55);vec2 q=(p-cp)*vec2(1.,3.);m+=exp(-dot(q,q)*4.);}c=c*(1.-fx1*.75)+c*m*fx1*1.4;}
 if(look>=249&&look<255){vec2 pp=dyn(sp);vec3 pc=pcol(pp);vec3 pgl=plight(pp);float pL=clamp(dot(pc,vec3(.299,.587,.114)),0.,1.);pc+=(look==253)?pgl*.22*(1.-.65*pL)+pc*pgl*2.6*(1.-.45*pL):pgl*(1.-.65*pL);float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));pc*=clamp((lc+.02)/(l0+.02),0.,2.5);pc=ptreat(pc,pp,p00);pc*=glow;pc=pc/(1.+max(pc-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(pc,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(pc,vec3(.299,.587,.114)),0.));}
 if(look==237){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  if(jmpN>.5){float jn=floor(jmpN+.5),jt=APH*jn,js=floor(jt),jq=mod(js-1.+jn,jn),jf=smoothstep(0.,.1,fract(jt));vec3 jo=mix(vec3(h(vec2(jq,seed+3.)),h(vec2(jq,seed+9.)),h(vec2(jq,seed+15.))),vec3(h(vec2(js,seed+3.)),h(vec2(js,seed+9.)),h(vec2(js,seed+15.))),jf)-.5;float jr=jo.z*1.6*jmpD;pp=mat2(cos(jr),-sin(jr),sin(jr),cos(jr))*pp*(1.+jo.z*.3*jmpD)+jo.xy*2.2*jmpD;}vec2 g=gl_FragCoord.xy*(1080./r.y);float ink=smoke(pp,(lx2)*MOVC,0.)*lx1;float lit=smokeLit(pp,(lx2)*MOVC,0.);
  vec3 inkc=mix(mix(INKA,INKI,smoothstep(.2,.6,lx4)),INKC,smoothstep(.7,1.,lx4));vec3 col=OBS;
  col=mix(col,inkc*(.5+.4*lit)*(.8+.2*fbm(g*.05)),ink);col+=AMBER*max(lit,0.)*ink*.3*lx3;
  col+=bloom(pp,vec2(-.9,.45),1.3,AMBER,.3,1.5)*lx3*.45*(1.-ink*.6);col+=(h(g*.6+floor(ATH*6.))-.5)*.05;
  ac=stage(col,pp,g,lx5*.8,.35);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==238){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec2 hf=vec2(mix(.5,.9,lx1)*a,mix(.3,.55,lx1));float d=panel(pp,vec2(0.),hf,.06);
  float pm=smoothstep(.006,-.006,d);float border=smoothstep(.006,.0,abs(d))*.5;float H=hz(pp,(.6)*MOVC);
  vec3 col=vec3(0.);col+=bloom(pp,vec2(-.7*a,.6),1.1,AMBER,.3,1.4)*.8*H;col+=bloom(pp,vec2(.8*a,-.5),1.,INDIGO,-.3,1.3)*.7*H;
  vec3 glass=col*.75+WARM*.05;float sweep=exp(-abs(pp.x-((ES(APH)*2.-1.)*MOV)*hf.x*1.1)*2.5)*lx3*.35*smoothstep(.0,.2,fract(APH))*smoothstep(1.,.8,fract(APH));
  glass=(glass+WARM*sweep)*scan(g,lx2,2.4);glass+=WARM*(h(g*.5+floor(ATH*8.))-.5)*.05;
  col=mix(col,glass,pm)+WARM*border*.6;col+=mix(AMBER,INDIGO,smoothstep(-.6*a,.6*a,pp.x))*exp(-abs(d)*6.)*lx4*.5*(1.-pm*.5);
  ac=stage(col,pp,g,lx5,.35);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==239){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec2 hf=vec2(mix(.5,.9,lx1)*a,mix(.3,.55,lx1));float d=panel(pp,vec2(0.),hf,.06);float pm=smoothstep(.006,-.006,d);
  vec3 inkc=mix(mix(INKA,INKI,smoothstep(.2,.6,lx4)),INKC,smoothstep(.7,1.,lx4));
  float ink=smoke(pp,(.5)*MOVC,0.)*lx2;float lit=smokeLit(pp,(.5)*MOVC,0.);vec3 col=OBS;col=mix(col,inkc*(.5+.4*lit),ink);col+=AMBER*max(lit,0.)*ink*.25;
  col+=bloom(pp,vec2(-.75*a,.55),1.,AMBER,.3,1.4)*.5*(1.-ink*.5);col+=bloom(pp,vec2(.8*a,-.5),.9,INDIGO,-.3,1.3)*.45;
  float inkB=smoke(pp*.85,(.5)*MOVC,.04)*lx2;vec3 glass=mix(OBS*1.5,inkc*.45,inkB)*.9+WARM*.045+WARM*.02*fbm(g*.03+seed);
  glass*=scan(g,lx3,2.4);glass+=WARM*(h(g*.5+floor(ATH*8.))-.5)*.04;
  col=mix(col,glass,pm)+WARM*smoothstep(.006,0.,abs(d))*.4+mix(AMBER,INDIGO,smoothstep(-.6*a,.6*a,pp.x))*exp(-abs(d)*6.)*.3*(1.-pm);
  ac=stage(col,pp,g,lx5,.35);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==240){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);float nb=floor(lx1+.5);vec3 col=vec3(0.);float H=hz(pp*1.3,(1.)*MOVC);
  for(int i=0;i<7;i++){float fi=float(i);if(fi>=nb)break;float k=fi/max(nb-1.,1.);vec2 src=vec2((k-.5)*.9*a,1.3);float aim=-1.5708+(k-.5)*.5;
  float ang=aim+((SP(APH*2.+fi*.06)-.5)*MOV)*.22*lx4;float b=beam(pp,src,ang,.08,1.8,.5);vec3 tint=mod(fi,2.)<.5?mix(AMBER,WARM,.5):INDIGO*.7;
  col+=tint*b*(.6+.4*H)*(1.1-k*.2);col+=bloom(pp,src,.35,tint,0.,1.)*.3;}
  float ink=smoke(pp,(.6)*MOVC,0.)*lx2;float lit=smokeLit(pp,(.6)*MOVC,0.);col=mix(col,col*.25+INKI*.06+AMBER*max(lit,0.)*.08,ink);
  col*=scan(g,lx3,2.2);col+=INDIGO*smoothstep(-.2,-1.2,pp.y)*.05;
  ac=stage(col,pp,g,lx5,.45);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==241){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);float i1=smoke(pp+vec2(.35*a,0.),(lx2)*MOVC,0.)*lx1,i2=smoke(pp*.95-vec2(.35*a,.1),(lx2)*MOVC,.07)*lx1;float l1=smokeLit(pp+vec2(.35*a,0.),(lx2)*MOVC,0.),l2=smokeLit(pp*.95-vec2(.35*a,.1),(lx2)*MOVC,.07);
  vec3 col=OBS*(.8+.2*fbm(g*.04));col=mix(col,INKI*(.5+.4*l1),i1);col=mix(col,INKA*(.5+.4*l2),i2*(1.-i1*.5));col=mix(col,mix(INKI,INKA,.5)*.5,i1*i2*.6);
  col+=WARM*max(l1,0.)*i1*.2*lx3+WARM*max(l2,0.)*i2*.25*lx3;col+=bloom(pp,vec2(0.,.95),1.2,WARM,0.,1.8)*lx3*.5*(1.-max(i1,i2)*.5);
  col*=scan(g,lx4,2.4);col+=(h(g*.6+floor(ATH*6.))-.5)*.05;
  ac=stage(col,pp,g,lx5*.8,.35);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==242){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec2 ctr=vec2(MOV*EO(APH)*.1,.1);float e=length(pp*vec2(1./a,1.));vec3 col=vec3(0.);
  for(int ch=0;ch<3;ch++){float fc=float(ch);vec2 q=pp+vec2((fc-1.)*lx4*.012*e,0.);vec3 b=bloom(q,ctr,1.1,AMBER,0.,1.3)*lx1*1.3;float v=ch==0?b.r:ch==1?b.g:b.b;if(ch==0)col.r=v;else if(ch==1)col.g=v;else col.b=v;}
  col*=hz(pp,(.5)*MOVC)*.5+.6;float ink=smoke(pp,(.4)*MOVC,0.)*.5;col=mix(col,col*.35+INKI*.05,ink*(1.-lx1*.3));
  float roll=((ES(APH*2.)*2.-1.)*MOV)*1.3;col+=WARM*exp(-abs(pp.y-roll)*5.)*lx3*.25*smoothstep(.0,.15,fract(APH*2.))*smoothstep(1.,.85,fract(APH*2.));
  col*=scan(g,lx2,2.4);col+=INDIGO*smoothstep(.5,1.6,length(pp))*.06;
  ac=stage(col,pp,g,lx5,.45);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==243){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);float nc=floor(lx1+.5);vec3 col=vec3(0.);float H=hz(pp*vec2(.8,1.4),(.9)*MOVC);
  for(int i=0;i<9;i++){float fi=float(i);if(fi>=nc)break;float k=fi/max(nc-1.,1.);float x=(k-.5)*1.7*a;float w=.07;
  float br=.55+.45*EB(APH*(1.+mod(fi,2.))+fi*.07)*lx3+(1.-lx3)*.3;vec3 tint=mod(fi,2.)<.5?AMBER:INDIGO;
  float core=exp(-abs(pp.x-x)/w);float halo=exp(-abs(pp.x-x)/(w*4.));float len=smoothstep(-1.2,-.3,pp.y)*smoothstep(1.3,.4,pp.y);
  col+=(mix(tint,WARM,core*.6)*core*1.3+tint*halo*.4)*len*br*(.75+.25*H);col+=bloom(pp,vec2(x,-.95),.5,tint,0.,1.6)*br*.3;}
  float ink=smoke(pp,(.5)*MOVC,0.)*lx2;float lit=smokeLit(pp,(.5)*MOVC,0.);col=mix(col,col*.25+INKI*.05+AMBER*max(lit,0.)*.06,ink);
  col*=scan(g,lx4,2.3);
  ac=stage(col,pp,g,lx5,.45);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==244){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  vec2 g=gl_FragCoord.xy*(1080./r.y);float cell=mix(5.,13.,lx2);float ink=smoke(pp,(.45)*MOVC,0.)*lx1;float lit=smokeLit(pp,(.45)*MOVC,0.);
  float L=exp(-length((pp-vec2(.3+MOV*EO(APH)*.1,.3))*vec2(.8,1.))*1.3)*lx3*(.8+.2*hz(pp,(.5)*MOVC));
  float v=clamp(ink*(.55+.35*lit)+L*.6,0.,1.);float hk=halft(g,v,cell,.5);float hm=halft(g+vec2(2.5,1.),v*.9,cell,.76)*.35;
  vec3 col=OBS;col+=mix(INKI,INKA,smoothstep(.2,.7,L))*hk*v*1.1+INKC*hm*v*.4;col+=bloom(pp,vec2(.3,.3),1.1,AMBER,0.,1.2)*lx3*.25;
  col*=scan(g,lx4,2.4);
  ac=stage(col,pp,g,lx5,.35);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==245){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float H=hz(pp,(.6)*MOVC);
  col+=bloom(pp,vec2(-.6*a,.5),1.,AMBER,.3,1.4)*.6*H;col+=bloom(pp,vec2(.7*a,-.4),1.,INDIGO,-.3,1.3)*.55*H;
  float ink=smoke(pp,(.5)*MOVC,0.)*lx4;float lit=smokeLit(pp,(.5)*MOVC,0.);col=mix(col,col*.3+INKI*.05+AMBER*max(lit,0.)*.06,ink);
  for(int i=0;i<3;i++){float fi=float(i);float y=(fi-1.)*mix(.35,.55,lx1);float d=panel(pp,vec2(0.,y),vec2(1.15*a,.1),.03);float bm=smoothstep(.006,-.006,d);
  float sw=exp(-abs(pp.x-((ES(APH+fi*.07)*2.-1.)*MOV)*1.5*a)*2.2)*lx3*.4*smoothstep(.0,.15,fract(APH+fi*.07))*smoothstep(1.,.85,fract(APH+fi*.07));
  vec3 glass=(col*.7+WARM*.05+WARM*sw)*scan(g,lx2,2.4)+WARM*(h(g*.5+floor(ATH*8.)+fi)-.5)*.04;col=mix(col,glass,bm)+WARM*smoothstep(.005,0.,abs(d))*.35;}
  ac=stage(col,pp,g,lx5,.4);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==246){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  vec2 g=gl_FragCoord.xy*(1080./r.y);float R0=mix(.45,.8,lx2);float d=length(pp);float H=hz(pp,(.7)*MOVC);float nl=floor(lx1+.5);
  float ring=exp(-pow((d-R0)*12.,2.))*.7+exp(-pow((d-R0)*3.5,2.))*.3;vec3 col=mix(AMBER,WARM,.35)*ring*.7*(.8+.2*H);
  for(int i=0;i<4;i++){float fi=float(i);float an=1.5708+fi*1.5708+.785;vec2 c0=vec2(cos(an),sin(an))*R0;float lit=fi<nl?1.:.0;float br=lit*(.85+.15*EB(APH*(3.+fi)+fi*.07));
  col+=bloom(pp,c0,.16,AMBER,0.,1.)*br*1.4+bloom(pp,c0,.7,AMBER,0.,1.)*br*.2*(.8+.2*H);col+=WARM*exp(-length(pp-c0)*40.)*br*1.5;col+=INDIGO*exp(-length(pp-c0)*5.)*(1.-lit)*.08;}
  float ink=smoke(pp,(.45)*MOVC,0.)*lx3;float lt=smokeLit(pp,(.45)*MOVC,0.);col=mix(col,col*.3+INKI*.06+AMBER*max(lt,0.)*.08,ink*smoothstep(R0-.25,R0+.3,d));
  col+=INDIGO*smoothstep(.3,1.9,d)*.06*H;col*=scan(g,lx4,2.4);
  ac=stage(col,pp,g,lx5,.4);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==247){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);float H=hz(pp,(.7)*MOVC);vec3 col=vec3(0.);
  col+=bloom(pp,vec2(0.,.05),.95,mix(AMBER,WARM,.5),0.,1.5)*lx1*1.4*(.85+.15*H);
  float ink=smoke(pp,(.5)*MOVC,0.)*lx2*smoothstep(.15,.85,length(pp*vec2(.8,1.)));float lt=smokeLit(pp,(.5)*MOVC,0.);col=mix(col,col*.3+INKI*.06+AMBER*max(lt,0.)*.1,ink);
  float bd=abs(pp.y+.62)-.11;float band=smoothstep(.006,-.006,bd);vec3 glass=(col*.6+WARM*.05)*scan(g,lx4,2.4)+WARM*(h(g*.5+floor(ATH*8.))-.5)*.04;col=mix(col,glass,band*lx3)+WARM*smoothstep(.006,0.,abs(bd))*.35*lx3;
  col+=INDIGO*smoothstep(.6,1.8,length(pp))*.05;
  ac=stage(col,pp,g,lx5,.5);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==248){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec2 hf=vec2(mix(.45,.8,lx1)*a,mix(.25,.45,lx1));float d=panel(pp,vec2(0.,.02),hf,.05);float pm=smoothstep(.006,-.006,d);
  float H=hz(pp,(.5)*MOVC);vec3 col=vec3(0.);
  col+=bloom(pp,vec2(-.55*a+MOV*EO(APH)*.15,.45+MOV*EO(APH*2.+.05)*.05),1.,AMBER,.3,1.4)*.9*(.85+.15*H);col+=bloom(pp,vec2(.65*a+MOV*EO(APH+.4)*.12,-.45),.95,INDIGO,-.3,1.3)*.8*(.85+.15*H);
  float ink=smoke(pp,(.5)*MOVC,0.)*lx3;float lt=smokeLit(pp,(.5)*MOVC,0.);col=mix(col,col*.3+INKI*.06+AMBER*max(lt,0.)*.08,ink);
  vec3 glass=col*.7+WARM*.04+WARM*.02*fbm(g*.03+seed);float st=h(vec2(floor(g.y*.5),floor(ATH*12.)))*h(g*.7+floor(ATH*12.));glass+=WARM*(st-.3)*.12*lx2;glass*=scan(g,lx2,2.6);
  glass+=WARM*exp(-max(-d,0.)*9.)*.08*lx4;
  col=mix(col,glass,pm)+WARM*smoothstep(.005,0.,abs(d))*.45*(.6+.4*lx4)+mix(AMBER,INDIGO,smoothstep(-.6*a,.6*a,pp.x))*exp(-abs(d)*7.)*lx4*.35*(1.-pm);
  ac=stage(col,pp,g,lx5,.4);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==255){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;float K=floor(lx4+.5);float fi=gfi(K);float st=gst(K);vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 jr=vec3(h(vec2(fi,seed+31.)),h(vec2(fi,seed+37.)),h(vec2(fi,seed+41.)));float JD=jmpD;float sd=seed+floor(jr.x*40.+.5)*1.37*step(.01,JD);vec2 q=pp;if(JD>.3&&h(vec2(fi,seed+43.))>.5)q.x=-q.x;q=RT((jr.y-.5)*1.3*JD)*q;q=q*mix(1.,.6+.95*jr.z,JD)+(vec2(h(vec2(fi,seed+47.)),h(vec2(fi,seed+53.)))-.5)*vec2(1.5*a,1.1)*JD+gwv(fi)*.014;vec3 col=vec3(0.);vec2 bq=gbl(q,fi,lx3);vec2 rq=RT(.35+EO(st)*.05)*bq;float str=fbm(vec2(rq.x*.9,rq.y*7.)+sd);float body=smoothstep(.45,.8,fbm(bq*1.2+CR(st)*.2+sd));
  float tooth=smoothstep(.35,.75,n(g*.6+fi*3.))*.6+.4;float v=body*smoothstep(.3,.7,str)*tooth;
  col=OBS*1.3+vec3(.02,.03,.03)+WARM*smoothstep(0.,.6,v)*1.3*lx1;col+=bloom(q,vec2(-.4*a,.3),1.4,AMBER,0.,1.5)*lx2*.25;
  ac=gfin(col,pp,g,fi,lx5,1.,0.);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==256){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;vec3 ro=vloop(.9)*lx4;vec3 rd=normalize(vec3(pp.x,pp.y+.3,1.7));rd.xz=vrot(rd.xz,sin(tA)*.07*lx4);rd.yz=vrot(rd.yz,sin(tA*2.)*.03*lx4);float T=1.;vec3 acc=vec3(0.);float t=.15+h(g)*.22;for(int i=0;i<34;i++){vec3 p=ro+rd*t;
  vec2 cq=p.xz-vec2(.15,.1)*(p.y-5.);float c1=1.-abs(fbm(cq*.5+vec2(cos(tA),sin(tA))*.3+seed)*2.-1.),c2=1.-abs(fbm(cq*.9-vec2(sin(tA),cos(tA))*.25+seed+3.)*2.-1.);float caus=pow(c1*c2,6.)*4.;
  float d=.02+.04*lx2+smoothstep(.5,.9,vfbm(p*.7+vloop(.5)+seed))*.15*lx2;vec3 Lc=mix(INDIGO*.25,vec3(.55,.8,1.)*1.6,smoothstep(0.,1.,caus))*(.3+caus*lx3*2.)+INDIGO*.03;
  if(d>.002){acc+=T*d*Lc*.22;T*=exp(-d*.22*.8);if(T<.02)break;}t+=.22;}col=acc+T*(INDIGO*.03);col*=.22+lx1*.75;
  ac=stage(col,pp,g,lx5,.35);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==257){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);float tA=6.28318*APH;
  float S0=.42+.35*lx1,W0=.025+.06*lx2;vec2 cp=pp-vec2(0.,-.05);float d=xcross(cp,S0,W0);float open=smoothstep(.005*PXK,-.005*PXK,d);
  vec2 lcn=vec2(0.,S0*.38);float acc=0.;vec2 dp=(cp-lcn)/30.;vec2 sp=cp;float wgt=1.;
  for(int i=0;i<30;i++){sp-=dp;float m=smoothstep(.012,-.012,xcross(sp,S0,W0));acc+=m*wgt;wgt*=.972;}
  acc/=30.;vec2 rq=cp-lcn;vec2 uq=abs(rq)/max(length(rq),1e-4);float RK=min(1.7778/max(uq.x,1e-4),1./max(uq.y,1e-4))/min(max(a,1.7778)/max(uq.x,1e-4),1./max(uq.y,1e-4));acc*=mix(1.,1./RK,smoothstep(S0,S0*2.5,length(rq)));float an=atan(rq.y,rq.x);float shaft=pow(smoothstep(.42,.78,fbm(vec2(an*15.,0.)+vec2(cos(tA),sin(tA))*.7+seed)),1.5)*.75+pow(smoothstep(.5,.85,fbm(vec2(an*34.,5.)-vec2(sin(tA),cos(tA))*.5+seed)),2.)*.5;float haze=.6+.4*fbm(cp*1.5+vec2(cos(tA),sin(tA))*.3+seed);float rays=shaft*exp(-length(rq)*RK*(2.6-lx4*1.3))*smoothstep(0.,.08,length(rq)-S0*.15)*haze*(1.-open);acc*=haze;
  vec3 col=mix(AMBER,WARM,.6)*(pow(acc,.75)*(.5+lx4*1.)+rays*(.12+.4*lx4));
  col+=mix(WARM,vec3(1.),.9)*open*4.+WARM*exp(-max(d,0.)/(.03+lx3*.15))*.35*lx3+AMBER*exp(-max(d,0.)/(.25+lx3*.5))*.06;
  col+=INDIGO*.025*(1.-length(pp)*.3);
  ac=stage(col,pp,g,lx5,.5);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==258){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);float tA=6.28318*APH;
  float S0=.42+.35*lx1,W0=.03+.07*lx2;vec2 cp=pp-vec2(0.,-.08);float d=xcross(cp,S0,W0);float body=smoothstep(.004*PXK,-.004*PXK,d);
  vec2 ls=vec2(0.,S0*.38+.04);vec2 lq=cp-ls;vec2 uq=abs(lq)/max(length(lq),1e-4);float RK=min(1.7778/max(uq.x,1e-4),1./max(uq.y,1e-4))/min(max(a,1.7778)/max(uq.x,1e-4),1./max(uq.y,1e-4));float src=exp(-length(cp-ls)*RK*(2.4-lx3*1.4));
  float acc=0.;vec2 dp=(cp-ls)/28.;vec2 sq=cp;float wgt=1.;
  for(int i=0;i<28;i++){sq-=dp;acc+=smoothstep(-.012,.012,xcross(sq,S0,W0))*wgt*exp(-length(sq-ls)*RK*1.4);wgt*=.97;}acc/=28.;
  vec2 rq=cp-ls;float an=atan(rq.y,rq.x);float shaft=.5+.5*smoothstep(.3,.8,fbm(vec2(an*12.,0.)+vec2(cos(tA),sin(tA))*.5+seed));float haze=.75+.25*fbm(cp*1.4+vec2(cos(tA),sin(tA))*.3+seed);
  vec3 col=mix(AMBER,WARM,.6)*(src*(.3+.5*lx3)+acc*(.25+lx4*1.1)*shaft)*haze;
  col=mix(col,vec3(.012,.011,.014),body);float spill=exp(-max(d,0.)/(.012+.02*lx3))*(1.-body);col+=mix(WARM,vec3(1.),.35)*spill*(.35+.6*lx3);
  col+=INDIGO*.02*(1.-length(pp)*.3);
  ac=stage(col,pp,g,lx5,.5);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==259){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;BP1=px1;BP2=px2;BP3=px3;BP4=px4;BP5=px5;BP6=px6;vec2 pp0=pp;vec3 accC=vec3(0.);float NS=4.;float pxs=2./r.y/(scale*RFIT());for(int sI=0;sI<4;sI++){float fs=float(sI);if(fs>=NS)break;vec2 jo=NS>1.?(sI==0?vec2(.25,.75):sI==1?vec2(-.75,.25):sI==2?vec2(-.25,-.75):vec2(.75,-.25)):vec2(0.);vec2 pp=pp0+jo*pxs;float yw=sin(tA)*.45*lx4+0.;vec3 ro=vec3(sin(yw)*2.6,.2+sin(tA*2.)*.15*lx4,-cos(yw)*2.6);vec3 rd=tdirB(pp,ro,vec3(0.,0.,0.),1.9);float t=0.;bool hit=false;for(int i=0;i<170;i++){float dd=bm_blob(ro+rd*t);if(dd<.0012*(1.+t*.2)){hit=true;break;}t+=dd*.9;if(t>14.)break;}vec3 cs=mix(vec3(.01,.011,.015),vec3(.045,.045,.06),smoothstep(-.9,.9,pp.y))*(1.-.35*length(pp))+mix(INDIGO,AMBER,.4)*.05*exp(-dot(pp,pp)*1.2);
  if(hit){vec3 p=ro+rd*t;vec2 e=vec2(.0015+.0008*t,0.);vec3 n=normalize(vec3(bm_blob(p+e.xyy)-bm_blob(p-e.xyy),bm_blob(p+e.yxy)-bm_blob(p-e.yxy),bm_blob(p+e.yyx)-bm_blob(p-e.yyx)));float ao=1.;for(int k=1;k<5;k++){float hk=float(k)*.08;ao-=(hk-bm_blob(p+n*hk))*.9/float(k);}ao=clamp(ao,0.,1.);float sh=1.;float st=.03;for(int k=0;k<14;k++){float hs=bm_blob(p+bkey()*st);sh=min(sh,10.*hs/st);st+=clamp(hs,.04,.3);if(sh<.02)break;}sh=clamp(sh,0.,1.);
  vec3 sc=vec3(0.);sc=bchrome(rd,n,mix(vec3(.95,.96,1.),vec3(1.,.82,.6),lx2))*(.55+.45*ao);
  cs=mix(cs,sc,exp(-max(t-6.,0.)*.12));}float cl=dot(cs,vec3(.299,.587,.114));cs*=min(1.,1.6/max(cl,1e-4));accC+=cs;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}col=accC/NS;col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);float ACK=.45+lx1*1.25;AC0=stage(AC0*ACK,pp,g,lx5,.55);AC1=stage(AC1*ACK,pp,g,lx5,.55);AC2=stage(AC2*ACK,pp,g,lx5,.55);AC3=stage(AC3*ACK,pp,g,lx5,.55);ACN=NS;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==260){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;BP1=px1;BP2=px2;BP3=px3;BP4=px4;BP5=px5;BP6=px6;vec2 pp0=pp;vec3 accC=vec3(0.);float NS=4.;float pxs=2./r.y/(scale*RFIT());for(int sI=0;sI<4;sI++){float fs=float(sI);if(fs>=NS)break;vec2 jo=NS>1.?(sI==0?vec2(.25,.75):sI==1?vec2(-.75,.25):sI==2?vec2(-.25,-.75):vec2(.75,-.25)):vec2(0.);vec2 pp=pp0+jo*pxs;float yw=sin(tA)*.45*lx4+0.;vec3 ro=vec3(sin(yw)*2.9,.5+sin(tA*2.)*.15*lx4,-cos(yw)*2.9);vec3 rd=tdirB(pp,ro,vec3(0.,0.,0.),1.8);float t=0.;bool hit=false;for(int i=0;i<170;i++){float dd=bm_torus(ro+rd*t);if(dd<.0012*(1.+t*.2)){hit=true;break;}t+=dd*.8;if(t>14.)break;}vec3 cs=mix(vec3(.01,.011,.015),vec3(.045,.045,.06),smoothstep(-.9,.9,pp.y))*(1.-.35*length(pp))+mix(INDIGO,AMBER,.4)*.05*exp(-dot(pp,pp)*1.2);
  if(hit){vec3 p=ro+rd*t;vec2 e=vec2(.0015+.0008*t,0.);vec3 n=normalize(vec3(bm_torus(p+e.xyy)-bm_torus(p-e.xyy),bm_torus(p+e.yxy)-bm_torus(p-e.yxy),bm_torus(p+e.yyx)-bm_torus(p-e.yyx)));float ao=1.;for(int k=1;k<5;k++){float hk=float(k)*.08;ao-=(hk-bm_torus(p+n*hk))*.9/float(k);}ao=clamp(ao,0.,1.);float sh=1.;float st=.03;for(int k=0;k<14;k++){float hs=bm_torus(p+bkey()*st);sh=min(sh,10.*hs/st);st+=clamp(hs,.04,.3);if(sh<.02)break;}sh=clamp(sh,0.,1.);
  vec3 sc=vec3(0.);sc=bglass(rd,n,.02+.06*lx2,mix(vec3(.92,.96,1.),vec3(1.,.8,.6),lx3))*(.7+.3*ao)+WARM*.03;
  cs=mix(cs,sc,exp(-max(t-6.,0.)*.12));}float cl=dot(cs,vec3(.299,.587,.114));cs*=min(1.,1.6/max(cl,1e-4));accC+=cs;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}col=accC/NS;col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);float ACK=.45+lx1*1.25;AC0=stage(AC0*ACK,pp,g,lx5,.55);AC1=stage(AC1*ACK,pp,g,lx5,.55);AC2=stage(AC2*ACK,pp,g,lx5,.55);AC3=stage(AC3*ACK,pp,g,lx5,.55);ACN=NS;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==261){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;BP1=px1;BP2=px2;BP3=px3;BP4=px4;BP5=px5;BP6=px6;vec2 pp0=pp;vec3 accC=vec3(0.);float NS=1.;float pxs=2./r.y/(scale*RFIT());for(int sI=0;sI<4;sI++){float fs=float(sI);if(fs>=NS)break;vec2 jo=NS>1.?(sI==0?vec2(.25,.75):sI==1?vec2(-.75,.25):sI==2?vec2(-.25,-.75):vec2(.75,-.25)):vec2(0.);vec2 pp=pp0+jo*pxs;vec3 ro=vec3(sin(tA)*.25*lx4,1.2+cos(tA*2.)*.15*lx4,-.6);vec3 rd=normalize(vec3(pp.x,pp.y-.55,1.6));float t=0.;bool hit=false;for(int i=0;i<72;i++){float dd=bm_folds(ro+rd*t);if(dd<.0012*(1.+t*.2)){hit=true;break;}t+=dd*.9;if(t>10.)break;}vec3 cs=mix(vec3(.01,.011,.015),vec3(.045,.045,.06),smoothstep(-.9,.9,pp.y))*(1.-.35*length(pp))+mix(INDIGO,AMBER,.4)*.05*exp(-dot(pp,pp)*1.2);
  if(hit){vec3 p=ro+rd*t;vec2 e=vec2(.0015+.0008*t,0.);vec3 n=normalize(vec3(bm_folds(p+e.xyy)-bm_folds(p-e.xyy),bm_folds(p+e.yxy)-bm_folds(p-e.yxy),bm_folds(p+e.yyx)-bm_folds(p-e.yyx)));float ao=1.;for(int k=1;k<5;k++){float hk=float(k)*.08;ao-=(hk-bm_folds(p+n*hk))*.9/float(k);}ao=clamp(ao,0.,1.);float sh=1.;float st=.03;for(int k=0;k<14;k++){float hs=bm_folds(p+bkey()*st);sh=min(sh,10.*hs/st);st+=clamp(hs,.04,.3);if(sh<.02)break;}sh=clamp(sh,0.,1.);
  vec3 sc=vec3(0.);sc=birid(rd,n,lx2+APH*.0)*(.6+.4*ao)*(.8+.4*lx3);
  cs=mix(cs,sc,exp(-max(t-6.,0.)*.12));}float cl=dot(cs,vec3(.299,.587,.114));cs*=min(1.,1.6/max(cl,1e-4));accC+=cs;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}col=accC/NS;col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);float ACK=.45+lx1*1.25;AC0=stage(AC0*ACK,pp,g,lx5,.55);AC1=stage(AC1*ACK,pp,g,lx5,.55);AC2=stage(AC2*ACK,pp,g,lx5,.55);AC3=stage(AC3*ACK,pp,g,lx5,.55);ACN=NS;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==262){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;BP1=px1;BP2=px2;BP3=px3;BP4=px4;BP5=px5;BP6=px6;vec2 pp0=pp;vec3 accC=vec3(0.);float NS=4.;float pxs=2./r.y/(scale*RFIT());for(int sI=0;sI<4;sI++){float fs=float(sI);if(fs>=NS)break;vec2 jo=NS>1.?(sI==0?vec2(.25,.75):sI==1?vec2(-.75,.25):sI==2?vec2(-.25,-.75):vec2(.75,-.25)):vec2(0.);vec2 pp=pp0+jo*pxs;float yw=sin(tA)*.45*lx4+.3;vec3 ro=vec3(sin(yw)*2.8,.7+sin(tA*2.)*.15*lx4,-cos(yw)*2.8);vec3 rd=tdirB(pp,ro,vec3(0.,0.,0.),1.9);float t=0.;bool hit=false;for(int i=0;i<170;i++){float dd=bm_rings(ro+rd*t);if(dd<.0012*(1.+t*.2)){hit=true;break;}t+=dd*.9;if(t>14.)break;}vec3 cs=mix(vec3(.01,.011,.015),vec3(.045,.045,.06),smoothstep(-.9,.9,pp.y))*(1.-.35*length(pp))+mix(INDIGO,AMBER,.4)*.05*exp(-dot(pp,pp)*1.2);
  if(hit){vec3 p=ro+rd*t;vec2 e=vec2(.0015+.0008*t,0.);vec3 n=normalize(vec3(bm_rings(p+e.xyy)-bm_rings(p-e.xyy),bm_rings(p+e.yxy)-bm_rings(p-e.yxy),bm_rings(p+e.yyx)-bm_rings(p-e.yyx)));float ao=1.;for(int k=1;k<5;k++){float hk=float(k)*.08;ao-=(hk-bm_rings(p+n*hk))*.9/float(k);}ao=clamp(ao,0.,1.);float sh=1.;float st=.03;for(int k=0;k<14;k++){float hs=bm_rings(p+bkey()*st);sh=min(sh,10.*hs/st);st+=clamp(hs,.04,.3);if(sh<.02)break;}sh=clamp(sh,0.,1.);
  vec3 sc=vec3(0.);vec3 base=mix(mix(AMBER,WARM,.4),INDIGO*1.1,smoothstep(-1.,1.,p.y+(lx3-.5)*1.5))*.85;sc=bplastic(rd,n,base,.4+.8*lx2)*(.35+.65*ao)*(.45+.55*sh);
  cs=mix(cs,sc,exp(-max(t-6.,0.)*.12));}float cl=dot(cs,vec3(.299,.587,.114));cs*=min(1.,1.6/max(cl,1e-4));accC+=cs;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}col=accC/NS;col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);float ACK=.45+lx1*1.25;AC0=stage(AC0*ACK,pp,g,lx5,.55);AC1=stage(AC1*ACK,pp,g,lx5,.55);AC2=stage(AC2*ACK,pp,g,lx5,.55);AC3=stage(AC3*ACK,pp,g,lx5,.55);ACN=NS;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==263){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;BP1=px1;BP2=px2;BP3=px3;BP4=px4;BP5=px5;BP6=px6;vec2 pp0=pp;vec3 accC=vec3(0.);float NS=4.;float pxs=2./r.y/(scale*RFIT());for(int sI=0;sI<4;sI++){float fs=float(sI);if(fs>=NS)break;vec2 jo=NS>1.?(sI==0?vec2(.25,.75):sI==1?vec2(-.75,.25):sI==2?vec2(-.25,-.75):vec2(.75,-.25)):vec2(0.);vec2 pp=pp0+jo*pxs;float yw=sin(tA)*.45*lx4+0.;vec3 ro=vec3(sin(yw)*3.0,.1+sin(tA*2.)*.15*lx4,-cos(yw)*3.0);vec3 rd=tdirB(pp,ro,vec3(0.,0.,0.),1.8);float t=0.;bool hit=false;for(int i=0;i<190;i++){float dd=bm_fins(ro+rd*t);if(dd<.0012*(1.+t*.2)){hit=true;break;}t+=dd*.8;if(t>14.)break;}vec3 cs=vec3(.012,.013,.018)+mix(INDIGO*.25,AMBER*.35,smoothstep(-.6,.6,pp.x/a))*exp(-pp.y*pp.y*2.5)*lx3;
  if(hit){vec3 p=ro+rd*t;vec2 e=vec2(.0015+.0008*t,0.);vec3 n=normalize(vec3(bm_fins(p+e.xyy)-bm_fins(p-e.xyy),bm_fins(p+e.yxy)-bm_fins(p-e.yxy),bm_fins(p+e.yyx)-bm_fins(p-e.yyx)));float ao=1.;for(int k=1;k<5;k++){float hk=float(k)*.08;ao-=(hk-bm_fins(p+n*hk))*.9/float(k);}ao=clamp(ao,0.,1.);float sh=1.;float st=.03;for(int k=0;k<14;k++){float hs=bm_fins(p+bkey()*st);sh=min(sh,10.*hs/st);st+=clamp(hs,.04,.3);if(sh<.02)break;}sh=clamp(sh,0.,1.);
  vec3 sc=vec3(0.);sc=bglass(rd,n,.03+.07*lx2,vec3(.95,.97,1.))*(.6+.4*ao);
  cs=mix(cs,sc,exp(-max(t-6.,0.)*.12));}float cl=dot(cs,vec3(.299,.587,.114));cs*=min(1.,1.6/max(cl,1e-4));accC+=cs;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}col=accC/NS;col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);float ACK=.45+lx1*1.25;AC0=stage(AC0*ACK,pp,g,lx5,.55);AC1=stage(AC1*ACK,pp,g,lx5,.55);AC2=stage(AC2*ACK,pp,g,lx5,.55);AC3=stage(AC3*ACK,pp,g,lx5,.55);ACN=NS;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==264){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;BP1=px1;BP2=px2;BP3=px3;BP4=px4;BP5=px5;BP6=px6;vec2 pp0=pp;vec3 accC=vec3(0.);float NS=1.;float pxs=2./r.y/(scale*RFIT());for(int sI=0;sI<4;sI++){float fs=float(sI);if(fs>=NS)break;vec2 jo=NS>1.?(sI==0?vec2(.25,.75):sI==1?vec2(-.75,.25):sI==2?vec2(-.25,-.75):vec2(.75,-.25)):vec2(0.);vec2 pp=pp0+jo*pxs;vec3 ro=vec3(sin(tA)*.4*lx4,.15+.08*sin(tA*2.)*lx4,0.);vec3 rd=normalize(vec3(pp.x,pp.y-.32,1.5));float t=0.;bool hit=false;for(int i=0;i<90;i++){float dd=bm_dunes(ro+rd*t);if(dd<.0012*(1.+t*.2)){hit=true;break;}t+=dd*.8;if(t>18.)break;}vec3 cs=mix(vec3(.01,.011,.015),mix(INDIGO,AMBER,.4)*.12,exp(-abs(pp.y-.05)*4.));
  if(hit){vec3 p=ro+rd*t;vec2 e=vec2(.0015+.0008*t,0.);vec3 n=normalize(vec3(bm_dunes(p+e.xyy)-bm_dunes(p-e.xyy),bm_dunes(p+e.yxy)-bm_dunes(p-e.yxy),bm_dunes(p+e.yyx)-bm_dunes(p-e.yyx)));float ao=1.;for(int k=1;k<5;k++){float hk=float(k)*.08;ao-=(hk-bm_dunes(p+n*hk))*.9/float(k);}ao=clamp(ao,0.,1.);float sh=1.;float st=.03;for(int k=0;k<14;k++){float hs=bm_dunes(p+bkey()*st);sh=min(sh,10.*hs/st);st+=clamp(hs,.04,.3);if(sh<.02)break;}sh=clamp(sh,0.,1.);
  vec3 sc=vec3(0.);sc=bplastic(rd,n,vec3(.02,.022,.03),.6+.9*lx2)*(.4+.6*ao);
  cs=mix(cs,sc,exp(-max(t-6.,0.)*.12));}float cl=dot(cs,vec3(.299,.587,.114));cs*=min(1.,1.6/max(cl,1e-4));accC+=cs;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}col=accC/NS;col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);float ACK=.45+lx1*1.25;AC0=stage(AC0*ACK,pp,g,lx5,.55);AC1=stage(AC1*ACK,pp,g,lx5,.55);AC2=stage(AC2*ACK,pp,g,lx5,.55);AC3=stage(AC3*ACK,pp,g,lx5,.55);ACN=NS;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==265){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;BP1=px1;BP2=px2;BP3=px3;BP4=px4;BP5=px5;BP6=px6;vec2 pp0=pp;vec3 accC=vec3(0.);float NS=4.;float pxs=2./r.y/(scale*RFIT());for(int sI=0;sI<4;sI++){float fs=float(sI);if(fs>=NS)break;vec2 jo=NS>1.?(sI==0?vec2(.25,.75):sI==1?vec2(-.75,.25):sI==2?vec2(-.25,-.75):vec2(.75,-.25)):vec2(0.);vec2 pp=pp0+jo*pxs;vec3 ro=vec3(sin(tA)*.6*lx4,.7+.1*sin(tA*2.)*lx4,-2.);vec3 rd=tdirB(pp,ro,vec3(0.,-.2,2.),1.7);float t=0.;bool hit=false;for(int i=0;i<90;i++){float dd=bm_pearls(ro+rd*t);if(dd<.0012*(1.+t*.2)){hit=true;break;}t+=dd*.9;if(t>16.)break;}vec3 cs=mix(vec3(.01,.011,.015),vec3(.045,.045,.06),smoothstep(-.9,.9,pp.y))*(1.-.35*length(pp))+mix(INDIGO,AMBER,.4)*.05*exp(-dot(pp,pp)*1.2);
  if(hit){vec3 p=ro+rd*t;vec2 e=vec2(.0015+.0008*t,0.);vec3 n=normalize(vec3(bm_pearls(p+e.xyy)-bm_pearls(p-e.xyy),bm_pearls(p+e.yxy)-bm_pearls(p-e.yxy),bm_pearls(p+e.yyx)-bm_pearls(p-e.yyx)));float ao=1.;for(int k=1;k<5;k++){float hk=float(k)*.08;ao-=(hk-bm_pearls(p+n*hk))*.9/float(k);}ao=clamp(ao,0.,1.);float sh=1.;float st=.03;for(int k=0;k<14;k++){float hs=bm_pearls(p+bkey()*st);sh=min(sh,10.*hs/st);st+=clamp(hs,.04,.3);if(sh<.02)break;}sh=clamp(sh,0.,1.);
  vec3 sc=vec3(0.);vec3 base=mix(vec3(.85,.86,.92),vec3(1.,.86,.72),lx3);sc=(bplastic(rd,n,base*.6,.5)+birid(rd,n,.2)*.5*lx2)*(.35+.65*ao)*(.5+.5*sh);
  cs=mix(cs,sc,exp(-max(t-6.,0.)*.12));}float cl=dot(cs,vec3(.299,.587,.114));cs*=min(1.,1.6/max(cl,1e-4));accC+=cs;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}col=accC/NS;col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);float ACK=.45+lx1*1.25;AC0=stage(AC0*ACK,pp,g,lx5,.55);AC1=stage(AC1*ACK,pp,g,lx5,.55);AC2=stage(AC2*ACK,pp,g,lx5,.55);AC3=stage(AC3*ACK,pp,g,lx5,.55);ACN=NS;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==266){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;BP1=px1;BP2=px2;BP3=px3;BP4=px4;BP5=px5;BP6=px6;vec2 pp0=pp;vec3 accC=vec3(0.);float NS=4.;float pxs=2./r.y/(scale*RFIT());for(int sI=0;sI<4;sI++){float fs=float(sI);if(fs>=NS)break;vec2 jo=NS>1.?(sI==0?vec2(.25,.75):sI==1?vec2(-.75,.25):sI==2?vec2(-.25,-.75):vec2(.75,-.25)):vec2(0.);vec2 pp=pp0+jo*pxs;float yw=sin(tA)*.45*lx4+0.;vec3 ro=vec3(sin(yw)*2.7,.3+sin(tA*2.)*.15*lx4,-cos(yw)*2.7);vec3 rd=tdirB(pp,ro,vec3(0.,0.,0.),1.8);float t=0.;bool hit=false;for(int i=0;i<170;i++){float dd=bm_crys(ro+rd*t);if(dd<.0012*(1.+t*.2)){hit=true;break;}t+=dd*.8;if(t>14.)break;}vec3 cs=mix(vec3(.01,.011,.015),vec3(.045,.045,.06),smoothstep(-.9,.9,pp.y))*(1.-.35*length(pp))+mix(INDIGO,AMBER,.4)*.05*exp(-dot(pp,pp)*1.2);
  if(hit){vec3 p=ro+rd*t;vec2 e=vec2(.0015+.0008*t,0.);vec3 n=normalize(vec3(bm_crys(p+e.xyy)-bm_crys(p-e.xyy),bm_crys(p+e.yxy)-bm_crys(p-e.yxy),bm_crys(p+e.yyx)-bm_crys(p-e.yyx)));float ao=1.;for(int k=1;k<5;k++){float hk=float(k)*.08;ao-=(hk-bm_crys(p+n*hk))*.9/float(k);}ao=clamp(ao,0.,1.);float sh=1.;float st=.03;for(int k=0;k<14;k++){float hs=bm_crys(p+bkey()*st);sh=min(sh,10.*hs/st);st+=clamp(hs,.04,.3);if(sh<.02)break;}sh=clamp(sh,0.,1.);
  vec3 sc=vec3(0.);sc=bglass(rd,n,.03+.08*lx2,mix(vec3(.94,.97,1.),vec3(.8,.85,1.),lx3))*(.6+.4*ao)+INDIGO*.02;
  cs=mix(cs,sc,exp(-max(t-6.,0.)*.12));}float cl=dot(cs,vec3(.299,.587,.114));cs*=min(1.,1.6/max(cl,1e-4));accC+=cs;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}col=accC/NS;col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);float ACK=.45+lx1*1.25;AC0=stage(AC0*ACK,pp,g,lx5,.55);AC1=stage(AC1*ACK,pp,g,lx5,.55);AC2=stage(AC2*ACK,pp,g,lx5,.55);AC3=stage(AC3*ACK,pp,g,lx5,.55);ACN=NS;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==267){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;BP1=px1;BP2=px2;BP3=px3;BP4=px4;BP5=px5;BP6=px6;vec2 pp0=pp;vec3 accC=vec3(0.);float NS=4.;float pxs=2./r.y/(scale*RFIT());for(int sI=0;sI<4;sI++){float fs=float(sI);if(fs>=NS)break;vec2 jo=NS>1.?(sI==0?vec2(.25,.75):sI==1?vec2(-.75,.25):sI==2?vec2(-.25,-.75):vec2(.75,-.25)):vec2(0.);vec2 pp=pp0+jo*pxs;float yw=sin(tA)*.45*lx4+0.;vec3 ro=vec3(sin(yw)*2.7,.95+sin(tA*2.)*.15*lx4,-cos(yw)*2.7);vec3 rd=tdirB(pp,ro,vec3(0.,.2,0.),1.8);float t=0.;bool hit=false;for(int i=0;i<170;i++){float dd=bm_xcross(ro+rd*t);if(dd<.0012*(1.+t*.2)){hit=true;break;}t+=dd*.8;if(t>14.)break;}vec3 cs=vec3(.01,.011,.015)+mix(INDIGO*.3,AMBER*.4,smoothstep(-.6,.6,pp.x/a))*exp(-pp.y*pp.y*2.)*.5*lx3+WARM*.06*exp(-dot(pp,pp)*1.6)*lx3;
  if(hit){vec3 p=ro+rd*t;vec2 e=vec2(.0015+.0008*t,0.);vec3 n=normalize(vec3(bm_xcross(p+e.xyy)-bm_xcross(p-e.xyy),bm_xcross(p+e.yxy)-bm_xcross(p-e.yxy),bm_xcross(p+e.yyx)-bm_xcross(p-e.yyx)));float ao=1.;for(int k=1;k<5;k++){float hk=float(k)*.08;ao-=(hk-bm_xcross(p+n*hk))*.9/float(k);}ao=clamp(ao,0.,1.);float sh=1.;float st=.03;for(int k=0;k<14;k++){float hs=bm_xcross(p+bkey()*st);sh=min(sh,10.*hs/st);st+=clamp(hs,.04,.3);if(sh<.02)break;}sh=clamp(sh,0.,1.);
  vec3 sc=vec3(0.);float mt=floor(px5+.5);sc=mt<.5?bglass(rd,n,.025+.07*lx2,vec3(.96,.97,1.)):mt<1.5?mix(bglass(rd,n,.02,vec3(.95)),benvS(n)*.55+WARM*.18*max(dot(n,bkey()),0.)+vec3(.05),.6):mt<2.5?bchrome(rd,n,vec3(.95,.96,1.)):bchrome(rd,n,vec3(1.,.78,.42));sc*=.65+.35*ao;
  cs=mix(cs,sc,exp(-max(t-6.,0.)*.12));}float cl=dot(cs,vec3(.299,.587,.114));cs*=min(1.,1.6/max(cl,1e-4));accC+=cs;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}col=accC/NS;col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);float ACK=.45+lx1*1.25;AC0=stage(AC0*ACK,pp,g,lx5,.55);AC1=stage(AC1*ACK,pp,g,lx5,.55);AC2=stage(AC2*ACK,pp,g,lx5,.55);AC3=stage(AC3*ACK,pp,g,lx5,.55);ACN=NS;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==268){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;vec3 ro=vloop(.9)*lx4;vec3 rd=normalize(vec3(pp.x,pp.y+.35,1.7));rd.xz=vrot(rd.xz,sin(tA)*.07*lx4);rd.yz=vrot(rd.yz,sin(tA*2.)*.03*lx4);float T=1.;vec3 acc=vec3(0.);float t=.15+h(g)*.25;for(int i=0;i<34;i++){vec3 p=ro+rd*t;
  vec3 Ls=normalize(vec3(.35,1.,.55));float d=.025+smoothstep(.3,.85,vfbm(p*.45+vloop(.7)+seed))*lx2*1.1;
  vec2 cq=p.xz-Ls.xz*(p.y-6.)/Ls.y;float gap=smoothstep(.62-lx3*.2,.72-lx3*.2,fbm(cq*.38+vec2(cos(tA),sin(tA))*.12+seed));
  vec3 Lc=mix(INDIGO*.04,mix(WARM,AMBER,.35)*1.7,gap)*(1.+2.5*pow(max(dot(rd,Ls),0.),8.));
  if(d>.002){acc+=T*d*Lc*.25;T*=exp(-d*.25*.6);if(T<.02)break;}t+=.25;}col=acc+T*(INDIGO*.02);col*=.22+lx1*.75;
  ac=stage(col,pp,g,lx5,.35);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==269){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;vec2 q=pp;float nR=floor(px2+.5);float fl=lx4;col=vec3(.004,.008,.022)+vec3(.0,.012,.03)*smoothstep(-1.,1.,q.y);
  float wd=.3+lx3*.55;float low=smoothstep(.55,-.35,q.y);
  for(int k=0;k<3;k++){float fk=float(k);if(fk>=nR)break;float ph=fk*2.4;
  float yc=-.48+(fk-(nR-1.)*.5)*.34+sin(q.x*.38+ph+sin(tA)*fl*1.1)*.3+sin(q.x*.9-ph*1.7+cos(tA)*fl*.9)*.1+(vfbm(vec3(q.x*.3+fk*3.,fk*7.,0.)+vloop(.5)*fl+seed)-.5)*.45*(.3+px3);
  float d=(q.y-yc)/(wd*(q.y>yc?1.7:.45));float band=exp(-d*d*1.1)*low;
  float wisp=smoothstep(.2,.9,vfbm(vec3(q.x*.7+fk*2.,q.y*.9+fk*5.,0.)+vloop(.8)*fl+seed*3.));float fine=vfbm(vec3(q.x*1.1,q.y*1.1+fk*9.,0.)+vloop(.4)*fl+seed*5.);band*=(.12+.88*wisp)*(.6+.6*fine);
  float str=1.-px4*.35+px4*.35*(.5+.5*sin(q.x*(5.+px4*9.)+tA*2.+fk*7.+vfbm(vec3(q.x*1.5,fk,0.)+seed)*7.));
  float I=band*str*(fk<.5?1.:fk<1.5?.8:.65);
  float t=clamp(d*.5+.5,0.,1.);
  vec3 c1=vec3(.2,1.,.55),c2=vec3(.1,.8,.8),c3=vec3(.55,.3,.9),c4=vec3(.95,.4,.65);
  vec3 cc=mix(mix(c3,c1,smoothstep(.05,.45,t)),mix(c2,c4,smoothstep(.55,1.,t)),smoothstep(.45,.6,t));
  col+=cc*I*(.9+lx2*1.5);
  col+=cc*exp(-abs(d)*.35)*wisp*.12*(.4+lx2)*low;}
  vec2 sg=floor(g*.5),sf=fract(g*.5)-.5;float sr=h(sg);float st2=step(.9975-.012*px1,sr);float tw=.5+.5*sin(tA*3.+6.28318*h(sg+7.));float big=step(.9994,sr);float sdd=length(sf);
  col+=vec3(.85,.9,1.)*st2*(.35+.75*h(sg+3.))*tw*(1.+1.6*big)*smoothstep(0.,.1,px1)*(.5+.5*smoothstep(-1.,1.,q.y));
  col+=vec3(.7,.85,1.)*big*st2*exp(-sdd*sdd*10.)*.6*tw*smoothstep(0.,.1,px1);
  col*=.22+lx1*.75;
  ac=stage(col,pp,g,lx5,.35);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==270){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;vec3 ro=vloop(.9)*lx4;vec3 rd=normalize(vec3(pp.x,pp.y+0.,1.7));rd.xz=vrot(rd.xz,sin(tA)*.07*lx4);rd.yz=vrot(rd.yz,sin(tA*2.)*.03*lx4);float T=1.;vec3 acc=vec3(0.);float t=.15+h(g)*.12;for(int i=0;i<40;i++){vec3 p=ro+rd*t;
  float nR=floor(px1+.5);float ram=.25+px2*1.4;float fq=.3+px3*1.1;float spc=.6+px4*1.6;float w0=(.03+lx3*.14)*(.6+px6*1.4);float dsum=0.;vec3 lsum=vec3(0.);float esum=0.;
  for(int k=0;k<3;k++){float fk=float(k);if(fk>=nR)break;float off=(fk-(nR-1.)*.5)*spc;
  float f=p.y-off-ram*sin(p.x*fq+p.z*.25+tA+fk*2.1)-ram*.45*sin(p.x*fq*2.3-tA*2.+fk)-(vfbm(p*.4+vloop(.4)+seed+fk*5.)-.5)*1.6*(.4+px2*.6);
  float e=exp(-f*f/(w0*w0));float wk=fk<.5?1.:fk<1.5?.75:.6;float cdr=.5+.5*sin(p.x*.4*fq+tA+fk*2.)*px5;
  vec3 ck=fk<.5?mix(AMBER,WARM,cdr):fk<1.5?mix(INDIGO*1.5,WARM,cdr*.35):mix(WARM,INDIGO*1.3,cdr);lsum+=ck*e*wk;esum+=e*wk;dsum+=e*wk;}
  float d=dsum*lx2*1.1/(.76+px6*.8);vec3 Lc=lsum/(esum+1e-3)*1.5;
  if(d>.002){acc+=T*d*Lc*.12;T*=exp(-d*.12*.45);if(T<.02)break;}t+=.12;}col=acc+T*(INDIGO*.02);col*=.22+lx1*.75;
  ac=stage(col,pp,g,lx5,.35);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==271){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;vec3 ro=vec3(0.);vec3 rd=normalize(vec3(pp.x,pp.y+0.,1.7));float T=1.;vec3 acc=vec3(0.);float t=.15+h(g)*.25;for(int i=0;i<40;i++){vec3 p=ro+rd*t;
  vec3 DR=vec3(.55,.1,-2.1)*(.25+lx4*1.5);float fa=fract(APH),fb=fract(APH+.5),wa=1.-abs(2.*fa-1.),wb=1.-wa,wn=1./sqrt(wa*wa+wb*wb);vec3 qa=p*.35+DR*(fa-.5)+seed,qb=p*.35+DR*(fb-.5)+seed+vec3(5.3,1.7,2.9);float n1=.5+((vfbm(qa)-.5)*wa+(vfbm(qb)-.5)*wb)*wn,n2=.5+((vfbm(qa*1.7+3.1)-.5)*wa+(vfbm(qb*1.7+3.1)-.5)*wb)*wn;float d=smoothstep(.52,.9,n1)*lx2*.9;   /* two copies always cross-fading: no jump at the loop point (Matthew 2026-11-26) */
  vec3 Lc=mix(INDIGO*1.3,mix(AMBER,WARM,n2),smoothstep(.55-lx3*.2,.75-lx3*.2,n2))*1.4*(.6+.8*smoothstep(.6,.9,n1));
  if(d>.002){acc+=T*d*Lc*.25;T*=exp(-d*.25*.7);if(T<.02)break;}t+=.25;}col=acc+T*(INDIGO*.02);col+=vec3(.85,.88,1.)*step(.998,h(floor(g*.5)))*.6*T;col*=.22+lx1*.75;
  ac=stage(col,pp,g,lx5,.35);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==272){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;BP1=px1;BP2=px2;BP3=px3;BP4=px4;BP5=px5;BP6=px6;vec2 pp0=pp;vec3 accC=vec3(0.);float pxs=2./r.y/(scale*RFIT());for(int sI=0;sI<4;sI++){vec2 jo=sI==0?vec2(.25,.75):sI==1?vec2(-.75,.25):sI==2?vec2(-.25,-.75):vec2(.75,-.25);vec2 pp=pp0+jo*pxs;float Dd=1.3+1.8*px2;float zc=APH*floor(px4+.5);vec3 ro=vec3(sin(tA)*.2*lx4,-.15+.05*sin(tA*2.)*lx4,zc*Dd-2.);vec3 rd=acam(pp,ro,ro+vec3(sin(tA)*.08*lx4,-.02,1.),1.4);float t=0.;bool hit=false;vec3 gacc=vec3(0.);for(int i=0;i<150;i++){vec3 q=ro+rd*t;float dd=am_cor(q);gacc+=(am_corL(q,zc)*lx2*1.5/(1.+pow(am_corFr(q),2.)*60.))*clamp(dd*.85,.01,.5);if(dd<.0012*(1.+t*.2)){hit=true;break;}t+=dd*.85;if(t>24.)break;}vec3 cs=vec3(.002,.002,.003)+mix(WARM,vec3(1.),.3)*.5*exp(-length(rd.xy)*9.);
  if(hit){vec3 p=ro+rd*t;vec2 e=vec2(.0015+.0008*t,0.);vec3 n=normalize(vec3(am_cor(p+e.xyy)-am_cor(p-e.xyy),am_cor(p+e.yxy)-am_cor(p-e.yxy),am_cor(p+e.yyx)-am_cor(p-e.yyx)));float ao=1.;for(int k=1;k<5;k++){float hk=float(k)*.08;ao-=(hk-am_cor(p+n*hk))*.9/float(k);}ao=clamp(ao,0.,1.);float sh=1.;float st=.03;for(int k=0;k<14;k++){float hs=am_cor(p+bkey()*st);sh=min(sh,10.*hs/st);st+=clamp(hs,.04,.3);if(sh<.02)break;}sh=clamp(sh,0.,1.);
  vec3 sc=vec3(0.);if(p.y<-.895){vec3 rf=reflect(rd,n);float rt=.03;vec3 ra=vec3(0.);for(int k=0;k<48;k++){vec3 rq=p+rf*rt;float rdd=am_corFr(rq);ra+=am_corL(rq,zc)*1.2/(1.+rdd*rdd*60.)*clamp(rdd,.01,.4);if(rdd<.004){ra+=am_corL(rq,zc)*1.4;break;}rt+=rdd*.9;if(rt>18.)break;}sc=vec3(.004,.004,.005)+ra*(.1+.7*pow(1.-max(dot(-rd,n),0.),4.))*(.3+1.2*lx3);}else{sc=am_corL(p,zc)*5.+bchrome(rd,n,vec3(.5))*.1;}
  cs=sc;}cs+=gacc;float cl=dot(cs,vec3(.299,.587,.114));cs*=min(1.,3./max(cl,1e-4));accC+=cs;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}col=accC*.25;col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);float ACK=.45+lx1*1.25;AC0=stage(AC0*ACK,pp,g,lx5,.55);AC1=stage(AC1*ACK,pp,g,lx5,.55);AC2=stage(AC2*ACK,pp,g,lx5,.55);AC3=stage(AC3*ACK,pp,g,lx5,.55);ACN=4.;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==273){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;BP1=px1;BP2=px2;BP3=px3;BP4=px4;BP5=px5;BP6=px6;vec2 pp0=pp;vec3 accC=vec3(0.);float pxs=2./r.y/(scale*RFIT());for(int sI=0;sI<4;sI++){vec2 jo=sI==0?vec2(.25,.75):sI==1?vec2(-.75,.25):sI==2?vec2(-.25,-.75):vec2(.75,-.25);vec2 pp=pp0+jo*pxs;vec3 ro=vec3(sin(tA)*.8*lx4,.1+.15*sin(tA*2.)*lx4,-2.2);vec3 rd=acam(pp,ro,vec3(sin(tA)*.3*lx4,0.,4.),1.4);float t=0.;bool hit=false;vec3 gacc=vec3(0.);for(int i=0;i<140;i++){vec3 q=ro+rd*t;float dd=am_bar(q);gacc+=(mix(WARM,INDIGO*1.5,.5+.5*sin(q.x*.5))*(am_barE(q)*lx2*1./(1.+pow(am_barS(q),2.)*30.)+lx3*.005))*clamp(dd*.85,.01,.5);if(dd<.0012*(1.+t*.2)){hit=true;break;}t+=dd*.85;if(t>20.)break;}vec3 cs=vec3(.003,.003,.005);
  if(hit){vec3 p=ro+rd*t;vec2 e=vec2(.0015+.0008*t,0.);vec3 n=normalize(vec3(am_bar(p+e.xyy)-am_bar(p-e.xyy),am_bar(p+e.yxy)-am_bar(p-e.yxy),am_bar(p+e.yyx)-am_bar(p-e.yyx)));float ao=1.;for(int k=1;k<5;k++){float hk=float(k)*.08;ao-=(hk-am_bar(p+n*hk))*.9/float(k);}ao=clamp(ao,0.,1.);float sh=1.;float st=.03;for(int k=0;k<14;k++){float hs=am_bar(p+bkey()*st);sh=min(sh,10.*hs/st);st+=clamp(hs,.04,.3);if(sh<.02)break;}sh=clamp(sh,0.,1.);
  vec3 sc=vec3(0.);if(p.y<-.84-1.6*px4){vec3 rf=reflect(rd,n);float rt=.03;vec3 ra=vec3(0.);for(int k=0;k<48;k++){vec3 rq=p+rf*rt;float rdd=am_barS(rq);vec3 bc=mix(WARM,INDIGO*1.5,.5+.5*sin(rq.x*.5));ra+=bc*am_barE(rq)*.8/(1.+rdd*rdd*30.)*clamp(rdd,.01,.4);if(rdd<.004){ra+=bc*am_barE(rq)*1.4;break;}rt+=rdd*.9;if(rt>16.)break;}sc=vec3(.004,.004,.005)+ra*(.15+.65*pow(1.-max(dot(-rd,n),0.),4.));}else{sc=mix(WARM,INDIGO*1.5,.5+.5*sin(p.x*.5))*(am_barE(p)*3.5+.03);}
  cs=sc;}cs+=gacc;float cl=dot(cs,vec3(.299,.587,.114));cs*=min(1.,3./max(cl,1e-4));accC+=cs;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}col=accC*.25;col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);float ACK=.45+lx1*1.25;AC0=stage(AC0*ACK,pp,g,lx5,.55);AC1=stage(AC1*ACK,pp,g,lx5,.55);AC2=stage(AC2*ACK,pp,g,lx5,.55);AC3=stage(AC3*ACK,pp,g,lx5,.55);ACN=4.;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==274){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;vec3 ro=vec3(sin(tA)*.15,cos(tA)*.06,0.)*lx4;vec3 rd=normalize(vec3(pp,2.1));float Rp=3.+5.*px1;vec3 C=vec3(0.,-Rp*1.02-.15,9.+Rp*.6);
  vec3 Ls=normalize(vec3(-.12,-.035+.22*px4,1.));vec3 oc=ro-C;float b=dot(oc,rd),cc=dot(oc,oc)-Rp*Rp,disc=b*b-cc;float tp=1e5;if(disc>0.){float tq=-b-sqrt(disc);if(tq>0.)tp=tq;}
  float hmin=length(oc-rd*b);float pxa=2./r.y/(scale*RFIT())/2.1*max(-b,1.);float alpha=smoothstep(pxa,-pxa,hmin-Rp);
  float atH=.25+.9*px2;float hz=max(hmin-Rp,0.);float sunF=max(dot(rd,Ls),0.);
  vec3 sky=vec3(.003,.003,.006)+vec3(.8,.85,1.)*step(.9985,h(floor(g*.5)))*.5*(.6+.4*sin(tA*2.+6.28*h(floor(g*.5)+3.)));
  vec3 atm=mix(INDIGO*1.6,mix(WARM,AMBER,.3)*1.6,pow(sunF,3.))*exp(-hz/atH*3.)*(.35+2.5*pow(sunF,6.))*(.6+.4*px2);
  vec3 spl=vec3(0.);{vec3 pt=ro+rd*max(tp,0.);vec3 nn=normalize(pt-C);vec3 sq=nn;sq.xz=vrot(sq.xz,.3*sin(tA)+.2);float tex=vfbm(sq*3.5+vec3(cos(tA),sin(tA),0.)*.04)*.7+vfbm(sq*9.+3.)*.3;
  float dl=dot(nn,Ls);float lit=smoothstep(-.12,.35,dl);vec3 land=mix(vec3(.02,.025,.04),mix(INDIGO*.5,WARM*.8,tex),.4+.6*lx2*tex);float fres=pow(1.-max(dot(-rd,nn),0.),4.);
  spl=land*(.1+lit*1.2)+mix(INDIGO,WARM,.6)*smoothstep(.15,-.1,abs(dl-.02)-.08)*.25*tex+mix(INDIGO*1.5,WARM*1.4,pow(sunF,2.))*fres*(.4+1.6*px2)*(.3+.7*smoothstep(-.6,.2,dl));spl*=max(1.+max(lx2-.5,0.)*3.*(2.*tex-1.),0.)*(1.+max(lx2-.5,0.)*.8);}
  vec3 Nr=normalize(vec3(.05,1.,-.32));float tr=dot(C-ro,Nr)/dot(rd,Nr);vec3 ring=vec3(0.);float ra=0.;
  if(px3>.02&&tr>0.){vec3 pr=ro+rd*tr;float rr=length(pr-C)/Rp;float band=smoothstep(1.35,1.42,rr)*smoothstep(2.25,2.1,rr)*(.45+.55*vfbm(vec3(rr*14.,1.,2.)))*(1.-.7*smoothstep(1.72,1.75,rr)*smoothstep(1.82,1.79,rr));
  vec3 oc2=pr-C;float b2=dot(oc2,Ls),c2=dot(oc2,oc2)-Rp*Rp;float shd=(b2<0.&&b2*b2-c2>0.)?.12:1.;ra=band*px3*(tr<tp?1.:0.);ring=mix(WARM,vec3(1.),.4)*(.25+1.2*pow(sunF,4.))*shd*.7;}
  vec3 cs=mix(sky+atm,spl,alpha);cs=mix(cs,ring,ra*.85);
  float gl=exp(-length(vec2(rd.x-Ls.x,(rd.y-Ls.y)*1.))*40.)*3.+exp(-length(rd.xy-Ls.xy)*9.)*.6+exp(-abs(rd.y-Ls.y)*90.)*exp(-abs(rd.x-Ls.x)*2.)*.5;
  cs+=mix(WARM,vec3(1.),.5)*gl*lx3*(1.-alpha*.92)*(.8+.2*sin(tA*2.));
  col=cs;col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==275){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;vec3 ro=vloop(.9)*lx4;vec3 rd=normalize(vec3(pp.x,pp.y+0.,1.7));rd.xz=vrot(rd.xz,sin(tA)*.07*lx4);rd.yz=vrot(rd.yz,sin(tA*2.)*.03*lx4);float T=1.;vec3 acc=vec3(0.);float t=.15+h(g)*.16;for(int i=0;i<72;i++){vec3 p=ro+rd*t;
  float d=.07+smoothstep(.3,.85,vfbm(p*.45+vloop(.6)+seed))*lx2*.6;vec3 Lc=vec3(.001);float nl=floor(px1+.5);vec3 S0=vec3(0.,mix(2.4,-2.,px4),9.);vec3 v=p-S0;float wd=.012+.06*px3;
  for(int k=0;k<8;k++){float fk=float(k);if(fk>=nl)break;float ang=1.5708+(fk-(nl-1.)*.5)*(.18+.4*px2)+sin(tA+fk*1.3)*.45*px2;vec3 nrm=vec3(cos(ang),sin(ang),0.);float pd=dot(v,nrm);
  vec3 u=cross(nrm,vec3(0.,0.,1.));float ap=abs(atan(dot(v,u),-v.z));float aper=smoothstep(.55,.4,ap)*step(v.z,0.);vec3 lcol=mod(fk,3.)<.5?WARM:mod(fk,3.)<1.5?INDIGO*1.6:AMBER;
  Lc+=lcol*9.*exp(-pd*pd/(wd*wd))*aper/(1.+dot(v,v)*.012);}
  acc+=T*(mix(WARM,vec3(1.),.4)*(lx3*lx3*.16/(1.+dot(p-vec3(0.,mix(2.4,-2.,px4),9.),p-vec3(0.,mix(2.4,-2.,px4),9.))*3.)+max(lx3-.5,0.)*1.1/(1.+dot(p-vec3(0.,mix(2.4,-2.,px4),9.),p-vec3(0.,mix(2.4,-2.,px4),9.))*.35)))*.16;if(d>.002){acc+=T*d*Lc*.16;T*=exp(-d*.16*.7);if(T<.02)break;}t+=.16;}col=acc+T*(INDIGO*.02);col*=.22+lx1*.75;
  ac=stage(col,pp,g,lx5,.35);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==276){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;BP1=px1;BP2=px2;BP3=px3;BP4=px4;BP5=px5;BP6=px6;vec2 uv=pp;float s0=ww_str(uv);float sx=ww_str(uv+vec2(.004,0.))-s0;vec2 bq=uv+vec2(sx*.08,0.);float m=floor(px3+.5);
  vec3 bl=m<.5?WARM*1.3*exp(-length(bq-vec2(sin(tA)*.5,.2+.15*cos(tA*2.)))*2.2)+INDIGO*1.6*exp(-length(bq-vec2(-sin(tA)*.6,-.3))*2.):m<1.5?mix(INDIGO*1.4,WARM*1.2,.5+.5*sin(bq.y*3.+tA))*(.5+.5*sin(bq.y*6.-tA*2.)):mix(WARM,AMBER,.4)*1.4*pow(max(0.,cos(atan(bq.y+.9,bq.x)*9.+tA)),8.)*exp(-length(bq+vec2(0.,.9))*.8);
  vec3 cs=bl*(.35+1.*lx3)*(.55+.45*s0);cs+=vec3(.85,.9,1.)*s0*.18*lx2*(.3+length(bl));
  float mist=smoothstep(-.4,-1.,uv.y)*(.5+.5*fbm(uv*vec2(2.,3.)+vec2(cos(tA),sin(tA))*.4))*px4;cs+=mix(vec3(.5,.55,.6),bl*.7+vec3(.06),.6)*mist*.5;col=cs;col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==277){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;BP1=px1;BP2=px2;BP3=px3;BP4=px4;BP5=px5;BP6=px6;vec3 Ls=normalize(vec3(.3,-.02+.25*px3,1.));vec3 ro=vec3(sin(tA)*.5*lx4,1.4+.5*px1,-4.+cos(tA)*.3*lx4);vec3 rd=acam(pp,ro,ro+vec3(0.,-.12,1.),1.5);float fogY=-.9+1.1*px2;
  float t=.1;bool hit=false;for(int i=0;i<110;i++){vec3 q=ro+rd*t;float dh=q.y-wsu_h(q.xz);if(dh<.004*t){hit=true;break;}t+=max(dh*.45,.02);if(t>70.)break;}
  vec3 sunC=mix(WARM,vec3(1.,.9,.8),.4);vec3 sky=mix(mix(WARM,AMBER,.3)*.8,INDIGO*.3,smoothstep(-.05,.4,rd.y))+sunC*(2.5*exp(-length(rd-Ls)*25.)+.4*exp(-length(rd-Ls)*3.));vec3 cs=sky;float tt=hit?t:70.;
  if(hit){vec3 q=ro+rd*t;vec2 e=vec2(.03,0.);vec3 n=normalize(vec3(wsu_h(q.xz-e.xy)-wsu_h(q.xz+e.xy),2.*e.x,wsu_h(q.xz-e.yx)-wsu_h(q.xz+e.yx)));cs=vec3(.02,.02,.03)*(.4+.6*n.y)+sunC*max(dot(n,Ls),0.)*.9+sunC*pow(1.-max(dot(-rd,n),0.),3.)*max(dot(rd,Ls),0.)*.6;cs=mix(cs,sky,1.-exp(-t*.02*(.5+lx3)));}
  float ty=rd.y<0.?(fogY-ro.y)/rd.y:1e3;float below=max(tt-ty,0.);float fg=1.-exp(-below*1.2);vec3 fogC=mix(mix(WARM,vec3(1.),.5)*.55,sunC*.9,pow(max(dot(rd,Ls),0.),4.))*(.5+.8*lx2);float fs=fbm(vec2((ro+rd*min(ty,70.)).xz*.3)+vec2(cos(tA),sin(tA))*.3)*.3;cs=mix(cs,fogC*(.85+fs),fg*step(fogY,ro.y));
  col=cs;col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==278){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;BP1=px1;BP2=px2;BP3=px3;BP4=px4;BP5=px5;BP6=px6;float el=.04+.5*px2;vec3 ro=vec3(sin(tA)*.3*lx4,sin(el)*9.,-cos(el)*9.);vec3 rd=acam(pp,ro,vec3(0.),1.6);
  float M=.45+.6*px3;float Rin=1.6,Rout=3.+5.*px1;vec3 p=ro,v=rd;vec3 cs=vec3(0.);float tr=1.;bool hole=false;
  for(int i=0;i<140;i++){float r2=dot(p,p);float rr=sqrt(r2);if(rr<1.){hole=true;break;}if(rr>30.)break;float dt=.04+.06*rr;vec3 pn=p+v*dt;v=normalize(v-p*(M*dt/(r2*rr))*1.4);
  if(p.y*pn.y<0.){float f0=p.y/(p.y-pn.y);vec3 x=mix(p,pn,f0);float rx=length(x.xz);if(rx>Rin&&rx<Rout){float an=atan(x.z,x.x);float tex=.55+.45*vfbm(vec3(cos(an-tA)*rx*.8,sin(an-tA)*rx*.8,rx*2.));float ring=smoothstep(Rin,Rin+.25,rx)*smoothstep(Rout,Rout*.7,rx);float temp=smoothstep(Rout,Rin,rx);vec3 dc=mix(mix(AMBER,WARM,.5),mix(vec3(1.,.95,.9),WARM,.3),pow(temp,1.5-px4))*(.4+(1.4+2.4*px4)*pow(temp,2.));float dop=1.+.65*dot(normalize(vec3(-x.z,0.,x.x)),-v);float al=ring*tex*.85;cs+=tr*dc*al*dop*1.2;tr*=1.-al*.8;}}
  p=pn;}
  vec3 bgS=vec3(0.);if(!hole){vec3 dd=normalize(v);vec2 sq=vec2(atan(dd.z,dd.x),asin(clamp(dd.y,-1.,1.)))*60.;vec2 sid=floor(sq);bgS=vec3(.8,.85,1.)*step(.985,h(sid))*(.4+.6*h(sid+3.))*smoothstep(.45,.1,length(fract(sq)-.5))*lx2+mix(INDIGO,WARM,.5)*.02;}
  col=cs+tr*bgS;col+=mix(WARM,AMBER,.4)*.15*lx3*exp(-abs(length(pp)-.25)*4.);col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==279){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;BP1=px1;BP2=px2;BP3=px3;BP4=px4;BP5=px5;BP6=px6;vec2 pp0=pp;vec3 accC=vec3(0.);float pxs=2./r.y/(scale*RFIT());for(int sI=0;sI<4;sI++){vec2 jo=sI==0?vec2(.25,.75):sI==1?vec2(-.75,.25):sI==2?vec2(-.25,-.75):vec2(.75,-.25);vec2 pp=pp0+jo*pxs;vec3 Ls=normalize(vec3(-.5+px3,.35,1.));vec3 ro=vec3(sin(tA)*.35*lx4,-.45+.05*sin(tA*2.),(cos(tA)-1.)*.8*lx4-1.);vec3 rd=acam(pp,ro,ro+vec3(sin(tA)*.1*lx4,.08,1.),1.35);float t=0.;bool hit=false;vec3 gacc=vec3(0.);for(int i=0;i<130;i++){vec3 q=ro+rd*t;float dd=wf_tr(q);gacc+=(mix(WARM,AMBER,.35)*(.5+.6*lx3)*lx2*.06*smoothstep(0.,.12,wf_tr(q+Ls*.5))*smoothstep(0.,.12,wf_tr(q+Ls*1.5))*smoothstep(0.,.12,wf_tr(q+Ls*3.))*(1.+3.*pow(max(dot(rd,Ls),0.),4.)))*clamp(dd*.85,.01,.5);if(dd<.0012*(1.+t*.2)){hit=true;break;}t+=dd*.85;if(t>26.)break;}vec3 cs=mix(vec3(.012,.014,.02),mix(WARM,AMBER,.3)*.7,pow(max(dot(rd,Ls),0.),3.))*(.5+.6*lx3);
  if(hit){vec3 p=ro+rd*t;vec2 e=vec2(.0015+.0008*t,0.);vec3 n=normalize(vec3(wf_tr(p+e.xyy)-wf_tr(p-e.xyy),wf_tr(p+e.yxy)-wf_tr(p-e.yxy),wf_tr(p+e.yyx)-wf_tr(p-e.yyx)));float ao=1.;for(int k=1;k<5;k++){float hk=float(k)*.08;ao-=(hk-wf_tr(p+n*hk))*.9/float(k);}ao=clamp(ao,0.,1.);float sh=1.;float st=.03;for(int k=0;k<14;k++){float hs=wf_tr(p+bkey()*st);sh=min(sh,10.*hs/st);st+=clamp(hs,.04,.3);if(sh<.02)break;}sh=clamp(sh,0.,1.);
  vec3 sc=vec3(0.);float ssh=1.;float st2=.06;for(int k=0;k<14;k++){float hs=wf_tr(p+Ls*st2);ssh=min(ssh,8.*hs/st2);st2+=clamp(hs,.05,.4);if(ssh<.02)break;}ssh=clamp(ssh,0.,1.);vec3 sunC=mix(WARM,AMBER,.35)*(.5+.6*lx3);if(p.y<-.995){sc=vec3(.012,.011,.01)*(.5+.5*fbm(p.xz*3.))+sunC*.3*ssh*max(dot(n,Ls),0.);}else{sc=vec3(.02,.016,.012)*(.4+.6*ao)+sunC*.6*ssh*max(dot(n,Ls),0.)+sunC*.25*pow(1.-max(dot(-rd,n),0.),3.)*max(dot(rd,Ls),0.);}
  cs=sc;}cs=mix(mix(vec3(.012,.014,.02),mix(WARM,AMBER,.3)*.7,pow(max(dot(rd,Ls),0.),3.))*(.5+.6*lx3),cs,exp(-min(t,26.)*((.015+.08*px4))));cs+=gacc;float cl=dot(cs,vec3(.299,.587,.114));cs*=min(1.,2.4/max(cl,1e-4));accC+=cs;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}col=accC*.25;col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);float ACK=.45+lx1*1.25;AC0=stage(AC0*ACK,pp,g,lx5,.55);AC1=stage(AC1*ACK,pp,g,lx5,.55);AC2=stage(AC2*ACK,pp,g,lx5,.55);AC3=stage(AC3*ACK,pp,g,lx5,.55);ACN=4.;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==280){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;BP1=px1;BP2=px2;BP3=px3;BP4=px4;BP5=px5;BP6=px6;vec3 Ls=normalize(vec3(.25,.04+.3*lx3,1.));vec3 ro=vec3(sin(tA)*.3*lx4,.6+.1*sin(tA*2.)*lx4,0.);vec3 rd=normalize(vec3(pp.x,pp.y-.25,1.6));
  vec3 sunC=mix(vec3(1.,.85,.7),mix(WARM,AMBER,.4)*1.3,.4+.5*px3);
  vec3 sky=mix(mix(WARM,AMBER,.5)*.55*(.6+.5*px3),INDIGO*.25,smoothstep(-.05,.45,rd.y))+sunC*(3.*exp(-length(rd-Ls)*30.)+.5*px4*exp(-length(rd-Ls)*4.));
  float T=1.;vec3 acc=vec3(0.);float t=.1+h(g)*.12;
  for(int i=0;i<52;i++){vec3 p=ro+rd*t;if(p.y<-2.2||t>16.)break;float d=wc_d(p);if(d>.01){float sd=wc_d(p+Ls*.5);float lt=exp(-sd*4.);float ph=.4+1.4*pow(max(dot(rd,Ls),0.),8.);vec3 Lc=sunC*lt*ph*1.8+mix(INDIGO*.22,WARM*.12,.5)*(.3+.7*smoothstep(-1.8,-.3,p.y));float sk=.12+t*.02;acc+=T*d*Lc*.9*sk;T*=exp(-d*1.5*sk);if(T<.02)break;}t+=.12+t*.02;}
  col=acc+T*sky;col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.55);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==281){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;col=cl_ceiling(pp,APH,2.5+px1*5.,px2,px3,px4,px5,lx4,px6,lx3,lx2);
  col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.35);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==282){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;col=cl_ceiling(pp,APH,2.5+px1*5.,px2,px3,px4,px5,lx4,px6,lx3,lx2);
  col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.35);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==283){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;float R=floor(1.+lx4*3.+.001);vec3 RA=em_fam(px6,0.),RB=em_fam(px6+1.,1.);vec2 pp0=pp;vec3 accC=vec3(0.);float pxs=2./r.y/(scale*RFIT());for(int sI=0;sI<4;sI++){vec2 jo=sI==0?vec2(.25,.75):sI==1?vec2(-.75,.25):sI==2?vec2(-.25,-.75):vec2(.75,-.25);vec2 pp=pp0+jo*pxs;vec2 q=abs(pp);float pw=2.+(1.-px2)*10.;float rr=pow(pow(q.x,pw)+pow(q.y,pw),1./pw);float n=floor(5.+px1*9.);float w0=.9/n;float ri=floor(rr/w0),fr=fract(rr/w0);float m=rg_spin(ri,px3);
  vec3 rc=em_ring(atan(pp.y,pp.x)/6.28318+ah1(ri*1.3)+APH*m*R,RA,RB);float ew=max(.03,1.5*pxs/w0);float edge=smoothstep(0.,ew,fr)*smoothstep(1.,1.-ew,fr);
  col=rc*(.82+.18*sin(fr*3.14159))*mix(1.,edge,step(.5,ri))*smoothstep(.9,.9-1.5*pxs,rr)*(.55+lx2*.9)+rg_core(length(pp),lx3);
  accC+=col;}col=accC*.25;
  col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.5);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==284){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float tA=6.28318*APH;float R=floor(1.+lx4*3.+.001);vec3 RA=em_fam(px6,0.),RB=em_fam(px6+1.,1.);vec2 pp0=pp;vec3 accC=vec3(0.);float pxs=2./r.y/(scale*RFIT());for(int sI=0;sI<4;sI++){vec2 jo=sI==0?vec2(.25,.75):sI==1?vec2(-.75,.25):sI==2?vec2(-.25,-.75):vec2(.75,-.25);vec2 pp=pp0+jo*pxs;float rr=length(pp)+1e-4;float k=10.+px1*30.;float ph=rr*k-tA*R*2.;float hgt=sin(ph)*exp(-rr*.8);vec2 dir=pp/rr;vec2 gr=dir*cos(ph)*k*.012*(.3+px2);vec3 nn=normalize(vec3(-gr,1.));
  vec2 sq=pp+gr*.25;float qr=length(sq);float n=floor(4.+px3*8.);float ri=floor(qr/(1.1/n)),fr=fract(qr/(1.1/n));float m=rg_spin(ri,.5);
  float aq=atan(sq.y,sq.x)/6.28318;float ew=max(.04,2.*pxs*n/1.1);float rj=fr<.5?ri-1.:ri+1.;float bw=.5*smoothstep(ew,0.,min(fr,1.-fr));vec3 c1=em_ring(aq+ah1(ri*1.3)+APH*m*R,RA,RB)*(.8+.2*sin(fr*3.14159)),c2=em_ring(aq+ah1(rj*1.3)+APH*rg_spin(rj,.5)*R,RA,RB)*(.8+.2*sin(fr*3.14159));vec3 bg=mix(c1,c2,bw)*smoothstep(1.3,.6,qr)+rg_core(qr,.45);col=rg_glass(nn,bg,px6,tA,lx3)*(.6+lx2*.8);
  accC+=col;}col=accC*.25;
  col*=.45+lx1*1.25;
  ac=stage(col,pp,g,lx5,.5);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==285){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);col+=mix(XICE*.08,AMBER*.12,smoothstep(.6,-1.,pp.y))*(.6+.4*xhz(pp,1.,0.));col+=bloom(pp,vec2(0.,-1.2),1.8,AMBER,0.,2.)*lx3*.6;
  float K=1.+floor(lx4*2.+.5);float em=xsnow(pp,3.,-K*2.,lx1*.5,.05,.2,1.)+xsnow(pp,1.6,-K,lx1*.3,.08,.25,4.)*.6;col+=vec3(1.,.42,.1)*em*(.6+.8*smoothstep(.5,-1.,pp.y));
  float sn=xsnow(pp,4.,K,lx2*.6,.05,.15,9.)+xsnow(pp,2.,K,lx2*.4,.08,.2,13.)*.7;col+=XSIL*sn*(.35+.6*smoothstep(-.5,1.,pp.y));
  col=max(col,OBS*.7);ac=stage(col,pp,g,lx5,0.45);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==286){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float sn=.55+.45*fbm(vec2(pp.x*1.2,pp.y*3.)+seed);float horiz=smoothstep(.35,-.2,pp.y);vec2 S0=vec2(-1.2*a,.35);col+=mix(XICE*.55,vec3(1.,.85,.75),lx3)*sn*horiz*(.45+.9*exp(-length(pp-S0)*.6))*lx2;
  col+=mix(vec3(.06,.08,.16),vec3(.45,.3,.35),lx3)*(1.-horiz)*(.4+.6*exp(-length(pp-S0)*.5))*lx2;col+=bloom(pp,S0,1.5,mix(XSIL,AMBER,lx3),0.,1.4)*lx2*.5;float k=1.+floor(lx4*3.+.5);float gl=(xglint(g,9.,lx1*.6,k,2.)+xglint(g,14.,lx1*.5,k+1.,6.)*.8)*horiz;col+=WARM*gl*1.2;
  col=max(col,OBS*.7);ac=stage(col,pp,g,lx5,0.45);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==287){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);float px=2./r.y;const float K=4.93827;const float K2=0.03805;const float FOC=3.00000;const float DSP=0.02800;float EX=0.16934*exp2((lx5-.5)*4.);float GTH=0.25000;const float GA=.028;const float GB=.2;float fb=lx4*2.;float mot=1.;vec3 lin=vec3(0.);vec3 halo=vec3(0.);const float GLOWK=.8;alOrb(lin,halo,pp,vec3((-4.71660),(-1.27040),14.44230)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.84442))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.84442))*0.15400)*mot),0.27080,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(2.42750,0.10860,17.68050)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.77942))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.77942))*0.15400)*mot),0.29830,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-1.89070),(-0.59840),17.00910)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.71673))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.71673))*0.15400)*mot),0.33710,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(1.51650,1.53780,18.04200)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.79784))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.79784))*0.15400)*mot),0.33580,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-3.87080),3.08550,9.63460)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.85568))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.85568))*0.15400)*mot),0.34800,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(6.85630,(-0.05120),18.80640)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.16877))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.16877))*0.15400)*mot),0.34970,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(7.13990,(-0.45630),12.77790)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.22694))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.22694))*0.15400)*mot),0.25400,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.87170,(-0.86310),9.11460)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.10838))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.10838))*0.15400)*mot),0.26600,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(3.16840,(-2.33990),18.63310)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.09119))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.09119))*0.15400)*mot),0.24130,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-3.41970),2.63430,11.22540)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.08189))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.08189))*0.15400)*mot),0.19770,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(6.92820,(-2.57480),13.51100)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.77984))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.77984))*0.15400)*mot),0.17420,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(5.28950,(-1.48280),11.71170)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.57089))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.57089))*0.15400)*mot),0.23340,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(4.41940,1.36690,17.36700)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.90152))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.90152))*0.15400)*mot),0.25380,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(7.19410,(-4.48170),14.76950)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.40197))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.40197))*0.15400)*mot),0.29910,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-2.66690),0.21170,10.97330)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.83668))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.83668))*0.15400)*mot),0.31340,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-1.38630),2.38850,13.72900)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.55926))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.55926))*0.15400)*mot),0.15040,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(1.55900,(-2.88030),12.60830)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.05851))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.05851))*0.15400)*mot),0.21580,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-1.23130),(-0.13460),12.72420)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.79037))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.79037))*0.15400)*mot),0.29060,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(7.16140,(-2.24040),16.90920)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.95863))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.95863))*0.15400)*mot),0.24280,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(4.93750,(-3.77380),9.44310)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.37429))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.37429))*0.15400)*mot),0.16990,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(4.81350,1.83640,14.11330)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.84176))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.84176))*0.15400)*mot),0.17130,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-2.38550),(-1.44740),12.96640)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.21472))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.21472))*0.15400)*mot),0.23360,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(7.15320,(-3.73730),10.49330)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.44984))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.44984))*0.15400)*mot),0.29960,vec3(1.00000,0.55000,0.20000),9.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(2.26300,(-4.48150),9.65530)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.63926))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.63926))*0.15400)*mot),0.31750,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(3.08540,2.22410,9.64030)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.58011))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.58011))*0.15400)*mot),0.26820,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(6.81960,(-3.37630),9.97450)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.75700))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.75700))*0.15400)*mot),0.19340,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(6.41520,1.44150,18.90990)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.66859))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.66859))*0.15400)*mot),0.18260,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-7.40670),(-0.90580),17.00600)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.66015))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.66015))*0.15400)*mot),0.18020,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-3.42590),0.79790,9.76970)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.79767))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.79767))*0.15400)*mot),0.15630,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(2.59000,0.43330,14.95650)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.14959))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.14959))*0.15400)*mot),0.27400,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-8.63900),1.08960,15.15800)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.28426))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.28426))*0.15400)*mot),0.16200,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(1.66810,(-1.32440),12.20030)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.98244))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.98244))*0.15400)*mot),0.21250,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-5.62690),1.68260,13.35230)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.84488))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.84488))*0.15400)*mot),0.17040,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.53330,2.66100,10.90800)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.83556))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.83556))*0.15400)*mot),0.31770,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-1.44410),3.68550,13.09520)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.25452))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.25452))*0.15400)*mot),0.18120,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-3.79720),(-2.55280),12.41070)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.81834))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.81834))*0.15400)*mot),0.16360,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-5.90720),1.36610,11.99890)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.70858))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.70858))*0.15400)*mot),0.25500,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-5.91660),3.69590,16.91670)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.29350))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.29350))*0.15400)*mot),0.31120,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-8.01300),(-3.47840),10.26860)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.26087))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.26087))*0.15400)*mot),0.16370,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-6.77240),1.84440,14.55530)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.31232))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.31232))*0.15400)*mot),0.22600,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-1.43070),(-0.45240),15.94120)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.12463))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.12463))*0.15400)*mot),0.19900,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-6.78340),1.36060,17.13220)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.55886))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.55886))*0.15400)*mot),0.32750,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(6.84840,(-4.38860),10.79150)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.78158))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.78158))*0.15400)*mot),0.31830,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(4.48140,(-4.04970),18.34560)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.99304))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.99304))*0.15400)*mot),0.21480,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-7.50130),4.15750,14.00310)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.64504))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.64504))*0.15400)*mot),0.23260,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(7.49910,(-0.61250),14.17250)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.82108))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.82108))*0.15400)*mot),0.29380,vec3(1.00000,0.72000,0.40000),7.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-4.33160),4.36080,11.34330)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.14982))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.14982))*0.15400)*mot),0.24410,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-3.57720),3.18970,9.31010)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.85613))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.85613))*0.15400)*mot),0.24450,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(8.37860,1.03980,13.36160)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.97018))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.97018))*0.15400)*mot),0.21020,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(6.49150,3.54230,18.64630)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.80307))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.80307))*0.15400)*mot),0.26380,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-3.71000),3.25490,16.68790)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.89802))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.89802))*0.15400)*mot),0.15880,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-5.44710),0.89420,13.07940)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.07693))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.07693))*0.15400)*mot),0.18120,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(7.93120,(-0.71930),14.07030)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.74587))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.74587))*0.15400)*mot),0.29410,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(2.29210,1.51350,13.66250)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.37930))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.37930))*0.15400)*mot),0.22050,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-2.35520),(-1.89640),14.95620)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.31786))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.31786))*0.15400)*mot),0.22540,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-3.20460),2.90180,12.33750)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.43647))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.43647))*0.15400)*mot),0.23770,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-5.69540),2.66500,11.78590)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.26362))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.26362))*0.15400)*mot),0.27840,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-8.91610),3.31980,18.43270)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.99588))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.99588))*0.15400)*mot),0.34740,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(1.59620,2.69170,11.87010)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.00075))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.00075))*0.15400)*mot),0.15900,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-1.55250),0.90950,18.39040)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.11436))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.11436))*0.15400)*mot),0.21830,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(5.82300,1.05750,9.07500)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.80513))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.80513))*0.15400)*mot),0.32250,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(8.54450,(-3.82490),17.54450)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.39068))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.39068))*0.15400)*mot),0.25040,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-7.56180),(-1.24050),10.78560)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.69093))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.69093))*0.15400)*mot),0.27090,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.64510,(-3.95580),15.95170)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.48051))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.48051))*0.15400)*mot),0.23500,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(5.26440,2.00360,15.67560)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.28306))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.28306))*0.15400)*mot),0.26280,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-6.81690),1.46180,17.43940)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.51520))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.51520))*0.15400)*mot),0.31720,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(1.15160,(-2.42090),17.28060)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.00153))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.00153))*0.15400)*mot),0.18600,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(4.45340,1.61750,10.60620)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.06598))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.06598))*0.15400)*mot),0.30120,vec3(0.95000,0.30000,0.12000),8.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(6.05630,1.15160,13.76350)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.45940))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.45940))*0.15400)*mot),0.18010,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(3.93880,1.82720,17.78810)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.02117))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.02117))*0.15400)*mot),0.33420,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.13040,(-1.44180),12.85870)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.76858))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.76858))*0.15400)*mot),0.26700,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(3.84870,2.88450,11.11130)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.18778))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.18778))*0.15400)*mot),0.26470,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(2.06160,1.86600,9.44940)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.96666))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.96666))*0.15400)*mot),0.21620,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-8.23620),(-1.77550),17.67780)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.65753))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.65753))*0.15400)*mot),0.34170,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-4.72260),4.20020,12.01090)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.89046))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.89046))*0.15400)*mot),0.25420,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(3.72510,(-4.40040),16.38030)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.41353))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.41353))*0.15400)*mot),0.16210,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(4.90090,0.52330,9.26920)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.42298))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.42298))*0.15400)*mot),0.29700,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(6.39960,(-1.56960),10.69280)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.67831))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.67831))*0.15400)*mot),0.28000,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(5.51260,(-3.43280),12.45280)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.08877))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.08877))*0.15400)*mot),0.20840,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-1.18170),3.74640,18.50160)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.53873))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.53873))*0.15400)*mot),0.19440,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(7.26500,3.71470,15.93710)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.68889))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.68889))*0.15400)*mot),0.32930,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-4.45550),(-0.30520),17.61660)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.24062))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.24062))*0.15400)*mot),0.30650,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-8.10120),(-2.18270),11.71400)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.72590))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.72590))*0.15400)*mot),0.25550,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-3.31390),(-1.43840),12.14580)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.61661))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.61661))*0.15400)*mot),0.27940,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(5.08720,2.61040,12.80260)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.57786))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.57786))*0.15400)*mot),0.27460,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-1.33460),3.82840,17.79670)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.14324))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.14324))*0.15400)*mot),0.22480,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-7.14360),(-4.55590),14.87760)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.60081))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.60081))*0.15400)*mot),0.17870,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(8.14340,2.58870,14.79080)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.79183))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.79183))*0.15400)*mot),0.15730,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-4.50060),2.18190,15.15980)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.39263))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.39263))*0.15400)*mot),0.22870,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(3.12940,(-0.24650),14.17090)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.43182))*0.22000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.43182))*0.15400)*mot),0.27860,vec3(1.00000,0.85000,0.60000),5.00000*(lx1*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-0.75330),(-0.60160),2.76740)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.24062))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.24062))*0.03500+sin(ALT*(APH+0.24062))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.20550,(-0.53540),2.81480)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.51227))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.51227))*0.03500+sin(ALT*(APH+0.51227))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.45870,(-0.40830),3.45340)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.76492))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.76492))*0.03500+sin(ALT*(APH+0.76492))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.49280,0.70730,2.91320)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.28807))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.28807))*0.03500+sin(ALT*(APH+0.28807))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.20320,(-0.56480),2.76720)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.10003))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.10003))*0.03500+sin(ALT*(APH+0.10003))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-1.14450),(-0.23450),2.97950)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.94686))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.94686))*0.03500+sin(ALT*(APH+0.94686))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-0.78660),(-0.35590),2.86050)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.99261))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.99261))*0.03500+sin(ALT*(APH+0.99261))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.65810,0.98240,2.64360)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.59635))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.59635))*0.03500+sin(ALT*(APH+0.59635))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-0.04900),(-0.06390),3.09900)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.98624))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.98624))*0.03500+sin(ALT*(APH+0.98624))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.80310,0.11420,3.32160)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.28654))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.28654))*0.03500+sin(ALT*(APH+0.28654))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-0.04490),0.71330,3.22070)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.18833))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.18833))*0.03500+sin(ALT*(APH+0.18833))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-0.23940),0.92050,3.23360)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.49481))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.49481))*0.03500+sin(ALT*(APH+0.49481))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-0.07830),(-0.53040),2.72960)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.09453))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.09453))*0.03500+sin(ALT*(APH+0.09453))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.52250,0.91740,3.17540)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.97644))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.97644))*0.03500+sin(ALT*(APH+0.97644))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.84930,(-0.62080),2.74210)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.46670))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.46670))*0.03500+sin(ALT*(APH+0.46670))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-0.57930),0.40950,2.68720)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.33986))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.33986))*0.03500+sin(ALT*(APH+0.33986))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.86060,(-0.49000),3.39980)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.27916))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.27916))*0.03500+sin(ALT*(APH+0.27916))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.87620,(-0.15340),2.81340)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.60486))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.60486))*0.03500+sin(ALT*(APH+0.60486))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.54950,(-0.81470),2.58590)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.19120))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.19120))*0.03500+sin(ALT*(APH+0.19120))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.80140,(-0.28670),2.79180)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.10912))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.10912))*0.03500+sin(ALT*(APH+0.10912))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.19270,(-0.98620),3.17550)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.46932))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.46932))*0.03500+sin(ALT*(APH+0.46932))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-0.39650),(-0.02820),2.93620)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.81382))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.81382))*0.03500+sin(ALT*(APH+0.81382))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-0.69580),0.91070,3.08510)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.39090))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.39090))*0.03500+sin(ALT*(APH+0.39090))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-0.26180),(-0.76160),3.04440)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.26651))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.26651))*0.03500+sin(ALT*(APH+0.26651))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-0.54060),(-0.77490),3.16540)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.41474))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.41474))*0.03500+sin(ALT*(APH+0.41474))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.92930,(-0.80620),3.40880)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.27318))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.27318))*0.03500+sin(ALT*(APH+0.27318))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(1.05910,0.54480,2.87420)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.55533))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.55533))*0.03500+sin(ALT*(APH+0.55533))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.61760,0.35180,2.79550)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.39038))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.39038))*0.03500+sin(ALT*(APH+0.39038))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.36980,(-0.46880),3.30610)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.16887))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.16887))*0.03500+sin(ALT*(APH+0.16887))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.61010,0.34560,3.46130)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.31427))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.31427))*0.03500+sin(ALT*(APH+0.31427))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.08680,(-0.01220),2.61330)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.35484))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.35484))*0.03500+sin(ALT*(APH+0.35484))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-0.35480),0.35710,3.21810)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.33081))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.33081))*0.03500+sin(ALT*(APH+0.33081))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.15930,0.29130,2.68200)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(2.*APH+0.89090))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(2.*APH+0.89090))*0.03500+sin(ALT*(APH+0.89090))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.31410,0.77980,2.67910)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.89139))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.89139))*0.03500+sin(ALT*(APH+0.89139))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.37290,0.86370,2.62310)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.01204))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.01204))*0.03500+sin(ALT*(APH+0.01204))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-0.86070),0.44100,2.83150)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.36032))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.36032))*0.03500+sin(ALT*(APH+0.36032))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.23380,0.29500,3.05490)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.36664))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.36664))*0.03500+sin(ALT*(APH+0.36664))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-0.10150),(-0.64720),2.81240)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.80142))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.80142))*0.03500+sin(ALT*(APH+0.80142))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3((-1.03540),0.50900,3.21580)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.74495))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.74495))*0.03500+sin(ALT*(APH+0.74495))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  alOrb(lin,halo,pp,vec3(0.10350,(-0.28160),3.23960)+vec3(1.00000,0.00000,-0.00000)*(cos(ALT*(1.*APH+0.20142))*0.05000*mot)+vec3(0.00000,1.00000,0.00000)*((sin(ALT*(1.*APH+0.20142))*0.03500+sin(ALT*(APH+0.20142))*.12)*mot),0.00400,vec3(1.00000,0.80000,0.50000),40.00000*(lx2*2.),K,K2,FOC,fb,px,DSP,GA,GB);
  vec3 hdr=(lin+halo*0.65000*GLOWK*(lx3*2.))*EX;vec3 col=alAgx(hdr);col=max(col,vec3(0.));ac=col;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==288){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);float px=2./r.y;const float K=4.93827;const float K2=0.00987;const float FOC=7.00000;const float DSP=0.01680;float EX=0.20848*exp2((lx5-.5)*4.);float GTH=0.30000;const float GA=.028;const float GB=.2;float fb=lx4*2.;float mot=1.;vec3 lin=vec3(0.);vec3 halo=vec3(0.);const float GLOWK=.8;for(int s=0;s<8;s++){float fs=float(s);float ds=mix(5.54410,10.74980,(fs+.5)/8.);float nc=112.;float cw=(7.07816-(-6.99972))/nc;float xw0=pp.x*ds/K;float ci=floor((xw0-(-6.99972))/cw);
  for(int j=-2;j<=2;j++){float cj=ci+float(j);if(cj<0.||cj>=nc)continue;float ha=alH(cj,fs+13.00000),hb=alH(cj+.37,fs+13.00000),hc=alH(cj+.71,fs+13.00000),hd=alH(cj+.13,fs+13.00000);
  float d=ds+(hd-.5)*(10.74980-5.54410)/8.;float xw=(-6.99972)+(cj+ha)*cw;float Lw=mix(3.59760,6.95470,hc);float w=mix(0.00336,0.01100,hb)*.5;float yc=mix((-1.03210),0.67640,hb*.6+ha*.4);float kk=(false&&d<9.)?2.:1.;float yb=yc-Lw*.5;float yt=yc+Lw*.5;float sw=mix(.05,.13,hc)*mot;
  float sx=K*xw/d;float sb=K*yb/d,st0=K*yt/d;float v=(pp.y-sb)/(st0-sb);float topw=clamp(v,0.,1.);float dx=pp.x-(sx+K*sw*(sin(ALT*(APH+hb)-topw*1.7)*.8+sin(ALT*(APH+hb*2.)+topw*2.4)*.2)*topw*topw*(3.-2.*topw)/d);float rc=K2*abs(d-FOC)/d*fb*.45;
  float yw=pp.y*d/K;float nz=fbm(vec2(xw*1.4,yw*1.4)*.5+13.00000);float LP=lx3*2.;float bu=pp.x+pp.y*.35;float SPN=2.*a+3.2;float kb=exp(-pow((bu+a+1.6-SPN*fract(APH))/.42,2.))+.7*exp(-pow((bu+a+1.6-SPN*fract(APH+.5))/.42,2.));float br=.55+.45*(.5-.5*cos(ALT*(APH+hd)));float gp=fract(APH*(1.+step(.8,ha))+hb*5.);float gq=topw-gp;float gl=(exp(-gq*gq*300.)+step(gq,0.)*exp(gq*14.)*.3)*sin(3.14159*gp)*step(.5,hc);float rmp=.014+pow(nz,4.2)*1.5*br+kb*(.08+pow(nz,1.6)*3.2)*LP*1.3+gl*LP*4.*(.4+kb); float lm=smoothstep(-rc-px,rc+px,(pp.y-sb))*smoothstep(-rc-px,rc+px,(st0-pp.y));
  float cvr=alLine(dx,K*w/d,rc,px)*lm; float e=2.00000*rmp*cvr*(lx1*2.);lin+=vec3(1.00000,0.55000,0.18000)*e;halo+=vec3(1.00000,0.55000,0.18000)*2.00000*rmp*(K*w/d)*alPsf1(dx,GA+rc)*smoothstep(-GA,GA,pp.y-sb)*smoothstep(-GA,GA,st0-pp.y)*.14*(lx1*2.);}}
  halo+=vec3(1.00000,0.55000,0.18000)*2.00000*.2*0.01750*smoothstep((-8.32830),(-0.03210),pp.y*8.34230/K)*smoothstep((-7.97260),0.32360,-pp.y*8.34230/K)*(lx1*2.);
  vec3 hdr=(lin+halo*0.60000*GLOWK*(lx2*lx2*4.)*2.2)*EX;vec3 col=alAgx(hdr);col=max(col,vec3(0.));ac=col;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==289){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float SPDm=max(1.,floor(el1+.5));float SZm=exp2((el2-.5)*1.6);float MAm=el3*1.25;float AMm=el4;float THm=exp2((el5-.5)*2.);pp/=SZm;float a=r.x/r.y;float px=2./r.y/SZm;const float K=3.45679;const float K2=0.;const float FOC=1.;const float DSP=0.0168;float EX=14.3006*exp2((lx5-.5)*4.);const float GA=0.03495;const float GB=0.11325;const float WA=0.1807;const float WB=0.1101;const float GT=0.5;const float SK=0.75;const float W0=0.6694;const vec3 SQ=vec3(4.431,0.034,3.);float fb=lx4*2.;vec3 lin=vec3(0.);vec3 halo=vec3(0.);{const float FAR=1.;const float RCUT=0.2268;float GG=(lx1*2.);int bi=int(floor((pp.x-((-2.22222)))/0.0694444));for(int bo=-4;bo<=4;bo++){int bj=bi+bo;if(bj<0||bj>=64)continue;for(int j=0;j<5;j++){int id=bj*5+j;vec4 aA=vec4(0.),aB=vec4(0.),aC=vec4(0.),aD=vec4(0.);if(id<165){if(id<85){if(id<36){if(id<21){if(id<15){if(id<10){if(id==0){aA=vec4((-13.716),(-2.5282),17.089,0.02386);aB=vec4(1.,0.97,0.92,158.6);aC=vec4(0.,0.58629,2.,0.58629);}}else{if(id==10){aA=vec4((-11.311),(-0.93683),19.254,0.02714);aB=vec4(1.,0.84,0.62,191.4);aC=vec4(0.,0.065976,1.,0.065976);}}}else{if(id<20){if(id==15){aA=vec4((-13.043),(-7.2938),22.525,0.02972);aB=vec4(1.,0.97,0.92,217.2);aC=vec4(0.,0.05491,2.,0.05491);}}else{if(id==20){aA=vec4((-9.2445),(-2.8101),16.783,0.02612);aB=vec4(1.,0.97,0.92,181.2);aC=vec4(0.,0.11436,2.,0.11436);}}}}else{if(id<26){if(id<25){if(id==21){aA=vec4((-12.192),(-0.89866),22.306,0.02516);aB=vec4(0.6,0.78,1.,171.6);aC=vec4(0.,0.69034,2.,0.69034);}}else{if(id==25){aA=vec4((-9.8134),7.019,18.189,0.02996);aB=vec4(1.,0.84,0.62,219.6);aC=vec4(0.,0.74495,1.,0.74495);}}}else{if(id<35){if(id==26){aA=vec4((-11.128),(-4.7053),20.633,0.02882);aB=vec4(0.6,0.78,1.,208.2);aC=vec4(0.,0.3154,2.,0.3154);}}else{if(id==35){aA=vec4((-10.184),(-6.8501),21.054,0.02416);aB=vec4(1.,0.84,0.62,161.6);aC=vec4(0.,0.76858,2.,0.76858);}}}}}else{if(id<65){if(id<60){if(id<37){if(id==36){aA=vec4((-8.6214),(-1.3207),17.217,0.02111);aB=vec4(1.,0.97,0.92,131.1);aC=vec4(0.,0.90152,1.,0.90152);}}else{if(id==37){aA=vec4((-8.9364),(-2.1343),17.936,0.02574);aB=vec4(0.6,0.78,1.,177.4);aC=vec4(0.,0.073213,1.,0.073213);}}}else{if(id<61){if(id==60){aA=vec4((-8.7777),3.0831,22.783,0.02907);aB=vec4(0.6,0.78,1.,210.7);aC=vec4(0.,0.021175,1.,0.021175);}}else{if(id==61){aA=vec4((-12.133),(-4.577),30.578,0.02671);aB=vec4(1.,0.97,0.92,187.1);aC=vec4(0.,0.60081,1.,0.60081);}}}}else{if(id<75){if(id<70){if(id==65){aA=vec4((-10.746),5.5394,28.233,0.02738);aB=vec4(1.,0.84,0.62,193.8);aC=vec4(0.,0.7259,1.,0.7259);}}else{if(id==70){aA=vec4((-8.3563),6.9979,24.293,0.02117);aB=vec4(0.6,0.78,1.,131.7);aC=vec4(0.,0.37875,1.,0.37875);}}}else{if(id<80){if(id==75){aA=vec4((-10.096),(-3.4377),31.413,0.02246);aB=vec4(1.,0.84,0.62,144.6);aC=vec4(0.,0.23736,1.,0.23736);}}else{if(id==80){aA=vec4((-8.4127),0.11979,27.422,0.02276);aB=vec4(0.6,0.78,1.,147.6);aC=vec4(0.,0.27318,1.,0.27318);}}}}}}else{if(id<130){if(id<120){if(id<100){if(id<90){if(id==85){aA=vec4((-7.3682),0.7017,25.836,0.0289);aB=vec4(0.6,0.78,1.,209.);aC=vec4(0.,0.91036,1.,0.91036);}}else{if(id==90){aA=vec4((-8.4671),7.8791,32.173,0.0242);aB=vec4(1.,0.84,0.62,162.);aC=vec4(0.,0.28426,1.,0.28426);}}}else{if(id<115){if(id==100){aA=vec4((-4.2298),(-5.3436),18.111,0.02754);aB=vec4(1.,0.97,0.92,195.4);aC=vec4(0.,0.28653,2.,0.28653);}}else{if(id==115){aA=vec4((-3.3673),2.6218,19.207,0.02414);aB=vec4(1.,0.84,0.62,161.4);aC=vec4(0.,0.74587,2.,0.74587);}}}}else{if(id<125){if(id<121){if(id==120){aA=vec4((-3.4808),(-6.3811),22.482,0.02948);aB=vec4(0.6,0.78,1.,214.8);aC=vec4(0.,0.96666,1.,0.96666);}}else{if(id==121){aA=vec4((-5.0824),5.8404,34.262,0.02965);aB=vec4(1.,0.84,0.62,216.5);aC=vec4(0.,0.14069,1.,0.14069);}}}else{if(id<126){if(id==125){aA=vec4((-3.9536),2.3433,28.516,0.02003);aB=vec4(0.6,0.78,1.,120.3);aC=vec4(0.,0.28465,1.,0.28465);}}else{if(id==126){aA=vec4((-2.0948),(-2.2201),16.271,0.02213);aB=vec4(0.6,0.78,1.,141.3);aC=vec4(0.,0.39573,1.,0.39573);}}}}}else{if(id<140){if(id<135){if(id<131){if(id==130){aA=vec4((-3.7592),(-4.3695),33.475,0.02619);aB=vec4(1.,0.84,0.62,181.9);aC=vec4(0.,0.39068,2.,0.39068);}}else{if(id==131){aA=vec4((-2.7303),(-1.7318),23.279,0.02278);aB=vec4(0.6,0.78,1.,147.8);aC=vec4(0.,0.10912,2.,0.10912);}}}else{if(id<136){if(id==135){aA=vec4((-1.7343),6.3676,19.686,0.02016);aB=vec4(1.,0.84,0.62,121.6);aC=vec4(0.,0.95348,1.,0.95348);}}else{if(id==136){aA=vec4((-2.1815),5.6701,22.673,0.02611);aB=vec4(1.,0.84,0.62,181.1);aC=vec4(0.,0.50448,1.,0.50448);}}}}else{if(id<151){if(id<150){if(id==140){aA=vec4((-2.0339),5.5147,33.454,0.02758);aB=vec4(1.,0.84,0.62,195.8);aC=vec4(0.,0.94686,1.,0.94686);}}else{if(id==150){aA=vec4((-0.70505),4.2456,19.143,0.02273);aB=vec4(1.,0.97,0.92,147.3);aC=vec4(0.,0.2235,1.,0.2235);}}}else{if(id<155){if(id==151){aA=vec4((-0.5968),1.9395,19.055,0.02088);aB=vec4(1.,0.84,0.62,128.8);aC=vec4(0.,0.68119,1.,0.68119);}}else{if(id==155){aA=vec4((-0.29958),(-2.3741),26.918,0.02383);aB=vec4(1.,0.84,0.62,158.3);aC=vec4(0.,0.69264,2.,0.69264);}}}}}}}else{if(id<216){if(id<186){if(id<173){if(id<171){if(id<170){if(id==165){aA=vec4(0.99769,5.497,34.761,0.02984);aB=vec4(1.,0.97,0.92,218.4);aC=vec4(0.,0.1714,1.,0.1714);}}else{if(id==170){aA=vec4(1.4062,7.6502,24.677,0.02068);aB=vec4(1.,0.84,0.62,126.8);aC=vec4(0.,0.16877,2.,0.16877);}}}else{if(id<172){if(id==171){aA=vec4(1.1605,0.28258,23.736,0.02039);aB=vec4(1.,0.97,0.92,123.9);aC=vec4(0.,0.68349,2.,0.68349);}}else{if(id==172){aA=vec4(0.93055,7.5855,22.712,0.02196);aB=vec4(0.6,0.78,1.,139.6);aC=vec4(0.,0.80547,2.,0.80547);}}}}else{if(id<180){if(id<174){if(id==173){aA=vec4(0.79414,6.9169,17.071,0.02849);aB=vec4(1.,0.84,0.62,204.9);aC=vec4(0.,0.5092,2.,0.5092);}}else{if(id==174){aA=vec4(1.5032,(-7.8717),32.053,0.02891);aB=vec4(1.,0.84,0.62,209.1);aC=vec4(0.,0.96746,2.,0.96746);}}}else{if(id<185){if(id==180){aA=vec4(2.648,(-0.75155),27.216,0.02523);aB=vec4(0.6,0.78,1.,172.3);aC=vec4(0.,0.10003,2.,0.10003);}}else{if(id==185){aA=vec4(1.9553,(-0.23402),16.382,0.02045);aB=vec4(0.6,0.78,1.,124.5);aC=vec4(0.,0.60239,1.,0.60239);}}}}}else{if(id<205){if(id<200){if(id<195){if(id==186){aA=vec4(3.4851,1.7803,32.424,0.02301);aB=vec4(0.6,0.78,1.,150.1);aC=vec4(0.,0.59159,2.,0.59159);}}else{if(id==195){aA=vec4(3.1842,5.5767,19.782,0.02581);aB=vec4(1.,0.84,0.62,178.1);aC=vec4(0.,0.96625,2.,0.96625);}}}else{if(id<201){if(id==200){aA=vec4(3.1773,2.4002,19.472,0.02263);aB=vec4(0.6,0.78,1.,146.3);aC=vec4(0.,0.24062,2.,0.24062);}}else{if(id==201){aA=vec4(4.9344,5.2784,30.412,0.02024);aB=vec4(0.6,0.78,1.,122.4);aC=vec4(0.,0.25884,2.,0.25884);}}}}else{if(id<211){if(id<210){if(id==205){aA=vec4(6.9791,6.3686,34.67,0.02697);aB=vec4(1.,0.97,0.92,189.7);aC=vec4(0.,0.28807,1.,0.28807);}}else{if(id==210){aA=vec4(7.1406,5.6544,34.613,0.02164);aB=vec4(1.,0.97,0.92,136.4);aC=vec4(0.,0.99261,1.,0.99261);}}}else{if(id<215){if(id==211){aA=vec4(3.5348,(-1.315),17.289,0.02315);aB=vec4(1.,0.84,0.62,151.5);aC=vec4(0.,0.87825,2.,0.87825);}}else{if(id==215){aA=vec4(7.3637,0.06533,32.814,0.02324);aB=vec4(0.6,0.78,1.,152.4);aC=vec4(0.,0.51227,1.,0.51227);}}}}}}else{if(id<251){if(id<235){if(id<230){if(id<225){if(id==216){aA=vec4(5.0181,(-4.5597),21.633,0.02549);aB=vec4(1.,0.84,0.62,174.9);aC=vec4(0.,0.1751,2.,0.1751);}}else{if(id==225){aA=vec4(7.533,(-0.25304),28.599,0.02515);aB=vec4(1.,0.84,0.62,171.5);aC=vec4(0.,0.84541,1.,0.84541);}}}else{if(id<231){if(id==230){aA=vec4(9.0327,(-0.59969),31.203,0.02105);aB=vec4(1.,0.97,0.92,130.5);aC=vec4(0.,0.89802,2.,0.89802);}}else{if(id==231){aA=vec4(9.3401,(-7.745),31.724,0.02103);aB=vec4(0.6,0.78,1.,130.3);aC=vec4(0.,0.96214,2.,0.96214);}}}}else{if(id<240){if(id<236){if(id==235){aA=vec4(10.458,(-3.706),33.786,0.02471);aB=vec4(1.,0.97,0.92,167.1);aC=vec4(0.,0.23841,1.,0.23841);}}else{if(id==236){aA=vec4(7.4532,7.7726,24.054,0.02088);aB=vec4(1.,0.84,0.62,128.8);aC=vec4(0.,0.32818,2.,0.32818);}}}else{if(id<250){if(id==240){aA=vec4(6.1287,7.3902,17.921,0.02481);aB=vec4(1.,0.84,0.62,168.1);aC=vec4(0.,0.37309,1.,0.37309);}}else{if(id==250){aA=vec4(12.812,(-0.92328),35.337,0.02461);aB=vec4(1.,0.84,0.62,166.1);aC=vec4(0.,0.81063,2.,0.81063);}}}}}else{if(id<260){if(id<255){if(id<252){if(id==251){aA=vec4(12.666,7.9126,34.841,0.02068);aB=vec4(1.,0.84,0.62,126.8);aC=vec4(0.,0.36521,2.,0.36521);}}else{if(id==252){aA=vec4(12.611,(-7.0322),34.376,0.02297);aB=vec4(1.,0.84,0.62,149.7);aC=vec4(0.,0.29657,1.,0.29657);}}}else{if(id<256){if(id==255){aA=vec4(13.857,0.54768,34.482,0.02126);aB=vec4(1.,0.97,0.92,132.6);aC=vec4(0.,0.24062,2.,0.24062);}}else{if(id==256){aA=vec4(12.086,(-1.4614),30.206,0.0214);aB=vec4(1.,0.84,0.62,134.);aC=vec4(0.,0.46932,2.,0.46932);}}}}else{if(id<275){if(id<270){if(id==260){aA=vec4(9.4219,(-0.69767),22.713,0.02575);aB=vec4(0.6,0.78,1.,177.5);aC=vec4(0.,0.7599,2.,0.7599);}}else{if(id==270){aA=vec4(13.998,(-7.4168),30.653,0.02088);aB=vec4(1.,0.97,0.92,128.8);aC=vec4(0.,0.2284,2.,0.2284);}}}else{if(id<310){if(id==275){aA=vec4(11.251,(-0.78507),23.521,0.02327);aB=vec4(0.6,0.78,1.,152.7);aC=vec4(0.,0.85568,1.,0.85568);}}else{if(id<315){if(id==310){aA=vec4(12.392,4.1455,20.031,0.02936);aB=vec4(1.,0.84,0.62,213.6);aC=vec4(0.,0.58011,2.,0.58011);}}else{if(id==315){aA=vec4(13.491,2.3536,21.356,0.02616);aB=vec4(1.,0.97,0.92,181.6);aC=vec4(0.,0.97565,2.,0.97565);}}}}}}}}if(aB.w<=0.)continue;if(AMm<.999&&fract(sin(float(id)*12.9898+3.7)*43758.5453)>AMm)continue;vec3 B=aA.xyz;vec3 P=B;float S0=aC.x;float PH=aC.y;float PK0=aC.z;float PP0=aC.w;{float w=(PH)*1.+(dot(P,vec3(0.,0.,-0.))+-0.)*0.;P+=MAm*vec3(0.08,0.,-0.)*(.7*sin(ALT*(1.*(APH*SPDm)+w+0.))+.3*sin(ALT*(2.*(APH*SPDm)+w*1.9+0.23)));P+=MAm*vec3(0.,-0.,0.05)*(.7*sin(ALT*(1.*(APH*SPDm)+w+0.37))+.3*sin(ALT*(2.*(APH*SPDm)+w*1.9+0.6)));P+=MAm*vec3(0.,0.06,0.)*(.7*sin(ALT*(1.*(APH*SPDm)+w+0.71))+.3*sin(ALT*(2.*(APH*SPDm)+w*1.9+0.94)));}alO2(lin,halo,pp,P,aA.w*THm,aB.rgb,aB.w*alPu((PK0)*SPDm,PP0,0.6,2.)*GG,K,K2,FOC,fb,px,DSP,GA,GB,WA,WB,GT,SK,W0,FAR,RCUT,SQ);}}}
  {const float FAR=1.;const float RCUT=0.22664;float GG=(lx2*2.);int bi=int(floor((pp.x-((-2.22222)))/0.0694444));for(int bo=-4;bo<=4;bo++){int bj=bi+bo;if(bj<0||bj>=64)continue;for(int j=0;j<9;j++){int id=bj*9+j;vec4 aA=vec4(0.),aB=vec4(0.),aC=vec4(0.),aD=vec4(0.);if(id<292){if(id<164){if(id<99){if(id<46){if(id<9){if(id<3){if(id<1){if(id==0){aA=vec4((-13.349),6.6822,17.375,0.0102);aB=vec4(1.,0.97,0.92,21.95);aC=vec4(0.,0.85613,1.,0.85613);}}else{if(id<2){if(id==1){aA=vec4((-11.75),0.43091,17.004,0.01524);aB=vec4(1.,0.97,0.92,72.39);aC=vec4(0.,0.25452,1.,0.25452);}}else{if(id==2){aA=vec4((-12.017),1.4673,16.902,0.01029);aB=vec4(0.6,0.78,1.,22.89);aC=vec4(0.,0.27916,2.,0.27916);}}}}else{if(id<5){if(id<4){if(id==3){aA=vec4((-13.947),0.33586,20.332,0.01228);aB=vec4(1.,0.84,0.62,42.76);aC=vec4(0.,0.31687,2.,0.31687);}}else{if(id==4){aA=vec4((-13.357),(-3.6746),19.265,0.01003);aB=vec4(1.,0.97,0.92,20.35);aC=vec4(0.,0.1246,1.,0.1246);}}}else{if(id<6){if(id==5){aA=vec4((-11.211),4.8427,16.076,0.01009);aB=vec4(1.,0.84,0.62,20.88);aC=vec4(0.,0.71286,2.,0.71286);}}else{if(id==6){aA=vec4((-13.577),0.39442,20.687,0.01002);aB=vec4(1.,0.97,0.92,20.17);aC=vec4(0.,0.49775,2.,0.49775);}}}}}else{if(id<28){if(id<19){if(id<18){if(id==9){aA=vec4((-13.29),2.7965,21.731,0.0165);aB=vec4(0.6,0.78,1.,84.98);aC=vec4(0.,0.066703,2.,0.066703);}}else{if(id==18){aA=vec4((-12.492),7.6939,21.303,0.01981);aB=vec4(1.,0.97,0.92,118.1);aC=vec4(0.,0.55926,2.,0.55926);}}}else{if(id<27){if(id==19){aA=vec4((-13.599),(-2.0696),22.864,0.01048);aB=vec4(0.6,0.78,1.,24.77);aC=vec4(0.,0.80142,1.,0.80142);}}else{if(id==27){aA=vec4((-11.329),5.0681,20.016,0.01187);aB=vec4(0.6,0.78,1.,38.7);aC=vec4(0.,0.85461,1.,0.85461);}}}}else{if(id<36){if(id<29){if(id==28){aA=vec4((-13.697),(-3.0617),24.322,0.01157);aB=vec4(0.6,0.78,1.,35.66);aC=vec4(0.,0.48316,2.,0.48316);}}else{if(id==29){aA=vec4((-10.181),3.5691,17.515,0.01221);aB=vec4(1.,0.84,0.62,42.14);aC=vec4(0.,0.4138,2.,0.4138);}}}else{if(id<45){if(id==36){aA=vec4((-12.39),(-4.0218),22.466,0.01817);aB=vec4(1.,0.97,0.92,101.7);aC=vec4(0.,0.60859,1.,0.60859);}}else{if(id==45){aA=vec4((-12.213),(-6.3521),23.279,0.01066);aB=vec4(0.6,0.78,1.,26.64);aC=vec4(0.,0.53512,1.,0.53512);}}}}}}else{if(id<73){if(id<56){if(id<54){if(id<47){if(id==46){aA=vec4((-10.736),(-6.2361),20.409,0.01054);aB=vec4(1.,0.97,0.92,25.39);aC=vec4(0.,0.56335,2.,0.56335);}}else{if(id==47){aA=vec4((-11.401),0.64094,21.66,0.01573);aB=vec4(1.,0.84,0.62,77.33);aC=vec4(0.,0.30563,2.,0.30563);}}}else{if(id<55){if(id==54){aA=vec4((-9.6624),3.3748,19.067,0.01);aB=vec4(1.,0.84,0.62,20.01);aC=vec4(0.,0.39598,2.,0.39598);}}else{if(id==55){aA=vec4((-9.9521),(-7.3451),19.144,0.01002);aB=vec4(1.,0.97,0.92,20.18);aC=vec4(0.,0.35322,1.,0.35322);}}}}else{if(id<64){if(id<63){if(id==56){aA=vec4((-13.994),(-6.9922),27.31,0.01128);aB=vec4(1.,0.84,0.62,32.76);aC=vec4(0.,0.1881,2.,0.1881);}}else{if(id==63){aA=vec4((-8.5184),6.9436,17.62,0.01143);aB=vec4(1.,0.97,0.92,34.3);aC=vec4(0.,0.50975,2.,0.50975);}}}else{if(id<72){if(id==64){aA=vec4((-11.152),4.025,22.694,0.01075);aB=vec4(0.6,0.78,1.,27.53);aC=vec4(0.,0.007186,2.,0.007186);}}else{if(id==72){aA=vec4((-7.738),3.0954,16.736,0.01);aB=vec4(0.6,0.78,1.,20.03);aC=vec4(0.,0.10838,2.,0.10838);}}}}}else{if(id<82){if(id<75){if(id<74){if(id==73){aA=vec4((-12.733),6.1059,26.784,0.01004);aB=vec4(1.,0.97,0.92,20.4);aC=vec4(0.,0.37208,2.,0.37208);}}else{if(id==74){aA=vec4((-11.763),(-1.6626),25.323,0.01136);aB=vec4(0.6,0.78,1.,33.58);aC=vec4(0.,0.46886,2.,0.46886);}}}else{if(id<81){if(id==75){aA=vec4((-11.098),(-4.4648),23.349,0.01507);aB=vec4(1.,0.97,0.92,70.68);aC=vec4(0.,0.94359,1.,0.94359);}}else{if(id==81){aA=vec4((-8.8454),7.0568,19.875,0.01206);aB=vec4(1.,0.84,0.62,40.59);aC=vec4(0.,0.80307,1.,0.80307);}}}}else{if(id<84){if(id<83){if(id==82){aA=vec4((-9.6707),(-0.77556),21.132,0.01);aB=vec4(1.,0.84,0.62,20.);aC=vec4(0.,0.69457,2.,0.69457);}}else{if(id==83){aA=vec4((-7.7863),2.9546,17.553,0.01001);aB=vec4(0.6,0.78,1.,20.05);aC=vec4(0.,0.95755,1.,0.95755);}}}else{if(id<90){if(id==84){aA=vec4((-12.341),(-5.8178),27.544,0.01334);aB=vec4(1.,0.84,0.62,53.43);aC=vec4(0.,0.46456,1.,0.46456);}}else{if(id==90){aA=vec4((-7.2522),6.6672,17.035,0.01263);aB=vec4(0.6,0.78,1.,46.33);aC=vec4(0.,0.914,1.,0.914);}}}}}}}else{if(id<135){if(id<118){if(id<109){if(id<101){if(id<100){if(id==99){aA=vec4((-12.884),1.554,31.524,0.01036);aB=vec4(0.6,0.78,1.,23.56);aC=vec4(0.,0.41353,1.,0.41353);}}else{if(id==100){aA=vec4((-8.3286),(-7.0278),20.469,0.01607);aB=vec4(1.,0.97,0.92,80.67);aC=vec4(0.,0.35314,1.,0.35314);}}}else{if(id<108){if(id==101){aA=vec4((-13.315),3.6909,32.336,0.01009);aB=vec4(1.,0.84,0.62,20.91);aC=vec4(0.,0.46394,1.,0.46394);}}else{if(id==108){aA=vec4((-13.154),(-2.9222),34.402,0.01132);aB=vec4(1.,0.97,0.92,33.19);aC=vec4(0.,0.18778,2.,0.18778);}}}}else{if(id<111){if(id<110){if(id==109){aA=vec4((-12.75),(-5.4349),32.301,0.0126);aB=vec4(1.,0.84,0.62,45.96);aC=vec4(0.,0.8909,1.,0.8909);}}else{if(id==110){aA=vec4((-12.645),7.6279,32.891,0.01117);aB=vec4(0.6,0.78,1.,31.75);aC=vec4(0.,0.23585,2.,0.23585);}}}else{if(id<117){if(id==111){aA=vec4((-7.6666),(-5.5492),19.807,0.01045);aB=vec4(1.,0.97,0.92,24.51);aC=vec4(0.,0.22664,1.,0.22664);}}else{if(id==117){aA=vec4((-10.835),(-1.5898),29.932,0.01025);aB=vec4(1.,0.84,0.62,22.51);aC=vec4(0.,0.57089,2.,0.57089);}}}}}else{if(id<127){if(id<120){if(id<119){if(id==118){aA=vec4((-9.8035),(-3.3187),27.084,0.01946);aB=vec4(0.6,0.78,1.,114.6);aC=vec4(0.,0.78801,2.,0.78801);}}else{if(id==119){aA=vec4((-9.4566),6.4093,25.639,0.01436);aB=vec4(1.,0.97,0.92,63.64);aC=vec4(0.,0.47766,1.,0.47766);}}}else{if(id<126){if(id==120){aA=vec4((-13.298),(-2.2683),35.159,0.01);aB=vec4(1.,0.84,0.62,20.);aC=vec4(0.,0.32942,1.,0.32942);}}else{if(id==126){aA=vec4((-9.2703),5.8586,27.042,0.01075);aB=vec4(1.,0.97,0.92,27.48);aC=vec4(0.,0.43182,1.,0.43182);}}}}else{if(id<129){if(id<128){if(id==127){aA=vec4((-10.339),(-3.6091),29.101,0.01781);aB=vec4(1.,0.84,0.62,98.05);aC=vec4(0.,0.76492,1.,0.76492);}}else{if(id==128){aA=vec4((-8.4664),6.9473,23.7,0.01718);aB=vec4(1.,0.84,0.62,91.83);aC=vec4(0.,0.75873,1.,0.75873);}}}else{if(id<130){if(id==129){aA=vec4((-9.6861),(-7.1686),27.536,0.01859);aB=vec4(1.,0.84,0.62,105.9);aC=vec4(0.,0.004669,2.,0.004669);}}else{if(id==130){aA=vec4((-11.624),2.6552,33.491,0.01012);aB=vec4(1.,0.97,0.92,21.22);aC=vec4(0.,0.40086,1.,0.40086);}}}}}}else{if(id<153){if(id<139){if(id<137){if(id<136){if(id==135){aA=vec4((-11.696),(-2.1776),34.95,0.01104);aB=vec4(1.,0.97,0.92,30.41);aC=vec4(0.,0.1912,2.,0.1912);}}else{if(id==136){aA=vec4((-7.7877),0.9219,23.543,0.01187);aB=vec4(1.,0.97,0.92,38.66);aC=vec4(0.,0.8914,1.,0.8914);}}}else{if(id<138){if(id==137){aA=vec4((-8.2586),(-5.0569),24.706,0.01785);aB=vec4(1.,0.84,0.62,98.53);aC=vec4(0.,0.77238,1.,0.77238);}}else{if(id==138){aA=vec4((-10.376),0.63815,31.65,0.01236);aB=vec4(1.,0.97,0.92,43.57);aC=vec4(0.,0.14912,1.,0.14912);}}}}else{if(id<145){if(id<144){if(id==139){aA=vec4((-8.3685),(-6.6531),24.837,0.01013);aB=vec4(1.,0.84,0.62,21.31);aC=vec4(0.,0.013521,2.,0.013521);}}else{if(id==144){aA=vec4((-6.7437),(-3.2506),21.304,0.01037);aB=vec4(0.6,0.78,1.,23.67);aC=vec4(0.,0.99588,1.,0.99588);}}}else{if(id<146){if(id==145){aA=vec4((-10.346),6.8635,32.932,0.01682);aB=vec4(0.6,0.78,1.,88.23);aC=vec4(0.,0.59635,1.,0.59635);}}else{if(id==146){aA=vec4((-10.834),(-0.04965),34.145,0.01013);aB=vec4(0.6,0.78,1.,21.27);aC=vec4(0.,0.61729,2.,0.61729);}}}}}else{if(id<157){if(id<155){if(id<154){if(id==153){aA=vec4((-6.1119),4.8609,21.622,0.01919);aB=vec4(0.6,0.78,1.,111.9);aC=vec4(0.,0.77983,2.,0.77983);}}else{if(id==154){aA=vec4((-10.273),(-5.0178),34.763,0.01196);aB=vec4(1.,0.84,0.62,39.55);aC=vec4(0.,0.84176,2.,0.84176);}}}else{if(id<156){if(id==155){aA=vec4((-5.1155),(-2.1947),17.496,0.01369);aB=vec4(1.,0.97,0.92,56.93);aC=vec4(0.,0.21472,2.,0.21472);}}else{if(id==156){aA=vec4((-9.0541),6.0303,31.146,0.01201);aB=vec4(0.6,0.78,1.,40.06);aC=vec4(0.,0.012041,2.,0.012041);}}}}else{if(id<162){if(id<158){if(id==157){aA=vec4((-8.8554),6.7676,29.868,0.01031);aB=vec4(1.,0.97,0.92,23.07);aC=vec4(0.,0.3902,1.,0.3902);}}else{if(id==158){aA=vec4((-5.6411),(-4.8175),19.488,0.01015);aB=vec4(0.6,0.78,1.,21.46);aC=vec4(0.,0.34112,1.,0.34112);}}}else{if(id<163){if(id==162){aA=vec4((-6.3978),1.7131,22.987,0.01177);aB=vec4(1.,0.84,0.62,37.73);aC=vec4(0.,0.39263,2.,0.39263);}}else{if(id==163){aA=vec4((-5.9272),(-3.6063),21.152,0.01262);aB=vec4(1.,0.84,0.62,46.16);aC=vec4(0.,0.88399,2.,0.88399);}}}}}}}}else{if(id<244){if(id<194){if(id<181){if(id<172){if(id<166){if(id<165){if(id==164){aA=vec4((-7.2893),(-5.1095),26.885,0.01855);aB=vec4(1.,0.84,0.62,105.5);aC=vec4(0.,0.14982,1.,0.14982);}}else{if(id==165){aA=vec4((-9.3051),(-3.7511),35.011,0.01594);aB=vec4(1.,0.97,0.92,79.36);aC=vec4(0.,0.45681,1.,0.45681);}}}else{if(id<171){if(id==166){aA=vec4((-5.8166),(-4.0872),20.915,0.01327);aB=vec4(0.6,0.78,1.,52.67);aC=vec4(0.,0.40917,1.,0.40917);}}else{if(id==171){aA=vec4((-8.6771),6.6744,34.558,0.01014);aB=vec4(1.,0.84,0.62,21.39);aC=vec4(0.,0.14983,1.,0.14983);}}}}else{if(id<174){if(id<173){if(id==172){aA=vec4((-6.0427),2.0495,24.045,0.01008);aB=vec4(0.6,0.78,1.,20.77);aC=vec4(0.,0.89944,2.,0.89944);}}else{if(id==173){aA=vec4((-6.6275),3.8945,26.678,0.01021);aB=vec4(1.,0.84,0.62,22.13);aC=vec4(0.,0.8128,1.,0.8128);}}}else{if(id<180){if(id==174){aA=vec4((-5.7887),(-1.0706),24.006,0.01538);aB=vec4(0.6,0.78,1.,73.79);aC=vec4(0.,0.84477,1.,0.84477);}}else{if(id==180){aA=vec4((-6.9357),6.7858,30.731,0.01235);aB=vec4(1.,0.97,0.92,43.55);aC=vec4(0.,0.081894,1.,0.081894);}}}}}else{if(id<190){if(id<183){if(id<182){if(id==181){aA=vec4((-7.6964),(-5.7757),33.673,0.01067);aB=vec4(1.,0.97,0.92,26.73);aC=vec4(0.,0.69093,2.,0.69093);}}else{if(id==182){aA=vec4((-6.2645),5.0064,26.477,0.01116);aB=vec4(1.,0.97,0.92,31.62);aC=vec4(0.,0.37179,2.,0.37179);}}}else{if(id<189){if(id==183){aA=vec4((-6.9264),7.0049,30.653,0.01867);aB=vec4(0.6,0.78,1.,106.7);aC=vec4(0.,0.91374,2.,0.91374);}}else{if(id==189){aA=vec4((-3.352),(-7.348),16.354,0.01008);aB=vec4(0.6,0.78,1.,20.79);aC=vec4(0.,0.14959,1.,0.14959);}}}}else{if(id<192){if(id<191){if(id==190){aA=vec4((-4.9575),7.7063,22.654,0.0101);aB=vec4(0.6,0.78,1.,21.01);aC=vec4(0.,0.31786,1.,0.31786);}}else{if(id==191){aA=vec4((-5.8648),1.046,29.165,0.01052);aB=vec4(0.6,0.78,1.,25.21);aC=vec4(0.,0.26087,2.,0.26087);}}}else{if(id<193){if(id==192){aA=vec4((-7.2036),4.3691,34.029,0.01);aB=vec4(1.,0.97,0.92,20.05);aC=vec4(0.,0.6166,1.,0.6166);}}else{if(id==193){aA=vec4((-6.6309),5.8806,32.605,0.01);aB=vec4(0.6,0.78,1.,20.);aC=vec4(0.,0.33081,1.,0.33081);}}}}}}else{if(id<211){if(id<207){if(id<198){if(id<195){if(id==194){aA=vec4((-7.4257),3.3017,35.681,0.01347);aB=vec4(0.6,0.78,1.,54.67);aC=vec4(0.,0.89077,1.,0.89077);}}else{if(id==195){aA=vec4((-6.6359),1.7051,32.676,0.01004);aB=vec4(1.,0.97,0.92,20.43);aC=vec4(0.,0.42437,2.,0.42437);}}}else{if(id<199){if(id==198){aA=vec4((-6.5823),(-0.52941),34.683,0.01001);aB=vec4(0.6,0.78,1.,20.09);aC=vec4(0.,0.35995,1.,0.35995);}}else{if(id==199){aA=vec4((-5.5124),(-4.6086),29.078,0.01);aB=vec4(1.,0.97,0.92,20.);aC=vec4(0.,0.40898,2.,0.40898);}}}}else{if(id<209){if(id<208){if(id==207){aA=vec4((-5.0565),2.578,28.487,0.01526);aB=vec4(1.,0.84,0.62,72.61);aC=vec4(0.,0.83556,1.,0.83556);}}else{if(id==208){aA=vec4((-4.5975),(-4.7096),26.071,0.01614);aB=vec4(1.,0.97,0.92,81.36);aC=vec4(0.,0.63256,2.,0.63256);}}}else{if(id<210){if(id==209){aA=vec4((-4.9664),3.2679,28.821,0.01661);aB=vec4(1.,0.97,0.92,86.09);aC=vec4(0.,0.44152,1.,0.44152);}}else{if(id==210){aA=vec4((-4.3846),4.2751,24.858,0.011);aB=vec4(0.6,0.78,1.,29.99);aC=vec4(0.,0.51959,2.,0.51959);}}}}}else{if(id<226){if(id<217){if(id<216){if(id==211){aA=vec4((-5.5328),(-0.33415),33.747,0.01476);aB=vec4(1.,0.84,0.62,67.58);aC=vec4(0.,0.026279,2.,0.026279);}}else{if(id==216){aA=vec4((-5.2211),(-6.5125),35.168,0.01681);aB=vec4(1.,0.97,0.92,88.06);aC=vec4(0.,0.41474,1.,0.41474);}}}else{if(id<225){if(id==217){aA=vec4((-3.0684),2.173,21.027,0.01045);aB=vec4(0.6,0.78,1.,24.51);aC=vec4(0.,0.11255,1.,0.11255);}}else{if(id==225){aA=vec4((-4.0294),7.4601,29.912,0.01023);aB=vec4(1.,0.84,0.62,22.33);aC=vec4(0.,0.53873,2.,0.53873);}}}}else{if(id<235){if(id<234){if(id==226){aA=vec4((-3.4356),(-0.28592),25.767,0.01145);aB=vec4(1.,0.84,0.62,34.55);aC=vec4(0.,0.34157,2.,0.34157);}}else{if(id==234){aA=vec4((-2.6617),0.49572,22.271,0.01047);aB=vec4(1.,0.97,0.92,24.66);aC=vec4(0.,0.2935,1.,0.2935);}}}else{if(id<243){if(id==235){aA=vec4((-3.37),(-5.5765),32.031,0.01017);aB=vec4(1.,0.97,0.92,21.74);aC=vec4(0.,0.91906,1.,0.91906);}}else{if(id==243){aA=vec4((-3.1224),0.96787,35.616,0.01141);aB=vec4(1.,0.97,0.92,34.13);aC=vec4(0.,0.98244,2.,0.98244);}}}}}}}else{if(id<267){if(id<254){if(id<248){if(id<246){if(id<245){if(id==244){aA=vec4((-3.4337),1.2642,34.421,0.01);aB=vec4(1.,0.97,0.92,20.03);aC=vec4(0.,0.81382,2.,0.81382);}}else{if(id==245){aA=vec4((-2.4854),(-2.2275),25.892,0.01528);aB=vec4(1.,0.84,0.62,72.81);aC=vec4(0.,0.77443,2.,0.77443);}}}else{if(id<247){if(id==246){aA=vec4((-2.4809),2.2764,30.534,0.01095);aB=vec4(1.,0.97,0.92,29.52);aC=vec4(0.,0.17057,1.,0.17057);}}else{if(id==247){aA=vec4((-3.146),(-5.3062),34.513,0.01003);aB=vec4(1.,0.97,0.92,20.27);aC=vec4(0.,0.73673,1.,0.73673);}}}}else{if(id<252){if(id<249){if(id==248){aA=vec4((-3.1913),1.9213,34.961,0.01087);aB=vec4(1.,0.97,0.92,28.74);aC=vec4(0.,0.32503,2.,0.32503);}}else{if(id==249){aA=vec4((-1.6583),0.01621,17.331,0.01001);aB=vec4(0.6,0.78,1.,20.12);aC=vec4(0.,0.77529,1.,0.77529);}}}else{if(id<253){if(id==252){aA=vec4((-2.3539),0.8062,35.131,0.01007);aB=vec4(1.,0.97,0.92,20.68);aC=vec4(0.,0.79767,1.,0.79767);}}else{if(id==253){aA=vec4((-2.1569),0.67113,33.669,0.01);aB=vec4(0.6,0.78,1.,20.);aC=vec4(0.,0.16887,1.,0.16887);}}}}}else{if(id<263){if(id<261){if(id<255){if(id==254){aA=vec4((-1.6992),(-4.584),25.703,0.01184);aB=vec4(1.,0.84,0.62,38.36);aC=vec4(0.,0.74061,2.,0.74061);}}else{if(id==255){aA=vec4((-2.4112),(-7.6691),35.767,0.01089);aB=vec4(1.,0.84,0.62,28.86);aC=vec4(0.,0.70729,1.,0.70729);}}}else{if(id<262){if(id==261){aA=vec4((-0.81937),1.3823,20.432,0.01529);aB=vec4(1.,0.84,0.62,72.91);aC=vec4(0.,0.000746,2.,0.000746);}}else{if(id==262){aA=vec4((-0.78638),2.3282,18.912,0.01001);aB=vec4(1.,0.84,0.62,20.14);aC=vec4(0.,0.55534,1.,0.55534);}}}}else{if(id<265){if(id<264){if(id==263){aA=vec4((-1.6581),(-0.63532),30.709,0.01113);aB=vec4(1.,0.97,0.92,31.25);aC=vec4(0.,0.35484,2.,0.35484);}}else{if(id==264){aA=vec4((-1.5524),(-5.1522),35.891,0.01023);aB=vec4(1.,0.84,0.62,22.28);aC=vec4(0.,0.36032,1.,0.36032);}}}else{if(id<266){if(id==265){aA=vec4((-1.5869),1.7941,34.909,0.01082);aB=vec4(0.6,0.78,1.,28.22);aC=vec4(0.,0.87611,2.,0.87611);}}else{if(id==266){aA=vec4((-0.98924),(-5.5793),18.67,0.01005);aB=vec4(0.6,0.78,1.,20.51);aC=vec4(0.,0.10048,2.,0.10048);}}}}}}else{if(id<275){if(id<271){if(id<269){if(id<268){if(id==267){aA=vec4((-1.3631),0.20444,30.52,0.01013);aB=vec4(1.,0.84,0.62,21.28);aC=vec4(0.,0.70758,2.,0.70758);}}else{if(id==268){aA=vec4((-1.1605),(-6.3343),21.388,0.01137);aB=vec4(0.6,0.78,1.,33.66);aC=vec4(0.,0.4606,1.,0.4606);}}}else{if(id<270){if(id==269){aA=vec4((-0.88117),7.2718,17.099,0.01);aB=vec4(1.,0.84,0.62,20.01);aC=vec4(0.,0.97853,2.,0.97853);}}else{if(id==270){aA=vec4((-0.424),(-1.7992),21.847,0.01783);aB=vec4(0.6,0.78,1.,98.28);aC=vec4(0.,0.66859,2.,0.66859);}}}}else{if(id<273){if(id<272){if(id==271){aA=vec4((-0.61902),(-7.8351),28.801,0.01069);aB=vec4(1.,0.84,0.62,26.94);aC=vec4(0.,0.26652,2.,0.26652);}}else{if(id==272){aA=vec4((-1.1154),4.6804,32.566,0.0105);aB=vec4(1.,0.97,0.92,25.);aC=vec4(0.,0.26615,1.,0.26615);}}}else{if(id<274){if(id==273){aA=vec4((-0.78752),(-6.6638),34.522,0.01087);aB=vec4(1.,0.84,0.62,28.71);aC=vec4(0.,0.40668,2.,0.40668);}}else{if(id==274){aA=vec4((-0.84587),(-3.412),29.608,0.01438);aB=vec4(1.,0.97,0.92,63.76);aC=vec4(0.,0.43234,1.,0.43234);}}}}}else{if(id<288){if(id<280){if(id<279){if(id==275){aA=vec4((-0.67448),(-5.0775),30.315,0.01566);aB=vec4(0.6,0.78,1.,76.62);aC=vec4(0.,0.96651,1.,0.96651);}}else{if(id==279){aA=vec4((-0.21154),(-1.1272),27.899,0.01673);aB=vec4(1.,0.84,0.62,87.31);aC=vec4(0.,0.31232,1.,0.31232);}}}else{if(id<281){if(id==280){aA=vec4((-0.21091),(-7.3029),22.334,0.01001);aB=vec4(1.,0.97,0.92,20.07);aC=vec4(0.,0.13321,1.,0.13321);}}else{if(id==281){aA=vec4((-0.28793),(-5.7625),30.437,0.01484);aB=vec4(1.,0.97,0.92,68.43);aC=vec4(0.,0.98779,1.,0.98779);}}}}else{if(id<290){if(id<289){if(id==288){aA=vec4(0.48558,(-4.3702),27.396,0.01376);aB=vec4(1.,0.97,0.92,57.58);aC=vec4(0.,0.26361,1.,0.26361);}}else{if(id==289){aA=vec4(0.39964,(-6.9124),28.54,0.0101);aB=vec4(1.,0.84,0.62,21.01);aC=vec4(0.,0.091654,1.,0.091654);}}}else{if(id<291){if(id==290){aA=vec4(0.06481,6.1783,26.222,0.01946);aB=vec4(1.,0.97,0.92,114.6);aC=vec4(0.,0.6646,1.,0.6646);}}else{if(id==291){aA=vec4(0.14402,3.0492,35.527,0.01029);aB=vec4(1.,0.97,0.92,22.86);aC=vec4(0.,0.55967,2.,0.55967);}}}}}}}}}else{if(id<406){if(id<351){if(id<317){if(id<307){if(id<300){if(id<298){if(id<297){if(id==292){aA=vec4(0.21135,(-0.86173),17.199,0.01079);aB=vec4(1.,0.97,0.92,27.95);aC=vec4(0.,0.094707,2.,0.094707);}}else{if(id==297){aA=vec4(1.0551,0.73204,28.195,0.01138);aB=vec4(1.,0.84,0.62,33.82);aC=vec4(0.,0.65753,2.,0.65753);}}}else{if(id<299){if(id==298){aA=vec4(0.75529,3.439,32.856,0.01433);aB=vec4(0.6,0.78,1.,63.33);aC=vec4(0.,0.80513,2.,0.80513);}}else{if(id==299){aA=vec4(0.39089,0.60649,16.867,0.01007);aB=vec4(1.,0.97,0.92,20.7);aC=vec4(0.,0.36664,1.,0.36664);}}}}else{if(id<302){if(id<301){if(id==300){aA=vec4(0.75954,(-2.9603),28.137,0.0102);aB=vec4(1.,0.97,0.92,22.04);aC=vec4(0.,0.30356,2.,0.30356);}}else{if(id==301){aA=vec4(1.027,1.7031,34.513,0.01179);aB=vec4(0.6,0.78,1.,37.94);aC=vec4(0.,0.15868,1.,0.15868);}}}else{if(id<306){if(id==302){aA=vec4(1.1312,(-2.5626),29.353,0.01018);aB=vec4(1.,0.84,0.62,21.8);aC=vec4(0.,0.6679,1.,0.6679);}}else{if(id==306){aA=vec4(1.797,(-7.4582),35.782,0.01829);aB=vec4(0.6,0.78,1.,102.9);aC=vec4(0.,0.77942,2.,0.77942);}}}}}else{if(id<311){if(id<309){if(id<308){if(id==307){aA=vec4(1.1804,1.3236,21.827,0.01085);aB=vec4(0.6,0.78,1.,28.47);aC=vec4(0.,0.40197,2.,0.40197);}}else{if(id==308){aA=vec4(1.7495,4.9256,34.255,0.01007);aB=vec4(0.6,0.78,1.,20.66);aC=vec4(0.,0.058513,1.,0.058513);}}}else{if(id<310){if(id==309){aA=vec4(1.3674,(-2.733),23.305,0.01001);aB=vec4(1.,0.84,0.62,20.06);aC=vec4(0.,0.98624,1.,0.98624);}}else{if(id==310){aA=vec4(1.9561,(-1.1667),34.247,0.01232);aB=vec4(1.,0.84,0.62,43.16);aC=vec4(0.,0.31427,1.,0.31427);}}}}else{if(id<315){if(id<312){if(id==311){aA=vec4(1.6665,(-0.94258),28.778,0.01016);aB=vec4(1.,0.97,0.92,21.65);aC=vec4(0.,0.3186,1.,0.3186);}}else{if(id==312){aA=vec4(1.0598,5.9171,18.441,0.01002);aB=vec4(1.,0.84,0.62,20.23);aC=vec4(0.,0.16727,2.,0.16727);}}}else{if(id<316){if(id==315){aA=vec4(1.4159,0.05166,19.451,0.01422);aB=vec4(1.,0.97,0.92,62.19);aC=vec4(0.,0.22694,1.,0.22694);}}else{if(id==316){aA=vec4(1.8771,(-5.3601),26.859,0.01003);aB=vec4(0.6,0.78,1.,20.27);aC=vec4(0.,0.55886,1.,0.55886);}}}}}}else{if(id<337){if(id<333){if(id<325){if(id<324){if(id==317){aA=vec4(2.2209,(-5.4169),31.563,0.01236);aB=vec4(0.6,0.78,1.,43.63);aC=vec4(0.,0.89181,1.,0.89181);}}else{if(id==324){aA=vec4(2.337,(-2.8928),27.791,0.01014);aB=vec4(1.,0.97,0.92,21.36);aC=vec4(0.,0.83165,1.,0.83165);}}}else{if(id<326){if(id==325){aA=vec4(1.7959,7.6898,22.124,0.01472);aB=vec4(1.,0.84,0.62,67.2);aC=vec4(0.,0.64067,2.,0.64067);}}else{if(id==326){aA=vec4(1.514,6.6656,18.155,0.01714);aB=vec4(0.6,0.78,1.,91.37);aC=vec4(0.,0.482,1.,0.482);}}}}else{if(id<335){if(id<334){if(id==333){aA=vec4(3.6433,(-4.8891),30.65,0.01267);aB=vec4(0.6,0.78,1.,46.71);aC=vec4(0.,0.48051,1.,0.48051);}}else{if(id==334){aA=vec4(2.8738,5.3345,26.542,0.01033);aB=vec4(1.,0.97,0.92,23.28);aC=vec4(0.,0.39038,2.,0.39038);}}}else{if(id<336){if(id==335){aA=vec4(2.853,4.8459,26.217,0.01092);aB=vec4(0.6,0.78,1.,29.24);aC=vec4(0.,0.51978,1.,0.51978);}}else{if(id==336){aA=vec4(2.4559,(-6.9847),20.83,0.01002);aB=vec4(1.,0.97,0.92,20.21);aC=vec4(0.,0.14303,1.,0.14303);}}}}}else{if(id<344){if(id<342){if(id<338){if(id==337){aA=vec4(3.311,6.8354,31.987,0.01);aB=vec4(0.6,0.78,1.,20.);aC=vec4(0.,0.43439,2.,0.43439);}}else{if(id==338){aA=vec4(3.3107,6.5849,31.554,0.01098);aB=vec4(1.,0.84,0.62,29.82);aC=vec4(0.,0.91568,2.,0.91568);}}}else{if(id<343){if(id==342){aA=vec4(4.4464,(-4.5902),33.199,0.01304);aB=vec4(1.,0.97,0.92,50.37);aC=vec4(0.,0.4594,1.,0.4594);}}else{if(id==343){aA=vec4(4.1111,(-2.8169),33.156,0.01142);aB=vec4(0.6,0.78,1.,34.19);aC=vec4(0.,0.84488,2.,0.84488);}}}}else{if(id<346){if(id<345){if(id==344){aA=vec4(3.3384,3.2045,26.226,0.01962);aB=vec4(0.6,0.78,1.,116.2);aC=vec4(0.,0.18833,2.,0.18833);}}else{if(id==345){aA=vec4(4.2366,1.3095,30.887,0.01196);aB=vec4(0.6,0.78,1.,39.58);aC=vec4(0.,0.70218,2.,0.70218);}}}else{if(id<347){if(id==346){aA=vec4(3.6936,1.6663,30.359,0.01296);aB=vec4(1.,0.97,0.92,49.56);aC=vec4(0.,0.52671,1.,0.52671);}}else{if(id==347){aA=vec4(2.6738,0.23999,19.41,0.01115);aB=vec4(1.,0.97,0.92,31.53);aC=vec4(0.,0.45749,1.,0.45749);}}}}}}}else{if(id<387){if(id<364){if(id<360){if(id<353){if(id<352){if(id==351){aA=vec4(3.1826,(-3.4376),20.93,0.01182);aB=vec4(0.6,0.78,1.,38.23);aC=vec4(0.,0.37429,2.,0.37429);}}else{if(id==352){aA=vec4(5.572,6.9628,35.793,0.01029);aB=vec4(1.,0.84,0.62,22.88);aC=vec4(0.,0.24355,2.,0.24355);}}}else{if(id<354){if(id==353){aA=vec4(3.4403,(-7.1438),21.381,0.01005);aB=vec4(0.6,0.78,1.,20.49);aC=vec4(0.,0.55277,1.,0.55277);}}else{if(id==354){aA=vec4(5.5159,(-2.4881),35.169,0.01014);aB=vec4(0.6,0.78,1.,21.38);aC=vec4(0.,0.066637,2.,0.066637);}}}}else{if(id<362){if(id<361){if(id==360){aA=vec4(5.4919,0.29769,30.662,0.011);aB=vec4(1.,0.84,0.62,29.98);aC=vec4(0.,0.79037,1.,0.79037);}}else{if(id==361){aA=vec4(5.6616,(-7.7176),34.082,0.01536);aB=vec4(1.,0.84,0.62,73.63);aC=vec4(0.,0.60486,2.,0.60486);}}}else{if(id<363){if(id==362){aA=vec4(2.9104,(-3.0882),17.576,0.01068);aB=vec4(1.,0.84,0.62,26.76);aC=vec4(0.,0.43619,2.,0.43619);}}else{if(id==363){aA=vec4(3.4093,(-2.1451),19.539,0.01019);aB=vec4(1.,0.84,0.62,21.91);aC=vec4(0.,0.21402,2.,0.21402);}}}}}else{if(id<372){if(id<370){if(id<369){if(id==364){aA=vec4(4.7373,(-2.5814),29.356,0.01541);aB=vec4(1.,0.84,0.62,74.08);aC=vec4(0.,0.80514,2.,0.80514);}}else{if(id==369){aA=vec4(6.632,1.4239,33.431,0.01);aB=vec4(1.,0.97,0.92,20.);aC=vec4(0.,0.89046,2.,0.89046);}}}else{if(id<371){if(id==370){aA=vec4(6.5327,7.2073,34.561,0.01085);aB=vec4(1.,0.84,0.62,28.55);aC=vec4(0.,0.091193,1.,0.091193);}}else{if(id==371){aA=vec4(5.3574,(-0.40942),27.081,0.01098);aB=vec4(0.6,0.78,1.,29.78);aC=vec4(0.,0.15338,2.,0.15338);}}}}else{if(id<379){if(id<378){if(id==372){aA=vec4(4.6296,3.5172,23.202,0.01664);aB=vec4(1.,0.97,0.92,86.35);aC=vec4(0.,0.21218,2.,0.21218);}}else{if(id==378){aA=vec4(3.6561,0.96332,16.668,0.01007);aB=vec4(1.,0.84,0.62,20.72);aC=vec4(0.,0.66015,1.,0.66015);}}}else{if(id<380){if(id==379){aA=vec4(5.6311,(-1.6802),26.537,0.01141);aB=vec4(1.,0.97,0.92,34.13);aC=vec4(0.,0.67831,1.,0.67831);}}else{if(id==380){aA=vec4(5.01,(-5.7085),23.512,0.01453);aB=vec4(1.,0.97,0.92,65.28);aC=vec4(0.,0.69295,2.,0.69295);}}}}}}else{if(id<396){if(id<391){if(id<389){if(id<388){if(id==387){aA=vec4(3.9778,6.8266,17.188,0.01002);aB=vec4(0.6,0.78,1.,20.25);aC=vec4(0.,0.97018,1.,0.97018);}}else{if(id==388){aA=vec4(7.5404,7.4456,32.254,0.01351);aB=vec4(0.6,0.78,1.,55.08);aC=vec4(0.,0.088769,2.,0.088769);}}}else{if(id<390){if(id==389){aA=vec4(4.8367,1.2647,21.214,0.01741);aB=vec4(0.6,0.78,1.,94.12);aC=vec4(0.,0.95575,2.,0.95575);}}else{if(id==390){aA=vec4(6.6742,(-2.4982),29.86,0.0101);aB=vec4(0.6,0.78,1.,21.01);aC=vec4(0.,0.58341,1.,0.58341);}}}}else{if(id<393){if(id<392){if(id==391){aA=vec4(7.2476,5.5571,30.315,0.01129);aB=vec4(0.6,0.78,1.,32.9);aC=vec4(0.,0.80549,2.,0.80549);}}else{if(id==392){aA=vec4(4.7869,0.35156,20.298,0.01324);aB=vec4(1.,0.84,0.62,52.36);aC=vec4(0.,0.16926,2.,0.16926);}}}else{if(id<394){if(id==393){aA=vec4(7.8419,(-2.1938),33.028,0.01581);aB=vec4(0.6,0.78,1.,78.11);aC=vec4(0.,0.72566,1.,0.72566);}}else{if(id==394){aA=vec4(6.09,(-3.3971),26.416,0.01911);aB=vec4(0.6,0.78,1.,111.1);aC=vec4(0.,0.65279,1.,0.65279);}}}}}else{if(id<400){if(id<398){if(id<397){if(id==396){aA=vec4(8.1633,5.6356,31.805,0.01);aB=vec4(1.,0.97,0.92,20.);aC=vec4(0.,0.757,1.,0.757);}}else{if(id==397){aA=vec4(6.6799,3.707,26.218,0.01782);aB=vec4(1.,0.97,0.92,98.16);aC=vec4(0.,0.68889,1.,0.68889);}}}else{if(id<399){if(id==398){aA=vec4(8.4224,(-2.039),33.951,0.01);aB=vec4(1.,0.84,0.62,20.);aC=vec4(0.,0.49481,1.,0.49481);}}else{if(id==399){aA=vec4(6.5382,1.7408,26.992,0.01017);aB=vec4(1.,0.84,0.62,21.75);aC=vec4(0.,0.62415,1.,0.62415);}}}}else{if(id<402){if(id<401){if(id==400){aA=vec4(5.3616,(-4.7037),21.997,0.01636);aB=vec4(1.,0.97,0.92,83.61);aC=vec4(0.,0.86645,2.,0.86645);}}else{if(id==401){aA=vec4(7.0582,5.7838,28.137,0.01293);aB=vec4(1.,0.97,0.92,49.34);aC=vec4(0.,0.57653,2.,0.57653);}}}else{if(id<405){if(id==402){aA=vec4(7.4089,(-6.3004),29.483,0.01669);aB=vec4(1.,0.97,0.92,86.87);aC=vec4(0.,0.55342,1.,0.55342);}}else{if(id==405){aA=vec4(8.8378,(-1.8385),33.609,0.01004);aB=vec4(1.,0.97,0.92,20.45);aC=vec4(0.,0.84442,2.,0.84442);}}}}}}}}else{if(id<459){if(id<434){if(id<419){if(id<415){if(id<408){if(id<407){if(id==406){aA=vec4(6.6852,(-1.5689),24.924,0.01006);aB=vec4(1.,0.97,0.92,20.56);aC=vec4(0.,0.79784,2.,0.79784);}}else{if(id==407){aA=vec4(9.366,2.6059,33.726,0.01009);aB=vec4(1.,0.84,0.62,20.87);aC=vec4(0.,0.69826,1.,0.69826);}}}else{if(id<414){if(id==408){aA=vec4(7.4469,(-6.1251),28.137,0.01184);aB=vec4(1.,0.97,0.92,38.36);aC=vec4(0.,0.041802,1.,0.041802);}}else{if(id==414){aA=vec4(9.1835,(-6.6626),30.57,0.0101);aB=vec4(1.,0.97,0.92,21.);aC=vec4(0.,0.12463,2.,0.12463);}}}}else{if(id<417){if(id<416){if(id==415){aA=vec4(7.0356,(-7.4906),23.898,0.01009);aB=vec4(1.,0.84,0.62,20.89);aC=vec4(0.,0.14324,2.,0.14324);}}else{if(id==416){aA=vec4(7.0049,(-2.9993),23.702,0.01);aB=vec4(1.,0.97,0.92,20.);aC=vec4(0.,0.5152,1.,0.5152);}}}else{if(id<418){if(id==417){aA=vec4(7.159,0.05171,24.808,0.01069);aB=vec4(1.,0.97,0.92,26.9);aC=vec4(0.,0.7923,2.,0.7923);}}else{if(id==418){aA=vec4(7.4993,(-5.6704),24.874,0.01955);aB=vec4(1.,0.84,0.62,115.5);aC=vec4(0.,0.93673,2.,0.93673);}}}}}else{if(id<425){if(id<423){if(id<420){if(id==419){aA=vec4(9.0826,4.3605,30.384,0.01);aB=vec4(0.6,0.78,1.,20.);aC=vec4(0.,0.23157,1.,0.23157);}}else{if(id==420){aA=vec4(10.41,(-0.65648),35.19,0.01019);aB=vec4(0.6,0.78,1.,21.91);aC=vec4(0.,0.060057,1.,0.060057);}}}else{if(id<424){if(id==423){aA=vec4(6.294,(-7.0578),19.565,0.01038);aB=vec4(1.,0.84,0.62,23.84);aC=vec4(0.,0.70858,2.,0.70858);}}else{if(id==424){aA=vec4(8.5228,(-0.42334),27.22,0.01027);aB=vec4(1.,0.84,0.62,22.68);aC=vec4(0.,0.83668,2.,0.83668);}}}}else{if(id<432){if(id<426){if(id==425){aA=vec4(8.8218,5.6588,28.867,0.01225);aB=vec4(0.6,0.78,1.,42.49);aC=vec4(0.,0.97644,2.,0.97644);}}else{if(id==426){aA=vec4(6.7081,(-7.3802),21.18,0.01351);aB=vec4(1.,0.97,0.92,55.08);aC=vec4(0.,0.33986,2.,0.33986);}}}else{if(id<433){if(id==432){aA=vec4(10.262,1.9603,31.671,0.01127);aB=vec4(1.,0.97,0.92,32.73);aC=vec4(0.,0.3793,2.,0.3793);}}else{if(id==433){aA=vec4(10.277,6.9612,31.093,0.01252);aB=vec4(1.,0.84,0.62,45.19);aC=vec4(0.,0.22415,1.,0.22415);}}}}}}else{if(id<445){if(id<441){if(id<436){if(id<435){if(id==434){aA=vec4(8.8575,5.9298,26.692,0.01);aB=vec4(1.,0.97,0.92,20.);aC=vec4(0.,0.28924,2.,0.28924);}}else{if(id==435){aA=vec4(7.222,7.5761,21.297,0.01637);aB=vec4(1.,0.97,0.92,83.65);aC=vec4(0.,0.64845,2.,0.64845);}}}else{if(id<437){if(id==436){aA=vec4(6.5999,(-6.2295),19.618,0.0101);aB=vec4(0.6,0.78,1.,21.02);aC=vec4(0.,0.84125,1.,0.84125);}}else{if(id==437){aA=vec4(8.7945,(-6.703),25.99,0.01139);aB=vec4(1.,0.97,0.92,33.86);aC=vec4(0.,0.36983,2.,0.36983);}}}}else{if(id<443){if(id<442){if(id==441){aA=vec4(10.534,(-4.9308),30.245,0.01001);aB=vec4(0.6,0.78,1.,20.12);aC=vec4(0.,0.076931,1.,0.076931);}}else{if(id==442){aA=vec4(12.058,(-6.061),35.065,0.01004);aB=vec4(1.,0.84,0.62,20.43);aC=vec4(0.,0.42298,2.,0.42298);}}}else{if(id<444){if(id==443){aA=vec4(9.2247,(-6.4194),26.095,0.01034);aB=vec4(0.6,0.78,1.,23.42);aC=vec4(0.,0.79183,1.,0.79183);}}else{if(id==444){aA=vec4(12.406,6.417,34.36,0.01391);aB=vec4(1.,0.97,0.92,59.13);aC=vec4(0.,0.2359,1.,0.2359);}}}}}else{if(id<450){if(id<447){if(id<446){if(id==445){aA=vec4(7.9344,0.14146,22.49,0.01059);aB=vec4(1.,0.84,0.62,25.92);aC=vec4(0.,0.19001,2.,0.19001);}}else{if(id==446){aA=vec4(11.943,3.3681,33.486,0.01144);aB=vec4(0.6,0.78,1.,34.37);aC=vec4(0.,0.068675,2.,0.068675);}}}else{if(id<448){if(id==447){aA=vec4(6.1275,6.9748,17.07,0.0114);aB=vec4(1.,0.84,0.62,33.99);aC=vec4(0.,0.22661,2.,0.22661);}}else{if(id==448){aA=vec4(6.5699,(-6.2673),18.528,0.01025);aB=vec4(1.,0.97,0.92,22.46);aC=vec4(0.,0.83639,2.,0.83639);}}}}else{if(id<452){if(id<451){if(id==450){aA=vec4(12.709,(-0.15128),34.252,0.01048);aB=vec4(1.,0.84,0.62,24.78);aC=vec4(0.,0.28307,2.,0.28307);}}else{if(id==451){aA=vec4(13.355,4.9245,34.922,0.01516);aB=vec4(1.,0.97,0.92,71.63);aC=vec4(0.,0.094526,1.,0.094526);}}}else{if(id<453){if(id==452){aA=vec4(8.3443,0.72246,22.838,0.0102);aB=vec4(1.,0.84,0.62,22.04);aC=vec4(0.,0.4667,2.,0.4667);}}else{if(id==453){aA=vec4(10.075,(-1.8699),27.611,0.01003);aB=vec4(0.6,0.78,1.,20.28);aC=vec4(0.,0.3659,2.,0.3659);}}}}}}}else{if(id<522){if(id<472){if(id<468){if(id<461){if(id<460){if(id==459){aA=vec4(12.01,(-5.8727),31.238,0.01858);aB=vec4(0.6,0.78,1.,105.8);aC=vec4(0.,0.001532,1.,0.001532);}}else{if(id==460){aA=vec4(9.811,(-5.1128),25.426,0.01104);aB=vec4(0.6,0.78,1.,30.4);aC=vec4(0.,0.74984,1.,0.74984);}}}else{if(id<462){if(id==461){aA=vec4(8.717,6.418,22.385,0.01188);aB=vec4(0.6,0.78,1.,38.77);aC=vec4(0.,0.48817,1.,0.48817);}}else{if(id==462){aA=vec4(6.7735,4.5361,17.574,0.01538);aB=vec4(1.,0.84,0.62,73.8);aC=vec4(0.,0.31366,1.,0.31366);}}}}else{if(id<470){if(id<469){if(id==468){aA=vec4(7.9836,1.5626,19.648,0.01088);aB=vec4(1.,0.84,0.62,28.77);aC=vec4(0.,0.71672,1.,0.71672);}}else{if(id==469){aA=vec4(12.126,3.7733,28.814,0.01141);aB=vec4(1.,0.97,0.92,34.05);aC=vec4(0.,0.95863,1.,0.95863);}}}else{if(id<471){if(id==470){aA=vec4(11.06,6.3099,26.487,0.01);aB=vec4(1.,0.84,0.62,20.);aC=vec4(0.,0.78158,1.,0.78158);}}else{if(id==471){aA=vec4(8.5578,(-0.65369),20.631,0.01702);aB=vec4(0.6,0.78,1.,90.24);aC=vec4(0.,0.3909,2.,0.3909);}}}}}else{if(id<495){if(id<474){if(id<473){if(id==472){aA=vec4(13.589,(-7.2112),33.722,0.01014);aB=vec4(1.,0.97,0.92,21.41);aC=vec4(0.,0.20142,2.,0.20142);}}else{if(id==473){aA=vec4(12.947,(-1.0628),31.864,0.01174);aB=vec4(0.6,0.78,1.,37.36);aC=vec4(0.,0.16477,2.,0.16477);}}}else{if(id<475){if(id==474){aA=vec4(13.867,(-1.7805),33.684,0.01254);aB=vec4(0.6,0.78,1.,45.39);aC=vec4(0.,0.74082,1.,0.74082);}}else{if(id==475){aA=vec4(11.537,4.3925,27.659,0.01);aB=vec4(1.,0.84,0.62,20.02);aC=vec4(0.,0.46999,1.,0.46999);}}}}else{if(id<497){if(id<496){if(id==495){aA=vec4(11.801,(-6.6767),25.158,0.01);aB=vec4(1.,0.84,0.62,20.);aC=vec4(0.,0.40243,2.,0.40243);}}else{if(id==496){aA=vec4(9.1922,7.5276,19.329,0.01046);aB=vec4(1.,0.84,0.62,24.57);aC=vec4(0.,0.50523,2.,0.50523);}}}else{if(id<504){if(id==497){aA=vec4(12.142,(-6.0482),25.393,0.01);aB=vec4(1.,0.97,0.92,20.01);aC=vec4(0.,0.00366,2.,0.00366);}}else{if(id==504){aA=vec4(7.9549,(-0.17035),16.225,0.01009);aB=vec4(1.,0.84,0.62,20.87);aC=vec4(0.,0.2328,2.,0.2328);}}}}}}else{if(id<567){if(id<541){if(id<532){if(id<531){if(id==522){aA=vec4(10.47,7.1264,19.836,0.01102);aB=vec4(0.6,0.78,1.,30.22);aC=vec4(0.,0.57786,1.,0.57786);}}else{if(id==531){aA=vec4(10.365,(-4.8151),18.902,0.01885);aB=vec4(0.6,0.78,1.,108.5);aC=vec4(0.,0.60176,1.,0.60176);}}}else{if(id<540){if(id==532){aA=vec4(9.1872,7.3207,16.437,0.01007);aB=vec4(1.,0.97,0.92,20.68);aC=vec4(0.,0.95173,1.,0.95173);}}else{if(id==540){aA=vec4(10.964,(-1.9081),18.948,0.01011);aB=vec4(0.6,0.78,1.,21.06);aC=vec4(0.,0.44984,2.,0.44984);}}}}else{if(id<550){if(id<549){if(id==541){aA=vec4(9.7935,(-7.3216),17.204,0.01082);aB=vec4(1.,0.97,0.92,28.16);aC=vec4(0.,0.1447,2.,0.1447);}}else{if(id==549){aA=vec4(13.16,(-5.1147),21.989,0.01108);aB=vec4(0.6,0.78,1.,30.81);aC=vec4(0.,0.63926,2.,0.63926);}}}else{if(id<558){if(id==550){aA=vec4(12.902,5.3606,21.844,0.01);aB=vec4(1.,0.97,0.92,20.);aC=vec4(0.,0.97827,2.,0.97827);}}else{if(id==558){aA=vec4(13.288,6.8645,21.508,0.01);aB=vec4(0.6,0.78,1.,20.);aC=vec4(0.,0.81834,1.,0.81834);}}}}}else{if(id<571){if(id<569){if(id<568){if(id==567){aA=vec4(13.474,(-4.9089),17.009,0.01461);aB=vec4(1.,0.84,0.62,66.1);aC=vec4(0.,0.43647,1.,0.43647);}}else{if(id==568){aA=vec4(13.405,0.16004,17.52,0.01023);aB=vec4(1.,0.97,0.92,22.29);aC=vec4(0.,0.99304,2.,0.99304);}}}else{if(id<570){if(id==569){aA=vec4(13.441,7.9953,20.348,0.01504);aB=vec4(0.6,0.78,1.,70.37);aC=vec4(0.,0.64504,2.,0.64504);}}else{if(id==570){aA=vec4(11.279,(-5.7187),17.612,0.01826);aB=vec4(1.,0.84,0.62,102.6);aC=vec4(0.,0.82108,1.,0.82108);}}}}else{if(id<573){if(id<572){if(id==571){aA=vec4(10.825,3.5109,16.287,0.01011);aB=vec4(0.6,0.78,1.,21.07);aC=vec4(0.,0.654,1.,0.654);}}else{if(id==572){aA=vec4(13.24,(-0.4786),18.406,0.01002);aB=vec4(0.6,0.78,1.,20.22);aC=vec4(0.,0.070769,2.,0.070769);}}}else{if(id<574){if(id==573){aA=vec4(13.403,(-1.1632),18.517,0.0126);aB=vec4(1.,0.97,0.92,45.95);aC=vec4(0.,0.22253,2.,0.22253);}}else{if(id==574){aA=vec4(13.944,6.6313,17.028,0.01916);aB=vec4(1.,0.97,0.92,111.6);aC=vec4(0.,0.47457,2.,0.47457);}}}}}}}}}if(aB.w<=0.)continue;if(AMm<.999&&fract(sin(float(id)*12.9898+3.7)*43758.5453)>AMm)continue;vec3 B=aA.xyz;vec3 P=B;float S0=aC.x;float PH=aC.y;float PK0=aC.z;float PP0=aC.w;{float w=(PH)*1.+(dot(P,vec3(0.,0.,-0.))+-0.)*0.;P+=MAm*vec3(0.08,0.,-0.)*(.7*sin(ALT*(1.*(APH*SPDm)+w+0.))+.3*sin(ALT*(2.*(APH*SPDm)+w*1.9+0.23)));P+=MAm*vec3(0.,-0.,0.05)*(.7*sin(ALT*(1.*(APH*SPDm)+w+0.37))+.3*sin(ALT*(2.*(APH*SPDm)+w*1.9+0.6)));P+=MAm*vec3(0.,0.06,0.)*(.7*sin(ALT*(1.*(APH*SPDm)+w+0.71))+.3*sin(ALT*(2.*(APH*SPDm)+w*1.9+0.94)));}alO2(lin,halo,pp,P,aA.w*THm,aB.rgb,aB.w*alPu((PK0)*SPDm,PP0,0.6,2.)*GG,K,K2,FOC,fb,px,DSP,GA,GB,WA,WB,GT,SK,W0,FAR,RCUT,SQ);}}}
  vec3 hdr=(lin+halo*(lx3*2.))*EX;vec3 col=alAgx(hdr);col=max(col,vec3(0.));ac=col;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==290){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;float px=2./r.y;vec2 q=pp;float NC=floor(mix(120.,640.,lx1));float x=(q.x/a*.5+.5)*NC;float ci=floor(x);float fx=fract(x)-.5;
  float h=rvH(ci*1.31),h2=rvH(ci*7.7),h3=rvH(ci*3.3);float wid=mix(.08,.36,h2)*mix(.6,1.6,el1);float soft=mix(.15,.95,el4);float strand=smoothstep(wid,wid*soft*.25,abs(fx))+smoothstep(wid*3.,0.,abs(fx))*.15*el4;
  float SH=floor(el2+.5);vec2 s=q/mix(.45,1.25,lx2);float m=0.;
  if(SH<.5)m=max(smoothstep(.17,.11,abs(s.x))*smoothstep(.82,.72,abs(s.y+.08)),smoothstep(.56,.49,abs(s.x))*smoothstep(.16,.1,abs(s.y-.28)));
  else if(SH<1.5){float leg=smoothstep(.1,.04,abs(abs(s.x)-.55))*step(s.y,.1)*step(-.92,s.y);float top=smoothstep(.1,.04,abs(length(vec2(s.x,s.y-.1))-.55))*step(.1,s.y);m=max(leg,top);}
  else if(SH<2.5)m=smoothstep(.1,.03,abs(length(s)-.62));
  float br=.5+.5*sin(6.28318*(APH*floor(el3*2.+1.)+h));float base=h*h*.38*mix(1.,.45+.55*br,lx3);float vert=smoothstep(1.15,.15,abs(q.y+(h3-.5)*.45));
  float tex=.62+.38*sin(q.y*mix(3.,10.,h)+h*20.+6.28318*APH*floor(h3*2.+1.));float bri=(base*vert*tex+m*lx4*2.*(.65+.35*h))*strand;
  vec3 C1=vec3(0.85,0.12,0.62),C2=vec3(1.0,0.85,0.97);vec3 acc=mix(C1,C2,clamp(bri*.8,0.,1.))*bri*3.+C1*m*lx4*.22;vec3 col=alAgx(acc*exp2((lx5-.5)*4.));ac=max(col,vec3(0.));
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==291){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;float T=6.28318*APH;
  float LITB=mix(.2,1.8,lx1);float BRE=lx2;float GLD=lx3*2.;float HZ=el1*2.;float EX=exp2(-0.25+(lx5-.5)*4.);float SOFT=mix(.01,.06,el2);float GLW=lx4*2.;float RG=.08;float LOW=el3*2.;float SW=el4;
  vec3 ro=vec3(0.0,-4.5,3.2);vec3 W=vec3(0.001,0.0015,0.003);
  float GSU=-11.+25.*fract(T/6.28318);vec3 GLD3=normalize(vec3(.35,-.55,.75));   // the glimmer: a band sweeping across the floor once per loop, from an unseen light (Matthew 2026-11-26)
  float sid0=sfI_s0(pp);float EDG=(sfI_s0(pp+vec2(.42,0.)*PXL)!=sid0||sfI_s0(pp+vec2(-.21,.36)*PXL)!=sid0||sfI_s0(pp+vec2(-.21,-.36)*PXL)!=sid0)?1.:0.;
  vec3 ACS=vec3(0.);float NSm=0.;
  for(int sI=0;sI<4;sI++){if(sI>0&&EDG<.5)break;vec2 q=pp+(sI==1?vec2(.42,0.):sI==2?vec2(-.21,.36):sI==3?vec2(-.21,-.36):vec2(0.))*PXL;
  vec3 rd=normalize(vec3(1.0,0.0,0.0)*(q.x*0.51429/a)+vec3(0.0,0.37139,0.92848)*(q.y*0.51429/a)-vec3(0.0,-0.92848,0.37139));vec3 acc=W;float tHit=1e4;
  if(rd.z<-.0001){
  float t0=(.12-ro.z)/rd.z;vec3 p0=ro+rd*t0;
  // the boxes this ray can meet inside the tile layer: the cell it enters and the next ones along the ray
  float best=1e4;vec2 bc=vec2(0.);vec2 c0=floor(p0.xy/1.05+.5);vec2 st=sign(rd.xy);
  for(int k=0;k<4;k++){vec2 c=c0+(k==1?vec2(st.x,0.):k==2?vec2(0.,st.y):k==3?st:vec2(0.));
  if(abs(c.x)>7.0+.5||c.y<-1.0-.5||c.y>10.0+.5)continue;vec3 ce=vec3(c*1.05,0.);vec2 tt=srSlab(ro-ce,rd,vec3(.48,.48,.12));if(tt.x<tt.y&&tt.x>0.&&tt.x<best){best=tt.x;bc=c;}}
  if(best<1e3){tHit=best;vec3 ce=vec3(bc*1.05,0.);vec3 hw=ro+rd*best;vec3 hp=hw-ce;vec3 n=srBoxN(hp,vec3(.48,.48,.12),.04);
  float cosi=max(dot(-rd,n),0.);float Fr=srF(cosi,1.47);
  // reflection: the room, the gliding card behind the camera and the two low cards at the sides; no light seen as a shape
  vec3 rr2=reflect(rd,n);vec3 refl=vec3(0.051,0.0595,0.085)*(.6+.4*max(rr2.z,0.))*(1.+RG*2.)+(LOW*(srCard(hw,rr2,vec3(-17.0,6.0,0.45),vec3(0.99979,0.0,0.02058),vec3(0.0,1.0,0.0),vec3(-0.02058,0.0,0.99979),30.,2.2,vec3(22.5,25.5,30.0))+srCard(hw,rr2,vec3(17.0,6.0,0.45),vec3(-0.99979,0.0,0.02058),vec3(0.0,1.0,0.0),vec3(-0.02058,0.0,-0.99979),30.,2.2,vec3(9.0,10.2,12.0))))/(1.+RG*4.);
  float GB=GLD*exp(-pow((hw.x*.8+hw.y*.35-GSU)/1.4,2.));float GTW=.55+.45*sin(3.*T+fract(sin(dot(bc,vec2(12.9898,78.233)))*43758.5453)*6.28318);   // glimmer band here, twinkling a little per tile
  // refraction: through the block, out of its underside, onto the light (or the dark base) beneath
  vec3 td=srRefr(rd,n,1./1.47);vec3 tp=hp+td*.001;vec2 tx=srSlab(tp,td,vec3(.48,.48,.12));vec3 ep=tp+td*max(tx.y,0.);
  vec3 en=srBoxN(ep,vec3(.48,.48,.12),.04);vec3 od=srRefr(td,-en,1.47);if(dot(od,od)<.5)od=reflect(td,-en);
  vec3 wp=ep+ce;float tl=(-0.2-wp.z)/min(od.z,-.0001);vec3 lp=wp+od*tl;vec2 lc=floor(lp.xy/1.05+.5);vec2 lq=lp.xy-lc*1.05;
  vec3 em=sfE_s0(lc,T,BRE,el5,el4);
  float fw=best*PXL*0.51429/a;   // one pixel, in world units, at this distance
  float sf=max(SOFT+RG*.35,fw*1.5);float inS=smoothstep(.46+sf,.46-sf,max(abs(lq.x),abs(lq.y)));
  vec3 emc=sfE_s0(bc,T,BRE,el5,el4);
  float edge=1.-smoothstep(.0,.07,min(.48-abs(hp.x),.48-abs(hp.y)));
  vec3 thru=(LOW*(srCard(wp,od,vec3(-17.0,6.0,0.45),vec3(0.99979,0.0,0.02058),vec3(0.0,1.0,0.0),vec3(-0.02058,0.0,0.99979),30.,2.2,vec3(22.5,25.5,30.0))+srCard(wp,od,vec3(17.0,6.0,0.45),vec3(-0.99979,0.0,0.02058),vec3(0.0,1.0,0.0),vec3(-0.02058,0.0,-0.99979),30.,2.2,vec3(9.0,10.2,12.0))))/(1.+RG*4.);   // the low cards and the highlight seen through the block: edges and faces light up from inside
  vec3 trans=thru+em*inS*LITB*.8*1.0+emc*LITB*(.3+.3*edge+RG*.6)*1.+vec3(0.051,0.0595,0.085)*(.35+RG*1.2)+vec3(0.0,0.0,0.0)*(.6+.5*edge)*(.5+.5*exp(-best*.05));   // frosted glass scatters the room light through the whole block (milk = 0 on clear glass)
  // thick glass edges: the bevels catch the broad cards and the light around them, on top and, seen through the block, underneath
  float wT=max(.009,fw*1.2),wB=max(.012,fw*1.6);float rT=exp(-srEdge(hp,vec3(.48,.48,.12))/wT)*.009/wT,rB=exp(-srEdge(ep,vec3(.48,.48,.12))/wB)*.012/wB;
  vec3 rimC=vec3(0.85,0.9,1.0)*(LOW*.5)*(1.-RG*1.4)+(emc*.12+em*inS*.08)*LITB+vec3(51.0,54.0,60.0)*GB*GTW*.22;
  acc=Fr*refl+(1.-Fr)*trans+rimC*(rT+.6*rB)*.7+vec3(51.0,54.0,60.0)*GB*(Fr*pow(max(dot(rr2,GLD3),0.),30.)*.08*GTW+Fr*.004);   // edges glint as the band passes; bevels catch a spark; faces only a faint sheen
  }else{ // in a gap or past the floor: the dark base under the tiles, lit by any light beside it
  float tb=(-0.25-ro.z)/rd.z;vec3 bp=ro+rd*tb;vec2 bc2=floor(bp.xy/1.05+.5);vec3 eb=sfE_s0(bc2,T,BRE,el5,el4);
  acc=eb*LITB*.035+vec3(0.051,0.0595,0.085)*.15;tHit=tb;}
  // glow around lit tiles (the lens glare in the Blender comp)
  vec3 gl=vec3(0.);vec3 gp=ro+rd*((0.-ro.z)/rd.z);vec2 gcen=floor(gp.xy/1.05+.5);
  for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++){vec2 c=gcen+vec2(float(i),float(j));vec3 e=sfE_s0(c,T,BRE,el5,el4);if(e.r+e.g+e.b<.001)continue;
  vec2 d=max(abs(gp.xy-c*1.05)-.46,0.);gl+=e*exp(-length(d)*9.);}
  acc+=gl*LITB*.02*GLW;
  }
  float fog=1.-exp(-min(tHit,60.)*0.02*HZ);acc=mix(acc,vec3(0.033,0.0385,0.055),fog);
  acc*=mix(1.,1.,smoothstep(.3,1.45,length(q*vec2(1./a,1.))));
  vec3 cs=max(alAgx(acc*EX),vec3(0.));ACS+=cs;NSm+=1.;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}
  ac=ACS/NSm;ACN=NSm>1.5?NSm:0.;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==292){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;float T=6.28318*APH;
  float LITB=mix(.2,1.8,lx1);float BRE=lx2;float GLD=lx3*2.;float HZ=el1*2.;float EX=exp2(-0.1+(lx5-.5)*4.);float SOFT=mix(.01,.06,el2);float GLW=lx4*2.;float RG=.08;float LOW=el3*2.;float SW=el4;
  vec3 ro=vec3(0.0,-3.2,1.6);vec3 W=vec3(0.001,0.0015,0.003);
  float GSU=-11.+25.*fract(T/6.28318);vec3 GLD3=normalize(vec3(.35,-.55,.75));   // the glimmer: a band sweeping across the floor once per loop, from an unseen light (Matthew 2026-11-26)
  float sid0=sfI_s1(pp);float EDG=(sfI_s1(pp+vec2(.42,0.)*PXL)!=sid0||sfI_s1(pp+vec2(-.21,.36)*PXL)!=sid0||sfI_s1(pp+vec2(-.21,-.36)*PXL)!=sid0)?1.:0.;
  vec3 ACS=vec3(0.);float NSm=0.;
  for(int sI=0;sI<4;sI++){if(sI>0&&EDG<.5)break;vec2 q=pp+(sI==1?vec2(.42,0.):sI==2?vec2(-.21,.36):sI==3?vec2(-.21,-.36):vec2(0.))*PXL;
  vec3 rd=normalize(vec3(1.0,0.0,0.0)*(q.x*0.6/a)+vec3(0.0,0.23227,0.97265)*(q.y*0.6/a)-vec3(0.0,-0.97265,0.23227));vec3 acc=W;float tHit=1e4;
  if(rd.z<-.0001){
  float t0=(.12-ro.z)/rd.z;vec3 p0=ro+rd*t0;
  // the boxes this ray can meet inside the tile layer: the cell it enters and the next ones along the ray
  float best=1e4;vec2 bc=vec2(0.);vec2 c0=floor(p0.xy/1.05+.5);vec2 st=sign(rd.xy);
  for(int k=0;k<4;k++){vec2 c=c0+(k==1?vec2(st.x,0.):k==2?vec2(0.,st.y):k==3?st:vec2(0.));
  if(abs(c.x)>7.0+.5||c.y<-1.0-.5||c.y>10.0+.5)continue;vec3 ce=vec3(c*1.05,0.);vec2 tt=srSlab(ro-ce,rd,vec3(.48,.48,.12));if(tt.x<tt.y&&tt.x>0.&&tt.x<best){best=tt.x;bc=c;}}
  if(best<1e3){tHit=best;vec3 ce=vec3(bc*1.05,0.);vec3 hw=ro+rd*best;vec3 hp=hw-ce;vec3 n=srBoxN(hp,vec3(.48,.48,.12),.04);
  float cosi=max(dot(-rd,n),0.);float Fr=srF(cosi,1.47);
  // reflection: the room, the gliding card behind the camera and the two low cards at the sides; no light seen as a shape
  vec3 rr2=reflect(rd,n);vec3 refl=vec3(0.085,0.068,0.051)*(.6+.4*max(rr2.z,0.))*(1.+RG*2.)+(LOW*(srCard(hw,rr2,vec3(-17.0,6.0,0.45),vec3(0.99979,0.0,0.02058),vec3(0.0,1.0,0.0),vec3(-0.02058,0.0,0.99979),30.,2.2,vec3(30.0,25.5,21.0))+srCard(hw,rr2,vec3(17.0,6.0,0.45),vec3(-0.99979,0.0,0.02058),vec3(0.0,1.0,0.0),vec3(-0.02058,0.0,-0.99979),30.,2.2,vec3(12.0,10.2,8.4))))/(1.+RG*4.);
  float GB=GLD*exp(-pow((hw.x*.8+hw.y*.35-GSU)/1.4,2.));float GTW=.55+.45*sin(3.*T+fract(sin(dot(bc,vec2(12.9898,78.233)))*43758.5453)*6.28318);   // glimmer band here, twinkling a little per tile
  // refraction: through the block, out of its underside, onto the light (or the dark base) beneath
  vec3 td=srRefr(rd,n,1./1.47);vec3 tp=hp+td*.001;vec2 tx=srSlab(tp,td,vec3(.48,.48,.12));vec3 ep=tp+td*max(tx.y,0.);
  vec3 en=srBoxN(ep,vec3(.48,.48,.12),.04);vec3 od=srRefr(td,-en,1.47);if(dot(od,od)<.5)od=reflect(td,-en);
  vec3 wp=ep+ce;float tl=(-0.2-wp.z)/min(od.z,-.0001);vec3 lp=wp+od*tl;vec2 lc=floor(lp.xy/1.05+.5);vec2 lq=lp.xy-lc*1.05;
  vec3 em=sfE_s1(lc,T,BRE,el5,el4);
  float fw=best*PXL*0.6/a;   // one pixel, in world units, at this distance
  float sf=max(SOFT+RG*.35,fw*1.5);float inS=smoothstep(.46+sf,.46-sf,max(abs(lq.x),abs(lq.y)));
  vec3 emc=sfE_s1(bc,T,BRE,el5,el4);
  float edge=1.-smoothstep(.0,.07,min(.48-abs(hp.x),.48-abs(hp.y)));
  vec3 thru=(LOW*(srCard(wp,od,vec3(-17.0,6.0,0.45),vec3(0.99979,0.0,0.02058),vec3(0.0,1.0,0.0),vec3(-0.02058,0.0,0.99979),30.,2.2,vec3(30.0,25.5,21.0))+srCard(wp,od,vec3(17.0,6.0,0.45),vec3(-0.99979,0.0,0.02058),vec3(0.0,1.0,0.0),vec3(-0.02058,0.0,-0.99979),30.,2.2,vec3(12.0,10.2,8.4))))/(1.+RG*4.);   // the low cards and the highlight seen through the block: edges and faces light up from inside
  vec3 trans=thru+em*inS*LITB*.8*1.0+emc*LITB*(.3+.3*edge+RG*.6)*1.+vec3(0.085,0.068,0.051)*(.35+RG*1.2)+vec3(0.0,0.0,0.0)*(.6+.5*edge)*(.5+.5*exp(-best*.05));   // frosted glass scatters the room light through the whole block (milk = 0 on clear glass)
  // thick glass edges: the bevels catch the broad cards and the light around them, on top and, seen through the block, underneath
  float wT=max(.009,fw*1.2),wB=max(.012,fw*1.6);float rT=exp(-srEdge(hp,vec3(.48,.48,.12))/wT)*.009/wT,rB=exp(-srEdge(ep,vec3(.48,.48,.12))/wB)*.012/wB;
  vec3 rimC=vec3(1.0,0.82,0.6)*(LOW*.5)*(1.-RG*1.4)+(emc*.12+em*inS*.08)*LITB+vec3(60.0,49.2,36.0)*GB*GTW*.22;
  acc=Fr*refl+(1.-Fr)*trans+rimC*(rT+.6*rB)*.7+vec3(60.0,49.2,36.0)*GB*(Fr*pow(max(dot(rr2,GLD3),0.),30.)*.08*GTW+Fr*.004);   // edges glint as the band passes; bevels catch a spark; faces only a faint sheen
  }else{ // in a gap or past the floor: the dark base under the tiles, lit by any light beside it
  float tb=(-0.25-ro.z)/rd.z;vec3 bp=ro+rd*tb;vec2 bc2=floor(bp.xy/1.05+.5);vec3 eb=sfE_s1(bc2,T,BRE,el5,el4);
  acc=eb*LITB*.035+vec3(0.085,0.068,0.051)*.15;tHit=tb;}
  // glow around lit tiles (the lens glare in the Blender comp)
  vec3 gl=vec3(0.);vec3 gp=ro+rd*((0.-ro.z)/rd.z);vec2 gcen=floor(gp.xy/1.05+.5);
  for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++){vec2 c=gcen+vec2(float(i),float(j));vec3 e=sfE_s1(c,T,BRE,el5,el4);if(e.r+e.g+e.b<.001)continue;
  vec2 d=max(abs(gp.xy-c*1.05)-.46,0.);gl+=e*exp(-length(d)*9.);}
  acc+=gl*LITB*.02*GLW;
  }
  float fog=1.-exp(-min(tHit,60.)*0.024*HZ);acc=mix(acc,vec3(0.055,0.044,0.033),fog);
  acc*=mix(1.,1.,smoothstep(.3,1.45,length(q*vec2(1./a,1.))));
  vec3 cs=max(alAgx(acc*EX),vec3(0.));ACS+=cs;NSm+=1.;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}
  ac=ACS/NSm;ACN=NSm>1.5?NSm:0.;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==293){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;float T=6.28318*APH;
  float LITB=mix(.2,1.8,lx1);float BRE=lx2;float GLD=lx3*2.;float HZ=el1*2.;float EX=exp2(-0.4+(lx5-.5)*4.);float SOFT=mix(.01,.06,el2);float GLW=lx4*2.;float RG=.35;float LOW=el3*2.;float SW=el4;
  vec3 ro=vec3(0.0,-4.5,2.4);vec3 W=vec3(0.001,0.0015,0.003);
  float GSU=-11.+25.*fract(T/6.28318);vec3 GLD3=normalize(vec3(.35,-.55,.75));   // the glimmer: a band sweeping across the floor once per loop, from an unseen light (Matthew 2026-11-26)
  float sid0=sfI_s3(pp);float EDG=(sfI_s3(pp+vec2(.42,0.)*PXL)!=sid0||sfI_s3(pp+vec2(-.21,.36)*PXL)!=sid0||sfI_s3(pp+vec2(-.21,-.36)*PXL)!=sid0)?1.:0.;
  vec3 ACS=vec3(0.);float NSm=0.;
  for(int sI=0;sI<4;sI++){if(sI>0&&EDG<.5)break;vec2 q=pp+(sI==1?vec2(.42,0.):sI==2?vec2(-.21,.36):sI==3?vec2(-.21,-.36):vec2(0.))*PXL;
  vec3 rd=normalize(vec3(1.0,0.0,0.0)*(q.x*0.51429/a)+vec3(0.0,0.28735,0.95783)*(q.y*0.51429/a)-vec3(0.0,-0.95783,0.28735));vec3 acc=W;float tHit=1e4;
  if(rd.z<-.0001){
  float t0=(.12-ro.z)/rd.z;vec3 p0=ro+rd*t0;
  // the boxes this ray can meet inside the tile layer: the cell it enters and the next ones along the ray
  float best=1e4;vec2 bc=vec2(0.);vec2 c0=floor(p0.xy/1.05+.5);vec2 st=sign(rd.xy);
  for(int k=0;k<4;k++){vec2 c=c0+(k==1?vec2(st.x,0.):k==2?vec2(0.,st.y):k==3?st:vec2(0.));
  if(abs(c.x)>7.0+.5||c.y<-1.0-.5||c.y>10.0+.5)continue;vec3 ce=vec3(c*1.05,0.);vec2 tt=srSlab(ro-ce,rd,vec3(.48,.48,.12));if(tt.x<tt.y&&tt.x>0.&&tt.x<best){best=tt.x;bc=c;}}
  if(best<1e3){tHit=best;vec3 ce=vec3(bc*1.05,0.);vec3 hw=ro+rd*best;vec3 hp=hw-ce;vec3 n=srBoxN(hp,vec3(.48,.48,.12),.04);
  float cosi=max(dot(-rd,n),0.);float Fr=srF(cosi,1.47);
  // reflection: the room, the gliding card behind the camera and the two low cards at the sides; no light seen as a shape
  vec3 rr2=reflect(rd,n);vec3 refl=vec3(0.0425,0.0595,0.085)*(.6+.4*max(rr2.z,0.))*(1.+RG*2.)+(LOW*(srCard(hw,rr2,vec3(-17.0,6.0,0.45),vec3(0.99979,0.0,0.02058),vec3(0.0,1.0,0.0),vec3(-0.02058,0.0,0.99979),30.,2.2,vec3(22.5,25.5,30.0))+srCard(hw,rr2,vec3(17.0,6.0,0.45),vec3(-0.99979,0.0,0.02058),vec3(0.0,1.0,0.0),vec3(-0.02058,0.0,-0.99979),30.,2.2,vec3(9.0,10.2,12.0))))/(1.+RG*4.);
  float GB=GLD*exp(-pow((hw.x*.8+hw.y*.35-GSU)/1.4,2.));float GTW=.55+.45*sin(3.*T+fract(sin(dot(bc,vec2(12.9898,78.233)))*43758.5453)*6.28318);   // glimmer band here, twinkling a little per tile
  // refraction: through the block, out of its underside, onto the light (or the dark base) beneath
  vec3 td=srRefr(rd,n,1./1.47);vec3 tp=hp+td*.001;vec2 tx=srSlab(tp,td,vec3(.48,.48,.12));vec3 ep=tp+td*max(tx.y,0.);
  vec3 en=srBoxN(ep,vec3(.48,.48,.12),.04);vec3 od=srRefr(td,-en,1.47);if(dot(od,od)<.5)od=reflect(td,-en);
  vec3 wp=ep+ce;float tl=(-0.2-wp.z)/min(od.z,-.0001);vec3 lp=wp+od*tl;vec2 lc=floor(lp.xy/1.05+.5);vec2 lq=lp.xy-lc*1.05;
  vec3 em=sfE_s3(lc,T,BRE,el5,el4);
  float fw=best*PXL*0.51429/a;   // one pixel, in world units, at this distance
  float sf=max(SOFT+RG*.35,fw*1.5);float inS=smoothstep(.46+sf,.46-sf,max(abs(lq.x),abs(lq.y)));
  vec3 emc=sfE_s3(bc,T,BRE,el5,el4);
  float edge=1.-smoothstep(.0,.07,min(.48-abs(hp.x),.48-abs(hp.y)));
  vec3 thru=(LOW*(srCard(wp,od,vec3(-17.0,6.0,0.45),vec3(0.99979,0.0,0.02058),vec3(0.0,1.0,0.0),vec3(-0.02058,0.0,0.99979),30.,2.2,vec3(22.5,25.5,30.0))+srCard(wp,od,vec3(17.0,6.0,0.45),vec3(-0.99979,0.0,0.02058),vec3(0.0,1.0,0.0),vec3(-0.02058,0.0,-0.99979),30.,2.2,vec3(9.0,10.2,12.0))))/(1.+RG*4.);   // the low cards and the highlight seen through the block: edges and faces light up from inside
  vec3 trans=thru+em*inS*LITB*.8*0.7+emc*LITB*(.3+.3*edge+RG*.6)*1.+vec3(0.0425,0.0595,0.085)*(.35+RG*1.2)+vec3(0.2032,0.2384,0.2912)*(.6+.5*edge)*(.5+.5*exp(-best*.05));   // frosted glass scatters the room light through the whole block (milk = 0 on clear glass)
  // thick glass edges: the bevels catch the broad cards and the light around them, on top and, seen through the block, underneath
  float wT=max(.009,fw*1.2),wB=max(.012,fw*1.6);float rT=exp(-srEdge(hp,vec3(.48,.48,.12))/wT)*.009/wT,rB=exp(-srEdge(ep,vec3(.48,.48,.12))/wB)*.012/wB;
  vec3 rimC=vec3(0.85,0.9,1.0)*(LOW*.5)*(1.-RG*1.4)+(emc*.12+em*inS*.08)*LITB+vec3(51.0,54.0,60.0)*GB*GTW*.22;
  acc=Fr*refl+(1.-Fr)*trans+rimC*(rT+.6*rB)*.7+vec3(51.0,54.0,60.0)*GB*(Fr*pow(max(dot(rr2,GLD3),0.),30.)*.08*GTW+Fr*.004);   // edges glint as the band passes; bevels catch a spark; faces only a faint sheen
  }else{ // in a gap or past the floor: the dark base under the tiles, lit by any light beside it
  float tb=(-0.25-ro.z)/rd.z;vec3 bp=ro+rd*tb;vec2 bc2=floor(bp.xy/1.05+.5);vec3 eb=sfE_s3(bc2,T,BRE,el5,el4);
  acc=eb*LITB*.035+vec3(0.0425,0.0595,0.085)*.15;tHit=tb;}
  // glow around lit tiles (the lens glare in the Blender comp)
  vec3 gl=vec3(0.);vec3 gp=ro+rd*((0.-ro.z)/rd.z);vec2 gcen=floor(gp.xy/1.05+.5);
  for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++){vec2 c=gcen+vec2(float(i),float(j));vec3 e=sfE_s3(c,T,BRE,el5,el4);if(e.r+e.g+e.b<.001)continue;
  vec2 d=max(abs(gp.xy-c*1.05)-.46,0.);gl+=e*exp(-length(d)*9.);}
  acc+=gl*LITB*.02*GLW;
  }
  float fog=1.-exp(-min(tHit,60.)*0.02*HZ);acc=mix(acc,vec3(0.0275,0.0385,0.055),fog);
  acc*=mix(1.,1.,smoothstep(.3,1.45,length(q*vec2(1./a,1.))));
  vec3 cs=max(alAgx(acc*EX),vec3(0.));ACS+=cs;NSm+=1.;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}
  ac=ACS/NSm;ACN=NSm>1.5?NSm:0.;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==294){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;float T=6.28318*APH;
  float LITB=mix(.2,1.8,lx1);float BRE=lx2;float GLD=lx3*2.;float HZ=el1*2.;float EX=exp2(-0.95+(lx5-.5)*4.);float SOFT=mix(.01,.06,el2);float GLW=lx4*2.;float RG=.08;float LOW=el3*2.;float SW=el4;
  vec3 ro=vec3(0.0,3.5,9.0);vec3 W=vec3(0.001,0.0015,0.003);
  float GSU=-11.+25.*fract(T/6.28318);vec3 GLD3=normalize(vec3(.35,-.55,.75));   // the glimmer: a band sweeping across the floor once per loop, from an unseen light (Matthew 2026-11-26)
  float sid0=sfI_s11(pp);float EDG=(sfI_s11(pp+vec2(.42,0.)*PXL)!=sid0||sfI_s11(pp+vec2(-.21,.36)*PXL)!=sid0||sfI_s11(pp+vec2(-.21,-.36)*PXL)!=sid0)?1.:0.;
  vec3 ACS=vec3(0.);float NSm=0.;
  for(int sI=0;sI<4;sI++){if(sI>0&&EDG<.5)break;vec2 q=pp+(sI==1?vec2(.42,0.):sI==2?vec2(-.21,.36):sI==3?vec2(-.21,-.36):vec2(0.))*PXL;
  vec3 rd=normalize(vec3(1.0,0.0,0.0)*(q.x*0.51429/a)+vec3(0.0,1.0,0.0)*(q.y*0.51429/a)-vec3(0.0,0.0,1.0));vec3 acc=W;float tHit=1e4;
  if(rd.z<-.0001){
  float t0=(.12-ro.z)/rd.z;vec3 p0=ro+rd*t0;
  // the boxes this ray can meet inside the tile layer: the cell it enters and the next ones along the ray
  float best=1e4;vec2 bc=vec2(0.);vec2 c0=floor(p0.xy/1.05+.5);vec2 st=sign(rd.xy);
  for(int k=0;k<4;k++){vec2 c=c0+(k==1?vec2(st.x,0.):k==2?vec2(0.,st.y):k==3?st:vec2(0.));
  if(abs(c.x)>8.0+.5||c.y<-2.0-.5||c.y>9.0+.5)continue;vec3 ce=vec3(c*1.05,0.);vec2 tt=srSlab(ro-ce,rd,vec3(.48,.48,.12));if(tt.x<tt.y&&tt.x>0.&&tt.x<best){best=tt.x;bc=c;}}
  if(best<1e3){tHit=best;vec3 ce=vec3(bc*1.05,0.);vec3 hw=ro+rd*best;vec3 hp=hw-ce;vec3 n=srBoxN(hp,vec3(.48,.48,.12),.04);
  float cosi=max(dot(-rd,n),0.);float Fr=srF(cosi,1.47);
  // reflection: the room, the gliding card behind the camera and the two low cards at the sides; no light seen as a shape
  vec3 rr2=reflect(rd,n);vec3 refl=vec3(0.051,0.0425,0.085)*(.6+.4*max(rr2.z,0.))*(1.+RG*2.)+(LOW*(srCard(hw,rr2,vec3(-17.0,6.0,0.45),vec3(0.99979,0.0,0.02058),vec3(0.0,1.0,0.0),vec3(-0.02058,0.0,0.99979),30.,2.2,vec3(22.5,25.5,30.0))+srCard(hw,rr2,vec3(17.0,6.0,0.45),vec3(-0.99979,0.0,0.02058),vec3(0.0,1.0,0.0),vec3(-0.02058,0.0,-0.99979),30.,2.2,vec3(9.0,10.2,12.0))))/(1.+RG*4.);
  float GB=GLD*exp(-pow((hw.x*.8+hw.y*.35-GSU)/1.4,2.));float GTW=.55+.45*sin(3.*T+fract(sin(dot(bc,vec2(12.9898,78.233)))*43758.5453)*6.28318);   // glimmer band here, twinkling a little per tile
  // refraction: through the block, out of its underside, onto the light (or the dark base) beneath
  vec3 td=srRefr(rd,n,1./1.47);vec3 tp=hp+td*.001;vec2 tx=srSlab(tp,td,vec3(.48,.48,.12));vec3 ep=tp+td*max(tx.y,0.);
  vec3 en=srBoxN(ep,vec3(.48,.48,.12),.04);vec3 od=srRefr(td,-en,1.47);if(dot(od,od)<.5)od=reflect(td,-en);
  vec3 wp=ep+ce;float tl=(-0.6-wp.z)/min(od.z,-.0001);vec3 lp=wp+od*tl;vec2 lc=floor(lp.xy/1.05+.5);vec2 lq=lp.xy-lc*1.05;
  vec3 em=sfE_s11(lc,T,BRE,el5,el4);
  float fw=best*PXL*0.51429/a;   // one pixel, in world units, at this distance
  float sf=max(SOFT+RG*.35,fw*1.5);float inS=smoothstep(.46+sf,.46-sf,max(abs(lq.x),abs(lq.y)));
  vec3 emc=sfE_s11(bc,T,BRE,el5,el4);
  float edge=1.-smoothstep(.0,.07,min(.48-abs(hp.x),.48-abs(hp.y)));
  vec3 thru=(LOW*(srCard(wp,od,vec3(-17.0,6.0,0.45),vec3(0.99979,0.0,0.02058),vec3(0.0,1.0,0.0),vec3(-0.02058,0.0,0.99979),30.,2.2,vec3(22.5,25.5,30.0))+srCard(wp,od,vec3(17.0,6.0,0.45),vec3(-0.99979,0.0,0.02058),vec3(0.0,1.0,0.0),vec3(-0.02058,0.0,-0.99979),30.,2.2,vec3(9.0,10.2,12.0))))/(1.+RG*4.);   // the low cards and the highlight seen through the block: edges and faces light up from inside
  vec3 trans=thru+em*inS*LITB*.8*1.0+emc*LITB*(.3+.3*edge+RG*.6)*1.+vec3(0.051,0.0425,0.085)*(.35+RG*1.2)+vec3(0.0,0.0,0.0)*(.6+.5*edge)*(.5+.5*exp(-best*.05));   // frosted glass scatters the room light through the whole block (milk = 0 on clear glass)
  // thick glass edges: the bevels catch the broad cards and the light around them, on top and, seen through the block, underneath
  float wT=max(.009,fw*1.2),wB=max(.012,fw*1.6);float rT=exp(-srEdge(hp,vec3(.48,.48,.12))/wT)*.009/wT,rB=exp(-srEdge(ep,vec3(.48,.48,.12))/wB)*.012/wB;
  vec3 rimC=vec3(0.4675,0.495,0.55)*(LOW*.5)*(1.-RG*1.4)+(emc*.12+em*inS*.08)*LITB+vec3(51.0,54.0,60.0)*GB*GTW*.22;
  acc=Fr*refl+(1.-Fr)*trans+rimC*(rT+.6*rB)*.7+vec3(51.0,54.0,60.0)*GB*(Fr*pow(max(dot(rr2,GLD3),0.),30.)*.08*GTW+Fr*.004);   // edges glint as the band passes; bevels catch a spark; faces only a faint sheen
  }else{ // in a gap or past the floor: the dark base under the tiles, lit by any light beside it
  float tb=(-0.65-ro.z)/rd.z;vec3 bp=ro+rd*tb;vec2 bc2=floor(bp.xy/1.05+.5);vec3 eb=sfE_s11(bc2,T,BRE,el5,el4);
  acc=eb*LITB*.035+vec3(0.051,0.0425,0.085)*.15;tHit=tb;}
  // glow around lit tiles (the lens glare in the Blender comp)
  vec3 gl=vec3(0.);vec3 gp=ro+rd*((0.-ro.z)/rd.z);vec2 gcen=floor(gp.xy/1.05+.5);
  for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++){vec2 c=gcen+vec2(float(i),float(j));vec3 e=sfE_s11(c,T,BRE,el5,el4);if(e.r+e.g+e.b<.001)continue;
  vec2 d=max(abs(gp.xy-c*1.05)-.46,0.);gl+=e*exp(-length(d)*9.);}
  acc+=gl*LITB*.02*GLW;
  }
  float fog=1.-exp(-min(tHit,60.)*0.02*HZ);acc=mix(acc,vec3(0.033,0.0275,0.055),fog);
  acc*=mix(1.,1.,smoothstep(.3,1.45,length(q*vec2(1./a,1.))));
  vec3 cs=max(alAgx(acc*EX),vec3(0.));ACS+=cs;NSm+=1.;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}
  ac=ACS/NSm;ACN=NSm>1.5?NSm:0.;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==295){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float hy=mix(-.9,-.2,lx3);float t0=clamp((pp.y-hy)/(1.-hy),0.,1.);
  vec3 sky=mix(vec3(1.,.55,.25),vec3(.85,.35,.4),smoothstep(0.,.25,t0));sky=mix(sky,vec3(.22,.14,.35),smoothstep(.2,.55,t0));sky=mix(sky,vec3(.03,.04,.12),smoothstep(.5,1.,t0));
  sky=mix(sky,vec3(.3,.14,.12),smoothstep(hy,hy-.25,pp.y));vec2 Sn=vec2(.15*a,hy-.08);float sun=exp(-length((pp-Sn)*vec2(.6,1.))*2.)*lx2;
  col+=sky*(.35+.65*lx2)*.8+vec3(1.,.6,.3)*sun*.9;
  float c1=y3lf(pp*vec2(.6,2.4)+vec2(0.,3.),vec2(1.,0.)*floor(1.+lx4*2.)),c2=y3lf(pp*vec2(1.2,4.)+vec2(5.,1.),vec2(2.,0.)*floor(1.+lx4*2.));
  float cl=smoothstep(.4,.7,c1*.7+c2*.4)*lx1*smoothstep(hy-.05,hy+.15,pp.y);float under=exp(-max(pp.y-hy,0.)*2.)*(.5+.5*smoothstep(.75,.45,c2));
  vec3 cc=mix(vec3(.12,.07,.14),vec3(1.,.55,.3)*1.3,under*lx2)+vec3(1.,.75,.5)*sun*.8;col=mix(col,cc,cl*.85);
  col=max(col,OBS*.7);ac=stage(col,pp,g,lx5,0.);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==296){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);vec2 wp=pp+vec2(fbm(pp*1.2+vec2(cos(ATH),sin(ATH))*.3+seed)-.5,0.)*.5;float s1=y3lf(wp*vec2(1.6,.9),vec2(0.,-1.-floor(lx3*2.+.5))),s2=y3lf(wp*vec2(3.,1.6)+4.,vec2(0.,-2.-floor(lx3*2.+.5)*2.));
  float wisp=pow(clamp(s1*.75+s2*.55-.45,0.,1.),1.3)*3.*lx1;float bl=exp(-length((pp-vec2(0.,-1.25))*vec2(.55,1.))*1.3);vec3 bc=mix(vec3(.9,.25,.15),vec3(1.,.62,.3),lx4);
  col+=vec3(.02,.004,.008)+vec3(.09,.012,.02)*smoothstep(1.,-1.,pp.y)*.5;col+=bc*bl*lx2*.55+bc*wisp*(.15+1.6*bl*lx2)+WARM*wisp*wisp*bl*lx2*.5;
  col=max(col,OBS*.7);ac=stage(col,pp,g,lx5,0.);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==297){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float Rb=.15+.2*lx3;vec3 bgF=y3bk(pp,Rb*1.15,lx4)*lx2;vec3 bgC=y3bk(pp,Rb*.8,lx4)*lx2;vec3 gw=y3bk(pp,Rb*4.,lx4)*lx2*(.4+lx1*1.2);
  float fogA=clamp(.5+.7*(fbm(pp*1.3+seed)-.5)+lx3*.35,0.,1.);
  vec3 base=mix(bgC,bgF*.55+gw*.14+vec3(.016,.019,.025),fogA);
  col+=vec3(.015,.018,.025)+base;
  col=max(col,OBS*.7);ac=stage(col,pp,g,lx5,0.);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==298){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);col+=vec3(.02,.008,.012);
  for(int i=0;i<6;i++){float fi=float(i);if(fi>=2.+lx1*4.)break;float ph=h(vec2(fi,seed))*6.28;
  float yc=-.8+fi*.32+.1*h(vec2(fi+2.,seed))+.22*lx3*sin(pp.x*(.9+.3*h(vec2(fi+4.,seed)))+ph+ATH)+.08*sin(pp.x*2.1-ATH*2.+ph);
  float tw=cos(pp.x*1.3+ph*2.+ATH);float w=(.03+.09*lx2)*(.25+.75*abs(tw));float d=abs(pp.y-yc);float rb=exp(-pow(d/w,2.));float ed=exp(-pow((d-w)/(.006+.01*lx2),2.))*(1.-abs(tw));
  float m=mod(fi,3.);vec3 c=m<.5?vec3(.9,.12,.1):m<1.5?vec3(1.,.66,.25):vec3(1.,.92,.8);
  col+=c*(rb*(.25+.75*pow(abs(tw),3.))*1.3+ed*.7)+c*exp(-d/(w*4.+.1))*.12*lx4;}
  col=max(col,OBS*.7);ac=stage(col,pp,g,lx5,0.);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==299){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float band=exp(-pow((dot(pp,vec2(.45,-.89))-.1)/(.35+.2*lx3),2.));float mw=fbm(pp*2.2+vec2(cos(ATH),sin(ATH))*.04+seed)*.7+fbm(pp*6.+seed)*.3;float dust=smoothstep(.45,.75,fbm(pp*3.5+seed+4.));
  col+=vec3(.008,.012,.03)+vec3(.12,.12,.2)*band*mw*lx3*(1.-dust*.7)+vec3(.25,.15,.1)*band*pow(mw,3.)*lx3*.6;
  col+=vec3(.28,.12,.08)*exp(-(pp.y+1.)*2.2)*.9;
  float s=y3st(g,9.,lx1*.45,lx4,1.)+y3st(g,17.,lx1*.6,lx4,5.)*1.3+y3st(g,6.,lx1*.5*band,lx4,9.)*.7;col+=vec3(.85,.9,1.)*s*smoothstep(-1.,-.6,pp.y);
  vec2 d=pp-vec2(.5*a,.48);vec2 dd=RT(.785)*d;float ry=exp(-abs(d.x)*70.)*exp(-abs(d.y)*2.)+exp(-abs(d.y)*70.)*exp(-abs(d.x)*2.8)*.7+(exp(-abs(dd.x)*90.)*exp(-abs(dd.y)*6.)+exp(-abs(dd.y)*90.)*exp(-abs(dd.x)*6.))*.3;
  float ld=length(d);col+=vec3(1.,.93,.8)*(exp(-ld*45.)*3.+exp(-ld*5.)*.35+ry*.6)*lx2*(.9+.1*sin(ATH));
  col=max(col,OBS*.7);ac=stage(col,pp,g,lx5,0.);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==300){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);vec2 dr=vec2(cos(ATH),sin(ATH))*.22*lx4;float fq=2.2+lx1*3.;float e=.004;
  float f0=y3sat(pp,fq,dr),fx=y3sat(pp+vec2(e,0.),fq,dr),fy=y3sat(pp+vec2(0.,e),fq,dr);vec3 nn=normalize(vec3(-(fx-f0)/e*.55,-(fy-f0)/e*.55,1.));
  vec3 Ld=normalize(vec3(-.7,.5,.45));vec3 H=normalize(Ld+vec3(0.,0.,1.));float dif=max(dot(nn,Ld),0.);float nh=max(dot(nn,H),0.);
  col+=vec3(.006,.09,.05)*(.3+2.2*dif*dif)*lx3+vec3(.01,.06,.04)*max(dot(nn,normalize(vec3(.6,-.3,.6))),0.)*lx3+vec3(.5,1.,.78)*pow(nh,10.)*.6*lx2*lx3+vec3(1.,.96,.88)*pow(nh,70.)*1.6*lx2*lx3;
  col+=bloom(pp,vec2(-1.1*a,.9),1.6,AMBER,.4,1.5)*.1*lx3;
  col=max(col,OBS*.7);ac=stage(col,pp,g,lx5,0.);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==301){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);vec3 fc=vec3(.006,.018,.012)+vec3(.02,.05,.03)*fbm(pp*1.2+seed);vec3 lg=vec3(0.);
  {vec2 lq=pp*1.6;vec2 li=floor(lq),lf=fract(lq);for(int k=0;k<9;k++){vec2 o=vec2(float(k-3*(k/3))-1.,float(k/3)-1.);vec2 id=li+o;if(h(id+.7)>lx2*.8)continue;vec2 cq=o+vec2(h(id+1.3),h(id+2.7));vec3 tc=xwarm(h(id+5.),.9)*(.8+.2*sin(ATH*2.+h(id)*30.));fc+=tc*xdisc(lf-cq,.08+.08*h(id+8.),.35+.5*lx3)*.9;lg+=tc*exp(-length(lf-cq)*3.5);}}
  for(int L0=0;L0<3;L0++){float fl=float(L0);float sc=(2.6-fl*.7)*(.7+lx1*.6);float bpx=(fl<.5?4.:fl>1.5?10.:0.)*lx3*1.6;float aa=PXL*sc*(1.+bpx);
  vec2 q=pp*sc+vec2(fl*5.3,fl*2.9)+vec2(cos(ATH+fl),sin(ATH+fl))*.02*lx4*(1.+fl);vec2 i0=floor(q),f0=fract(q);float cov=0.;vec3 nc=vec3(0.);
  for(int k=0;k<9;k++){vec2 o=vec2(float(k-3*(k/3))-1.,float(k/3)-1.);vec2 id=i0+o;if(h(id+fl*5.+.3)>.9)continue;
  float an=-.9+h(id+fl*3.)*1.8+3.14159*step(.5,h(id+11.));vec2 v=RT(an)*(f0-o-vec2(h(id+1.),h(id+2.)));
  float Lt=.9+.5*h(id+4.);float s=v.x,t=v.y;if(s<-.3||s>Lt+.3)continue;
  float tw=.6*smoothstep(.005+aa,max(.005-aa,0.),abs(t))*smoothstep(-.02,.02,s)*smoothstep(Lt,Lt-.05,s);
  float sd=t<0.?-1.:1.;float at=abs(t);float N=26.;float th0=.78+.25*h(id+7.);float best=0.;vec3 bcol=vec3(0.);
  for(int j=-1;j<=1;j++){float sb=s-at/tan(th0);float jj=floor(sb*N)+float(j);float s0=jj/N;if(s0<0.||s0>Lt)continue;
  float hj=h(vec2(jj,id.x*7.+id.y*13.+sd));float tn=th0+(hj-.5)*.35;float Ln=(.16+.07*h(vec2(jj+3.,id.y+sd)))*(.45+.55*smoothstep(Lt+.05,Lt*.6,s0));
  vec2 nd=vec2(cos(tn),sin(tn));vec2 rel=vec2(s-s0,at);float l=dot(rel,nd);float xc=rel.x*nd.y-rel.y*nd.x;
  float hw=.0095*(1.-.25*l/Ln)*smoothstep(Ln,Ln*.8,l);float cv=smoothstep(hw+aa,max(hw-aa,0.),abs(xc))*smoothstep(-aa,aa,l)*smoothstep(Ln+aa,Ln-aa,l);
  if(cv>best){best=cv;float xr=clamp(xc/max(hw,1e-4),-1.,1.);float facet=.5+.5*xr*(hj>.5?1.:-1.);
  float under=step(.62,hj)*exp(-pow((abs(xr)-.45)/.2,2.))*(1.-smoothstep(0.,4.,bpx));float spec=exp(-pow(xr/.3,2.))*pow(max(nd.y*sd*.6+.4,0.),3.);
  bcol=mix(vec3(.022,.075,.04),vec3(.085,.22,.11),facet*(.45+.55*l/Ln))+vec3(.3,.45,.4)*under*.3+(vec3(.12,.15,.12)+lg*.7)*spec*.4;}}
  float a1=max(best,tw);vec3 c1=best>=tw?bcol:vec3(.03,.035,.02);if(a1>cov){cov=a1;nc=c1;}}
  nc*=fl<.5?.5:fl>1.5?1.1:1.;nc+=lg*.1;fc=mix(fc,nc,cov);
  if(L0==0){vec2 lq=pp*2.3+3.1;vec2 li=floor(lq),lf=fract(lq);for(int k=0;k<9;k++){vec2 o=vec2(float(k-3*(k/3))-1.,float(k/3)-1.);vec2 id=li+o;if(h(id+2.7)>lx2*.55)continue;vec2 cq=o+vec2(h(id+1.1),h(id+2.2));vec3 tc=xwarm(h(id+6.),.9)*(.8+.2*sin(ATH*2.+h(id)*20.));fc+=tc*xdisc(lf-cq,.05+.05*h(id+8.),.25+.3*lx3)*.8;lg+=tc*exp(-length(lf-cq)*4.)*.7;}}}
  col+=fc*1.25;
  col=max(col,OBS*.7);ac=stage(col,pp,g,lx5,0.);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==302){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float hor=-.38;float sky=smoothstep(hor-.015,hor+.015,pp.y);float sp=.5+lx4*1.6;float K=1.+floor(lx4*2.+.5);vec3 au=vec3(0.);
  for(int k=0;k<3;k++){float fk=float(k);
  float yc=.02+fk*.19+(y3fb(vec2(pp.x*.32+fk*4.1,fk*2.),vec2(sp,0.),fk*3.)-.5)*.75+(y3fb(vec2(pp.x*1.3+fk*2.,fk),vec2(sp*2.5,0.),fk*5.+1.)-.5)*.12;
  float yb=.02+fk*.19+(y3fb(vec2((pp.x+.02)*.32+fk*4.1,fk*2.),vec2(sp,0.),fk*3.)-.5)*.75+(y3fb(vec2((pp.x+.02)*1.3+fk*2.,fk),vec2(sp*2.5,0.),fk*5.+1.)-.5)*.12;
  float fold=1.+.9*smoothstep(.4,2.5,abs(yb-yc)/.02);float above=pp.y-yc;float w=.22+lx2*.55;
  float cur=smoothstep(-.05-.1*lx2,.015,above)*exp(-max(above,0.)/(w*(.6+.3*fk)));
  float rays=.35+.65*smoothstep(.3,.8,y3fb(vec2(pp.x*(5.-lx2*2.5)+fk*7.+yc*2.,pp.y*.18),vec2(sp*4.,0.),fk*9.+3.));
  float wave=.55+.45*sin(pp.x*(1.6+fk*.4)-ATH*K+fk*2.1);
  vec3 c0=mix(vec3(.10,.95,.50),vec3(.85,.25,.65),smoothstep(.0,w*1.2,above));c0=mix(c0,vec3(.2,.6,1.),fk*.25);au+=c0*cur*rays*fold*wave*(.6-fk*.13);}
  au*=lx1;col+=mix(vec3(.01,.02,.05),vec3(.02,.05,.08),smoothstep(1.,hor,pp.y))*sky;col+=au*sky*.85;
  col+=vec3(.85,.9,1.)*(y3st(g,13.,.3,.5,1.)+y3st(g,23.,.5,.5,4.)*1.2)*sky*.45*(1.-clamp(length(au),0.,1.));
  float dep=clamp((hor-pp.y)/(1.+hor),0.,1.);vec3 sn=vec3(.05,.07,.11)*(.6+.4*fbm(vec2(pp.x*1.5,pp.y*6.)+seed));
  col+=(sn+vec3(.08,.45,.28)*lx1*.35*(1.-dep*.6)*(.6+.4*sin(pp.x*1.6-ATH*K)))*(1.-sky);col+=vec3(.7,1.,.85)*xglint(g,10.,lx3*.6,2.,4.)*(1.-sky)*(.3+lx1*.6)*(1.+6.*max(lx3-.5,0.));
  col+=vec3(.08,.35,.22)*exp(-abs(pp.y-hor)*7.)*lx1*.45;
  col=max(col,OBS*.7);ac=stage(col,pp,g,lx5,0.);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==303){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);vec2 S0=vec2(-1.35*a,1.2);vec2 dir=normalize(vec2(1.,-.62));vec2 dd=pp-S0;float al=dot(dd,dir);float cr=dot(dd,vec2(-dir.y,dir.x));
  float W=(.2+.2*lx2)+al*.11;float u=cr/W;float edg=.1+.09*al;float ins=smoothstep(1.+edg,1.-edg,abs(u))*smoothstep(-.1,.45,al);
  float mw=.045+.03*al;float mul=1.-.8*(exp(-pow((u-.36)/mw,2.))+exp(-pow((u+.36)/mw,2.)))-.4*exp(-pow(u/(mw*.8),2.));
  float fogv=y3fb(pp*vec2(1.2,1.8),vec2(-.45,.3),0.);float vol=ins*max(mul,0.)*exp(-al*.2)*(.5+.5*fogv);
  col+=vec3(.008,.014,.035)+vec3(.03,.05,.11)*(.4+.6*y3fb(pp*.9,vec2(-.3,.15),5.))*(.5+.5*smoothstep(-1.,1.,pp.y));
  col+=vec3(1.,.6,.3)*vol*lx2*.34;col+=bloom(pp,S0+dir*.1,1.1,AMBER,0.,1.)*lx2*.35;
  float gs=(sin(ATH)*.5+sin(ATH*2.+1.3)*.25)*.1*lx4;float wd=.3+lx4*1.1;
  float fl=y3fl(pp,14.,vec2(-wd*.4,3.),lx1*.55,1.1,.5,1.,gs*.6)*.35+y3fl(pp,9.,vec2(-wd*.5,3.),lx1*.5,1.6,.35,2.,gs*.8)*.55+y3fl(pp,6.,vec2(-wd*.6,3.),lx1*.45,2.4,.25,3.,gs)*.95
  +y3fl(pp,4.,vec2(-wd*.75,2.6),lx1*.4,5.,.5,4.,gs*1.3)*.7+y3fl(pp,2.6,vec2(-wd*.9,2.2),lx1*.35*lx3,13.,.8,5.,gs*1.6)*.4+y3fl(pp,1.7,vec2(-wd,2.),lx1*.3*lx3,28.,.9,6.,gs*2.)*.25;
  col+=(vec3(.45,.55,.8)*.1+vec3(1.,.78,.5)*vol*lx2*2.8)*fl;
  col=max(col,OBS*.7);ac=stage(col,pp,g,lx5,0.);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==304){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;float T=6.28318*APH;
  float yw=1.*el4*.6;vec3 tg=vec3(0.0,10.0,1.55);float CMS=1.;tg*=mix(1.,CMS,1.);vec3 r0=(vec3(0.0,-1.6,1.45)-vec3(0.0,10.0,1.55))*CMS;s2b_RO=tg+vec3(r0.x*cos(yw)-r0.y*sin(yw),r0.x*sin(yw)+r0.y*cos(yw),r0.z);s2b_CW=normalize(tg-s2b_RO);s2b_CU=normalize(cross(s2b_CW,vec3(0.,0.,1.)));s2b_CV=cross(s2b_CU,s2b_CW);s2b_GLD=normalize(-s2b_CW+vec3(0.,0.,.55));s2b_SH=fract(APH);s2b_RM=floor(clamp(el5,0.,2.)+.001);s2b_E5=el5;
  vec4 K=vec4(T,lx2,mix(.15,1.85,lx1),el3*2.);vec4 K2=vec4((fract(APH)*2.-1.)*(a+1.4),lx3*2.,lx4*2.,el2*2.);
  float EX=exp2(0.+(lx5-.5)*4.);float HZ=el1*2.;
  float sid0=s2b_id(pp);
  float EDG=(s2b_id(pp+vec2(.42,0.)*PXL)!=sid0||s2b_id(pp+vec2(-.21,.36)*PXL)!=sid0||s2b_id(pp+vec2(-.21,-.36)*PXL)!=sid0||1.>.5)?1.:0.;
  vec3 ACS=vec3(0.);float NSm=0.;
  for(int sI=0;sI<4;sI++){if(sI>0&&EDG<.5)break;vec2 q=pp+(sI==1?vec2(.42,0.):sI==2?vec2(-.21,.36):sI==3?vec2(-.21,-.36):vec2(0.))*PXL;
  vec3 acc=s2b_px(s2b_o(q),s2b_r(q),K,K2,HZ);
  vec3 cs=max(alAgx(acc*EX),vec3(0.));ACS+=cs;NSm+=1.;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}
  ac=ACS/NSm;ACN=NSm>1.5?NSm:0.;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==305){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;float T=6.28318*APH;
  float yw=1.*el4*.6;vec3 tg=vec3(0.0,4.0,1.6);float CMS=1.;tg*=mix(1.,CMS,1.);vec3 r0=(vec3(0.0,-4.4,1.6)-vec3(0.0,4.0,1.6))*CMS;s2c_RO=tg+vec3(r0.x*cos(yw)-r0.y*sin(yw),r0.x*sin(yw)+r0.y*cos(yw),r0.z);s2c_CW=normalize(tg-s2c_RO);s2c_CU=normalize(cross(s2c_CW,vec3(0.,0.,1.)));s2c_CV=cross(s2c_CU,s2c_CW);s2c_GLD=normalize(-s2c_CW+vec3(0.,0.,.55));s2c_SH=fract(APH);s2c_RM=floor(clamp(el5,0.,2.)+.001);s2c_E5=el5;
  vec4 K=vec4(T,lx2,mix(.15,1.85,lx1),el3*2.);vec4 K2=vec4((fract(APH)*2.-1.)*(a+1.4),lx3*2.,lx4*2.,el2*2.);
  float EX=exp2(0.+(lx5-.5)*4.);float HZ=el1*2.;
  float sid0=s2c_id(pp);
  float EDG=(s2c_id(pp+vec2(.42,0.)*PXL)!=sid0||s2c_id(pp+vec2(-.21,.36)*PXL)!=sid0||s2c_id(pp+vec2(-.21,-.36)*PXL)!=sid0||0.>.5)?1.:0.;
  vec3 ACS=vec3(0.);float NSm=0.;
  for(int sI=0;sI<4;sI++){if(sI>0&&EDG<.5)break;vec2 q=pp+(sI==1?vec2(.42,0.):sI==2?vec2(-.21,.36):sI==3?vec2(-.21,-.36):vec2(0.))*PXL;
  vec3 acc=s2c_px(s2c_o(q),s2c_r(q),K,K2,HZ);
  vec3 cs=max(alAgx(acc*EX),vec3(0.));ACS+=cs;NSm+=1.;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}
  ac=ACS/NSm;ACN=NSm>1.5?NSm:0.;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==306){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;float T=6.28318*APH;
  float yw=1.*el4*.6;vec3 tg=vec3(0.0,4.0,1.75);float CMS=1.;tg*=mix(1.,CMS,1.);vec3 r0=(vec3(0.0,-3.6,1.5)-vec3(0.0,4.0,1.75))*CMS;s2d_RO=tg+vec3(r0.x*cos(yw)-r0.y*sin(yw),r0.x*sin(yw)+r0.y*cos(yw),r0.z);s2d_CW=normalize(tg-s2d_RO);s2d_CU=normalize(cross(s2d_CW,vec3(0.,0.,1.)));s2d_CV=cross(s2d_CU,s2d_CW);s2d_GLD=normalize(-s2d_CW+vec3(0.,0.,.55));s2d_SH=fract(APH);s2d_RM=floor(clamp(el5,0.,2.)+.001);s2d_E5=el5;
  vec4 K=vec4(T,lx2,mix(.15,1.85,lx1),el3*2.);vec4 K2=vec4((fract(APH)*2.-1.)*(a+1.4),lx3*2.,lx4*2.,el2*2.);
  float EX=exp2(0.+(lx5-.5)*4.);float HZ=el1*2.;
  float sid0=s2d_id(pp);
  float EDG=(s2d_id(pp+vec2(.42,0.)*PXL)!=sid0||s2d_id(pp+vec2(-.21,.36)*PXL)!=sid0||s2d_id(pp+vec2(-.21,-.36)*PXL)!=sid0||0.>.5)?1.:0.;
  vec3 ACS=vec3(0.);float NSm=0.;
  for(int sI=0;sI<4;sI++){if(sI>0&&EDG<.5)break;vec2 q=pp+(sI==1?vec2(.42,0.):sI==2?vec2(-.21,.36):sI==3?vec2(-.21,-.36):vec2(0.))*PXL;
  vec3 acc=s2d_px(s2d_o(q),s2d_r(q),K,K2,HZ);
  vec3 cs=max(alAgx(acc*EX),vec3(0.));ACS+=cs;NSm+=1.;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}
  ac=ACS/NSm;ACN=NSm>1.5?NSm:0.;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==307){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;float T=6.28318*APH;
  float yw=0.*el4*.6;vec3 tg=vec3(0.0,0.0,2.1);float CMS=1.;tg*=mix(1.,CMS,1.);vec3 r0=(vec3(0.0,-3.1,2.1)-vec3(0.0,0.0,2.1))*CMS;s2i_RO=tg+vec3(r0.x*cos(yw)-r0.y*sin(yw),r0.x*sin(yw)+r0.y*cos(yw),r0.z);s2i_CW=normalize(tg-s2i_RO);s2i_CU=normalize(cross(s2i_CW,vec3(0.,0.,1.)));s2i_CV=cross(s2i_CU,s2i_CW);s2i_GLD=normalize(-s2i_CW+vec3(0.,0.,.55));s2i_SH=fract(APH);s2i_RM=floor(clamp(el5,0.,2.)+.001);s2i_E5=el5;
  vec4 K=vec4(T,lx2,mix(.15,1.85,lx1),el3*2.);vec4 K2=vec4((fract(APH)*2.-1.)*(a+1.4),lx3*2.,lx4*2.,el2*2.);
  float EX=exp2(0.+(lx5-.5)*4.);float HZ=el1*2.;
  float sid0=s2i_id(pp);
  float EDG=(s2i_id(pp+vec2(.42,0.)*PXL)!=sid0||s2i_id(pp+vec2(-.21,.36)*PXL)!=sid0||s2i_id(pp+vec2(-.21,-.36)*PXL)!=sid0||0.>.5)?1.:0.;
  vec3 ACS=vec3(0.);float NSm=0.;
  for(int sI=0;sI<4;sI++){if(sI>0&&EDG<.5)break;vec2 q=pp+(sI==1?vec2(.42,0.):sI==2?vec2(-.21,.36):sI==3?vec2(-.21,-.36):vec2(0.))*PXL;
  vec3 acc=s2i_px(s2i_o(q),s2i_r(q),K,K2,HZ);
  vec3 cs=max(alAgx(acc*EX),vec3(0.));ACS+=cs;NSm+=1.;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}
  ac=ACS/NSm;ACN=NSm>1.5?NSm:0.;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==308){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;float T=6.28318*APH;
  float yw=1.*el4*.6;vec3 tg=vec3(0.0,0.0,3.6);float CMS=1.;tg*=mix(1.,CMS,1.);vec3 r0=(vec3(0.0,-8.4,3.6)-vec3(0.0,0.0,3.6))*CMS;s2l_RO=tg+vec3(r0.x*cos(yw)-r0.y*sin(yw),r0.x*sin(yw)+r0.y*cos(yw),r0.z);s2l_CW=normalize(tg-s2l_RO);s2l_CU=normalize(cross(s2l_CW,vec3(0.,0.,1.)));s2l_CV=cross(s2l_CU,s2l_CW);s2l_GLD=normalize(-s2l_CW+vec3(0.,0.,.55));s2l_SH=fract(APH);s2l_RM=floor(clamp(el5,0.,2.)+.001);s2l_E5=el5;
  vec4 K=vec4(T,lx2,mix(.15,1.85,lx1),el3*2.);vec4 K2=vec4((fract(APH)*2.-1.)*(a+1.4),lx3*2.,lx4*2.,el2*2.);
  float EX=exp2(0.+(lx5-.5)*4.);float HZ=el1*2.;
  float sid0=s2l_id(pp);
  float EDG=(s2l_id(pp+vec2(.42,0.)*PXL)!=sid0||s2l_id(pp+vec2(-.21,.36)*PXL)!=sid0||s2l_id(pp+vec2(-.21,-.36)*PXL)!=sid0||0.>.5)?1.:0.;
  vec3 ACS=vec3(0.);float NSm=0.;
  for(int sI=0;sI<4;sI++){if(sI>0&&EDG<.5)break;vec2 q=pp+(sI==1?vec2(.42,0.):sI==2?vec2(-.21,.36):sI==3?vec2(-.21,-.36):vec2(0.))*PXL;
  vec3 acc=s2l_px(s2l_o(q),s2l_r(q),K,K2,HZ);
  vec3 cs=max(alAgx(acc*EX),vec3(0.));ACS+=cs;NSm+=1.;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}
  ac=ACS/NSm;ACN=NSm>1.5?NSm:0.;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==309){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;float T=6.28318*APH;
  float yw=0.*el4*.6;vec3 tg=vec3(0.0,6.0,2.1);float CMS=1.;tg*=mix(1.,CMS,1.);vec3 r0=(vec3(0.0,-3.2,1.6)-vec3(0.0,6.0,2.1))*CMS;s2o_RO=tg+vec3(r0.x*cos(yw)-r0.y*sin(yw),r0.x*sin(yw)+r0.y*cos(yw),r0.z);s2o_CW=normalize(tg-s2o_RO);s2o_CU=normalize(cross(s2o_CW,vec3(0.,0.,1.)));s2o_CV=cross(s2o_CU,s2o_CW);s2o_GLD=normalize(-s2o_CW+vec3(0.,0.,.55));s2o_SH=fract(APH);s2o_RM=floor(clamp(el5,0.,2.)+.001);s2o_E5=el5;
  vec4 K=vec4(T,lx2,mix(.15,1.85,lx1),el3*2.);vec4 K2=vec4((fract(APH)*2.-1.)*(a+1.4),lx3*2.,lx4*2.,el2*2.);
  float EX=exp2(0.+(lx5-.5)*4.);float HZ=el1*2.;
  float sid0=s2o_id(pp);
  float EDG=(s2o_id(pp+vec2(.42,0.)*PXL)!=sid0||s2o_id(pp+vec2(-.21,.36)*PXL)!=sid0||s2o_id(pp+vec2(-.21,-.36)*PXL)!=sid0||0.>.5)?1.:0.;
  vec3 ACS=vec3(0.);float NSm=0.;
  for(int sI=0;sI<4;sI++){if(sI>0&&EDG<.5)break;vec2 q=pp+(sI==1?vec2(.42,0.):sI==2?vec2(-.21,.36):sI==3?vec2(-.21,-.36):vec2(0.))*PXL;
  vec3 acc=s2o_px(s2o_o(q),s2o_r(q),K,K2,HZ);
  vec3 cs=max(alAgx(acc*EX),vec3(0.));ACS+=cs;NSm+=1.;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}
  ac=ACS/NSm;ACN=NSm>1.5?NSm:0.;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==310){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;float T=6.28318*APH;
  float yw=1.*el4*.6;vec3 tg=vec3(0.0,0.0,2.05);float CMS=clamp(max((arH+max(arW*clamp(arK,0.,1.),.2)+(clamp(floor(arN+.5),1.,8.)-1.)*.42+.25)/4.43,(arW+(clamp(floor(arN+.5),1.,8.)-1.)*.42+.2)/2.93),.45,2.6);tg*=mix(1.,CMS,1.);vec3 r0=(vec3(0.0,-7.2,1.25)-vec3(0.0,0.0,2.05))*CMS;s2q_RO=tg+vec3(r0.x*cos(yw)-r0.y*sin(yw),r0.x*sin(yw)+r0.y*cos(yw),r0.z);s2q_CW=normalize(tg-s2q_RO);s2q_CU=normalize(cross(s2q_CW,vec3(0.,0.,1.)));s2q_CV=cross(s2q_CU,s2q_CW);s2q_GLD=normalize(-s2q_CW+vec3(0.,0.,.55));s2q_SH=fract(APH);s2q_RM=floor(clamp(el5,0.,2.)+.001);s2q_E5=el5;
  vec4 K=vec4(T,lx2,mix(.15,1.85,lx1),el3*2.);vec4 K2=vec4((fract(APH)*2.-1.)*(a+1.4),lx3*2.,lx4*2.,el2*2.);
  float EX=exp2(0.+(lx5-.5)*4.);float HZ=el1*2.;
  float sid0=s2q_id(pp);
  float EDG=(s2q_id(pp+vec2(.42,0.)*PXL)!=sid0||s2q_id(pp+vec2(-.21,.36)*PXL)!=sid0||s2q_id(pp+vec2(-.21,-.36)*PXL)!=sid0||0.>.5)?1.:0.;
  vec3 ACS=vec3(0.);float NSm=0.;
  for(int sI=0;sI<4;sI++){if(sI>0&&EDG<.5)break;vec2 q=pp+(sI==1?vec2(.42,0.):sI==2?vec2(-.21,.36):sI==3?vec2(-.21,-.36):vec2(0.))*PXL;
  vec3 acc=s2q_px(s2q_o(q),s2q_r(q),K,K2,HZ);
  vec3 cs=max(alAgx(acc*EX),vec3(0.));ACS+=cs;NSm+=1.;if(sI==0)AC0=cs;else if(sI==1)AC1=cs;else if(sI==2)AC2=cs;else AC3=cs;}
  ac=ACS/NSm;ACN=NSm>1.5?NSm:0.;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==311){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=gl_FragCoord.xy*(1080./r.y);vec3 col=vec3(0.);float Pm=4.*a+4.;float dx=max(a-abs(pp.x),0.),dy=max(1.-abs(pp.y),0.);
  float dm=floor(el1+.5);float dir=dm>.5&&dm<1.5?-1.:1.;float Np=floor(lx3+.5);float sp=floor(lx5+.5);float T=APH*sp;float pat=floor(el3+.5);float tl=lx4;
  float th1=.003+lx1*.05;float gw=th1*5.+.04;float fog=.75+.5*fbm(pp*2.+seed);
  float uh=pp.y>0.?(pp.x+a)/Pm:(3.*a+2.-pp.x)/Pm;float uv=pp.x>0.?(2.*a+1.-pp.y)/Pm:(4.*a+3.+pp.y)/Pm;   // distance round the frame (clockwise from top left) of the nearest top/bottom and side edge
  float eh=abs(pp.x)/a,ev=abs(pp.y);   // 0 at the middle of an edge, 1 at its corners (Corners pattern)
  vec2 U=vec2(uh,uv),E=vec2(eh,ev);vec2 W=vec2(0.);
  for(int k=0;k<2;k++){float u=U[k];float wk;
  if(dm>1.5){float m=fract(u-a/Pm);u=min(m,1.-m)*2.;}   // Mirror: both halves run from top centre down to bottom centre
  float dd=dm>1.5?-1.:dir;
  if(pat<.5){float f=fract(u*Np-dd*T);float hw=.004*Np*(1.+lx1*2.);float L=mix(.08,.7,tl);float e=.02+lx1*.03;wk=smoothstep(1.-L-e,1.-L+e,f)*smoothstep(1.,1.-e*1.5,f)*1.5;}
  else if(pat<1.5){float N=Np*8.;float id=floor(u*N)-dd*floor(T*6.);float on=step(mod(id,6.),floor(tl*4.+.5));float fs=fract(u*N);wk=on*smoothstep(0.,.12,fs)*smoothstep(1.,.88,fs)*1.2;}
  else{float f=fract((1.-E[k])*Np*.5-T);float hw=.012*Np;float L=mix(.08,.7,tl);float e=.03;wk=smoothstep(1.-L-e,1.-L+e,f)*smoothstep(1.,1.-e,f)*1.5;}   // Corners: light pours out of the four corners toward the middle of each side
  W[k]=wk;}
  float ch=exp(-dy/th1),cv=exp(-dx/th1),gh=exp(-dy/gw)*fog,gv=exp(-dx/gw)*fog;
  float v=W.x*(ch*1.4+gh*lx2*.9)+W.y*(cv*1.4+gv*lx2*.9)+el2*(max(ch,cv)*.35+max(gh,gv)*lx2*.25);
  vec3 hue=vec3(1.,.42,.1);col+=hue*v+mix(hue,vec3(1.),.65)*v*v*.25;
  ac=agx(col);
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==312){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=pp;vec2 Q=gl_FragCoord.xy*(1080./r.y);float FR=floor(fract(APH)*120.);float SP=max(floor(el3+.5),1.);float T=6.283185*fract(APH)*SP;vec3 BG,IK;gzCW(el5,BG,IK);
  vec2 MO=vec2(.006,-.004)*el1*3.;vec2 F=zcc_f(g,T,lx1,lx2,lx3,el2,PXL,a);vec2 Fs=F;if(el1>.001)Fs=zcc_f(g+MO,T,lx1,lx2,lx3,el2,PXL,a);float mI=gzInk(F.x,Q,g,lx4);float mS=gzInk(Fs.x,Q+31.,g,lx4)*el1;
  vec3 col=F.y<0.&&dot(BG,vec3(.3,.59,.11))<.15?mix(BG,IK,-F.y*.75):BG*(1.+F.y);col=mix(col,mix(BG,IK,.25)*.8,mS*(1.-mI)*.8);col=mix(col,IK,mI);col=gzPaper(col,g,Q,FR,lx4,lx5);ac=col;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==313){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=pp;vec2 Q=gl_FragCoord.xy*(1080./r.y);float FR=floor(fract(APH)*120.);float SP=max(floor(el3+.5),1.);float T=6.283185*fract(APH)*SP;vec3 BG,IK;gzCW(el5,BG,IK);
  vec2 MO=vec2(.006,-.004)*el1*3.;vec2 F=zcd_f(g,T,lx1,lx2,lx3,el2,PXL,a);vec2 Fs=F;if(el1>.001)Fs=zcd_f(g+MO,T,lx1,lx2,lx3,el2,PXL,a);float mI=gzInk(F.x,Q,g,lx4);float mS=gzInk(Fs.x,Q+31.,g,lx4)*el1;
  vec3 col=F.y<0.&&dot(BG,vec3(.3,.59,.11))<.15?mix(BG,IK,-F.y*.75):BG*(1.+F.y);col=mix(col,mix(BG,IK,.25)*.8,mS*(1.-mI)*.8);col=mix(col,IK,mI);col=gzPaper(col,g,Q,FR,lx4,lx5);ac=col;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==314){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=pp;vec2 Q=gl_FragCoord.xy*(1080./r.y);float FR=floor(fract(APH)*120.);float SP=max(floor(el3+.5),1.);float T=6.283185*fract(APH)*SP;vec3 BG,IK;gzCW(el5,BG,IK);
  vec2 MO=vec2(.006,-.004)*el1*3.;vec2 F=zck_f(g,T,lx1,lx2,lx3,el2,PXL,a);vec2 Fs=F;if(el1>.001)Fs=zck_f(g+MO,T,lx1,lx2,lx3,el2,PXL,a);float mI=gzInk(F.x,Q,g,lx4);float mS=gzInk(Fs.x,Q+31.,g,lx4)*el1;
  vec3 col=F.y<0.&&dot(BG,vec3(.3,.59,.11))<.15?mix(BG,IK,-F.y*.75):BG*(1.+F.y);col=mix(col,mix(BG,IK,.25)*.8,mS*(1.-mI)*.8);col=mix(col,IK,mI);col=gzPaper(col,g,Q,FR,lx4,lx5);ac=col;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==315){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=pp;vec2 Q=gl_FragCoord.xy*(1080./r.y);float FR=floor(fract(APH)*120.);float SP=max(floor(el3+.5),1.);float T=6.283185*fract(APH)*SP;vec3 BG,IK;gzCW(el5,BG,IK);
  vec2 MO=vec2(.006,-.004)*el1*3.;vec2 F=zcp_f(g,T,lx1,lx2,lx3,el2,PXL,a);vec2 Fs=F;if(el1>.001)Fs=zcp_f(g+MO,T,lx1,lx2,lx3,el2,PXL,a);float mI=gzInk(F.x,Q,g,lx4);float mS=gzInk(Fs.x,Q+31.,g,lx4)*el1;
  vec3 col=F.y<0.&&dot(BG,vec3(.3,.59,.11))<.15?mix(BG,IK,-F.y*.75):BG*(1.+F.y);col=mix(col,mix(BG,IK,.25)*.8,mS*(1.-mI)*.8);col=mix(col,IK,mI);col=gzPaper(col,g,Q,FR,lx4,lx5);ac=col;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==316){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=pp;vec2 Q=gl_FragCoord.xy*(1080./r.y);float FR=floor(fract(APH)*120.);float SP=max(floor(el3+.5),1.);float T=6.283185*fract(APH)*SP;vec3 BG,IK;gz2CW(el5,BG,IK);
  vec2 MO=vec2(.006,-.004)*el1*3.;vec2 F=zna_f(g,T,lx1,lx2,lx3,el2,PXL,a);vec2 Fs=F;if(el1>.001)Fs=zna_f(g+MO,T,lx1,lx2,lx3,el2,PXL,a);float mI=gzInk(F.x,Q,g,lx4);float mS=gzInk(Fs.x,Q+31.,g,lx4)*el1;
  vec3 col=F.y<0.&&dot(BG,vec3(.3,.59,.11))<.15?mix(BG,IK,-F.y*.75):BG*(1.+F.y);col=mix(col,mix(BG,IK,.25)*.8,mS*(1.-mI)*.8);col=mix(col,IK,mI);col=gzPaper(col,g,Q,FR,lx4,lx5);ac=col;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==317){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=pp;vec2 Q=gl_FragCoord.xy*(1080./r.y);float FR=floor(fract(APH)*120.);float SP=max(floor(el3+.5),1.);float T=6.283185*fract(APH)*SP;vec3 BG,IK;gz2CW(el5,BG,IK);
  vec2 MO=vec2(.006,-.004)*el1*3.;vec2 F=zne_f(g,T,lx1,lx2,lx3,el2,PXL,a);vec2 Fs=F;if(el1>.001)Fs=zne_f(g+MO,T,lx1,lx2,lx3,el2,PXL,a);float mI=gzInk(F.x,Q,g,lx4);float mS=gzInk(Fs.x,Q+31.,g,lx4)*el1;
  vec3 col=F.y<0.&&dot(BG,vec3(.3,.59,.11))<.15?mix(BG,IK,-F.y*.75):BG*(1.+F.y);col=mix(col,mix(BG,IK,.25)*.8,mS*(1.-mI)*.8);col=mix(col,IK,mI);col=gzPaper(col,g,Q,FR,lx4,lx5);ac=col;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==318){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=pp;vec2 Q=gl_FragCoord.xy*(1080./r.y);float FR=floor(fract(APH)*120.);float SP=max(floor(el3+.5),1.);float T=6.283185*fract(APH)*SP;vec3 BG,IK;gz2CW(el5,BG,IK);
  vec2 MO=vec2(.006,-.004)*el1*3.;vec2 F=znf_f(g,T,lx1,lx2,lx3,el2,PXL,a);vec2 Fs=F;if(el1>.001)Fs=znf_f(g+MO,T,lx1,lx2,lx3,el2,PXL,a);float mI=gzInk(F.x,Q,g,lx4);float mS=gzInk(Fs.x,Q+31.,g,lx4)*el1;
  vec3 col=F.y<0.&&dot(BG,vec3(.3,.59,.11))<.15?mix(BG,IK,-F.y*.75):BG*(1.+F.y);col=mix(col,mix(BG,IK,.25)*.8,mS*(1.-mI)*.8);col=mix(col,IK,mI);col=gzPaper(col,g,Q,FR,lx4,lx5);ac=col;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==319){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=pp;vec2 Q=gl_FragCoord.xy*(1080./r.y);float FR=floor(fract(APH)*120.);float SP=max(floor(el3+.5),1.);float T=6.283185*fract(APH)*SP;vec3 BG,IK;gz2CW(el5,BG,IK);
  vec2 MO=vec2(.006,-.004)*el1*3.;vec2 F=znk_f(g,T,lx1,lx2,lx3,el2,PXL,a);vec2 Fs=F;if(el1>.001)Fs=znk_f(g+MO,T,lx1,lx2,lx3,el2,PXL,a);float mI=gzInk(F.x,Q,g,lx4);float mS=gzInk(Fs.x,Q+31.,g,lx4)*el1;
  vec3 col=F.y<0.&&dot(BG,vec3(.3,.59,.11))<.15?mix(BG,IK,-F.y*.75):BG*(1.+F.y);col=mix(col,mix(BG,IK,.25)*.8,mS*(1.-mI)*.8);col=mix(col,IK,mI);col=gzPaper(col,g,Q,FR,lx4,lx5);ac=col;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==320){vec2 pp=dyn(sp);pp-=vec2(shift*r.x/r.y,shiftY)*2.;pp=pp/(scale*RFIT());float PXL=2./r.y/(scale*RFIT());float PXK=540.*PXL;vec3 ac=vec3(0.);vec3 AC0=vec3(0.),AC1=vec3(0.),AC2=vec3(0.),AC3=vec3(0.);float ACN=0.;
  float a=r.x/r.y;vec2 g=pp;vec2 Q=gl_FragCoord.xy*(1080./r.y);float FR=floor(fract(APH)*120.);float SP=max(floor(el3+.5),1.);float T=6.283185*fract(APH)*SP;vec3 BG,IK;gz2CW(el5,BG,IK);
  vec2 MO=vec2(.006,-.004)*el1*3.;vec2 F=znn_f(g,T,lx1,lx2,lx3,el2,PXL,a);vec2 Fs=F;if(el1>.001)Fs=znn_f(g+MO,T,lx1,lx2,lx3,el2,PXL,a);float mI=gzInk(F.x,Q,g,lx4);float mS=gzInk(Fs.x,Q+31.,g,lx4)*el1;
  vec3 col=F.y<0.&&dot(BG,vec3(.3,.59,.11))<.15?mix(BG,IK,-F.y*.75):BG*(1.+F.y);col=mix(col,mix(BG,IK,.25)*.8,mS*(1.-mI)*.8);col=mix(col,IK,mI);col=gzPaper(col,g,Q,FR,lx4,lx5);ac=col;
  float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));float kr=clamp((lc+.02)/(l0+.02),0.,2.5);if(ACN>.5){vec3 cc=vec3(0.);for(int i=0;i<4;i++){if(float(i)>=ACN)break;vec3 ai=(i==0?AC0:i==1?AC1:i==2?AC2:AC3)*kr*glow;ai=ai/(1.+max(ai-1.,0.)*.6);cc+=(fcol>.5&&fcol<1.5)?xrc(ai,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ai,vec3(.299,.587,.114)),0.));}c=cc/ACN;}else{ac*=kr;ac*=glow;ac=ac/(1.+max(ac-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(ac,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(ac,vec3(.299,.587,.114)),0.));}}
 if(look==204){vec3 vr=vrgb(vcov((sp-vec2(shift*r.x/r.y,shiftY)*2.)/scale));float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));c=mix(vr*glow*clamp((lc+.02)/(l0+.02),0.,2.5),c,vtint);}
 if(finish==179){float a=fx4*.0174533;vec2 ax=vec2(cos(a),sin(a));vec3 n=normalize(vec3(ax*loc*1.3*(.4+fx5),1.));c=flLit(flSat(c,1.15),n,abs(loc)*2.,.4+fx5*1.4);c*=mix(.3,1.,smoothstep(.5,.5-3./r.y*fx1*.5,abs(loc)));}
 if(finish==180){float e=exp(-loc*60.);c=c*(1.-e*.6)+c3*e*fx5*.8;}
 if(finish==182){if(loc>.5){vec3 a=ramp(field(sp+vec2(fx5*.05,0.))*glow),b=ramp(field(sp-vec2(fx5*.05,0.))*glow);c=vec3(a.r,c.g,b.b);}}
 if(finish==183){vec2 sc=gl_FragCoord.xy/r;float ln=.5+.5*sin(sc.y*fx1*6.28318+TH*fx4);c*=mix(1.,.55+.75*ln,.8);float tri=fract(gl_FragCoord.x*(540./r.y)/2.);vec3 mk=vec3(smoothstep(.34,.1,abs(tri-.17)),smoothstep(.34,.1,abs(tri-.5)),smoothstep(.34,.1,abs(tri-.83)));c=mix(c,c*mk*2.6,fx2);c+=c*c*fx5*.7;c*=smoothstep(1.,.965,loc);}
 if(finish==184){float k=fx1*.5;vec2 cl=floor(p*k);c*=smoothstep(fx2*.62,fx2*.62-.14,loc)*1.5;vec2 pn=mod(cl,fx3);float seam=min(min(pn.x,pn.y),min(fx3-1.-pn.x,fx3-1.-pn.y));c*=1.-fx4*.5*step(seam,.5);float tw=h(cl+seed);c*=1.+fx5*2.5*step(.985,tw)*(.5+.5*sin(TH*2.+tw*40.));}
 if(finish==185){c*=smoothstep(fx2*.45,fx2*.45+.06,loc)*smoothstep(1.,.94,loc)*1.2;}
 if(finish==186){float tv=clamp(v+fx3*.4+sin(TH*fx5)*.1*step(.5,fx5),0.,1.);if(fx2>.01){tv=mix(tv,floor(tv*(4.+fx2*12.))/(4.+fx2*12.),fx2);}vec3 hv=mix(vec3(.02,.01,.12),vec3(.45,.03,.55),smoothstep(0.,.3,tv));hv=mix(hv,vec3(.95,.25,.1),smoothstep(.25,.55,tv));hv=mix(hv,vec3(1.,.8,.2),smoothstep(.5,.8,tv));hv=mix(hv,vec3(1.,1.,.92),smoothstep(.78,1.,tv));c=mix(c,mix(hv,c,fx4),fx1);}
 if(finish==187){float a=fx3*.0174533;float u=dot(p,vec2(cos(a),sin(a)))*fx2+v*fx2*1.6+fbm(p*2.+seed)*fx4*2.-TH*fx5/6.28318;vec3 ho=.55+.45*cos(6.28318*(u+vec3(0.,.33,.67)));float lum=dot(c,vec3(.299,.587,.114));c=mix(c,ho*(.2+1.2*lum),fx1);}
 if(finish==188){float a=fx2*.0174533+sin(TH)*fx3*1.5;vec2 e=vec2(cos(a),sin(a))*fx1*.1+p*fx4*fx1*.12;float vr=field(sp+e)*glow,vb=field(sp-e)*glow;vec3 ms=vec3(clamp(vr,0.,1.),clamp(v,0.,1.),clamp(vb,0.,1.));vec3 cr=ramp(vr),cb=ramp(vb);vec3 kp=vec3(cr.r,c.g,cb.b);c=mix(ms*(c3*.35+.8),kp,fx5);}
 if(finish==189){float a=fx4*.0174533;float u=dot(p,vec2(-sin(a),cos(a)))*fx1*.5+clamp(v,0.,1.2)*fx2*7.-PH()*fx5;float l=abs(fract(u)-.5)*2.;float t=clamp(v,0.,1.)*fx3*1.15+.02;float mk=smoothstep(t+.1,t-.1,l);c=mix(c0*.7,ramp(min(v*1.2+.18,1.)),mk);}
 if(finish==190){vec2 gp=floor(gl_FragCoord.xy*(540./r.y)/fx1)+floor(PH()*fx5)*vec2(3.,1.);float b=0.,sc=.25;vec2 m0=mod(gp,4.);vec2 m2=floor(m0/2.),m1=m0-m2*2.;float bb=(mod(m1.x+m1.y*3.,4.)==0.?0.:mod(m1.x+m1.y*3.,4.)==3.?2.:mod(m1.x+m1.y*3.,4.)==2.?3.:1.)*4.+(mod(m2.x+m2.y*3.,4.)==0.?0.:mod(m2.x+m2.y*3.,4.)==3.?2.:mod(m2.x+m2.y*3.,4.)==2.?3.:1.);b=(bb+.5)/16.-.5;float tv=clamp((v-.5)*(1.+fx4*2.)+.5,0.,1.);float qv=floor(tv*(fx2-1.)+b+.5)/(fx2-1.);c=mix(ramp(clamp(qv,0.,1.)),c,fx3);}
 if(finish==191){float k=fx1*.5;vec2 cl=floor(p*k*vec2(.68,1.)),g=fract(p*k*vec2(.68,1.));float tq=floor(PH()*fx3);float id=h(cl+tq*.73*step(.5,h(cl+7.)));vec2 q=(g-.5)/(.5*fx2)*vec2(1.,1.);float bx=step(abs(q.x),.82)*step(abs(q.y),.86);vec2 gb=floor((q+1.)*vec2(1.5,2.5));float px=step(.42,h(gb+floor(id*53.)))*bx;float tv=clamp(v,0.,1.);float th0=1.-tv*1.25;px*=step(th0,id*.5+.5);c=mix(mix(c0*.8,ramp(min(tv*1.25+.2,1.)),px)+ramp(tv)*fx5,c,fx4);}
 if(finish==192){float qv=v*fx1+fx4;float fq=fract(qv),iq=floor(qv);float st=(iq+smoothstep(.5-fx3*.5-.02,.5+fx3*.5+.02,fq))/fx1;float ed=exp(-pow(min(fq,1.-fq)*fx1*2.4,2.));c=ramp(st);c+=c3*ed*fx2*.45*clamp(v*1.6,0.,1.);c+=ramp(min(st+.2,1.))*fx5*.35*st;}
 if(finish==193){float a=fx2*.0174533+sin(TH+p.x*1.3)*fx4*.5;vec2 dr=vec2(cos(a),sin(a))*fx1*.11;float acc=v,wt=1.;for(int i=1;i<8;i++){float fi=float(i);float k=exp(-fi*fx3*.42);acc+=field(sp+dr*fi)*glow*k;wt+=k;}c=mix(ramp(acc/wt*1.06),c,fx5);}
 if(finish==194){vec2 ct=vec2(fx3,fx4);float acc=v,wt=1.;for(int i=1;i<8;i++){float fi=float(i);float k=fi*fx1*.045;float an=k*fx2*2.+sin(TH)*fx1*fx2*.2;vec2 q=(sp-ct)*(1.-k);q=mat2(cos(an),-sin(an),sin(an),cos(an))*q;acc+=field(q+ct)*glow*(1.-fi*.08);wt+=1.-fi*.08;}c=mix(ramp(acc/wt*1.12),c,fx5);}
 if(finish==195){float T0=LTH;vec3 ec=c;for(int i=1;i<7;i++){float fi=float(i);if(fi>fx1)break;LTH=T0-fi*fx2*.22;float ve=field(sp)*glow*pow(1.-fx3*.8,fi);vec3 ce=ramp(ve);ce=mix(ce,ce*mix(vec3(1.),c3*1.3,fi/fx1),fx4);ec=mix(max(ec,ce),ec+ce*.6,fx5);}LTH=T0;c=ec;}
 if(finish==196){c*=1.-fx5*.55*pow(abs(loc-.5)*2.,3.);c+=c*fx5*.35*exp(-pow((loc-.2)*8.,2.));}
 if(finish==197){c+=c3*fx5*.4*smoothstep(.8,2.8,loc)+c*fx5*.15*loc;}
 if(finish==198){float a=r.x/r.y;float w=2.*a/fx1;float id=floor((p.x+a)/w);vec2 q=vec2(p.x+a-(id+.5)*w,p.y);float ga=fx2*.25;vec2 hb=vec2(w*.5-ga,1.-ga);float d=rbox(q,hb,min(hb.x,hb.y)*fx3+.003);float m=smoothstep(.004,-.004,d);if(m>.001){vec2 tp=vec2(h(gl_FragCoord.xy*.73),h(gl_FragCoord.xy*.31+4.))-.5;float bl=(field(sp+tp*fx4*.2)+field(sp-tp.yx*fx4*.16)+field(sp+tp.yx*vec2(-1.,1.)*fx4*.12)+v/glow)*.25*glow;vec3 fc=ramp(bl*1.04);fc=flSlabP(fc,q,hb,.05+fx5*.12,min(hb.x,hb.y)*fx3+.003,2.5/r.y,.4+fx5*1.4,11.,.5,.55);c=mix(c*.06,fc,clamp(m*1.6,0.,1.));}else c*=.06;}
 if(finish==199){float a=r.x/r.y;float wd=2.*a/fx5;float id=floor((p.x+a)/wd);float x=p.x+a-(id+.5)*wd;float yb=-.9;float top=yb+fx2*2.;float d=p.y>top?length(vec2(x,p.y-top))-fx1:max(abs(x)-fx1,yb-p.y);float L=flLum(c);c=mix(c0*.25+c2*.45*exp(-max(d,0.)*6.5)*fx3,c,smoothstep(.005,-.005,d))+flTw(c+c3*.15)*exp(-abs(d)*(90.-fx4*60.))*fx4*.7*(.45+L);}
 if(finish==200){vec2 sy=p;if(p.y<fx4)sy.y=2.*fx4-p.y;vec2 q=sy-vec2(0.,fx4+fx2);float d=rbox(q,vec2(fx1,fx2),.012);float m=smoothstep(.005,-.005,d);vec3 gw=ramp(min(field(vec2(0.,fx4+fx2))*glow,1.))*exp(-max(d,0.)*(9.-fx3*7.))*fx3;c=flSlab(c,q,vec2(fx1,fx2),.035,.012,2.5/r.y,.9)*m+gw*(1.-m)+c0*.25*(1.-m);if(p.y<fx4)c*=exp((p.y-fx4)*3.5)*fx5;}
 if(finish==201){c*=smoothstep(1.005,.99,loc);c+=c0*.3;if(p.y<fx4)c*=exp((p.y-fx4)*4.)*fx5;}
 if(finish==202){c*=smoothstep(1.005,.985,loc);c+=c0*.2;float fy=-fx2-.04;if(p.y<fy)c+=ramp(.45)*fx4*.5*exp((p.y-fy)*5.)*exp(-p.x*p.x*.8);}
 if(finish==203){float fr=fract(loc);float dp=floor(loc*.5+.25);c*=1.-exp(-fr*(26.-fx2*20.))*.75*fx2-.0;c*=pow(1.-fx5*.75,dp);}
 if(finish==204){vec2 cc=C(1.)*fx4;vec2 q=vec2(fbm(p*fx1+cc+seed),fbm(p*fx1-cc+seed+5.));float sk=fbm(p*fx1*1.3+q*2.2);float mk=smoothstep(fx2-.03-fx3*.2,fx2+.03+fx3*.2,sk);c=mix(c0*.35,c,mk)+c3*exp(-pow((sk-fx2)/(.012+fx3*.04),2.))*fx5*.55;}
 if(finish==205){float e=abs(fract(v*4.+loc*.7)-.5);c*=1.-fx4*.65*smoothstep(.1,0.,e);c=mix(c,c3*.92+c*.25,fx3*(1.-clamp(v*1.3,0.,1.)));}
 if(finish==206){float a=r.x/r.y;vec2 q=p/vec2(a,1.);float dg=max(abs(q.x),abs(q.y));float nz=fbm(p*fx4+C(1.)*.45+seed);float amt=fx1*(.72+.28*sin(TH*fx5+nz*3.)*step(.5,fx5));float bn=dg+nz*.55-1.25+amt*.95;float e=smoothstep(0.,.03+fx2*.28,bn);vec3 hot=mix(vec3(1.,.42,.1),vec3(1.,.92,.68),exp(-bn*bn*90.));c=mix(c,vec3(.015,.005,.002),smoothstep(.1,.55,bn));c+=hot*e*exp(-bn*(9.-fx3*6.))*fx3*1.15;}
 if(finish==207){vec2 e=vec2(.012,0.);float gx=field(sp+e)*glow-v,gy=field(sp+e.yx)*glow-v;float ed=clamp(length(vec2(gx,gy))*16.,0.,1.);float a=fx4*.0174533;float u=dot(p,vec2(cos(a),sin(a)));float band=fx3<.5?1.:exp(-pow((fract(u*.25+PH()*fx3)-.5)/(.05+fx2*.28),2.));c=c*mix(1.,.28,1.-fx5)+mix(c2,c3,ed)*ed*band*fx1*1.5+c*band*fx1*.3;}
 if(finish==208){float a1=sin(TH)*fx4*.06;vec2 pa=mat2(cos(a1),-sin(a1),sin(a1),cos(a1))*p;float g1=mix(p.x,length(p),fx5),g2=mix(pa.x,length(pa+vec2(fx2*.3,0.)),fx5);float l1=.5+.5*sin(g1*fx1*3.14159);float l2=.5+.5*sin((g2+fx2*.04)*(fx1*(1.+fx2*.08))*3.14159);float mo=l1*l2;c=mix(c,c*mo*2.4+flTw(c)*mo*mo*.12*(.2+flLum(c)*1.5),fx3);}
 if(finish==209){float a=r.x/r.y;c*=smoothstep(fx2*a+.05,fx2*a-.05,abs(loc));}
 if(finish==210){vec2 sg=gl_FragCoord.xy*(1080./r.y);float sa=r.x/r.y; vec3 hb=bloom(p00,vec2(-.62*sa+EO(APH)*.1,.55),.95,AMBER,.3,1.4)+bloom(p00,vec2(.72*sa+EO(APH+.33)*.08,-.1),1.,INDIGO,-.2,1.3)*.85+bloom(p00,vec2(EO(APH+.66)*.1,-.62),.7,WARM,0.,1.8)*.5;hb*=hz(p00,.6);c=c+hb*fx1*.5*(1.-c*.5); float sm=smoke(p00,.5,0.);c=mix(c,c*.3+INDIGO*.045+AMBER*.02,sm*fx2*.85); float gl0=dot(c,vec3(.299,.587,.114));vec3 tc=mix(INDIGO,mix(AMBER,WARM,smoothstep(.5,1.,gl0)),smoothstep(.05,.55,gl0));c=mix(c,tc*(gl0/max(dot(tc,vec3(.299,.587,.114)),1e-3)),fx3*.6); c*=scan(sg,fx4,2.4);c=max(c,OBS*1.2*(1.-smoothstep(.6,1.8,length(p00*vec2(1./max(sa,1.),1.)))*.35)); float gn=fgrain(sg,floor(ATH*8.))-.5;float gl=dot(c,vec3(.299,.587,.114));c+=gn*fx5*(.08+.5*(1.-abs(gl*2.-1.)));}
 if(finish==211){float sa=r.x/r.y;vec3 ac=mix(AMBER,WARM,fx3*.6);float H=hz(p00,fx2); vec3 hb=bloom(p00,vec2(-.62*sa+EO(APH)*.14*fx2,.55+EO(APH*2.+.05)*.05*fx2),.95,ac,.3,1.4)+bloom(p00,vec2(.72*sa+EO(APH+.33)*.1*fx2,-.1),1.,INDIGO,-.2,1.3)*fx4*1.4+bloom(p00,vec2(EO(APH+.66)*.12*fx2,-.62),.7,WARM,0.,1.8)*.5; hb*=mix(1.,H*1.3,fx5);c=c+hb*fx1*.6*(1.-c*.5);c=max(c,OBS);}
 if(finish==212){vec2 q=p00*mix(1.5,.7,fx5);float sm=smoke(q,fx2,0.);float lt=smokeLit(q,fx2,0.); vec3 inkc=mix(mix(INKI,INKA,smoothstep(.2,.6,fx3)),INKC,smoothstep(.7,1.,fx3)); c=mix(c,c*.25+inkc*.09+AMBER*max(lt,0.)*.12*fx4,sm*fx1*.9);c=max(c,OBS);}
 if(finish==213){float gl0=dot(c,vec3(.299,.587,.114));vec3 sh=mix(vec3(gl0),INDIGO,fx2),hi=mix(vec3(1.),mix(AMBER,WARM,smoothstep(.5,1.,gl0)),fx3); vec3 tc=mix(sh,hi,smoothstep(.05,.55,gl0));vec3 gr=tc*(gl0/max(dot(tc,vec3(.299,.587,.114)),1e-3));c=mix(c,gr,fx1); c=mix(c,(c-.5)*(1.+fx4*.8)+.5,fx4>.001?1.:0.);c=max(c,OBS*fx5*1.2);}
 if(finish==214){vec2 sg=gl_FragCoord.xy*(1080./r.y);float sa=r.x/r.y;float e=length(p00*vec2(1./sa,1.)); if(fx4>.001){vec2 o=vec2(fx4*.006*e,0.);vec3 ca=ramp(field(sp+o)*glow),cb=ramp(field(sp-o)*glow);c=vec3(ca.r,c.g,cb.b);} c*=scan(sg,fx1,mix(1.6,3.6,fx2));float roll=(ES(APH*2.)*2.-1.)*1.3;c+=WARM*exp(-abs(p00.y-roll)*5.)*fx3*.2*smoothstep(.0,.15,fract(APH*2.))*smoothstep(1.,.85,fract(APH*2.)); c*=1.-smoothstep(.5,1.6,e)*fx5*.6;c=max(c,OBS);}
 if(finish==215){vec2 sg=gl_FragCoord.xy*(1080./r.y)*mix(1.4,.5,fx2);float gn=fgrain(sg,floor(ATH*mix(2.,12.,fx3)))-.5;float gl=dot(c,vec3(.299,.587,.114)); c=max(c,OBS*fx5*1.2);c+=gn*fx1*mix(.3,.08+.5*(1.-abs(gl*2.-1.)),fx4);}
 if(finish==216){vec2 sg=gl_FragCoord.xy*(1080./r.y);float sa=r.x/r.y;vec2 hf=vec2(mix(.35,1.,fx1)*sa,mix(.15,.6,fx2));float d=panel(p00,vec2(0.),hf,.05);float pm=smoothstep(.006,-.006,d); vec3 bl=c;for(int i=0;i<4;i++){float fi=float(i);vec2 o=vec2(cos(fi*1.57),sin(fi*1.57))*.03*fx3;bl+=ramp(field(sp+o)*glow);}bl/=5.; vec3 gls=mix(c,bl,fx3)*.75+WARM*.05+WARM*.02*fbm(sg*.03+seed);gls*=scan(sg,fx5,2.4);gls+=WARM*(h(sg*.5+floor(ATH*8.))-.5)*.04;gls+=WARM*exp(-max(-d,0.)*9.)*.08*fx4; c=mix(c,gls,pm)+WARM*smoothstep(.005,0.,abs(d))*.45*(.6+.4*fx4)+mix(AMBER,INDIGO,smoothstep(-.6*sa,.6*sa,p00.x))*exp(-abs(d)*7.)*fx4*.35*(1.-pm);c=max(c,OBS);}
 if(finish==217){float k=fx1*.5;vec2 Q=p*k,i0=floor(Q),f=fract(Q);float d1=9.,d2=9.;vec2 bs=vec2(0.);for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 b=vec2(float(x),float(y));vec2 o=vec2(h(i0+b),h(i0+b+11.3))*.8+.1;float d=length(b+o-f);if(d<d1){d2=d1;d1=d;bs=i0+b+o;}else if(d<d2)d2=d;}float e=d2-d1,pv=h(bs*1.7+seed),L=dot(c,vec3(.299,.587,.114));vec3 wg=mix(vec3(.9,.94,1.),vec3(1.,.95,.86),clamp(fx4+(pv-.5)*.45,0.,1.));float an=pv*6.2832;vec2 dq=vec2(cos(an)*p.x+sin(an)*p.y,cos(an)*p.y-sin(an)*p.x)*fx1;float tex=mix(1.,.8+.4*(sn(vec2(dq.x*.9,dq.y*7.)+bs*3.)*.6+sn(dq*3.1+bs)*.4),.5+.5*fx5);vec3 g=wg*pow(clamp(L*1.2,0.,1.2),.85)*(.84+.32*pv)*tex*(.75+.5*fx3*(1.-smoothstep(0.,.7,d1)));g*=.7+.3*smoothstep(.0,.25,e);float lw=.01+fx2*.07,aa=max(.008,4.*k/r.y),gL=dot(g,vec3(.299,.587,.114));float m=1.-smoothstep(lw,lw+aa,e);float rid=exp(-pow((e-lw*.4)/(lw*.22+.003),2.));c=mix(g,vec3(.022,.024,.028)+vec3(.1,.095,.09)*rid*(.15+.85*min(gL*2.5,1.))+g*.2*smoothstep(0.,lw+aa,e),m);}
 if(dfAmt<.999||dfPulse>.001){float am=clamp(dfAmt-dfPulse*(.5-.5*cos(th)),0.,1.);c=mix(ramp(field(p00)*glow),c,am);}
 if(dySplit>.001){float R0=dyRate*th;vec2 e0=vec2(cos(R0),sin(R0))*dySplit*.035;vec3 ca=ramp(field(sp+e0)*glow),cb=ramp(field(sp-e0)*glow),c9=ramp(vvC);c=vec3(c.r+ca.r-c9.r,c.g,c.b+cb.b-c9.b);c=max(c,0.);}
 if(dyHue>.001||dyHueW>.001){float R0=dyRate*th;c=max(hueR(c,sin(R0)*dyHue*3.14159+sin(R0+p00.x*1.6+p00.y)*dyHueW*2.2),0.);}
 if(tintAmt>.001){vec3 tint=vec3(tintR,tintG,tintB);float tl=dot(c,vec3(.2126,.7152,.0722));vec3 tc=tint*tl/max(dot(tint,vec3(.2126,.7152,.0722)),.25);c=mix(c,min(tc,1.),tintAmt);}
 if(ocOn>.5){vec3 h=ocHSV(max(c,0.));float dh=0.,sm=0.,lm=0.,km=0.,mm=0.;{float d=fract(h.x-ocC0+.5)-.5;float w=(ocN>0.5)?(d<0.?max(1.+d/max(ocWl0,1e-3),0.):max(1.-d/max(ocWr0,1e-3),0.)):0.;dh+=w*ocH0;sm+=w*(ocS0-1.);lm+=w*(ocL0-1.);km+=w*(ocK0-1.);mm+=w*ocM0;}{float d=fract(h.x-ocC1+.5)-.5;float w=(ocN>1.5)?(d<0.?max(1.+d/max(ocWl1,1e-3),0.):max(1.-d/max(ocWr1,1e-3),0.)):0.;dh+=w*ocH1;sm+=w*(ocS1-1.);lm+=w*(ocL1-1.);km+=w*(ocK1-1.);mm+=w*ocM1;}{float d=fract(h.x-ocC2+.5)-.5;float w=(ocN>2.5)?(d<0.?max(1.+d/max(ocWl2,1e-3),0.):max(1.-d/max(ocWr2,1e-3),0.)):0.;dh+=w*ocH2;sm+=w*(ocS2-1.);lm+=w*(ocL2-1.);km+=w*(ocK2-1.);mm+=w*ocM2;}{float d=fract(h.x-ocC3+.5)-.5;float w=(ocN>3.5)?(d<0.?max(1.+d/max(ocWl3,1e-3),0.):max(1.-d/max(ocWr3,1e-3),0.)):0.;dh+=w*ocH3;sm+=w*(ocS3-1.);lm+=w*(ocL3-1.);km+=w*(ocK3-1.);mm+=w*ocM3;}{float d=fract(h.x-ocC4+.5)-.5;float w=(ocN>4.5)?(d<0.?max(1.+d/max(ocWl4,1e-3),0.):max(1.-d/max(ocWr4,1e-3),0.)):0.;dh+=w*ocH4;sm+=w*(ocS4-1.);lm+=w*(ocL4-1.);km+=w*(ocK4-1.);mm+=w*ocM4;}{float d=fract(h.x-ocC5+.5)-.5;float w=(ocN>5.5)?(d<0.?max(1.+d/max(ocWl5,1e-3),0.):max(1.-d/max(ocWr5,1e-3),0.)):0.;dh+=w*ocH5;sm+=w*(ocS5-1.);lm+=w*(ocL5-1.);km+=w*(ocK5-1.);mm+=w*ocM5;}float k=smoothstep(.04,.25,h.y);h.x=fract(h.x+dh*k*.5);h.y=clamp(h.y*(1.+sm*k),0.,1.);h.z=max(mm+(h.z-mm)*(1.+km*k),0.)*(1.+lm*k);c=ocRGB(h);}
 c*=mix(1.,clamp(1.15-.45*pow(length(uv-.5)*1.6,1.8),.15,1.),dark);
 gl_FragColor=vec4(c,1.);}