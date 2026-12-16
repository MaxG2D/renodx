//-----------------------------------------------------------------------------
// Samplers
//-----------------------------------------------------------------------------
sampler2D sMaskMapSampler     : register(s0);
sampler2D sCurFrameMapSampler : register(s1);

// Default parameters matching vanilla behavior at BLUR_STRENGTH = 1.0
static const float  BLUR_STRENGTH = 1.0;
static const float2 BLUR_CENTER   = float2(0.5, 0.5);
static const float  VANILLA_SCALE = 4.29; // Matches mean offset of vanilla 17-tap weights

struct PS_INPUT {
    float2 uv0      : TEXCOORD0;
    float3 blurData : TEXCOORD1; // xy: radial step scale, z: radial distance exponent
    float4 maskUVs  : TEXCOORD2; // xy: mask UV 1, zw: mask UV 2
    float4 tint     : COLOR0;    // Vertex color / tint
};

float4 main(PS_INPUT IN) : COLOR0
{
    float2 delta = (IN.uv0 - BLUR_CENTER) * 2.0;
    float distSq = saturate(dot(delta, delta));
    float falloff = pow(distSq, IN.blurData.z * 0.5);
    float2 stepVec = delta * IN.blurData.xy * falloff * (BLUR_STRENGTH * VANILLA_SCALE);

    // 7-tap tapered blur (weights: 1 + 6 + 5 + 4 + 3 + 2 + 1 = 22)
    float3 c = tex2D(sCurFrameMapSampler, IN.uv0).rgb;
    c += tex2D(sCurFrameMapSampler, IN.uv0 - stepVec).rgb       * 6.0;
    c += tex2D(sCurFrameMapSampler, IN.uv0 - stepVec * 2.0).rgb * 5.0;
    c += tex2D(sCurFrameMapSampler, IN.uv0 - stepVec * 3.0).rgb * 4.0;
    c += tex2D(sCurFrameMapSampler, IN.uv0 - stepVec * 4.0).rgb * 3.0;
    c += tex2D(sCurFrameMapSampler, IN.uv0 - stepVec * 5.0).rgb * 2.0;
    c += tex2D(sCurFrameMapSampler, IN.uv0 - stepVec * 6.0).rgb;

    c *= (1.0 / 22.0);

    // Dual mask screen blend and vertex tint
    float4 m1 = tex2D(sMaskMapSampler, IN.maskUVs.xy);
    float4 m2 = tex2D(sMaskMapSampler, IN.maskUVs.zw);
    float4 mask = m1 + m2 - m1 * m2;

    float4 o;
    o.rgb = c * mask.rgb * IN.tint.rgb;
    o.a   = mask.a * IN.tint.a;
    return o;
}