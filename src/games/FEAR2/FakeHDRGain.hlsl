namespace FakeHDRGain {
  static const float EPSILON = 1e-6;

  float3 ApplyFakeHDRGain(float3 color, float gainScale, float threshold, float saturationMultiplier) {
    // Keep 1.0 neutral and reach 4096 at the top of the 0-2 control range.
    float gainScaleSquared = gainScale * gainScale;
    float gainScaleFourth = gainScaleSquared * gainScaleSquared;
    float gainScaleEighth = gainScaleFourth * gainScaleFourth;
    float intensity = gainScaleEighth * gainScaleFourth - 1.0;

    // max/min mask: high only when all channels are bright
    float colorMax = max(max(color.r, color.g), max(color.b, EPSILON));
    float colorMin = max(min(min(color.r, color.g), color.b), EPSILON);
    float gainMask = 1.0 - exp(-(colorMax * colorMin) / max(threshold, EPSILON));
    gainMask *= gainMask;
    float finalMask = (intensity >= 0.0) ? gainMask : (1.0 - gainMask);
    float gain = 1.0 + intensity * finalMask;
    float gainInfluence = saturate(intensity);
    float luminanceInput = dot(float3(0.2126, 0.7152, 0.0722), color.rgb);
    float saturationScale = (gain > 1.0) ? saturationMultiplier : 1.0;
    float chromaScale = gain * saturationScale;
    float3 result = color * chromaScale + luminanceInput * (gain - chromaScale);

    // Soft HDR compression of the part above 1.0
    float maxRGB = max(result.r, max(result.g, result.b));
    float ratio = saturate((maxRGB - 1.0) / max(maxRGB, 1.0));
    float compression = rcp(1.0 + ratio * gainInfluence);
    result *= lerp(1.0, compression, saturate(maxRGB - 1.0));

    return clamp(result, 0.0, 65504.0);
  }

  float Apply(float color, float gainScale, float threshold, float saturationMultiplier) {
    return ApplyFakeHDRGain(color.xxx, gainScale, threshold, saturationMultiplier).x;
  }
  float2 Apply(float2 color, float gainScale, float threshold, float saturationMultiplier) {
    return float2(Apply(color.x, gainScale, threshold, saturationMultiplier), color.y);
  }
  float3 Apply(float3 color, float gainScale, float threshold, float saturationMultiplier) {
    return ApplyFakeHDRGain(color, gainScale, threshold, saturationMultiplier);
  }
  float4 Apply(float4 color, float gainScale, float threshold, float saturationMultiplier) {
    return float4(ApplyFakeHDRGain(color.rgb, gainScale, threshold, saturationMultiplier), color.a);
  }
}  // namespace FakeHDRGain