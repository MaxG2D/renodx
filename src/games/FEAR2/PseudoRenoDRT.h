#ifndef FEAR2_PSEUDO_RENODRT_H
#define FEAR2_PSEUDO_RENODRT_H

namespace Fear2PseudoRenoDRT {
  float3 Reinhard(float3 color, float peak_white_nits, float game_white_nits, float hue_shift) {
    float inverse_peak_ratio = min(
        max(game_white_nits, 1.0f) / max(peak_white_nits, 1.0f),
        1.0f);
    float3 per_channel_scale = rcp(1.0f + max(color - 1.0f, 0.0f) * inverse_peak_ratio);
    float max_channel = max(color.r, max(color.g, color.b));
    float hue_preserved_scale = rcp(1.0f + max(max_channel - 1.0f, 0.0f) * inverse_peak_ratio);
    float3 scale = lerp(per_channel_scale, hue_preserved_scale, saturate(hue_shift));

    return color * scale;
  }
}

#endif
