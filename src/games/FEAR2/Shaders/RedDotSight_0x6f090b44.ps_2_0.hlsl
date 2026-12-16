float4 k_vFogParameters;      // x: start, y: scale, z: max strength, w: falloff exponent
float4 k_vObjectLightColor;   // only .w is used
sampler2D sAdditiveMapSampler : register(s0);

float4 main(float2 uv      : TEXCOORD0,
            float  fogDist : TEXCOORD1,
            float4 color   : COLOR0) : COLOR0
{
    // Fog factor
    float fogT      = min(max(fogDist - k_vFogParameters.x, 0.0) * k_vFogParameters.y, 1.0);
    float fogFactor = 1.0 - pow(max(fogT, 0.0), k_vFogParameters.w) * k_vFogParameters.z;

    // Premultiply by texture alpha, then scale by light intensity and vertex alpha
    float4 tex = tex2D(sAdditiveMapSampler, uv);
    float3 result = tex.rgb * tex.a * (k_vObjectLightColor.w * 10) * color.w * fogFactor;

    // Alpha is hardcoded to 1 in the assembly
    return float4(result, 1.0);
}