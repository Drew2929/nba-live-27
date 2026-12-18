// ShadowLift.fx - gently opens up dark areas only. Mid-tones and highlights are left alone; pure black stays black.
#include "ReShade.fxh"

uniform float Strength <
    ui_type = "slider"; ui_min = 0.0; ui_max = 0.6;
    ui_label = "Shadow lift";
> = 0.16;

uniform float Range <
    ui_type = "slider"; ui_min = 0.1; ui_max = 0.6;
    ui_label = "How far up the darks it reaches";
> = 0.35;

float4 PS_ShadowLift(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target
{
    float3 c = tex2D(ReShade::BackBuffer, uv).rgb;
    float l = dot(c, float3(0.2126, 0.7152, 0.0722));
    // weight: 0 at pure black, rises quickly, fades to 0 by "Range"
    float w = smoothstep(0.0, 0.04, l) * (1.0 - smoothstep(0.0, Range, l));
    float gain = 1.0 + Strength * w * 2.0;
    return float4(saturate(c * gain), 1.0);
}

technique ShadowLift < ui_tooltip = "Brightens only the dark areas a little."; >
{
    pass { VertexShader = PostProcessVS; PixelShader = PS_ShadowLift; }
}
