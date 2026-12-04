#include <flutter/runtime_effect.glsl>

#define PI 3.14159265359
#define MAX_WAVES 3

uniform float N;
uniform vec2 u_size;
uniform vec2 u_boardSize;
uniform float u_density;

uniform sampler2D u_state1;
uniform sampler2D u_state2;
uniform sampler2D u_waveColor1;
uniform sampler2D u_waveColor2;
uniform sampler2D u_waveColor3;
uniform sampler2D u_waveState1;
uniform sampler2D u_waveState2;
uniform sampler2D u_waveState3;

float u_seed;
float u_scale;
float u_brightness;
float u_modeT;
float u_flash;

vec3 u_wC[MAX_WAVES];
vec4 u_wDT[MAX_WAVES];

out vec4 fragColor;

float rand (vec2 v) {
    return fract(sin(dot(v.xy, vec2(12.9898, 78.233))) * 43758.5453123 * u_seed);
}

float rand2(vec2 v) {
    return -0.5 + rand(v);
}

vec2 stableSign(vec2 x) {
    return sign(x) * smoothstep(0.1, 0.5, abs(x));
}

mat2 rotate(float theta){
    return mat2(
    cos(theta), -sin(theta),
    sin(theta), cos(theta)
    );
}

float smoothside(vec2 a, vec2 b, vec2 p, float w) {
    vec2 pa = p - a;
    vec2 ba = b - a;
    vec2 baPerpNorm = normalize(vec2(-ba.y, ba.x));
    return smoothstep(-w, w, dot(pa, baPerpNorm));
}

float quad(vec2 a, vec2 b, vec2 c, vec2 d, vec2 p, float w) {
    return smoothside(a, b, p, w)
    * smoothside(b, c, p, w)
    * smoothside(c, d, p, w)
    * smoothside(d, a, p, w);
}

float tileWaveTime(vec2 p, vec4 wDT, float x) {
    float w = 0.5;// Inner tile period relative to wave period
    vec2 delay = (step(0.5, - wDT.xy) + stableSign(wDT.xy) * p) * (1 / w - 1);
    float t = x / w * 1.5 - delay.x - delay.y;
    return clamp(t, 0.0, 1.0);
}

float tileRotTime(vec2 p) {
    float t = 0.0;
    for (int i=0; i < MAX_WAVES; i++) {
        t += tileWaveTime(p, u_wDT[i], u_wDT[i].w);
    }
    return fract(t);
}

vec3 tileColor(vec2 p) {
    vec3 color = vec3(0.0, 0.0, 0.0);
    float drawCount = 0.0;
    for (int i=0; i < MAX_WAVES; i++) {
        float x = step(0.001, u_wDT[i].w);
        float t = ((1-x) * u_wDT[i].z + x * tileWaveTime(p, u_wDT[i], u_wDT[i].z));
        t *= max(0.0, 1.0 - drawCount);
        drawCount += t;
        color += u_wC[i] * t;
    }
    return color + u_wC[MAX_WAVES - 1] * max(0.0, 1.0 - drawCount);
}

vec4 tiles(vec2 pos, vec2 size, float brightness, float flash) {
    vec2[3 * 3] v;// Tile vertices
    float vr = 0.1;// Vertex position random factor
    int iT = int(pos.x * (N-1));
    int jT = int(pos.y * (N-1));
    for (int ii=0; ii < 3; ii++) {
        for (int jj=0; jj < 3; jj++) {
            int i = iT + ii;
            int j = jT + jj;
            float rx = vr * rand2(vec2(i+1, j+1)) * step(0.5, i) * (1 - step(N - 0.5, i));
            float ry = vr * rand2(vec2(j+6, i+1)) * step(0.5, j) * (1 - step(N - 0.5, j));
            v[ii*3 + jj] = vec2(0.01 + (0.98 / N) * i + rx, 0.01 + (0.98 / N) * j + ry);
        }
    }

    float d = 0.005;// Tile distance from vertex
    float dr = 0.005;// Tile random distance from vertex
    float sm = 1.1 / u_density;// Smoothing factor
    float smn = sm / size.x;
    vec3 color = vec3(0.0, 0.0, 0.0);
    float b = 0.0;
    float qq = 0.0;
    for (int ii=0; ii<2; ii++) {
        for (int jj=0; jj<2; jj++) {
            int i = iT + ii;
            int j = jT + jj;
            float t = tileRotTime(vec2(i, j) / (N-1));
            vec2 i0j0 = v[ii*3 + jj];
            vec2 i0j1 = v[ii*3 + jj+1];
            vec2 i1j0 = v[(ii+1)*3 + jj];
            vec2 i1j1 = v[(ii+1)*3 + jj+1];
            i0j0 += dr * rand2(vec2(i+1, j+1));
            i0j1 += dr * rand2(vec2(i+1+100, j+2+400));
            i1j0 += dr * rand2(vec2(i+2+200, j+1+500));
            i1j1 += dr * rand2(vec2(i+2+300, j+2+600));
            float q = (1-step(N, i)) * (1-step(N, j)) * quad(
            mix(i0j0 + vec2(d, d), i1j0 + vec2(-d, d), t),
            mix(i1j0 + vec2(-d, d), i1j1 + vec2(-d, -d), t),
            mix(i1j1 + vec2(-d, -d), i0j1 + vec2(d, -d), t),
            mix(i0j1 + vec2(d, -d), i0j0 + vec2(d, d), t),
            pos,
            smn);
            b += (0.65 + 0.6 * rand(vec2(i+1, j+1))) * q * brightness;
            qq += q;
            color += vec3(tileColor(vec2(i, j) / (N-1)) * q);
        }
    }

    vec3 flashed = mix(color, vec3(1.0, 1.0, 1.0), flash * qq);
    vec3 light = step(1.0, b) * mix(flashed, vec3(1.0, 1.0, 1.0), b - 1.0);
    light += step(0.0, 1.0 - b) * flashed * b;

    return vec4(light, smoothstep(0.0, 0.95, qq));
}

void main() {
    vec2 p = FlutterFragCoord().xy / u_size;

    vec4 state1 = texture(u_state1, p);
    vec4 state2 = texture(u_state2, p);
    vec4 wC_1 = texture(u_waveColor1, p);
    vec4 wC_2 = texture(u_waveColor2, p);
    vec4 wC_3 = texture(u_waveColor3, p);
    vec4 wDT_1 = texture(u_waveState1, p);
    vec4 wDT_2 = texture(u_waveState2, p);
    vec4 wDT_3 = texture(u_waveState3, p);

    u_scale = state1.x;
    u_brightness = state1.y;
    u_modeT = state1.z;
    u_flash = state1.w;
    ivec2 index = ivec2(state2.xy * 255.0);
    u_seed = (index.x * 1000 + index.y + 1) * 0.001;

    u_wC[0] = wC_1.xyz;
    u_wC[1] = wC_2.xyz;
    u_wC[2] = wC_3.xyz;

    u_wDT[0] = vec4(vec2(2, 2) * wDT_1.xy - vec2(1, 1), wDT_1.z, wDT_1.w);
    u_wDT[1] = vec4(vec2(2, 2) * wDT_2.xy - vec2(1, 1), wDT_2.z, wDT_2.w);
    u_wDT[2] = vec4(vec2(2, 2) * wDT_3.xy - vec2(1, 1), wDT_3.z, wDT_3.w);

    vec2 tileSize = vec2(1.0, 1.0) / u_boardSize;
    vec2 tileOrigin = index * tileSize;
    p = (p - tileOrigin) / tileSize;
    p -= 0.5;
    p /= u_scale;
    vec2 scaledP = p;


    // Rotate with mode
    p = p * (1 + 0.3 * u_modeT);

    // Warp with mode
    float l = length(p);
    float w = (10 * pow(1-l, 1.0) * pow(l, 4.0) - 0.3) * 0.8;
    p *= (1.0 + u_modeT * w);

    // Mode light effect
    float mode = step(0.001, u_modeT);
    // Circular gradient
    float brightness = u_brightness * ((1 - mode) * pow(1-l, 0.1) + mode * 1.2 * pow(1-l, 0.2));
    // Central diamond highlight
    brightness *= (1-mode) + (mode) * (0.6 + 0.4 * (1.0 - step(0.5, max(abs(p.x), abs(p.y)) * u_modeT) * 1.0));

    vec4 tiled = tiles(fract(p + 0.5), u_size * tileSize, brightness, u_flash);
    vec2 inBounds = step(0.0, scaledP + 0.5) * step(scaledP + 0.5, vec2(1.0));
    float mask = inBounds.x * inBounds.y;
    fragColor = tiled * mask;
}
