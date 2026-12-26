#ifndef FEAR2_PSEUDO_RENODRT_H
#define FEAR2_PSEUDO_RENODRT_H

namespace Fear2PseudoRenoDRT {
  float3 Filmic(float3 color, float peak_white_nits, float game_white_nits, float hue_shift, float blowout) {
    // Bound FP16 extrema before ratio math to avoid Inf/Inf in the hue-preserving path.
    color = clamp(color, -65504.0f, 65504.0f);
    float game_white = game_white_nits;
    float headroom = max(peak_white_nits - game_white, 0.0001f) / game_white;
    float3 clipped_color = min(color, 1.0f);
    float3 highlights = color - clipped_color;
    float3 per_channel = mad(headroom, highlights / (highlights + headroom), clipped_color);
    float max_channel = max(color.r, max(color.g, color.b));
    float mapped_peak = max(per_channel.r, max(per_channel.g, per_channel.b));
    float3 hue_preserved = color * (mapped_peak / max(max_channel, 0.0001f));
    float3 mapped = lerp(hue_preserved, per_channel, hue_shift);

    float luminance = dot(mapped, float3(0.2126f, 0.7152f, 0.0722f));
    float desaturation = blowout * saturate(max_channel - 1.0f);
    return lerp(mapped, luminance.xxx, desaturation);
  }
}

#endif
