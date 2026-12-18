// CrowdShake.fx - short camera-shake bursts, like the NCAA Basketball 10 crowd rumble.
// ReShade can't hear the crowd, so bursts come on a timer at random moments.
#include "ReShade.fxh"

uniform float Timer < source = "timer"; >;

uniform float Strength <
    ui_type = "slider"; ui_min = 0.0; ui_max = 1.0;
    ui_label = "Shake strength";
> = 0.40;

uniform float Every <
    ui_type = "slider"; ui_min = 5.0; ui_max = 120.0; ui_step = 1.0;
    ui_label = "About how many seconds between shakes";
> = 30.0;

uniform float Length <
    ui_type = "slider"; ui_min = 0.3; ui_max = 4.0;
    ui_label = "How long each shake lasts (seconds)";
> = 1.6;

float Hash(float n) { return frac(sin(n * 12.9898) * 43758.5453); }

float4 PS_CrowdShake(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target
{
    float t = Timer * 0.001;
    float period = max(Every, Length + 1.0);
    float cycle = floor(t / period);
    float start = Hash(cycle + 1.0) * (period - Length);
    float local = t - cycle * period - start;
    float env = 0.0;
    if (local > 0.0 && local < Length)
        env = sin(3.14159265 * local / Length);
    float2 off = float2(sin(t * 53.0) + 0.5 * sin(t * 91.0), cos(t * 47.0) + 0.5 * sin(t * 77.0));
    off *= 0.004 * Strength * env;
    float zoom = 1.0 - 0.015 * Strength * env;
    float2 uv2 = (uv - 0.5) * zoom + 0.5 + off;
    return float4(tex2D(ReShade::BackBuffer, uv2).rgb, 1.0);
}

technique CrowdShake < ui_tooltip = "Random short screen-shake bursts (crowd rumble). Toggle with F8."; >
{
    pass { VertexShader = PostProcessVS; PixelShader = PS_CrowdShake; }
}
