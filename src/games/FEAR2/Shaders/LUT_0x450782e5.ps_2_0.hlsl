//-----------------------------------------------------------------------------
// Parameters
//-----------------------------------------------------------------------------
float  k_fFade         : register(c0);
float3 k_vColorWeights : register(c1);

//-----------------------------------------------------------------------------
// Samplers
//-----------------------------------------------------------------------------
sampler2D sGradientMap0Sampler : register(s0);
sampler2D sGradientMap1Sampler : register(s1);
sampler2D sCurFrameMapSampler  : register(s2);

//-----------------------------------------------------------------------------
// Input Structure
//-----------------------------------------------------------------------------
struct PS_INPUT
{
    float4 vertexColor : COLOR0;
    float2 uv0         : TEXCOORD0;
};

//-----------------------------------------------------------------------------
// Main Shader Program
//-----------------------------------------------------------------------------
float4 main(PS_INPUT IN) : COLOR0
{
    // Sample HDR renderer output.
    float4 frameColor = pow(tex2D(sCurFrameMapSampler, IN.uv0),1/2.2);

    // Preserve the original LUT intensity calculation.
    float intensity = dot(frameColor.rgb, k_vColorWeights);

    // Do not clamp or otherwise modify the original lookup coordinate.
    float2 lutUV = float2(0.5, intensity);

    // Sample gradient maps.
    float4 grad0 = tex2D(sGradientMap0Sampler, lutUV);
    float4 grad1 = tex2D(sGradientMap1Sampler, lutUV);

    // Preserve the original blending and vertex tint.
    float4 gradedColor = lerp(grad0, grad1, k_fFade) * IN.vertexColor;

    // Normalize weights for luminance calculations.
    float weightSum = dot(k_vColorWeights, float3(1.0, 1.0, 1.0));
    float3 luminanceWeights = k_vColorWeights / max(weightSum, 1e-6);

    // Calculate original and graded luminance.
    float sourceLuminance = dot(frameColor.rgb, luminanceWeights);
    float gradedLuminance = dot(gradedColor.rgb, luminanceWeights);

    // Replace graded luminance with original HDR luminance.
    float3 outputColor = gradedColor.rgb +
                         (sourceLuminance - gradedLuminance);

    return pow(float4(outputColor, gradedColor.a), 2.2);
}