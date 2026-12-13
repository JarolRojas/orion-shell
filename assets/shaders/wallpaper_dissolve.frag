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
    // Fine monospace-proportioned character grid (tall cells, ~3:1 like real ASCII glyphs)
    const vec2 grid = vec2(160.0, 54.0);
    const float band = 0.22;

    vec2 cell = floor(qt_TexCoord0 * grid);
    vec2 cellUv = (cell + 0.5) / grid;

    // Gentle diagonal typing sweep: characters paint line by line across the screen
    float sweep = cellUv.y * 0.42 + cellUv.x * 0.30;

    // Soft radial ripple from the first origin
    vec2 aspect = vec2(1.7778, 1.0);
    float dist = length((cellUv - origin1) * aspect) / 1.6;

    // Subtle per-character and per-line organic noise
    float noise = hash(cell);
    float lineNoise = hash(vec2(0.0, cell.y) + 13.0);
    float organic = noise * 0.10 + lineNoise * 0.06;

    // Full-screen threshold spanning [0.0, 0.78]
    float t = sweep * 0.55 + dist * 0.30 + organic;
    t = clamp(t, 0.0, 0.78);

    // Scale progress so that 1.0 reaches past every cell's front band
    float p = progress * (0.78 + band);

    // Stage 1: old wallpaper still visible underneath
    if (p <= t) {
        fragColor = vec4(0.0);
        return;
    }

    // Stage 3: final sharp pixel
    if (progress >= 1.0 || p >= t + band) {
        fragColor = texture(source, qt_TexCoord0) * qt_Opacity;
        return;
    }

    // Stage 2: active paint front
    float f = clamp((p - t) / band, 0.0, 1.0);

    // Crisp real texture stays sharp while its glyphs appear
    vec4 c = texture(source, qt_TexCoord0);

    // Softly reveal each tall character cell top-to-bottom
    vec2 local = fract(qt_TexCoord0 * grid);
    float glyphFill = smoothstep(local.y - 0.35, local.y + 0.15, f * 1.25);

    // Smooth alpha fade
    float a = smoothstep(0.0, 0.85, f) * mix(0.25, 1.0, glyphFill);

    // Delicate phosphor/cursor highlight bell curve
    float glow = sin(f * 3.14159265) * (1.0 - f);

    fragColor = vec4((c.rgb + accentColor.rgb * c.a * glow * 0.30) * a, c.a * a) * qt_Opacity;
}
