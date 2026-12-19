shader_type canvas_item;

uniform vec2 u_c = vec2(-0.8, 0.156);
uniform vec2 u_center = vec2(0.0, 0.0);
uniform float u_zoom = 1.0;
uniform float u_aspect = 1.5;
uniform float u_base_span = 3.2;
uniform int u_max_iter = 128;

vec3 hsl2rgb(vec3 c) {
    vec3 rgb = clamp(abs(mod(c.x * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);
    return c.z + c.y * (rgb - 0.5) * (1.0 - abs(2.0 * c.z - 1.0));
}

void fragment() {
    vec2 z = (UV - vec2(0.5)) * vec2(u_base_span * u_aspect, u_base_span) / u_zoom + u_center;
    int iter = 0;
    while (iter < u_max_iter && dot(z, z) < 4.0) {
        float nx = z.x * z.x - z.y * z.y + u_c.x;
        z.y = 2.0 * z.x * z.y + u_c.y;
        z.x = nx;
        iter += 1;
    }

    if (iter == u_max_iter) {
        COLOR = vec4(0.008, 0.012, 0.047, 1.0);
    } else {
        float z2 = dot(z, z);
        float nu = float(iter) + 1.0 - log2(0.5 * log2(z2));
        float t = clamp(nu / float(u_max_iter), 0.0, 1.0);
        float hue = mod(0.62 + t * 2.2, 1.0);
        float light = 0.42 + 0.18 * sin(t * PI);
        COLOR = vec4(hsl2rgb(vec3(hue, 0.85, light)), 1.0);
    }
}
