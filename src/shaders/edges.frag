#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float lo;
    float hi;
};
layout(binding = 1) uniform sampler2D source;

void main() {
    float x = qt_TexCoord0.x;
    float a = (lo > 0.0 ? smoothstep(0.0, lo, x) : 1.0) * (1.0 - smoothstep(1.0 - hi, 1.0, x));
    fragColor = texture(source, qt_TexCoord0) * a * qt_Opacity;
}
