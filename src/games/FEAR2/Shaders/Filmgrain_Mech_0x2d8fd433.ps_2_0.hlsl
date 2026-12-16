float k_fFilmGrain;
float k_fFilmGrain_Scale;

sampler2D sNoiseTextureSampler : register(s0);
sampler2D sCurFrameMapSampler  : register(s1);

float4 main(float2 uv : TEXCOORD0) : COLOR0
{
    // Two noise fetches at different scales, multiplied and centered on zero
    //float2 scaledUV = (uv - 0.5) * k_fFilmGrain_Scale;
	float2 scaledUV = (uv - 0.5) * k_fFilmGrain_Scale * 2;
    float3 noise1 = tex2D(sNoiseTextureSampler, scaledUV + 0.5).rgb;
    float3 noise2 = tex2D(sNoiseTextureSampler, scaledUV * 2.0 + 0.5).rgb;
    float3 grain  = noise1 * noise2 - 0.5;

    float3 scene = tex2D(sCurFrameMapSampler, uv).rgb;

    // scene = min(scene, 1.0);
    //float3 result = scene + grain * k_fFilmGrain;
	float3 result = scene + grain * k_fFilmGrain * 0.25;

    // The 8-bit target used to clamp negatives for free; grain can push dark pixels below 0
    return float4(max(result, 0.0), 0.0);
}