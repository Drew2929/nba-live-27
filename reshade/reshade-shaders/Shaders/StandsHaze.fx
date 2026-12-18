// StandsHaze.fx - dark, slowly drifting arena haze over the far-away stands (depth based). Court/players stay clear.
// Made for NBA Live 10 on RPCS3. Tweak in the ReShade menu (Home key).
#include "ReShade.fxh"

uniform float HazeStart < ui_type = "drag"; ui_min = 0.0; ui_max = 1.0; ui_step = 0.005;
    ui_label = "Start distance"; ui_tooltip = "Depth where the haze begins (raise if the court gets hazy)."; > = 0.10;
uniform float HazeEnd < ui_type = "drag"; ui_min = 0.0; ui_max = 1.0; ui_step = 0.005;
    ui_label = "Full distance"; ui_tooltip = "Depth where the haze is at full strength."; > = 0.35;
uniform float Strength < ui_type = "drag"; ui_min = 0.0; ui_max = 1.0; ui_label = "Strength"; > = 0.55;
uniform float Darken < ui_type = "drag"; ui_min = 0.0; ui_max = 1.0; ui_label = "Darken stands";
    ui_tooltip = "How much the stands are dimmed under the haze."; > = 0.45;
uniform float3 HazeColor < ui_type = "color"; ui_label = "Haze colour"; > = float3(0.16, 0.15, 0.17);
uniform float TopBias < ui_type = "drag"; ui_min = 0.0; ui_max = 1.0; ui_label = "More haze higher up";
    ui_tooltip = "Upper rows get more haze, like smoke rising to the rafters."; > = 0.5;
uniform float Drift < ui_type = "drag"; ui_min = 0.0; ui_max = 1.0; ui_label = "Smoke drift"; > = 0.35;
uniform float Timer < source = "timer"; >;

float hash(float2 p) { return frac(sin(dot(p, float2(127.1, 311.7))) * 43758.5453); }
float vnoise(float2 p)
{
    float2 i = floor(p), f = frac(p); f = f * f * (3.0 - 2.0 * f);
    return lerp(lerp(hash(i), hash(i + float2(1, 0)), f.x), lerp(hash(i + float2(0, 1)), hash(i + float2(1, 1)), f.x), f.y);
}
float3 PS_Haze(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target
{
    float3 col = tex2D(ReShade::BackBuffer, uv).rgb;
    float d = ReShade::GetLinearizedDepth(uv);
    if (d >= 0.9999) return col;                                   // sky / no depth: leave alone
    float h = smoothstep(HazeStart, HazeEnd, d);
    h *= lerp(1.0, saturate(1.35 - uv.y * 1.3), TopBias);           // stronger toward the top of the screen
    float t = Timer * 0.00003;
    float n = vnoise(uv * float2(5.0, 3.0) + float2(t, t * 0.6)) * 0.6 + vnoise(uv * float2(11.0, 7.0) - float2(t * 1.7, t)) * 0.4;
    h *= lerp(1.0, 0.55 + 0.9 * n, Drift);                          // slow drifting smoke
    h = saturate(h * Strength);
    float3 dim = col * (1.0 - Darken);
    return lerp(col, dim + HazeColor * 0.6, h);
}
technique StandsHaze < ui_tooltip = "Dark drifting haze over the far stands so the crowd looks fuller."; >
{
    pass { VertexShader = PostProcessVS; PixelShader = PS_Haze; }
}
