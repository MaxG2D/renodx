#include "../shared.h"
#include "../FakeHDRGain.hlsl"

// Global Parameters
float2 k_vHDRRangeAndExposure;
sampler2D sDiffuseMapSampler  : register(s0);
sampler2D sEmissiveMapSampler : register(s1);

struct PS_INPUT {
    // t0.xy = Texture coordinates for sampling maps
    // t0.z  = Alpha reference value for pixel clipping (alpha test)
    float3 t0 : TEXCOORD0; 
};

float4 main(PS_INPUT IN) : COLOR0 
{
    // Constants from assembly: c1.xyz = NTSC weights, c1.w = 16.0 intensity scale
    const float3 LUMINANCE_WEIGHTS = float3(0.3f, 0.59f, 0.11f);
    const float ALPHA_SCALE = 16.0f;
    // Sample the Diffuse Map and perform Alpha Testing (texkill)
    // Assembly: 
    //   texld r0, t0, s0
    //   add r0, r0.w, -t0.z
    //   texkill r0
    float4 diffuseSample = tex2D(sDiffuseMapSampler, IN.t0.xy);
    // clip() discards the pixel if (diffuseSample.a - referenceValue) < 0
    clip(diffuseSample.a - IN.t0.z);
    // Sample the Emissive Map
    float4 emissiveSample = tex2D(sEmissiveMapSampler, IN.t0.xy);
    emissiveSample.rgb = FakeHDRGain::ApplyFakeHDRGain(emissiveSample.rgb,
                                                       CUSTOM_EMISSIVES_GLOW,
                                                       CUSTOM_EMISSIVES_GLOW_CONTRAST,
                                                       CUSTOM_EMISSIVES_GLOW_SATURATION);
    // Calculate HDR-Exposed RGB Color for the Emissive Output
    // Assembly: mul r1.xyz, r0, c0.y
    float exposure = k_vHDRRangeAndExposure.y;
    float3 exposedColor = emissiveSample.rgb * exposure;
    // Extract Luminance & Scale for Bloom/Glow Mask
    float luminance = dot(exposedColor, LUMINANCE_WEIGHTS);
    float hdrRange = k_vHDRRangeAndExposure.x;
    // Scale by HDR range and the emissive texture's alpha mask
    float maskedLuminance = (luminance * hdrRange * emissiveSample.a);
    // Pack Final Intensity into Alpha
    // Assembly: mul r1.w, r0.x, c1.w (c1.w is 16.0)
    float finalAlpha = maskedLuminance * ALPHA_SCALE;
    // Output Color and Packed Glow Mask
    // Assembly: mov oC0, r1
    return float4(exposedColor, finalAlpha);
}