// LocalClarity.fx - large-radius local contrast so the stands, crowd and arena depth stand out more.
#include "ReShade.fxh"

uniform float Strength <
    ui_type = "slider"; ui_min = 0.0; ui_max = 1.5;
    ui_label = "Clarity strength";
> = 0.45;

uniform float Radius <
    ui_type = "slider"; ui_min = 0.5; ui_max = 3.0;
    ui_label = "Blur radius";
> = 1.5;

texture LC_Small  { Width = BUFFER_WIDTH / 4; Height = BUFFER_HEIGHT / 4; Format = RGBA16F; };
texture LC_Small2 { Width = BUFFER_WIDTH / 4; Height = BUFFER_HEIGHT / 4; Format = RGBA16F; };
sampler sLC_Small  { Texture = LC_Small; };
sampler sLC_Small2 { Texture = LC_Small2; };

static const float W[5] = { 0.2270270270, 0.1945945946, 0.1216216216, 0.0540540541, 0.0162162162 };

float4 PS_Down(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target
{
    return tex2D(ReShade::BackBuffer, uv);
}

float4 PS_BlurH(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target
{
    float2 px = float2(BUFFER_RCP_WIDTH * 4.0 * Radius, 0.0);
    float4 c = tex2D(sLC_Small, uv) * W[0];
    [unroll] for (int i = 1; i < 5; i++)
        c += (tex2D(sLC_Small, uv + px * i) + tex2D(sLC_Small, uv - px * i)) * W[i];
    return c;
}

float4 PS_BlurV(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target
{
    float2 px = float2(0.0, BUFFER_RCP_HEIGHT * 4.0 * Radius);
    float4 c = tex2D(sLC_Small2, uv) * W[0];
    [unroll] for (int i = 1; i < 5; i++)
        c += (tex2D(sLC_Small2, uv + px * i) + tex2D(sLC_Small2, uv - px * i)) * W[i];
    return c;
}

float4 PS_Apply(float4 pos : SV_Position, float2 uv : TEXCOORD) : SV_Target
{
    float3 c = tex2D(ReShade::BackBuffer, uv).rgb;
    float3 b = tex2D(sLC_Small, uv).rgb;
    float l = dot(c, float3(0.2126, 0.7152, 0.0722));
    float mid = saturate(1.0 - abs(l - 0.5) * 1.6);          // strongest in the midtones, gentle on highlights/blacks
    float d = dot(c - b, float3(0.2126, 0.7152, 0.0722));
    c += d * Strength * mid;
    return float4(saturate(c), 1.0);
}

technique LocalClarity < ui_tooltip = "Local contrast so the stands and crowd stand out."; >
{
    pass { VertexShader = PostProcessVS; PixelShader = PS_Down;  RenderTarget = LC_Small; }
    pass { VertexShader = PostProcessVS; PixelShader = PS_BlurH; RenderTarget = LC_Small2; }
    pass { VertexShader = PostProcessVS; PixelShader = PS_BlurV; RenderTarget = LC_Small; }
    pass { VertexShader = PostProcessVS; PixelShader = PS_Apply; }
}
