float  k_fRcpFalloffDistance  : register(c0);
float  k_fRcpThickness        : register(c1);
float  k_fConeCameraFalloff   : register(c2);
float  k_fDensity             : register(c3);
float  k_fHDRScale            : register(c4);
float2 k_vHDRRangeAndExposure : register(c5);
float4 k_vObjectLightColor    : register(c6);
float4 k_vScene_ZRange        : register(c7);

sampler2D sDepthMapSampler : register(s0);

float4 main(float4 t0 : TEXCOORD0, float4 t2 : TEXCOORD2, float4 t3 : TEXCOORD3) : COLOR
{
    float3 ray = -t2.xyz;
    float3 cam = t3.xyz + t2.xyz - float3(-150.0, -150.0, 0.0);

    float maxS = tex2D(sDepthMapSampler, t0.xy / t0.w).r / t0.w;
    float nearS = k_vScene_ZRange.x / t0.w;

    // point on the ray that is deepest inside the cone
    float a = 18.46 - cam.z;
    float cr = dot(cam.xy, ray.xy);
    float den = a * dot(ray.xy, ray.xy) + ray.z * cr;
    float best = den > 1e-4 ? (-ray.z * dot(cam.xy, cam.xy) - a * cr) / den : maxS;

    // x = at the camera, y = along the ray
    float2 s = float2(nearS, min(max(best, nearS), maxS));
    float2 px = cam.x + ray.x * s;
    float2 py = cam.y + ray.y * s;
    float2 h = max(-(cam.z + ray.z * s), 0.0);

    float2 fRadial = saturate(1.0 - sqrt(px * px + py * py) / (h * 0.65 + 12.0));
    float2 fAlong = saturate(1.0 - h * k_fRcpFalloffDistance);
    float2 f = pow(fRadial, k_fConeCameraFalloff) * fAlong * fAlong;
    f.y *= saturate(maxS * t0.w * k_fRcpThickness);

    float fAlpha = max(f.x, f.y) * k_fDensity;
    float3 color = k_vObjectLightColor.rgb * (k_vHDRRangeAndExposure.x * k_vHDRRangeAndExposure.y);

    return float4(min(color * fAlpha, k_fHDRScale), fAlpha);
}