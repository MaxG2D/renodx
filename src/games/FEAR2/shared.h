#ifndef SRC_TEMPLATE_SHARED_H_
#define SRC_TEMPLATE_SHARED_H_

// Must be 32bit aligned
// Should be 4x32
// The first 23 floats must match the PS 2/3 shader_injection array mapping below.
struct ShaderInjectData {
  float peak_white_nits;
  float diffuse_white_nits;
  float graphics_white_nits;
  float color_grade_strength;

  float tone_map_type;
  float tone_map_blowout;
  float tone_map_hue_correction;
  float tone_map_hue_shift;

  float tone_map_hue_processor;
  float tone_map_per_channel;
  float gamma_correction;
  float intermediate_encoding;

  float intermediate_color_space;
  float swap_chain_decoding;
  float swap_chain_gamma_correction;
  float swap_chain_encoding;

  float swap_chain_encoding_color_space;
  float Custom_Sprites_Glow;
  float Custom_Sprites_Glow_Contrast;
  float Custom_Sprites_Glow_Saturation;

  float Custom_Emissives_Glow;
  float Custom_Emissives_Glow_Contrast;
  float Custom_Emissives_Glow_Saturation;

  float tone_map_exposure;
  float tone_map_highlights;
  float tone_map_shadows;
  float tone_map_contrast;
  float tone_map_saturation;
  float tone_map_highlight_saturation;
  float tone_map_flare;
  float tone_map_working_color_space;
  float tone_map_clamp_color_space;
  float tone_map_clamp_peak;
  float intermediate_scaling;
  float swap_chain_custom_color_space;
  float swap_chain_clamp_color_space;
};

#ifndef __cplusplus
#if (__SHADER_TARGET_MAJOR == 2) || (__SHADER_TARGET_MAJOR == 3)

float4 shader_injection[9] : register(c7);

#define RENODX_TONE_MAP_EXPOSURE             1.0f
#define RENODX_TONE_MAP_HIGHLIGHTS           1.0f
#define RENODX_TONE_MAP_SHADOWS              1.0f
#define RENODX_TONE_MAP_CONTRAST             1.0f
#define RENODX_TONE_MAP_SATURATION           1.0f
#define RENODX_TONE_MAP_HIGHLIGHT_SATURATION 1.0f
#define RENODX_TONE_MAP_FLARE                0.0f
#define RENODX_TONE_MAP_WORKING_COLOR_SPACE  color::convert::COLOR_SPACE_BT2020
#define RENODX_TONE_MAP_CLAMP_COLOR_SPACE    color::convert::COLOR_SPACE_BT709
#define RENODX_TONE_MAP_CLAMP_PEAK           color::convert::COLOR_SPACE_BT709
#define RENODX_SWAP_CHAIN_CUSTOM_COLOR_SPACE COLOR_SPACE_CUSTOM_BT709D65
#define RENODX_SWAP_CHAIN_CLAMP_COLOR_SPACE  color::convert::COLOR_SPACE_BT709
#define RENODX_PEAK_WHITE_NITS               shader_injection[0][0]
#define RENODX_DIFFUSE_WHITE_NITS            shader_injection[0][1]
#define RENODX_GRAPHICS_WHITE_NITS           shader_injection[0][2]
#define RENODX_COLOR_GRADE_STRENGTH          shader_injection[0][3]
#define RENODX_TONE_MAP_TYPE                 shader_injection[1][0]
#define RENODX_TONE_MAP_BLOWOUT              shader_injection[1][1]
#define RENODX_TONE_MAP_HUE_CORRECTION       shader_injection[1][2]
#define RENODX_TONE_MAP_HUE_SHIFT            shader_injection[1][3]
#define RENODX_TONE_MAP_HUE_PROCESSOR        shader_injection[2][0]
#define RENODX_TONE_MAP_PER_CHANNEL          shader_injection[2][1]
#define RENODX_GAMMA_CORRECTION              shader_injection[2][2]
#define RENODX_INTERMEDIATE_ENCODING          shader_injection[2][3]
#define RENODX_INTERMEDIATE_COLOR_SPACE       shader_injection[3][0]
#define RENODX_SWAP_CHAIN_DECODING            shader_injection[3][1]
#define RENODX_SWAP_CHAIN_GAMMA_CORRECTION    shader_injection[3][2]
#define RENODX_SWAP_CHAIN_ENCODING            shader_injection[3][3]
#define RENODX_SWAP_CHAIN_ENCODING_COLOR_SPACE shader_injection[4][0]
#define CUSTOM_SPRITES_GLOW                   shader_injection[4][1]
#define CUSTOM_SPRITES_GLOW_CONTRAST          shader_injection[4][2]
#define CUSTOM_SPRITES_GLOW_SATURATION        shader_injection[4][3]
#define CUSTOM_EMISSIVES_GLOW                 shader_injection[5][0]
#define CUSTOM_EMISSIVES_GLOW_CONTRAST        shader_injection[5][1]
#define CUSTOM_EMISSIVES_GLOW_SATURATION      shader_injection[5][2]



#define RENODX_RENO_DRT_TONE_MAP_METHOD renodx::tonemap::renodrt::config::tone_map_method::REINHARD
#else
#if ((__SHADER_TARGET_MAJOR == 5 && __SHADER_TARGET_MINOR >= 1) || __SHADER_TARGET_MAJOR >= 6)
cbuffer shader_injection : register(b13, space50) {
  ShaderInjectData shader_injection : packoffset(c0);
}
#elif (__SHADER_TARGET_MAJOR < 5) || ((__SHADER_TARGET_MAJOR == 5) && (__SHADER_TARGET_MINOR < 1))
cbuffer shader_injection : register(b13) {
  ShaderInjectData shader_injection : packoffset(c0);
}

#define RENODX_TONE_MAP_EXPOSURE               1.0f
#define RENODX_TONE_MAP_HIGHLIGHTS             1.0f
#define RENODX_TONE_MAP_SHADOWS                1.0f
#define RENODX_TONE_MAP_CONTRAST               1.0f
#define RENODX_TONE_MAP_SATURATION             1.0f
#define RENODX_TONE_MAP_HIGHLIGHT_SATURATION   1.0f
#define RENODX_TONE_MAP_FLARE                  0.0f
#define RENODX_TONE_MAP_WORKING_COLOR_SPACE    color::convert::COLOR_SPACE_BT2020
#define RENODX_TONE_MAP_CLAMP_COLOR_SPACE      color::convert::COLOR_SPACE_BT709
#define RENODX_TONE_MAP_CLAMP_PEAK             color::convert::COLOR_SPACE_BT709
#define RENODX_SWAP_CHAIN_CUSTOM_COLOR_SPACE   COLOR_SPACE_CUSTOM_BT709D65
#define RENODX_SWAP_CHAIN_CLAMP_COLOR_SPACE    color::convert::COLOR_SPACE_BT709
#define RENODX_RENO_DRT_TONE_MAP_METHOD        renodx::tonemap::renodrt::config::tone_map_method::REINHARD
#define RENODX_PEAK_WHITE_NITS                 shader_injection.peak_white_nits
#define RENODX_DIFFUSE_WHITE_NITS              shader_injection.diffuse_white_nits
#define RENODX_GRAPHICS_WHITE_NITS             shader_injection.graphics_white_nits
#define RENODX_COLOR_GRADE_STRENGTH            shader_injection.color_grade_strength
#define RENODX_TONE_MAP_TYPE                   shader_injection.tone_map_type
#define RENODX_GAMMA_CORRECTION                shader_injection.gamma_correction
#define RENODX_TONE_MAP_PER_CHANNEL            shader_injection.tone_map_per_channel
#define RENODX_TONE_MAP_HUE_PROCESSOR          shader_injection.tone_map_hue_processor
#define RENODX_TONE_MAP_HUE_CORRECTION         shader_injection.tone_map_hue_correction
#define RENODX_TONE_MAP_HUE_SHIFT              shader_injection.tone_map_hue_shift
#define RENODX_TONE_MAP_BLOWOUT                shader_injection.tone_map_blowout
#define RENODX_INTERMEDIATE_ENCODING           shader_injection.intermediate_encoding
#define RENODX_SWAP_CHAIN_DECODING             shader_injection.swap_chain_decoding
#define RENODX_SWAP_CHAIN_GAMMA_CORRECTION     shader_injection.swap_chain_gamma_correction
#define RENODX_SWAP_CHAIN_ENCODING             shader_injection.swap_chain_encoding
#define RENODX_SWAP_CHAIN_ENCODING_COLOR_SPACE shader_injection.swap_chain_encoding_color_space
#define CUSTOM_SPRITES_GLOW                    shader_injection.Custom_Sprites_Glow
#define CUSTOM_SPRITES_GLOW_CONTRAST           shader_injection.Custom_Sprites_Glow_Contrast
#define CUSTOM_SPRITES_GLOW_SATURATION         shader_injection.Custom_Sprites_Glow_Saturation
#define CUSTOM_EMISSIVES_GLOW                   shader_injection.Custom_Emissives_Glow
#define CUSTOM_EMISSIVES_GLOW_CONTRAST          shader_injection.Custom_Emissives_Glow_Contrast
#define CUSTOM_EMISSIVES_GLOW_SATURATION        shader_injection.Custom_Emissives_Glow_Saturation

#endif

#endif

#include "../../shaders/renodx.hlsl"
#include "../../shaders/tonemap.hlsl"

#endif

#endif  // SRC_TEMPLATE_SHARED_H_
