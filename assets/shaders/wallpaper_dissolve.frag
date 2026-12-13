#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress;
    float seed;
    vec2 origin1;
    vec2 origin2;
    vec4 accentColor;
};

layout(binding = 1) uniform sampler2D source;

float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21) + seed);
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float vnoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
    float v = 0.0;
    float amp = 0.5;
    mat2 rot = mat2(0.8, 0.6, -0.6, 0.8);
    for (int i = 0; i < 3; i++) {
        v += amp * vnoise(p);
        p = rot * p * 2.0 + 17.0;
        amp *= 0.5;
    }
    return v;
}

void main() {
    // Keep the bloom balanced near the screen center
    vec2 center = mix(vec2(0.5, 0.5), origin1, 0.45);

    // Aspect-corrected radial distance from the wave origin
    vec2 delta = (qt_TexCoord0 - center) * vec2(1.7778, 1.0);
    float r = length(delta);
    vec2 dir = r > 0.0001 ? delta / r : vec2(1.0, 0.0);

    // Organic fluid warp of the wavefront
    float warp = fbm(delta * 2.6 + vec2(seed * 0.13, -seed * 0.09)) * 0.32 + fbm(delta * 5.2 - progress * 0.6) * 0.10;
    float field = r * 0.58 + warp;

    // Normalized so progress 0 is invisible and 1 is fully settled
    float p = progress * 1.48 - 0.12;

    // Soft feathered reveal mask
    float reveal = smoothstep(-0.10, 0.06, p - field);
    if (reveal <= 0.001) {
        fragColor = vec4(0.0);
        return;
    }
    if (progress >= 1.0) {
        fragColor = texture(source, qt_TexCoord0) * qt_Opacity;
        return;
    }

    // Silky wavefront ribbon
    float front = exp(-pow((p - field) / 0.055, 2.0)) * (1.0 - smoothstep(0.85, 1.0, progress));

    // Liquid-glass refraction offset
    vec2 refractUv = clamp(qt_TexCoord0 - dir * 0.016 * front, 0.001, 0.999);

    // Delicate prismatic chromatic sheen along the wave direction
    float ca = 0.0045 * front;
    float cr = texture(source, clamp(refractUv + dir * ca, 0.001, 0.999)).r;
    vec4 cg = texture(source, refractUv);
    float cb = texture(source, clamp(refractUv - dir * ca, 0.001, 0.999)).b;
    vec3 rgb = vec3(cr, cg.g, cb);

    // Subtle luminous Orion accent rim glow
    rgb += accentColor.rgb * cg.a * front * 0.28;

    fragColor = vec4(rgb * reveal, cg.a * reveal) * qt_Opacity;
}
