// Adapted from Paper Shaders paper-texture.ts, https://github.com/paper-design/shaders
// Apache License 2.0. The roughness, fiber and wrinkle functions are ported to Metal.
// Modified noise sampling, lighting, fixed stationery palette and compute entry point.
#include <metal_stdlib>
using namespace metal;
constant float TWO_PI = 6.28318530718f;
float hash21(float2 p) { p=fract(p*float2(0.3183099f,0.3678794f))+0.1f; p+=dot(p,p+19.19f); return fract(p.x*p.y); }
float2 hash22(float2 p) { p=fract(p*float2(0.3183099f,0.3678794f))+0.1f; p+=dot(p,p.yx+19.19f); return fract(float2(p.x*p.y,p.x+p.y)); }
// Deterministic replacement for the library's 50x50 noise texture.
float3 paperNoise(float2 uv) {
 float2 cell=floor(fract(uv)*50.0f+0.001f);
 return float3(hash22(cell+float2(31.0f,9.0f)),hash21(cell+float2(73.0f,59.0f)));
}
float sizeScale(float size, float smallScale, float bigScale) {
  return size <= 1.0f ? mix(smallScale, bigScale, size) : bigScale / size;
}

float getRoughness(float2 p, float2 lightDir, float2 seedShift, float basePixel) {
  float2 u = p / float2(2, 4);
  float w = 100.0f * basePixel;
  float eps = 4.0f * w;

  float size = sizeScale(0.60f, 3.2f, 0.8f);
  float logLac = log2(2.1f);
  float level = -log2(w + 1e-8f) / logLac;
  float baseLevel = floor(level) - 2.0f;
  float fade = fract(level);

  float2 px = (u.x + float2(eps, -eps)) * 0.1f;
  float py = u.y * 0.1f;

  float2 sum = float2(0.0f);
  float norm = 0.0f, amp = 0.5f;
  float freq = exp2(baseLevel * logLac);
  for (int i = 0; i < 4; i++) {
    float absIdx = baseLevel + float(i);
    float2 qx = size * px * freq;
    float qy = size * py * freq;

    float wi = 1.0f;
    if (i == 0) wi = 1.0f - fade;
    if (i == 3) wi = fade;

    float2 fx = fract(qx);
    float fy = fract(qy);
    float2 shift = 0.5f + absIdx * 0.3f + seedShift;
    float uvY = floor(qy) / 50.0f + shift.y;
    float2 s0a = paperNoise(fract(float2(floor(qx.x) / 50.0f + shift.x, uvY))).rg;
    float2 s1a = paperNoise(fract(float2( ceil(qx.x) / 50.0f + shift.x, uvY))).rg;
    float2 s0b = paperNoise(fract(float2(floor(qx.y) / 50.0f + shift.x, uvY))).rg;
    float2 s1b = paperNoise(fract(float2( ceil(qx.y) / 50.0f + shift.x, uvY))).rg;
    float2 ny0 = mix(float2(s0a.r, s0b.r), float2(s0a.g, s0b.g), fy);
    float2 ny1 = mix(float2(s1a.r, s1b.r), float2(s1a.g, s1b.g), fy);
    float2 n = mix(ny0, ny1, fx);

    sum += amp * wi * n;
    norm += amp * wi;
    amp *= 0.8f;
    freq *= 2.1f;
  }

  float2 r = sum / norm;
  float dx = 0.5f + r.x - r.y;
  float grain = 3.0f * dx * dx - 0.7f;

  float rowBand = fract(dot(p, lightDir) * 0.05f * size);
  return grain + 0.6f * 0.0f * (rowBand - 0.5f);
}

float getFiber(float2 p, float2 seedShift, float basePixel) {
  float size = sizeScale(0.42f, 4.0f, 1.0f);
  float w = 50.0f * basePixel;
  float level = -log2(w + 1e-8f);
  float baseLevel = floor(level) - 3.0f;
  float fade = fract(level);

  float2 grad = float2(0.0f);
  float scale = 1.0f;
  float amp = 1.0f;
  float freq = pow(1.7f, baseLevel);
  for (int i = 0; i < 5; i++) {
    float absIdx = baseLevel + float(i);
    float2 q = size * p * freq;

    float an = absIdx * 0.8f;
    float rc = cos(an), rs = sin(an);
    q = float2(rc * q.x - rs * q.y, rs * q.x + rc * q.y);

    float wi = 1.0f;
    if (i == 0) wi = 1.0f - fade;
    if (i == 4) wi = fade;

    float2 iq = floor(q);
    float2 fq = fract(q);
    float shift = absIdx * 0.3f;
    float4 uv = fract(float4(iq, iq + 1.0f) / 50.0f + 0.5f + shift + float4(seedShift, seedShift));
    float aF = paperNoise(uv.xy).b;
    float bF = paperNoise(uv.zy).b;
    float cF = paperNoise(uv.xw).b;
    float dF = paperNoise(uv.zw).b;
    float2 u = fq * fq * (3.0f - 2.0f * fq);
    float2 du = 8.0f * fq * (1.0f - fq);
    float dx = du.x * mix(bF - aF, dF - cF, u.y);
    float dy = du.y * mix(cF - aF, dF - bF, u.x);
    grad += wi * amp * scale * float2(rc * dx + rs * dy, -rs * dx + rc * dy);
    scale *= 1.7f;
    amp *= 0.5f;
    freq *= 1.7f;
  }

  return clamp(0.333f * length(grad), 0.0f, 1.0f);
}


float2 getCrumpleDetail(float2 uv, float freq, float shift, float basePixel, thread float &depth) {
  depth = 0.0f;
  float2 v = uv * freq;
  float pixel = 0.9f * freq * basePixel;
  float2 base = floor(v);
  float n1 = 9.0f, n2 = 9.0f;
  float2 s1 = float2(0.0f), s2 = float2(0.0f), q1 = float2(0.0f), q2 = float2(0.0f);

  for (int y = -1; y <= 1; y++) {
    for (int x = -1; x <= 1; x++) {
      float2 cell = base + float2(float(x), float(y));
      float2 q = hash22(float2(cell.y * 1.9f + 3.1f + shift, cell.x * 1.3f + 0.11f * 4.0f));
      float keep = 0.8f;
      if (q.y > keep) continue;

      float2 r = hash22(float2(cell.x + 0.37f * 4.0f + shift + 11.1f, cell.y - 0.21f * 4.0f + 5.7f));
      float2 s = cell + 0.06f + 0.88f * r;

      float2 d = v - s;
      float dsq = dot(d, d);
      if (dsq < n1) {
        n2 = n1;
        s2 = s1;
        q2 = q1;
        n1 = dsq;
        s1 = s;
        q1 = q;
      } else if (dsq < n2) {
        n2 = dsq;
        s2 = s;
        q2 = q;
      }
    }
  }

  if (n1 > 8.0f) return float2(0.0f);

  float an1 = q1.x * TWO_PI, mag1 = q1.y / 0.8f;
  float2 t1 = float2(cos(an1), sin(an1)) * mix(0.3f, 1.7f, mag1 * mag1);
  float an2 = q2.x * TWO_PI, mag2 = q2.y / 0.8f;
  float2 t2 = float2(cos(an2), sin(an2)) * mix(0.3f, 1.7f, mag2 * mag2);

  float2 span = s1 - s2;
  float spanLen = max(length(span), 1e-4f);
  float toEdge = (n2 - n1) / (2.0f * spanLen);

  float pair = hash21(s1 + s2 + 1.7f * abs(s1 - s2));
  float pairSoft = 0.05f + 0.1f * step(pair, 0.4f);
  float b = clamp(toEdge / max(1.5f * pixel, 0.5f * pairSoft), 0.0f, 1.0f);
  b = b * b * (3.0f - 2.0f * b);
  float d1 = max(sqrt(n1), 1e-4f);
  depth = 0.2f * d1;
  float shoulderAmt = max(0.0f, 1.0f - toEdge / 0.42f) * b;
  float2 shoulder = float2(0.0f);
  if (shoulderAmt > 0.0f) {
    float d2 = max(sqrt(n2), 1e-4f);
    shoulder = shoulderAmt * ((v - s2) / d2 - (v - s1) / d1);
  }

  float2 mid = 0.5f * (t1 + t2);
  return mid + (t1 - mid) * b + 0.9f * shoulder;
}


kernel void stationery(texture2d<float,access::write> output [[texture(0)]], uint2 tid [[thread_position_in_grid]]) {
 if(tid.x>=output.get_width()||tid.y>=output.get_height()) return;
 float2 uv=(float2(tid)+0.5f)/float2(output.get_width(),output.get_height())-0.5f;
 float px=1.0f/float(output.get_height());
 float2 seedShift=floor(fract(4.0f*float2(0.7548776662f,0.5698402909f))*50.0f)/50.0f;
 float2 light=normalize(float2(-0.65f,-0.76f));
 float rough=0.45f*getRoughness(1000.0f*uv,light,seedShift,px);
 float fiber=0.38f*getFiber(50.0f*uv,seedShift,px);
 float2 detail=float2(0.0f); float depth; float frequency=7.6f; float amplitude=0.2f;
 for(int i=0;i<3;i++){
   detail+=amplitude*getCrumpleDetail(uv,frequency,31.0f*float(i),px,depth);
   amplitude*=0.5f; frequency*=2.1f;
 }
 float relief=dot(detail,light)*0.012f;
 float texture=clamp(rough+fiber,0.0f,1.0f);
 float3 base=float3(0.997f,0.992f,0.978f);
 float3 shadow=float3(0.78f,0.765f,0.725f);
 float3 rgb=clamp(mix(base,shadow,texture*0.38f)+relief,0.0f,1.0f);
 output.write(float4(rgb,1.0f),tid);
}
