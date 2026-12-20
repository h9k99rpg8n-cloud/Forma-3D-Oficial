#include <metal_stdlib>
using namespace metal;

struct Uniforms {
    float4x4 mvp;
};

struct LineVertexIn {
    float3 position [[attribute(0)]];
    float4 color    [[attribute(1)]];
};

struct LineVertexOut {
    float4 position [[position]];
    float4 color;
};

vertex LineVertexOut lineVertex(LineVertexIn in [[stage_in]],
                                constant Uniforms &uniforms [[buffer(1)]]) {
    LineVertexOut out;
    out.position = uniforms.mvp * float4(in.position, 1.0);
    out.color = in.color;
    return out;
}

fragment float4 lineFragment(LineVertexOut in [[stage_in]]) {
    return in.color;
}

struct MeshVertexIn {
    float3 position [[attribute(0)]];
    float3 normal   [[attribute(1)]];
    float4 color    [[attribute(2)]];
};

struct MeshVertexOut {
    float4 position [[position]];
    float3 normal;
    float4 color;
};

vertex MeshVertexOut meshVertex(MeshVertexIn in [[stage_in]],
                                constant Uniforms &uniforms [[buffer(1)]]) {
    MeshVertexOut out;
    out.position = uniforms.mvp * float4(in.position, 1.0);
    out.normal = in.normal;
    out.color = in.color;
    return out;
}

fragment float4 meshFragment(MeshVertexOut in [[stage_in]]) {
    float3 lightDirection = normalize(float3(0.5, -0.6, 0.8));
    float diffuse = max(dot(normalize(in.normal), lightDirection), 0.0);
    float intensity = 0.35 + 0.65 * diffuse;
    return float4(in.color.rgb * intensity, in.color.a);
}
