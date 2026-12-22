#version 440

// Liquid glass: refracta la foto de la pantalla en el borde de un rectángulo redondeado.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 size;        // tamaño del panel
    vec4 screenRect;  // posición y tamaño actuales en pantalla
    vec2 screenSize;
    float radius;
    float bevel;      // ancho del borde que deforma
    float refraction; // píxeles de desplazamiento máximo
    float aberration; // separación de colores
    vec4 tint;
};

layout(binding = 1) uniform sampler2D sharp;
layout(binding = 2) uniform sampler2D blurred;

void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * size;
    vec2 q = abs(p) - size * 0.5 + radius;
    float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;

    vec2 n = (q.x > 0.0 && q.y > 0.0) ? normalize(q)
           : (q.x > q.y ? vec2(1.0, 0.0) : vec2(0.0, 1.0));
    n *= sign(p);

    float edge = 1.0 - clamp(-d / bevel, 0.0, 1.0);
    float bend = edge * edge * edge;

    vec2 base = screenRect.xy + qt_TexCoord0 * screenRect.zw;
    vec2 offset = -n * bend * refraction;

    // En el borde se ve más nítido (se nota la lente); en el centro, desenfocado.
    float clear = smoothstep(0.0, 1.0, edge) * 0.7;
    vec3 color;
    for (int i = 0; i < 3; i++) {
        vec2 uv = (base + offset * (1.0 + float(i - 1) * aberration)) / screenSize;
        color[i] = mix(texture(blurred, uv)[i], texture(sharp, uv)[i], clear);
    }

    color = mix(color, tint.rgb, tint.a * (1.0 - 0.5 * bend));

    // Brillos del contorno: fuertes arriba a la izquierda y abajo a la derecha.
    float facing = abs(dot(n, normalize(vec2(-0.6, -0.8))));
    float rim = smoothstep(-2.0, -0.5, d);
    float glow = smoothstep(-10.0, 0.0, d);
    color += rim * (0.18 + 0.55 * facing * facing) + glow * glow * 0.12 * facing;

    float alpha = (1.0 - smoothstep(-0.75, 0.75, d)) * qt_Opacity;
    fragColor = vec4(color * alpha, alpha);
}
