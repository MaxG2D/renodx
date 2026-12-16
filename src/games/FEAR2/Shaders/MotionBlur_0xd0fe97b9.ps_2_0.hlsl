// 1 = original blur reproduced from the assembly
// 0 = improved blur (normalized Gaussian that keeps the brightness of bright pixels)
#define VANILLA_BLUR 0

float k_fAfterImageColor;
float k_fAfterImageHDR;
float k_fSampleScale;

sampler2D sVelocityBufferSampler : register(s0);
sampler2D sCurFrameMapSampler    : register(s1);
sampler2D sLastFrameMapSampler   : register(s2);

#if !VANILLA_BLUR
static const int   HALF_TAPS      = 4;    // tap pairs: 4 = 9 taps (fits ps_2_0); 10 = 21 taps needs ps_2_b or better
static const float REACH          = 0.8;  // outermost tap as a fraction of the blur vector (1.0 = the original span)
static const float HIGHLIGHT_KEEP = 16.0; // 0 = plain Gaussian average; higher = bright pixels survive the smear
#endif

float4 main(float2 velUV : TEXCOORD0, float2 uv : TEXCOORD1) : COLOR0
{
    // Velocity is stored in [0,1] with 0.5 = no motion; the full range is 0.036 * (v - 0.5) UV.
    // The 0.036 is applied at the taps instead, so it folds into compile-time constants.
	float MBAmount = 1;
    float2 d        = tex2D(sVelocityBufferSampler, velUV).xy - 0.5;
    float2 blurVec  = d * k_fSampleScale * MBAmount;
    bool   isStatic = max(abs(d.x), abs(d.y)) <= 0.0196078438;     // 5/255, as in the original

    float4 center = tex2D(sCurFrameMapSampler, uv);
    float4 blurred;

#if VANILLA_BLUR
    // Original: taps at -1.0 .. +1.0 of the blur vector in steps of 0.2, Gaussian weights from the assembly
    blurred = tex2D(sCurFrameMapSampler, uv - blurVec * 0.036)  * 0.00876415055
            + tex2D(sCurFrameMapSampler, uv - blurVec * 0.0288) * 0.0269954838
            + tex2D(sCurFrameMapSampler, uv - blurVec * 0.0216) * 0.0647588
            + tex2D(sCurFrameMapSampler, uv - blurVec * 0.0144) * 0.120985359
            + tex2D(sCurFrameMapSampler, uv - blurVec * 0.0072) * 0.176032662
            + center                                            * 0.199471146
            + tex2D(sCurFrameMapSampler, uv + blurVec * 0.0072) * 0.176032662
            + tex2D(sCurFrameMapSampler, uv + blurVec * 0.0144) * 0.120985359
            + tex2D(sCurFrameMapSampler, uv + blurVec * 0.0216) * 0.0647588
            + tex2D(sCurFrameMapSampler, uv + blurVec * 0.0288) * 0.0269954838
            + tex2D(sCurFrameMapSampler, uv + blurVec * 0.036)  * 0.00876415055;
#else
    // Gaussian, sigma = 0.4 of the vector (same shape as the original).
    //   A = sum(w * s)        plain Gaussian sum
    //   Q = sum(w * luma * s) same, with each tap also weighted by its own luma
    //   result = (A + K*Q) / (sum(w) + K*luma(A))   [= weights of w * (1 + K*luma), normalized]
    const float3 LUMA = float3(0.3, 0.59, 0.11);

    float4 A         = center;
    float4 Q         = center * dot(center.rgb, LUMA);
    float  weightSum = 1.0;

    [unroll]
    for (int i = 1; i <= HALF_TAPS; i++)
    {
        float  t  = REACH * i / HALF_TAPS;
        float  w  = exp(-3.125 * t * t);
        float4 sp = tex2D(sCurFrameMapSampler, uv + blurVec * (0.036 * t));
        float4 sn = tex2D(sCurFrameMapSampler, uv - blurVec * (0.036 * t));

        A += (sp + sn) * w;
        Q += sp * dot(sp.rgb, LUMA * w) + sn * dot(sn.rgb, LUMA * w);
        weightSum += 2.0 * w;
    }
    blurred = (A + HIGHLIGHT_KEEP * Q) / (weightSum + HIGHLIGHT_KEEP * dot(A.rgb, LUMA));
#endif

    // Shared by both paths: dead zone and after-image as in the assembly
    float4 cur  = isStatic ? center : blurred;
    float4 last = tex2D(sLastFrameMapSampler, uv);

    float3 rgb = lerp(cur.rgb, last.rgb, k_fAfterImageColor * 0.75); // Afterimage effect
    float  a   = max(cur.a, lerp(cur.a, last.a, k_fAfterImageHDR));   // same result as the original compare for k >= 0
    return float4(rgb, a);
}