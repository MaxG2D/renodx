#include "./shared.h"

namespace FakeHDRGain {
  static const float EPSILON = 1e-6;

  float GetMax(float3 c) { return max(c.r, max(c.g, c.b)); }
  float GetMin(float3 c) { return min(c.r, min(c.g, c.b)); }

  float3 ApplyFakeHDRGain(float3 color, float gainScale, float threshold, float saturationMultiplier) {
    float intensity = gainScale - 1.0;

    // max/min mask: high only when all channels are bright
    float colorMax = max(GetMax(color), 0.0001);
    float colorMin = max(GetMin(color), 0.0001);
    float gainMask = 1.0 - exp(-(colorMax * colorMin) / max(threshold, EPSILON));
    float finalMask = (intensity >= 0.0) ? gainMask : (1.0 - gainMask);

    // Gain
    float3 gainMasked = color * (1.0 + intensity * finalMask);

    // Procedural saturation
    float luminanceInput = renodx::color::y::from::BT709(color);
    float luminanceGain = renodx::color::y::from::BT709(gainMasked);
    float3 chromaOriginal = color - luminanceInput;
    float3 chromaGained = gainMasked - luminanceGain;
    float chromaGainedMag = max(length(chromaGained), EPSILON);

    float3 chromaBoosted = chromaGained * saturationMultiplier;
    float saturationRatio = saturate(length(chromaOriginal) / chromaGainedMag);
    float gainInfluence = saturate(intensity);
    float3 chromaFinal = lerp(chromaBoosted, chromaGained, gainInfluence * (1.0 - saturationRatio));
    float3 result = luminanceGain + chromaFinal;

    // Soft HDR compression of the part above 1.0
    float maxRGB = GetMax(result);
    if (maxRGB > 1.0 && intensity > 0.0) {
      float ratio = (maxRGB - 1.0) / maxRGB;
      float compression = 1.0 / (1.0 + ratio * gainInfluence);
      result = lerp(result, result * compression, saturate(maxRGB - 1.0));
    }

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