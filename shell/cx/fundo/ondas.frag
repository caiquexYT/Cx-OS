#version 440
// Ondas do Cx OS: camadas com luz vinda da esquerda. Desenho próprio, todo em código.
// Primeiro em cinza; no fim o cinza vira as cores do tema (sombra, meio e luz).
// `tempo` vai de 0 a 1 em uma volta: cada onda completa um número inteiro de ciclos, então o laço não tem emenda.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float tempo;
    float proporcao;
    vec4 sombra;
    vec4 meio;
    vec4 luz;
};

const float VOLTA = 6.28318530718;

// Uma crista: altura média, duas ondas e um morro em `pico`, com a encosta esquerda e a direita próprias.
// `queda` faz a onda mergulhar a partir de `desde`, para a da frente não esconder a de trás inteira.
struct Onda { float base; float a1; float k1; float n1; float f1; float a2; float k2; float n2; float f2; float morro; float pico; float esq; float dir; float queda; float desde; };

float altura(Onda o, float x) {
    float t = tempo * VOLTA;
    float centro = o.pico + 0.03 * sin(t * o.n1 + o.f2);
    // largura da encosta muda aos poucos no alto do morro, para não aparecer uma linha no brilho
    float d = (x - centro) / mix(o.esq, o.dir, smoothstep(-0.22, 0.22, x - centro));
    return o.base
        + o.a1 * sin(x * o.k1 + t * o.n1 + o.f1)
        + o.a2 * sin(x * o.k2 - t * o.n2 + o.f2)
        - o.morro * exp(-d * d) * (1.0 + 0.07 * sin(t + o.f1))
        + o.queda * smoothstep(o.desde, o.desde + 0.55, x);
}

// Pinta uma camada sobre `cor`: crista clara, corpo que escurece para baixo e sombra no que está atrás.
vec3 camada(vec3 cor, Onda o, vec2 p, float claro, float escuro, float fundura, float brilho, float nevoa, float px) {
    float y = altura(o, p.x);
    float inclinacao = (altura(o, p.x + 0.004) - altura(o, p.x - 0.004)) / 0.008;
    float d = p.y - y;
    // sombra suave acima da crista, sobre a camada de trás
    cor *= 1.0 - 0.16 * exp(-max(-d, 0.0) / 0.020) * step(d, 0.0);
    float luz = clamp(0.55 - inclinacao * 1.6, 0.0, 1.0); // sobe para a direita = virado para a luz
    float corpo = smoothstep(0.0, fundura, d);
    float v = mix(claro, escuro, pow(corpo, 0.8));
    v += brilho * luz * exp(-d / (fundura * 0.28));
    v += 0.06 * (luz - 0.5) * (1.0 - corpo);
    float dobra = d - fundura * (0.42 + 0.16 * sin(p.x * 3.1 + o.f1));
    v += 0.35 * brilho * luz * exp(-dobra * dobra / (fundura * fundura * 0.012));
    v = mix(v, 0.80, nevoa);
    return mix(cor, vec3(v), smoothstep(-px, px, d));
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 p = vec2(uv.x * proporcao, uv.y);
    float px = fwidth(p.y);
    float L = proporcao;

    // céu
    float ceu = mix(0.86, 0.74, smoothstep(0.0, 0.62, uv.y));
    ceu += 0.07 * exp(-length((uv - vec2(0.12, 0.05)) * vec2(1.0, 1.4)) * 2.2);
    vec3 cor = vec3(ceu);

    // ao longe
    cor = camada(cor, Onda(0.625, 0.014, 4.2, 1.0, 0.3, 0.007, 9.0, 1.0, 1.7, 0.085, 0.05 * L, 0.22, 0.28, 0.0, 9.0), p, 0.85, 0.58, 0.15, 0.10, 0.50, px);
    cor = camada(cor, Onda(0.668, 0.018, 3.4, 1.0, 2.6, 0.009, 7.5, 2.0, 0.4, 0.080, 0.24 * L, 0.20, 0.18, 0.0, 9.0), p, 0.82, 0.50, 0.16, 0.12, 0.28, px);
    // a onda grande: sobe devagar pela esquerda e quebra à direita do meio
    cor = camada(cor, Onda(0.800, 0.012, 2.6, 1.0, 4.1, 0.006, 6.0, 1.0, 2.2, 0.335, 0.66 * L, 0.64, 0.58, 0.0, 9.0), p, 0.70, 0.17, 0.22, 0.26, 0.02, px);
    // sombra funda embaixo dela
    cor = camada(cor, Onda(0.940, 0.012, 2.4, 1.0, 1.1, 0.006, 5.0, 1.0, 0.7, 0.275, 0.79 * L, 0.52, 0.42, 0.0, 9.0), p, 0.11, 0.008, 0.08, 0.20, 0.0, px);
    // dobras claras à esquerda, que mergulham para a direita
    cor = camada(cor, Onda(0.720, 0.022, 5.2, 1.0, 1.9, 0.010, 11.0, 2.0, 0.6, 0.070, 0.10 * L, 0.16, 0.20, 0.34, 0.34), p, 0.83, 0.38, 0.11, 0.14, 0.12, px);
    cor = camada(cor, Onda(0.790, 0.024, 4.3, 1.0, 4.4, 0.010, 9.0, 2.0, 2.9, 0.090, 0.23 * L, 0.20, 0.22, 0.30, 0.52), p, 0.79, 0.30, 0.13, 0.18, 0.04, px);
    // faixa clara na frente
    cor = camada(cor, Onda(0.925, 0.018, 3.0, 1.0, 0.9, 0.008, 7.0, 2.0, 3.3, 0.175, 0.27 * L, 0.42, 0.40, 0.06, 0.80), p, 0.72, 0.13, 0.12, 0.22, 0.0, px);
    // dobra escura à direita e primeiro plano
    cor = camada(cor, Onda(0.995, 0.014, 2.3, 1.0, 2.0, 0.006, 5.5, 1.0, 0.2, 0.185, 0.90 * L, 0.46, 0.36, 0.0, 9.0), p, 0.30, 0.012, 0.09, 0.26, 0.0, px);
    cor = camada(cor, Onda(0.975, 0.014, 3.2, 1.0, 5.2, 0.005, 8.0, 2.0, 1.1, 0.040, 0.36 * L, 0.30, 0.34, 0.0, 9.0), p, 0.22, 0.05, 0.07, 0.08, 0.0, px);

    // grão fino contra faixas no degradê
    float grao = fract(sin(dot(gl_FragCoord.xy, vec2(12.9898, 78.233))) * 43758.5453);
    float g = cor.r;
    vec3 tom = g < 0.5 ? mix(sombra.rgb, meio.rgb, g * 2.0) : mix(meio.rgb, luz.rgb, g * 2.0 - 1.0);
    fragColor = vec4(tom + (grao - 0.5) / 255.0, 1.0) * qt_Opacity;
}
