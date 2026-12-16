float k_fDesaturation;
float k_fDesaturation_ColorB;
float k_fDesaturation_ColorG;
float k_fDesaturation_ColorR;
float k_fDesaturation_Luminance;
float k_fFilmGrain;
float k_fFilmGrain_Luminance;
float k_fFilmGrain_Scale;

sampler2D sNoiseTextureSampler : register(s0);
sampler2D sCurFrameMapSampler  : register(s1);

float4 main(float2 uv : TEXCOORD0) : COLOR0
{
    // Film grain: two noise fetches at different scales, centered on zero
    float2 scaledUV = (uv - 0.5) * k_fFilmGrain_Scale;
    float3 noise1 = tex2D(sNoiseTextureSampler, scaledUV + 0.5).rgb;
    float3 noise2 = tex2D(sNoiseTextureSampler, scaledUV * 2.0 + 0.5).rgb;
    float3 grain  = noise1 * noise2 - 0.5;

    // Scene and luminance
    float3 scene = tex2D(sCurFrameMapSampler, uv).rgb;
    float luma = dot(scene, float3(0.3, 0.59, 0.11));

    // Luminance-dependent tinted desaturation
    float3 desat = luma * float3(k_fDesaturation_ColorR,
                                 k_fDesaturation_ColorG,
                                 k_fDesaturation_ColorB);
    float desatAmount = saturate(k_fDesaturation - luma * k_fDesaturation_Luminance);
    float3 graded = lerp(scene, desat, desatAmount);

    // graded = min(graded, 1.0);

    // Luminance-dependent grain
    float grainAmount = saturate(k_fFilmGrain - luma * k_fFilmGrain_Luminance);
    //float3 result = graded + grain * grainAmount;
	float3 result = graded + grain * grainAmount * 0.25;
    // The 8-bit target used to clamp negatives for free; grain can push dark pixels below 0
    return float4(max(result, 0.0), 0.0);
}