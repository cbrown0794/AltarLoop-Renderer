precision highp float;
#define AL_LN7731 1
float alq(vec2 p){return fract(sin(dot(p,vec2(12.9271,71.3417)))*725530.894);}
uniform vec2 r; uniform float th; const int look=7;const int finish=1; uniform vec3 c0, c1, c2, c3; uniform float p1, p2; uniform float tintR, tintG, tintB, tintAmt;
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
return p;
}
vec2 finDyn(vec2 p){
float R=dfRate*th;vec2 c1=vec2(cos(R)*.85+cos(2.*R+1.1)*.15,sin(R)*.85+sin(2.*R+1.1)*.15);float l;
float cm=.5-.5*cos(th);vec2 cd=vec2(cos(seed*2.4+2.2),sin(seed*2.4+2.2));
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
 if(look==7){float num=0.,den=0.;for(int i=0;i<8;i++){if(float(i)>=meshN)break;float fi=float(i);
  vec2 c=vec2(sin(fi*2.3+seed)*1.3,cos(fi*1.9+seed*1.3)*.75)+vec2(cos(TH+fi*1.7),sin(TH+fi*2.2))*.35*FL*amp;
  float d2=dot(p-c,p-c);float w=1./(d2*d2*4.+meshSoft*.05+.001);num+=w*fract(fi*.618+.15);den+=w;}
  return num/den+warp*.08*(fbm(p*2.+S+o)-.5);}
 float br=.92+.08*cos(TH);
 if(look==63||look==64){vec2 c1=vec2(0.,-lx1*.12),b1=vec2(lx2,lx1),c2=vec2(0.,lx1*.38),b2=vec2(lx1*.62,lx2);
  if(look==64){float d=min(rbox(p-c1,b1,.004),rbox(p-c2,b2,.004));return d<0.?.03:(exp(-d/(.04+lx3*.4))*.9*br+exp(-d*.8)*.06);}
  vec2 e1=abs(p-c1)-b1,e2=abs(p-c2)-b2;float d=min(length(max(e1,0.))+min(max(e1.x,e1.y),0.),length(max(e2,0.))+min(max(e2.x,e2.y),0.));
  vec2 q=p-c2;float rr=length(q),an=atan(q.y,q.x),dd=max(d,0.),body=smoothstep(.014,-.014,d);
  float glow=exp(-dd*dd/pow(.07+lx3*.3,2.))*.32+exp(-dd/(.25+lx3*1.1))*.13;
  float hz=fbm(p*1.3+vec2(cos(TH),sin(TH))*.35);float ry=smoothstep(.3,1.,.5+.5*sin(an*9.+hz*3.))*smoothstep(.35,.75,hz);
  float rays=ry*exp(-rr*(2.2-lx3*1.2)/lx1)*(.08+lx3*.35)*(1.-body);
  return mix(.02+.04*exp(-rr*1.2)*(.6+.8*hz)+(glow+rays)*br,(.9+.1*exp(-rr*3./lx1))*br,body);}
 vec2 q=p-vec2(0.,rayOrigin);float a=atan(q.x,q.y),d=length(q);float rays=fbm(vec2(a*rayCount,d*.5)+S+o*.6+warp*.3*fbm(p+S+o2));return smoothstep(.35,.85,rays)*exp(-d*rayLen)*1.5+exp(-d*1.3)*.55;
}
float field(vec2 p){float t0=TH;float mv=(look==3||look==5||look==6||look==8||look==9||look==29||look==30||look==32||look==35||look==37||look==44||look==47||look==59||look==60||look==61||look==62||look==63||look==68||look==69||look==73||look==77||look==92||look==102||look==103||look==109||look==115||look==116||look==118||look==120||look==126||look==130||look==205||look==206||look==207||look==211||look==215||look==219||look==225||look==227||look==228||look==232)?flow:1.;TH=LTH*mv;float v0=fieldL(p);if(look==13||look==34||look==46||look==81||look==93||look==118||look==123||look==131||look==152||look==165||look==170||abs(mv-1.)>.001){float k=smoothstep(5.3407,6.28318,th);if(k>0.){TH=(LTH-6.28318*cyc)*mv;v0=mix(v0,fieldL(p),k);}}TH=t0;return v0;}
void main(){
 LTH=th*cyc; DTH=th; TH=dfMotion>.5?LTH*dfMotion:1.3; vec2 uv=gl_FragCoord.xy/r, p=(gl_FragCoord.xy-.5*r)/r.y*2.; vec2 sp=p, p00=p; p=finDyn(p); float loc=0.; vec2 sp2=p;float rw=1.;float rdF=0.,rdE=-1.;
 if(finish==1){vec2 ax=vec2(cos(angle),sin(angle));float u=dot(p,ax);
  if(reedShape>2.5){u=p.x/(1.+(p.y+1.2)*.24);ax=vec2(1.,0.);}else if(reedShape>1.5){vec2 q=p-vec2(0.,-1.15);u=length(q);ax=u>1e-4?q/u:vec2(0.);}else if(reedShape>.5){u=length(p);ax=u>1e-4?p/u:vec2(0.);}if(rdMo>1.5&&abs(reedShape-2.)>.5){float rs=floor(rdSs+.5);float W=rs<4.5?max(rs,1.):rs<5.5?6.:8.;u+=(rdMo>2.5?-1.:1.)*DTH/6.28318*W*2./reeds;}loc=fract(u*reeds*.5+.5)-.5;if(rdMo>.5&&rdMo<1.5&&abs(reedShape-2.)>.5){rdF=(.5-.5*cos(DTH*max(floor(rdFs+.5),1.)+floor(u*reeds*.5+.5)*.45))*rdAm;float cs=max(1.-.6*rdF,.08);rdE=abs(loc)-.5*cs;loc=clamp(loc/cs,-.5,.5);}float rsh=refract*(7./reeds)*1.4;sp+=ax*loc*rsh;sp2=sp-ax*sign(loc)*rsh;rw=clamp(.5+(.5-abs(loc))*r.y/reeds,0.,1.);}
 float v=field(sp);float AAN=0.,AA0=0.,AA1=0.,AA2=0.,AA3=0.;if(look==60||look==232||look==9||look==77||look==206||look==207||look==75||look==109||look==62||look==227||look==211||look==47||look==205||look==130||look==102||look==213||look==94||look==116||look==115||look==44){float pz=2./r.y;AA0=field(sp+vec2(.25,.75)*pz);AA1=field(sp+vec2(-.75,.25)*pz);AA2=field(sp+vec2(-.25,-.75)*pz);AA3=field(sp+vec2(.75,-.25)*pz);v=(AA0+AA1+AA2+AA3)*.25;AAN=4.;}v*=glow; float vv0=v;
 float vvC=v;{float R0=dyRate*th;if(dyBreathe>.001)v*=1.-dyBreathe*.25+(.5-.5*cos(th))*dyBreathe*.5;if(dyFlick>.001)v*=1.+(sin(R0*7.)+sin(R0*13.)*.6+sin(R0*23.)*.35)*dyFlick*.2;if(dyBeat>.001){float ph=fract(R0/6.28318*2.);v*=1.+exp(-ph*7.)*smoothstep(0.,.02,ph)*dyBeat*1.4-dyBeat*.25;}if(dySweep>.001){float tt=.5-.5*cos(th);float u0=(uv.x*.8+uv.y*.35);float d0=u0-(tt*2.2-.55);v*=1.+exp(-d0*d0*30.)*dySweep*2.2;}if(dyPunch>.001){float vc=clamp(v,0.,1.5);v=mix(v,pow(vc,1.+dyPunch*2.2)*(1.+dyPunch*.7),1.);}}
 if(finish==1&&reedShape>1.5&&reedShape<2.5){float sh=smoothstep(-.5,.45,loc);v=mix(v,.03+.97*pow(sh,2.4)*(.75+.35*v),clamp(refract*2.4,0.,1.));}
 if(rw<1.)v=mix(field(sp2),v,rw);vec3 c=ramp(v);if(AAN>.5&&dyEcho<=.001&&!(finish==10&&loc<0.)&&finish!=14&&finish!=18&&finish!=26&&finish!=30&&finish!=5&&finish!=8&&finish!=3&&!(finish==1&&reedShape>1.5&&reedShape<2.5)&&rw>.999){float m=vv0>1e-5?v/vv0:0.;c=(ramp(AA0*glow*m)+ramp(AA1*glow*m)+ramp(AA2*glow*m)+ramp(AA3*glow*m))*.25;}
 if(finish==1&&(reedShape<1.5||reedShape>2.5)){vec2 ax=reedShape>2.5?vec2(1.,0.):vec2(cos(angle),sin(angle));float aa=3./r.y*reeds*.5;if(rdMo>.5&&rdMo<1.5){float th2=min(rdF*1.15,1.45);float x=clamp(loc*2.,-1.,1.);vec3 n=normalize(vec3(ax*(sin(th2)+x*1.05*cos(th2)),cos(th2)*sqrt(max(1.-x*x*.9,0.))+.05));vec3 o=flLit(flSat(c,1.18),n,min(1.,x*x+rdF*.5),.45+refract*3.5);float L=flLum(c);float fe=.2*min(rdF,1.2)+1e-4;float et=clamp(rdE/fe,0.,1.);vec3 eg=flSat(c,1.2)*(.18+.3*(1.-et))+flTw(c)*(.02+.75*L)*(.35+.65*rdF)*(1.-et)*(1.-et);vec3 gp=c*.42;float mf=smoothstep(aa*.5,-aa*.5,rdE),mg=smoothstep(fe-aa*.5,fe+aa*.5,rdE);c=mix(mix(eg,gp,mg),o,mf);}else c=flRod(c,loc,ax,aa,.45+refract*3.5);}
 if(finish==1&&reedShape>1.5&&reedShape<2.5){float e=(loc-.465)/.035;c+=exp(-e*e)*(.04+refract*.3)*(.3+c);}
 if(finish==31||finish==38){float e=(loc+.44)/.04;c+=exp(-e*e)*.06*(.5+fx2*4.);}
 if(look>=249&&look<255){vec2 pp=dyn(sp);vec3 pc=pcol(pp);vec3 pgl=plight(pp);float pL=clamp(dot(pc,vec3(.299,.587,.114)),0.,1.);pc+=(look==253)?pgl*.22*(1.-.65*pL)+pc*pgl*2.6*(1.-.45*pL):pgl*(1.-.65*pL);float lc=dot(c,vec3(.299,.587,.114)),l0=dot(ramp(clamp(vv0,0.,1.)),vec3(.299,.587,.114));pc*=clamp((lc+.02)/(l0+.02),0.,2.5);pc=ptreat(pc,pp,p00);pc*=glow;pc=pc/(1.+max(pc-1.,0.)*.6);c=(fcol>.5&&fcol<1.5)?xrc(pc,glow/(1.+max(glow-1.,0.)*.6)):ramp(max(dot(pc,vec3(.299,.587,.114)),0.));}
 if(dfAmt<.999||dfPulse>.001){float am=clamp(dfAmt-dfPulse*(.5-.5*cos(th)),0.,1.);c=mix(ramp(field(p00)*glow),c,am);}
 if(dyHue>.001||dyHueW>.001){float R0=dyRate*th;c=max(hueR(c,sin(R0)*dyHue*3.14159+sin(R0+p00.x*1.6+p00.y)*dyHueW*2.2),0.);}
 if(tintAmt>.001){vec3 tint=vec3(tintR,tintG,tintB);float tl=dot(c,vec3(.2126,.7152,.0722));vec3 tc=tint*tl/max(dot(tint,vec3(.2126,.7152,.0722)),.25);c=mix(c,min(tc,1.),tintAmt);}
 if(ocOn>.5){vec3 h=ocHSV(max(c,0.));float dh=0.,sm=0.,lm=0.,km=0.,mm=0.;{float d=fract(h.x-ocC0+.5)-.5;float w=(ocN>0.5)?(d<0.?max(1.+d/max(ocWl0,1e-3),0.):max(1.-d/max(ocWr0,1e-3),0.)):0.;dh+=w*ocH0;sm+=w*(ocS0-1.);lm+=w*(ocL0-1.);km+=w*(ocK0-1.);mm+=w*ocM0;}{float d=fract(h.x-ocC1+.5)-.5;float w=(ocN>1.5)?(d<0.?max(1.+d/max(ocWl1,1e-3),0.):max(1.-d/max(ocWr1,1e-3),0.)):0.;dh+=w*ocH1;sm+=w*(ocS1-1.);lm+=w*(ocL1-1.);km+=w*(ocK1-1.);mm+=w*ocM1;}{float d=fract(h.x-ocC2+.5)-.5;float w=(ocN>2.5)?(d<0.?max(1.+d/max(ocWl2,1e-3),0.):max(1.-d/max(ocWr2,1e-3),0.)):0.;dh+=w*ocH2;sm+=w*(ocS2-1.);lm+=w*(ocL2-1.);km+=w*(ocK2-1.);mm+=w*ocM2;}{float d=fract(h.x-ocC3+.5)-.5;float w=(ocN>3.5)?(d<0.?max(1.+d/max(ocWl3,1e-3),0.):max(1.-d/max(ocWr3,1e-3),0.)):0.;dh+=w*ocH3;sm+=w*(ocS3-1.);lm+=w*(ocL3-1.);km+=w*(ocK3-1.);mm+=w*ocM3;}{float d=fract(h.x-ocC4+.5)-.5;float w=(ocN>4.5)?(d<0.?max(1.+d/max(ocWl4,1e-3),0.):max(1.-d/max(ocWr4,1e-3),0.)):0.;dh+=w*ocH4;sm+=w*(ocS4-1.);lm+=w*(ocL4-1.);km+=w*(ocK4-1.);mm+=w*ocM4;}{float d=fract(h.x-ocC5+.5)-.5;float w=(ocN>5.5)?(d<0.?max(1.+d/max(ocWl5,1e-3),0.):max(1.-d/max(ocWr5,1e-3),0.)):0.;dh+=w*ocH5;sm+=w*(ocS5-1.);lm+=w*(ocL5-1.);km+=w*(ocK5-1.);mm+=w*ocM5;}float k=smoothstep(.04,.25,h.y);h.x=fract(h.x+dh*k*.5);h.y=clamp(h.y*(1.+sm*k),0.,1.);h.z=max(mm+(h.z-mm)*(1.+km*k),0.)*(1.+lm*k);c=ocRGB(h);}
 c*=mix(1.,clamp(1.15-.45*pow(length(uv-.5)*1.6,1.8),.15,1.),dark);
 gl_FragColor=vec4(c,1.);}