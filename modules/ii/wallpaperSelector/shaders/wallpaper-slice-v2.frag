#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 viewport;
    vec2 quadOrigin;
    vec2 quadSize;
    vec2 imageScale;
    float pivotY;
    float revealRadius;
    float angle;
    float halfSector;
    float imageReady;
    vec4 fallbackColor;
} ubuf;

layout(binding = 1) uniform sampler2D wallpaper;

void main() {
    vec2 pixel = ubuf.quadOrigin + qt_TexCoord0 * ubuf.quadSize;
    vec2 ray = pixel - vec2(ubuf.viewport.x * 0.5, ubuf.pivotY);
    float revealEdge = ubuf.revealRadius - length(ray);
    if (revealEdge <= 0.0)
        discard;

    float seam = 0.0;
    if (ubuf.halfSector < 3.14) {
        vec2 direction = vec2(sin(ubuf.angle), cos(ubuf.angle));
        float along = dot(ray, direction);
        float across = abs(dot(ray, vec2(direction.y, -direction.x)));
        float edge = along * sin(ubuf.halfSector) - across * cos(ubuf.halfSector);
        if (edge < 0.0)
            discard;
        seam = (1.0 - smoothstep(0.0, 1.15, edge)) * 0.52;
    }

    // Apply the desktop's centered crop in screen space. Only the mask rotates.
    vec2 uv = (pixel / ubuf.viewport - 0.5) * ubuf.imageScale + 0.5;
    vec4 color = ubuf.fallbackColor;
    if (ubuf.imageReady > 0.5) {
        vec4 imageColor = texture(wallpaper, uv);
        color = imageColor + ubuf.fallbackColor * (1.0 - imageColor.a);
    }
    color.rgb = mix(color.rgb, vec3(0.96) * color.a, seam);
    fragColor = color * smoothstep(0.0, 1.5, revealEdge) * ubuf.qt_Opacity;
}
