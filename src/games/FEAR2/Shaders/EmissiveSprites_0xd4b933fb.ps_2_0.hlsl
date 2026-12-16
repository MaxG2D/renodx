// ==========================================
// GLOBAL PARAMETERS & REGISTERS
// ==========================================
float  k_fHDRScale;             // c0: Global HDR intensity scale multiplier
float4 k_vFogParameters;        // c1: x = Start, y = Density, z = Max Opacity, w = Power
float2 k_vHDRRangeAndExposure;  // c2: x = HDR Range
sampler2D sDiffuseMapSampler : register(s0);

struct PS_INPUT {
    float2 uv      : TEXCOORD1; // t1.xy (Texture coordinates)
    float4 depth   : TEXCOORD2; // t2 (t2.w holds view-space depth/distance for fog)
    float4 extra   : TEXCOORD4; // t4 (Additional vertex lighting/mask data)
    float4 color   : COLOR0;    // v0 (Vertex color)
};

float4 main(PS_INPUT IN) : COLOR0 
{
    const float3 LUMINANCE_WEIGHTS = float3(0.3f, 0.59f, 0.11f);

    // 1. Sample Texture
    // Assembly: texld r0, t1, s0
    float4 surfaceColor = tex2D(sDiffuseMapSampler, IN.uv);

    // 2. Exponential Distance Fog Calculation
    // Assembly matches the standard game fog formula we saw in the red dot sight shader
    float distancePastFogStart = max(0.0f, IN.depth.w - k_vFogParameters.x);
    float fogFactor = saturate(distancePastFogStart * k_vFogParameters.y);
    float fogDensity = pow(fogFactor, k_vFogParameters.w);
    float fogVisibility = 1.0f - (fogDensity * k_vFogParameters.z);

    // 3. Combine Surface Color with Vertex Lighting and Interpolators
    // Assembly: 
    //   mul r0, r0, v0
    //   mul r0, r0, t4
    float4 combinedColor = surfaceColor * IN.color * IN.extra * 2;

    // 4. Apply Fog and Premultiply RGB by Alpha
    // Assembly: 
    //   mul r0.xyz, r1.x, r0 (Apply fog visibility)
    //   mul r0.xyz, r0.w, r0 (Scale RGB by Alpha)
    float3 finalRGB = combinedColor.rgb * fogVisibility;
    finalRGB *= combinedColor.a; // Emissive boost scaling via alpha

    // 5. Pack HDR Luminance into Alpha Channel
    // Assembly: 
    //   dp3 r1.x, r0, c4      (Extract luminance of final RGB)
    //   mul r1.x, r1.x, c2.x  (Scale by HDR Range)
    //   mul r0.w, r1.x, c0.x  (Scale by HDR Scale -> outputs to r0.w)
    float luminance = dot(finalRGB, LUMINANCE_WEIGHTS);
    float hdrIntensity = luminance * k_vHDRRangeAndExposure.x * k_fHDRScale;

    // 6. Output Color with Packed HDR Alpha
    return float4(finalRGB, hdrIntensity);
}