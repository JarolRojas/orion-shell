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

void main() {
    const vec2 grid = vec2(96.0, 54.0);
    const float band = 0.15;

    vec2 cell = floor(qt_TexCoord0 * grid);
    vec2 cellUv = (cell + 0.5) / grid;

    // Aspect-corrected distance to the nearest origin
    vec2 aspect = vec2(1.7778, 1.0);
    float d1 = length((cellUv - origin1) * aspect);
    float d2 = length((cellUv - origin2) * aspect);
    float dist = min(d1, d2) / 2.0;

    float cluster = hash(floor(cell * 0.25) + 7.0);
    float noise = hash(cell);

    // Per-cell threshold in [0.0, 0.84]
    float t = clamp(dist, 0.0, 1.0) * 0.55 + cluster * 0.17 + noise * 0.12;
    t = clamp(t, 0.0, 0.84);

    // Scale progress so that 1.0 is past every cell's front band
    float p = progress * (0.84 + band);

    // Stage 1: old wallpaper still visible underneath
    if (p < t) {
        fragColor = vec4(0.0);
        return;
    }

    // Stage 3: final sharp pixel
    if (progress >= 1.0 || p >= t + band) {
        fragColor = texture(source, qt_TexCoord0) * qt_Opacity;
        return;
    }

    // Stage 2: active decomposition front
    float f = (p - t) / band;
    float split = 0.0025 * (1.0 - f);
    vec4 sr = texture(source, cellUv + vec2(split, 0.0));
    vec4 sg = texture(source, cellUv);
    vec4 sb = texture(source, cellUv - vec2(split, 0.0));
    vec4 c = vec4(sr.r, sg.g, sb.b, sg.a);

    float scan = 0.85 + 0.15 * sin(qt_TexCoord0.y * grid.y * 6.2831853 + progress * 60.0);
    float flicker = step(0.35, hash(cell + floor(progress * 24.0)));
    float edge = (1.0 - f) * (1.0 - f);

    vec3 rgb = c.rgb * scan;
    rgb += accentColor.rgb * c.a * edge * (0.6 + 0.4 * flicker);

    float a = mix(0.55 + 0.45 * flicker, 1.0, f);
    fragColor = vec4(rgb * a, c.a * a) * qt_Opacity;
}
