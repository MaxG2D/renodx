float3 k_vFogColor;        // c0
float4 k_vFogParameters;   // c1: x = start, y = scale, z = max strength, w = falloff exponent

sampler2D   sDiffuseMapSampler     : register(s0);
samplerCUBE sEnvironmentMapSampler : register(s1);
sampler2D   sNormalMapSampler      : register(s2);

struct PS_INPUT
{
    float2 uv      : TEXCOORD0;
    float4 color   : COLOR0;
    float4 viewFog : TEXCOORD1;   // xyz: surface-to-eye vector, w: fog distance
    float3 tbn0    : TEXCOORD2;   // rows of the tangent-to-world matrix
    float3 tbn1    : TEXCOORD3;
    float3 tbn2    : TEXCOORD4;
};

float4 main(PS_INPUT i) : COLOR0
{
    // Normal map: X in green, Y in alpha, Z reconstructed (rsq/rcp in the assembly = sqrt(abs(x)))
    float4 nm = tex2D(sNormalMapSampler, i.uv);
    float2 xy = nm.ga * 2.0 - 1.0;
    float3 tangentNormal = normalize(float3(xy, sqrt(abs(1.0 - xy.x * xy.x - xy.y * xy.y))));

    // Tangent space -> world space
    float3 N = normalize(float3(dot(i.tbn0, tangentNormal),
                                dot(i.tbn1, tangentNormal),
                                dot(i.tbn2, tangentNormal)));

    // Reflection vector and environment lookup
    float3 V = normalize(i.viewFog.xyz);
    float3 R = reflect(-V, N);

    float3 env     = texCUBE(sEnvironmentMapSampler, R).rgb;
	float envSampleMax = max(max(env.x, max(env.y, env.z)), 0.0001) / 3;
	float envSampleMin = max(min(env.x, min(env.y, env.z)), 0.0001) / 3;
    float4 diffuse = tex2D(sDiffuseMapSampler, i.uv);

    // Environment tinted by diffuse and vertex color
    float3 lit = (env * ((envSampleMax * envSampleMin) * 200)) * diffuse.rgb * i.color.rgb;

    // Fog (same fog curve as the other shaders), blended toward the fog color
    float fogT = min(max(i.viewFog.w - k_vFogParameters.x, 0.0) * k_vFogParameters.y, 1.0);
    float fog  = pow(fogT, k_vFogParameters.w) * k_vFogParameters.z;

    float3 color = lit + fog * (k_vFogColor - lit);

    return float4(color, diffuse.a * i.color.a);
}