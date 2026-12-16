// UI shader: fog-faded, alpha-premultiplied color, with luminance written to alpha

float4  k_vFogParameters;         // x: fog start distance
                                  // y: fog distance scale
                                  // z: max fog strength
                                  // w: fog falloff exponent
float2  k_vHDRRangeAndExposure;   // x: exposure (y unused)
sampler2D sDiffuseMapSampler : register(s0);

struct PS_INPUT
{
    float2 uv        : TEXCOORD1;
    float4 fogInput  : TEXCOORD2;   // only .w is used (fog distance)
    float4 tint      : TEXCOORD4;
    float4 vertColor : COLOR0;
};

static const float3 LUMA_WEIGHTS = float3(0.300000012, 0.589999974, 0.109999999);

float4 main(PS_INPUT input) : COLOR0
{
    // --- Fog factor ---
    float fogStart    = k_vFogParameters.x;
    float fogScale    = k_vFogParameters.y;
    float fogStrength = k_vFogParameters.z;
    float fogExponent = k_vFogParameters.w;

    float fogDistance = max(input.fogInput.w - fogStart, 0.0);
    float fogT        = min(fogDistance * fogScale, 1.0);
    // HDR port: float targets keep NaN/Inf, so guard pow().
    // Original: pow(fogT, fogExponent), where negative fogT is possible if fogScale < 0.
    fogT = max(fogT, 0.0);
    float fogAmount = pow(fogT, fogExponent);
    fogAmount = isfinite(fogAmount) ? fogAmount : 1.0;   // legacy: Inf was clamped to max on write
    float fogFactor   = 1.0 - fogAmount * fogStrength;   // 1 = no fog, lower = more faded

    // --- Base color ---
    float4 color = tex2D(sDiffuseMapSampler, input.uv);
    color *= input.vertColor;
    color *= input.tint;

    // --- Apply fog, then premultiply by alpha ---
    color.rgb = fogFactor * color.rgb;
    color.rgb = color.a * color.rgb;

    // --- Output: alpha channel is replaced by exposure-scaled luminance ---
    float luminance = dot(color.rgb, LUMA_WEIGHTS);
    color.a = luminance * k_vHDRRangeAndExposure.x;

	color = max(color, 0.0);	// at least never emit negatives
	color = pow(color, 2.2);	// Gamma correction after HDR upgrade
    return color;
}