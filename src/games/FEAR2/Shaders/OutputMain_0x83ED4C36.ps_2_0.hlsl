#include "../shared.h"

// Global Parameters
float4 k_vHDRImageWeight;
float3 k_vHDRToneMapParams;

sampler2D sBloomResult0Sampler : register(s0);
sampler2D sBloomResult1Sampler : register(s1);
sampler2D sBloomResult2Sampler : register(s2);
sampler2D sSourceScreenSampler : register(s3);

struct PS_INPUT {
    float2 t0 : TEXCOORD0;
    float2 t1 : TEXCOORD1;
    float2 t2 : TEXCOORD2;
    float2 t3 : TEXCOORD3;
};

float4 main(PS_INPUT IN) : COLOR0 
{
    // 1. Sample textures
    float3 sceneColor = tex2D(sSourceScreenSampler, IN.t3).rgb;
    float3 bloom0     = tex2D(sBloomResult0Sampler, IN.t0).rgb;
    float3 bloom1     = tex2D(sBloomResult1Sampler, IN.t1).rgb;
    float3 bloom2     = tex2D(sBloomResult2Sampler, IN.t2).rgb;

    // 2. Calculate the base weighted color
    float3 weightedColor = (sceneColor * k_vHDRImageWeight.x) + 
                           (bloom0     * k_vHDRImageWeight.y) + 
                           (bloom1     * k_vHDRImageWeight.z);

    // 3. Calculate total bloom and its modifier weight
    float3 totalBloom = max(bloom0 + bloom1 + bloom2, 0.0f);
    float3 bloomModifier = max(1.0f - (totalBloom * k_vHDRImageWeight.w * 0.05), 0.0f); // k_vHDRImageWeight.w is bloom amount
	float3 safeBloom = max((((bloom0 * 0.33) + (bloom1 * 0.66) + (bloom2))* k_vHDRImageWeight.w), 0.0f);

    // 4. Combine bloom and base color using a Screen Blend formulation
    // Assembly: mad r0.xyz, r1, -r0, c2.x => 1.0 - (bloomModifier * (1.0 - weightedColor))
    //float3 hdrColor = 1.0f - (bloomModifier * (1.0f - weightedColor));
	//float3 hdrColor = weightedColor;
	//float3 hdrColor = lerp(sceneColor, safeBloom, log10(1 + 1.0));
	//float3 hdrColor = sceneColor + (safeBloom * 0.075);
	float3 hdrColor = lerp(sceneColor + (safeBloom * 0.075), weightedColor, 0.5);

    // 5. Exponential Tonemapping
    // Assembly used exp2(x * 1.44269502), which is mathematically identical to standard exp(x)
    float exposure = k_vHDRToneMapParams.z;
    float3 exposedColor = max(1.0f - exp(-hdrColor * exposure), 0.0f);
    
    // Scale the exposed color
    //float3 tonemappedColor = exposedColor * k_vHDRToneMapParams.y;
	float3 tonemappedColor = hdrColor * k_vHDRToneMapParams.y;

    // 6. Final Blend
    // Assembly used nested 'mad' instructions which expand exactly to a lerp:
    // r0 = ToneMap.x * (ToneMap.y * exposed - hdrColor) + hdrColor
    float blendFactor = k_vHDRToneMapParams.x;
    float3 finalColor = lerp(hdrColor, tonemappedColor, blendFactor);
    //finalColor.rgb = renodx::draw::RenderIntermediatePass(finalColor.rgb);
	//return float4(finalColor, 1.0f);
    return float4(pow(hdrColor, 2.2), 1.0f);
}