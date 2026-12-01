// Standalone MME shadow-caster pass.
#include "spotlight_common.fxh"
float4x4 WorldMatrix : WORLD;
struct VSInput { float4 position : POSITION; };
struct VSOutput { float4 position : POSITION; float depth : TEXCOORD0; };
VSOutput ShadowVS(VSInput input)
{
    VSOutput output;
    float4 worldPosition = mul(input.position, WorldMatrix);
    float4 lightClip = mul(worldPosition, GetSpotViewProjection());
    output.position = lightClip;
    output.depth = lightClip.z / max(lightClip.w, 0.00001);
    return output;
}
float4 ShadowPS(VSOutput input) : COLOR0
{
    return float4(input.depth, input.depth, input.depth, 1.0);
}
technique ShadowCaster < string MMDPass = "object"; >
{
    pass P0
    {
        ZEnable = TRUE; ZWriteEnable = TRUE; ZFunc = LESSEQUAL;
        AlphaBlendEnable = FALSE; AlphaTestEnable = FALSE; CullMode = CCW;
        VertexShader = compile vs_3_0 ShadowVS();
        PixelShader = compile ps_3_0 ShadowPS();
    }
}
technique ShadowCasterSS < string MMDPass = "object_ss"; >
{
    pass P0
    {
        ZEnable = TRUE; ZWriteEnable = TRUE; ZFunc = LESSEQUAL;
        AlphaBlendEnable = FALSE; AlphaTestEnable = FALSE; CullMode = CCW;
        VertexShader = compile vs_3_0 ShadowVS();
        PixelShader = compile ps_3_0 ShadowPS();
    }
}
technique Edge < string MMDPass = "edge"; > {}
technique Shadow < string MMDPass = "shadow"; > {}
technique ZPlot < string MMDPass = "zplot"; > {}
