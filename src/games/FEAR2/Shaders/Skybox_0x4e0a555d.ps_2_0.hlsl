//-----------------------------------------------------------------------------
// Parameters
//-----------------------------------------------------------------------------
float  k_fHDRScale             : register(c0);
float2 k_vHDRRangeAndExposure  : register(c1);

//-----------------------------------------------------------------------------
// Samplers
//-----------------------------------------------------------------------------
sampler2D sEmissiveMapSampler  : register(s0);

//-----------------------------------------------------------------------------
// Input Structure
//-----------------------------------------------------------------------------
struct PS_INPUT {
    float2 uv0 : TEXCOORD0; // Skybox UV coordinates
};

//-----------------------------------------------------------------------------
// Main Shader Program
//-----------------------------------------------------------------------------
float4 main(PS_INPUT IN) : COLOR0
{
    // 1. Sample the skybox/emissive texture
    float4 emissiveTex = tex2D(sEmissiveMapSampler, IN.uv0);
	float emissiveTexMax = max(max(emissiveTex.x, max(emissiveTex.y, max(emissiveTex.z, emissiveTex.w))), 0.0001) / 4;
	float emissiveTexMin = max(min(emissiveTex.x, min(emissiveTex.y, min(emissiveTex.z, emissiveTex.w))), 0.0001) / 4;

    // 2. Apply exposure scaling to the RGB color
    float3 finalColor = emissiveTex.rgb * k_vHDRRangeAndExposure.y * ((emissiveTexMax * emissiveTexMin) * 2000);

    // 3. Compute luminance for HDR output and factor in parameters
    float luminance = dot(finalColor, float3(0.3, 0.59, 0.11));
    
    // Multiply by the HDR range scalar, texture alpha, and global HDR scale
    float hdrAlpha = luminance * k_vHDRRangeAndExposure.x;
    hdrAlpha *= emissiveTex.a;
    hdrAlpha *= k_fHDRScale;

    // 4. Pack the alpha channel with a 16x boost 
    // (A common technique in older HDR renderers to amplify bright sky pixels for bloom)
    float alphaOut = hdrAlpha * 200.0;

    return float4(finalColor, alphaOut);
}