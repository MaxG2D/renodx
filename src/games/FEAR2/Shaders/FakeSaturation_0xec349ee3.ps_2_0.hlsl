//-----------------------------------------------------------------------------
// Parameters
//-----------------------------------------------------------------------------
float k_fDesaturation          : register(c0);
float k_fDesaturation_ColorB   : register(c1);
float k_fDesaturation_ColorG   : register(c2);
float k_fDesaturation_ColorR   : register(c3);

//-----------------------------------------------------------------------------
// Samplers
//-----------------------------------------------------------------------------
sampler2D sCurFrameMapSampler  : register(s0);

//-----------------------------------------------------------------------------
// Input Structure
//-----------------------------------------------------------------------------
struct PS_INPUT {
    float2 uv0 : TEXCOORD0; // Screen-space UV coordinates
};

//-----------------------------------------------------------------------------
// Main Shader Program
//-----------------------------------------------------------------------------
float4 main(PS_INPUT IN) : COLOR0
{
    // 1. Sample the current frame texture
    float4 frameColor = tex2D(sCurFrameMapSampler, IN.uv0);

    // 2. Compute standard perceptual luminance (grayscale)
    // Uses standard weights: Red (0.3), Green (0.59), Blue (0.11)
    float luminance = dot(frameColor.rgb, float3(0.3, 0.59, 0.11));

    // 3. Apply custom color channel multipliers to the luminance
    // This allows the desaturated look to lean toward a specific color tone (e.g., sepia, cold blue)
    float3 tintedDesat = float3(
        luminance * k_fDesaturation_ColorR,
        luminance * k_fDesaturation_ColorG,
        luminance * k_fDesaturation_ColorB
    );

    // 4. Linearly interpolate between the original color and the tinted desaturation
    // Controlled by the k_fDesaturation parameter (c0.x)
    //float3 finalColor = lerp(frameColor.rgb, tintedDesat, k_fDesaturation);
	float3 finalColor = lerp(frameColor.rgb, tintedDesat, 0.0);

    // Alpha is explicitly set to 0 (or unused in screen-space post-processing)
    return float4(finalColor, 0.0);
}