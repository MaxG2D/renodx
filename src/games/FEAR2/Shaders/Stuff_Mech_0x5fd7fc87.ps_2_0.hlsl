float k_fXOffset;
float k_fYOffset;
sampler2D sCurFrameMapSampler : register(s0);

float4 main(float4 t0 : TEXCOORD0) : COLOR0
{
    float2 uv     = t0.xy / t0.w;
    float2 offset = float2(-k_fXOffset, k_fYOffset);

    // Scene, plus a clamped copy matching what the 8-bit buffer used to provide
    float3 sceneHDR = tex2D(sCurFrameMapSampler, uv).rgb;
    float3 scene    = saturate(sceneHDR);
    float  luma     = saturate(dot(scene, float3(0.3, 0.59, 0.11)));

    // Three luma-dependent offset fetches (also clamped, as in the original)
    float3 sA = saturate(tex2D(sCurFrameMapSampler, uv + offset * (8.0 * (1.0 - luma) - 1.0)).rgb);
    float3 sB = saturate(tex2D(sCurFrameMapSampler, uv + offset * (-6.0 * luma - 1.0)).rgb);
    float3 sC = saturate(tex2D(sCurFrameMapSampler, uv + offset * (2.0 * luma - 1.0)).rgb);

    // Per-channel mask: R from fetch A, G from fetch C, B from fetch B
    float3 mask = float3(saturate((sA.r - 0.2) * 1.47058821), sC.g, sB.b);

    // Screen-style combination of offset fetch, scene and mask
    float3 prod = (1.0 - sC) * (1.0 - scene) * (1.0 - mask);

    // Per-channel curve of the scene (R untouched, G and B remapped)
    float3 curve = float3(scene.r,
                          saturate((scene.g - 0.3)  * 1.66666663),
                          saturate((scene.b - 0.35) * 2.22222233));

    float3 base   = saturate((0.8 - prod * (1.0 - curve)) * 1.25);
    float3 graded = pow(base, 1.0 - luma);

    // HDR: add back what the clamp removed. White graded to exactly 1.0 in the original,
    // so a pixel at 4.0 now comes out at 4.0 instead of being crushed to 1.0.
    //return float4(max(graded + (sceneHDR - scene), 0.0), 0.0);
    return float4(max(sceneHDR,0.0), 0.0);
}