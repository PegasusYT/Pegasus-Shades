static const float3 ink    = float3(.063,.058,.101);
static const float3 carbon = float3(.138,.125,.203);
static const float3 alloy  = float3(.495,.468,.555);
static const float3 pearl  = float3(.854,.833,.880);
static const float3 violet = float3(.553,.170,.970);
static const float3 rose   = float3(.990,.057,.390);
static const float3 red    = float3(1.00,.088,.155);

float fillMask(float d) {
    return saturate(.5-d/max(.0001, fwidth(d)));
}
float stripe(float x, float halfWidth) {
    float px = max(.0001, fwidth(x));
    return saturate(.5+(halfWidth-abs(x))/px)*saturate(2*halfWidth/px);
}
float repeatBar(float x, float period, float duty) {
    float u = x/period;
    float px = max(.0001, fwidth(u));
    float d = abs(frac(u+.5)-.5);
    return lerp(saturate(.5+(.5*duty-d)/px), duty, saturate(2*px-.5));
}
float chamfer(float2 p, float2 halfSize, float cut) {
    float2 q = abs(p)-halfSize;
    return max(max(q.x,q.y), (q.x+q.y+cut)*.707107);
}
float3 accent(float t) {
    return lerp(violet, rose, saturate(t));
}

float3 wings(float2 q) {
    float3 t = saturate((q.x-float3(.015,.062,.13))/float3(.97,.84,.655));
    float3 arch = t*(1-t);
    float3 bend = t+arch*(1-2*t)*float3(1.55,1.48,1.32);
    float3 y = float3(.06,.03,.01) + float3(.93,.625,.377)*bend;
    float3 w = arch*float3(.283,.233,.181);
    float3 px = max(.0001, fwidth(q.y-y));
    return saturate(.5+(w-abs(q.y-y))/px)*saturate(2*w/px);
}
float3 insignia(float3 baseColor, float2 q, float3 a, float3 b, float3 c) {
    float3 m = wings(q);
    return lerp(lerp(lerp(baseColor,a,m.x),b,m.y),c,m.z);
}
float3 silverMark(float3 c, float2 q) {
    return lerp(c, float3(.98,.94,1), saturate(dot(wings(q),float3(1,1,1))));
}
float3 flourish(float3 c, float2 q) {
    float t = saturate(q.x);
    float a = 4*t*(1-t);
    float h = q.y-(.10+.8*t+.50*t*(1-t)*(1-2*t));
    float px = max(.0001,fwidth(h));
    float core = saturate(.5+(.119*a-abs(h))/px)*saturate(a*2);
    float tip = saturate(.5+(.057*a-abs(h-.235*a))/px)*saturate(a*2);
    c = lerp(c,ink, saturate(.5+(.177*a-abs(h))/px)*saturate(a*2));
    c = lerp(c,accent(t*1.3),core);
    return lerp(c,lerp(violet,pearl,t),tip);
}

float3 paint(float3 p, float2 uv, float3 src, float3 n) {
    float grain = dot(src,float3(.26,.58,.16))-.45;
    float3 c = carbon;

#if SKIN == 3458 || SKIN == 8838
    float y = p.y-.004;
    float d = 2.561-abs(y);
    float edge = saturate(1-abs(d-.15)*3.4);
    float ribs = repeatBar(y,.048,.44)-.44;
    float3 trim = accent(.5+.49*y/2.561);
    #if SKIN == 3458
        float endDist = 20.198-abs(p.x);
        c = carbon + .055*grain + .021*ribs + .028*saturate(1-abs(y)*.47);
        c = lerp(c,ink,fillMask(d-.255));
        c += .13*trim*edge*edge;
        c = lerp(c,trim+float3(.09,.045,.08),stripe(d-.122,.058));
        c = lerp(c,pearl,stripe(d-.258,.014));
        float ticks = repeatBar(y,.576,.50)*stripe(endDist-.315,.215)*fillMask(abs(y)-2.1);
        c = lerp(c,pearl,ticks);
        c = silverMark(c, float2(-y/1.98,(p.x+17.92)/1.12)+.5);
    #else
        c = pearl + .048*grain + .016*ribs - .033*abs(y);
        c = lerp(c,ink,stripe(d-.18,.063)+stripe(d-.86,.018));
        c = lerp(c,trim,stripe(d-.18,.024));
        c = flourish(c,float2((p.x*sign(y)+13.75)/26.5, (d-.22)/.61));
        c = lerp(c,alloy,stripe(abs(p.x)-16.42,.022));
    #endif
    float3 side = ink + .12*abs(n.x)+.042*grain;
    side = lerp(side,trim,stripe(p.z-1.425,.032));
    c = lerp(side,c,step(1.45,p.z)*step(.65,abs(n.z)));

#elif SKIN == 6959
    float2 q = p.xy - float2(.0024,.0056);
    float border = chamfer(q,float2(19.96,19.29),1.62);
    c = carbon+.12*grain+.027*(q.y/20);
    c = lerp(c,ink,fillMask(border-.30)-fillMask(border+.30));
    c = lerp(c,pearl,stripe(border,.078));
    float tick = repeatBar(q.x-.37*q.y,1.55,.44)*stripe(abs(q.y)-18.05,.68);
    c = lerp(c,pearl,tick*stripe(q.x-14.0*sign(q.y),3.36));
    c = insignia(c, (q-float2(1.6,-2.0))/float2(33,28)+.5,pearl,accent(.32+.023*q.x),rose);

#elif SKIN == 3095
    float2 q = abs(p.xy);
    float d = chamfer(p.xy,float2(3.52,3.52),.775);
    float rim = max(q.x,q.y);
    c = carbon+.072*grain + .034*(p.y*.22);
    c = silverMark(c, p.xy/float2(3.35,1.92)+.5);
    float3 frameColor = alloy+.095*grain+.086*abs(n.z)+.054*p.y*.22;
    c = lerp(c,frameColor,fillMask(-d));
    c = lerp(c,ink,stripe(d,.069)+stripe(rim-4.39,.06));
    c = lerp(c,pearl,stripe(d-.104,.016));
    float tape = fillMask(7.11-q.x-q.y)*fillMask(rim-4.24);
    c = lerp(c,lerp(ink,red,repeatBar(q.x-q.y,.87,.48)),tape);
    float bolt = length(q-float2(3.32,3.32));
    c = lerp(c,ink,fillMask(bolt-.095));
    c = lerp(c,pearl,fillMask(bolt-.051));
    float slot = chamfer(float2(rim-3.94,min(q.x,q.y)),float2(.107,.88),.071);
    c = lerp(c,ink,fillMask(slot-.051));
    c = lerp(c,violet+.13,fillMask(slot+.007));
    c = lerp(c,float3(.94,.79,1),fillMask(slot+.068));
    c = lerp(ink+.055*grain+.12*stripe(p.z-.38,.015),c,step(.65,abs(n.z)));

#elif SKIN == 8171
    float endDist = 69.155-abs(p.y);
    float sideDist = 20.014-abs(p.x);
    c = carbon+.125*grain;
    c = lerp(c,pearl,stripe(sideDist-.69,.125));
    float dash = repeatBar(p.y,14,.52)*stripe(p.x,.34)*fillMask(12.5-endDist);
    float bars = repeatBar(p.x+1.61,3.22,.58)*stripe(endDist-5.82,4.4)*stripe(p.x,16.1);
    c = lerp(c,pearl,max(dash,bars));
    c = flourish(c,float2((endDist-12)/49,(sideDist-1.22)/4.58));
    c = lerp(c,accent(.5+.024*p.x),stripe(sideDist-.28,.079));

#elif SKIN == 18450
    float y = abs(p.y);
    c = carbon+.152*grain;
    c = lerp(c,pearl,stripe(y-.142,.055)+stripe(y-5.73,.077));
    float3 shoulder = alloy+.11*grain-.18*stripe(y-6.07,.045);
    shoulder = lerp(shoulder,ink,stripe(y-6.9,.23));
    shoulder = lerp(shoulder,accent(.5+.07*p.y),stripe(y-6.9,.06));
    c = lerp(c,shoulder,step(5.99,y));
    float3 curb = pearl+.09*grain-.10;
    curb = flourish(curb,float2(frac((p.x+40)/40),(p.z-.52)/.64));
    curb = lerp(curb,rose,stripe(p.z-1.116,.034));
    curb = lerp(curb,ink+.15*grain,step(1.15,p.z));
    c = lerp(c,curb,step(7.49,y));
    c = lerp(ink+.11*grain,c,step(.30,p.z));

#elif SKIN == 8858
    float x = abs(uv.x-.5);
    c = carbon+.42*grain;
    c = lerp(c,alloy+.22*grain,stripe(x-.278,.017));
    c = lerp(c,pearl,stripe(x-.278,.006));
    c = lerp(c,accent(.5+.13*p.x),stripe(x-.464,.008));
#elif SKIN == 88581
    float x = abs(p.x);
    c = ink+.086+.31*grain;
    c = lerp(c,accent(.5+.09*p.x),stripe(x-5.18,.068));
    c = lerp(c,pearl,stripe(x-4.86,.15)*repeatBar(p.y+.6*x,1,.48)*repeatBar(p.y,14,.19));

#elif SKIN == 7657
    c = alloy+.25*grain;
    float rim = max(abs(p.x)-9.81,abs(p.z)-1.52);
    c = lerp(c,ink+.16*grain,step(0,rim));
    c = lerp(c,accent(.5+.05*p.x),stripe(p.z-.04,.067));
    c = lerp(c,pearl,stripe(abs(p.z)-1.62,.02));
#elif SKIN == 76571
    float2 q = float2(uv.x,4-uv.y)-.5;
    float d = chamfer(q,float2(.461,.454),.055);
    c = lerp(ink,carbon,fillMask(d));
    c = lerp(c,accent(q.x+.5),stripe(d,.022));
    c = silverMark(c,q/float2(.76,.48)+.5);

#elif SKIN == 3331
    float x = abs(p.x-8.258);
    float z = p.z;
    c = carbon+.23*grain;
    float edge = min(abs(z-4.67),abs(z+10.21));
    c = lerp(c,alloy+.12*grain,fillMask(edge-.56));
    c = lerp(c,accent(.5+.012*p.y),stripe(edge,.11));
    float endFrame = fillMask(28.2-abs(p.y));
    float3 metal = alloy+.15+.10*grain;
    metal = flourish(metal,float2((z+9.1)/12.3,(x-7.75)/.98));
    c = lerp(c,metal,step(7.55,x)*endFrame);
    c = lerp(c,rose,stripe(x-8.48,.042)*endFrame);
    c = silverMark(c,float2((p.x-8.258)/3.64,(z-2.80)/1.62)+.5);

#elif SKIN == 3437
    float d = chamfer(float2(p.x,p.z+.40),float2(1.175,5.26),.105);
    float v = saturate((p.z+5.66)/10.52);
    float3 lamp = lerp(rose,violet,v)+float3(.105,.104,.12)*(1-abs(p.x)*.64);
    lamp += .022*grain+.043*stripe(frac(p.z+.5)-.5,.014);
    lamp = silverMark(lamp,float2(p.x/1.83,(p.z-.11)/1.04)+.5);
    lamp = insignia(lamp,float2(p.x/2.44,(p.z+6.21)/4.15)+float2(.5,0),ink,pearl,violet);
    c = lerp(ink+.093*grain,lamp,fillMask(d)*step(.3,abs(n.y)));
    c = lerp(c,pearl,stripe(d-.044,.018)*step(.3,abs(n.y)));

#elif SKIN == 2774
    float x = frac(uv.x);
    c = pearl+.082*grain-.03;
    c = lerp(c,alloy,stripe(frac((p.z+.25)/3)-.5,.003));
    c = lerp(c,ink+.06*grain,fillMask(p.z+9.27));
    c = insignia(c,float2(x,(p.z+10.68)/5.7),ink,violet,rose);
    c = lerp(c,carbon,stripe(p.z-10.63,.205));
    c = lerp(c,red+.07,stripe(p.z-10.63,.092));
    c = lerp(c,alloy+.18*grain,step(11.18,p.z));

#elif SKIN == 3877
    c = ink+.08+.16*grain+.03*n.z;
    float facing = lerp(p.y,p.x,step(abs(n.x),abs(n.y)));
    c = silverMark(c,float2(facing/.36,(p.z+.408)/.20)+.5);
    c = insignia(c,float2(facing/.72,(p.z+1.57)/.79)+float2(.5,0),pearl,violet,red);
    c = lerp(c,violet+.15,stripe(p.z-.212,.04));
    c = lerp(c,alloy,stripe(p.z+1.62,.026));
#elif SKIN == 38771
    float band = repeatBar(p.z,.088,.51);
    c = red + float3(.18,.085,.025)*band + .053*grain;
    c += float3(.12,.42,.34)*saturate(1-abs(p.z-1.10)*4.85);

#elif SKIN == 34580 || SKIN == 30950
    #if SKIN == 34580
        float halfSpan = 20.198;
    #else
        float halfSpan = 4.49;
    #endif
    float d = halfSpan-abs(uv.x*10);
    c = carbon+.082*grain+.026*saturate(d*.63);
    c = lerp(c,ink,fillMask(d-.49));
    c = lerp(c,accent(.5+uv.x*5/halfSpan),stripe(d-.214,.094));
    c = lerp(c,pearl,stripe(d-.46,.024));
#else
    #error Unknown Pegasus material
#endif
    return saturate(c);
}

#ifndef TEST_PLATE
float4x4 clipMatrix : WORLDVIEWPROJECTION;
float4x4 worldMatrix : WORLD;
float3 eye : CAMERAPOSITION;
texture original < string textureState="0,Texture"; >;
float4 diffuseMaterial < string materialState="Diffuse"; >;
int diffuseSource < string renderState="DIFFUSEMATERIALSOURCE"; >;
int lit < string renderState="LIGHTING"; >;
sampler2D surface = sampler_state {
    Texture=<original>;
    MinFilter=Linear; MagFilter=Linear; MipFilter=Linear;
};
struct Vertex {
    float4 clip : POSITION0;
    float3 localPos : TEXCOORD0;
    float2 uv : TEXCOORD1;
    float3 view : TEXCOORD2;
    float alpha : TEXCOORD3;
};
Vertex VSMain(float3 pos:POSITION0, float2 tex:TEXCOORD0, float4 diffuse:COLOR0) {
    Vertex o;
    o.clip = mul(float4(pos,1), clipMatrix);
    o.uv = tex;
    o.localPos = pos;
    o.view = eye - mul(float4(pos,1),worldMatrix).xyz;
    o.alpha = (lit != 0 && diffuseSource == 0) ? diffuseMaterial.a : diffuse.a;
    return o;
}
float4 PSMain(Vertex i) : COLOR0 {
    float4 originalColor = tex2D(surface,i.uv);
    float3 a = cross(ddy(i.localPos),ddx(i.localPos));
    float3 normal = a * rsqrt(max(dot(a,a),1.e-20));
    float3 c = paint(i.localPos,i.uv,originalColor.rgb,normal);
    float3 wn = normalize(mul(normal,(float3x3)worldMatrix));
    float glancing = 1-saturate(abs(dot(wn,normalize(i.view))));
    float sun = abs(dot(wn,float3(-.37,.41,.833)));
    c *= .86+.145*sun;
    c += float3(.058,.052,.077)*glancing*glancing;
    #if SKIN == 2774
        return float4(saturate(c),i.alpha);
    #else
        return float4(saturate(c),originalColor.a*i.alpha);
    #endif
}
technique Pegasus {
    pass Paint {
        VertexShader = compile vs_3_0 VSMain();
        PixelShader = compile ps_3_0 PSMain();
    }
}
#endif
