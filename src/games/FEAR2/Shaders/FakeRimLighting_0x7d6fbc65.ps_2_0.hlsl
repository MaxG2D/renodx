//-----------------------------------------------------------------------------
// Parameters
//-----------------------------------------------------------------------------
float  k_fMaxSpecularPower      : register(c0);
float  k_fRimPower              : register(c1);
float  k_fRimScale              : register(c2);
float2 k_vHDRRangeAndExposure   : register(c3);
float4 k_vObjectLightColor      : register(c4);
float4 k_vSpecularColor         : register(c5);

//-----------------------------------------------------------------------------
// Samplers
//-----------------------------------------------------------------------------
sampler2D sDiffuseMapSampler              : register(s0);
sampler2D sNormalMapSampler               : register(s1);
sampler2D sRimMapSampler                  : register(s2);
sampler2D sSpecularMapSampler             : register(s3);

sampler3D sStaticLightVolume_XNegSampler  : register(s4);
sampler3D sStaticLightVolume_XPosSampler  : register(s5);
sampler3D sStaticLightVolume_YNegSampler  : register(s6);
sampler3D sStaticLightVolume_YPosSampler  : register(s7);
sampler3D sStaticLightVolume_ZNegSampler  : register(s8);
sampler3D sStaticLightVolume_ZPosSampler  : register(s9);

//-----------------------------------------------------------------------------
// Input Structure
//-----------------------------------------------------------------------------
struct PS_INPUT {
    float2 uv0              : TEXCOORD0;
    float3 lightVolUV       : TEXCOORD1;
    float3 localViewVec     : TEXCOORD2;
    float3 worldViewVec     : TEXCOORD3;
    float3 tangentToWorld0  : TEXCOORD4;
    float3 tangentToWorld1  : TEXCOORD5;
    float3 tangentToWorld2  : TEXCOORD6;
};

//-----------------------------------------------------------------------------
// Main Shader Program (Tuned for strict < 64 instruction count)
//-----------------------------------------------------------------------------
float4 main(PS_INPUT IN) : COLOR0
{
    // 1. Texture Fetches
    float4 diffuseTex  = tex2D(sDiffuseMapSampler,  IN.uv0);
    float4 normalTex   = tex2D(sNormalMapSampler,   IN.uv0);
    float4 rimTex      = tex2D(sRimMapSampler,      IN.uv0);
    float4 specTex     = tex2D(sSpecularMapSampler, IN.uv0);

    // 2. Sample 6-Sided Ambient Light Volumes
    float3 lightXNeg = tex3D(sStaticLightVolume_XNegSampler, IN.lightVolUV).rgb;
    float3 lightXPos = tex3D(sStaticLightVolume_XPosSampler, IN.lightVolUV).rgb;
    float3 lightYNeg = tex3D(sStaticLightVolume_YNegSampler, IN.lightVolUV).rgb;
    float3 lightYPos = tex3D(sStaticLightVolume_YPosSampler, IN.lightVolUV).rgb;
    float3 lightZNeg = tex3D(sStaticLightVolume_ZNegSampler, IN.lightVolUV).rgb;
    float3 lightZPos = tex3D(sStaticLightVolume_ZPosSampler, IN.lightVolUV).rgb;

    // 3. Unpack Normal Map & Transform (Vectorized to save instructions)
    float3 localNormal;
    localNormal.xy = normalTex.yw * 2.0 - 1.0;
    localNormal.z  = sqrt(1.0 - dot(localNormal.xy, localNormal.xy));
    localNormal    = normalize(localNormal);

    float3x3 tangentToWorld = float3x3(IN.tangentToWorld0, IN.tangentToWorld1, IN.tangentToWorld2);
    float3 worldNormal = normalize(mul(tangentToWorld, localNormal));

    // 4. Diffuse Volume Integration
    float3 wPos = saturate(worldNormal);
    float3 wNeg = saturate(-worldNormal);
    
    float3 diffuseLight = lightXPos * wPos.x + lightXNeg * wNeg.x +
                          lightYPos * wPos.y + lightYNeg * wNeg.y +
                          lightZPos * wPos.z + lightZNeg * wNeg.z;

    // 5. Rim Lighting Calculation
    float3 localView = normalize(IN.localViewVec);
    float NdotV = saturate(dot(localNormal, localView));
    float rimFactor = rimTex.a * pow(1.0 - NdotV, k_fRimPower);
    float3 albedoWithRim = lerp(diffuseTex.rgb, (rimTex.rgb * k_fRimScale) * 0.20, rimFactor);

    // 6. Optimized Specular Volume Integration
    float3 worldView = normalize(IN.worldViewVec);
    float3 R = reflect(-worldView, worldNormal);
    float3 rPos = saturate(R);
    float3 rNeg = saturate(-R);

    float3 specLightBase = lightXPos * rPos.x + lightXNeg * rNeg.x +
                           lightYPos * rPos.y + lightYNeg * rNeg.y +
                           lightZPos * rPos.z + lightZNeg * rNeg.z;

    float specPower = specTex.a * (k_vSpecularColor.a * k_fMaxSpecularPower);
    float specFactor = pow(saturate(dot(worldNormal, worldView)), specPower);
    float3 specLight = specLightBase * specFactor;

    // 7. Combined Lighting & Inline HDR Alpha Output
    float3 finalColor = (diffuseLight * albedoWithRim * k_vObjectLightColor.rgb) + 
                        (specLight * specTex.rgb * k_vSpecularColor.rgb);

    float alphaOut = dot(finalColor, float3(0.3, 0.59, 0.11)) * k_vHDRRangeAndExposure.x;

    return float4(finalColor, alphaOut);
}