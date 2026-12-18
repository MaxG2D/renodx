#ifndef FEAR2_PSEUDO_RENODRT_H
#define FEAR2_PSEUDO_RENODRT_H

namespace Fear2PseudoRenoDRT {
  float3 Filmic(float3 color, float peak_white_nits, float game_white_nits, float hue_shift, float blowout) {
    float game_white = game_white_nits;
    float headroom = max(peak_white_nits - game_white, 0.0f) / game_white;
    float3 highlights = max(color - 1.0f, 0.0f);
    float3 mapped_highlights = headroom * highlights / max(highlights + headroom, 0.0001f);
    float3 per_channel = min(color, 1.0f) + mapped_highlights;
    float max_channel = max(color.r, max(color.g, color.b));
    float mapped_peak = max(per_channel.r, max(per_channel.g, per_channel.b));
    float3 hue_preserved = color * (mapped_peak / max(max_channel, 0.0001f));
    float3 mapped = lerp(per_channel, hue_preserved, 1.0f - hue_shift);

    float luminance = dot(mapped, float3(0.2126f, 0.7152f, 0.0722f));
    float desaturation = blowout * saturate(max_channel - 1.0f);
    return lerp(mapped, luminance.xxx, desaturation);
  }
}

#endif
