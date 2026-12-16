// Global Parameters
float2 k_vHDRRangeAndExposure;
sampler2D sEmissiveMapSampler : register(s0);

struct PS_INPUT {
    float2 uv : TEXCOORD0;
};

float4 main(PS_INPUT IN) : COLOR0 
{
    // c1.xyz = NTSC Luminance weights, c1.w = 16.0 multiplier
    const float3 LUMINANCE_WEIGHTS = float3(0.3f, 0.59f, 0.11f);
    const float ALPHA_SCALE = 16.0f;

    // 1. Sample the emissive texture (RGB = Color, A = Mask)
    float4 emissiveSample = tex2D(sEmissiveMapSampler, IN.uv);
	float emissiveSampleMax = max(max(emissiveSample.x, max(emissiveSample.y, max(emissiveSample.z, emissiveSample.w))), 0.0001) / 4;
	float emissiveSampleMin = max(min(emissiveSample.x, min(emissiveSample.y, min(emissiveSample.z, emissiveSample.w))), 0.0001) / 4;
    // 2. Calculate the HDR-exposed RGB color
    // Assembly: mul r1.xyz, r0, c0.y
    float exposure = k_vHDRRangeAndExposure.y;
	//float3 exposedColor = emissiveSample.rgb * exposure;
    float3 exposedColor = emissiveSample.rgb * exposure * ((emissiveSampleMax * emissiveSampleMin) * 2000);
	//float3 exposedColor = emissiveSample.rgb * exposure * lerp(1, emissiveSampleMax * 2500 ,emissiveSampleMin);

    // 3. Convert exposed color to luminance
    // Assembly: dp3 r0.x, r1, c1
    float luminance = dot(exposedColor, LUMINANCE_WEIGHTS);

    // 4. Scale by HDR range
    // Assembly: mul r0.x, r0.x, c0.x
    float hdrRange = k_vHDRRangeAndExposure.x;
    float scaledLuminance = luminance * hdrRange;

    // 5. Mask the intensity using the texture's alpha channel
    // Assembly: mul r0.x, r0.w, r0.x
    float maskedLuminance = scaledLuminance * emissiveSample.a;

    // 6. Scale the final intensity for the alpha channel output
    // Assembly: mul r1.w, r0.x, c1.w (c1.w is 16)
    float finalAlpha = maskedLuminance * ALPHA_SCALE;

    // 7. Output the exposed RGB color, and the packed glow intensity in Alpha
    // Assembly: mov oC0, r1 (r1.xyz is exposedColor, r1.w is finalAlpha)
    return float4(exposedColor, finalAlpha);
}