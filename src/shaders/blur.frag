#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 dir;
    float sat;
    float s2;
};
layout(binding = 1) uniform sampler2D source;

void main() {
    vec4 c = vec4(0.0);
    float w = 0.0;
    for (int i = -20; i <= 20; i++) {
        float k = exp(-float(i * i) / s2);
        c += texture(source, qt_TexCoord0 + dir * float(i)) * k;
        w += k;
    }
    c /= w;
    float l = dot(c.rgb, vec3(0.2126, 0.7152, 0.0722));
    fragColor = vec4(mix(vec3(l), c.rgb, sat), c.a) * qt_Opacity;
}
