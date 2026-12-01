// Lower-cost standalone MME receiver. No off-screen shadow pass.
#include "spotlight_common.fxh"
float4x4 WorldMatrix : WORLD;
float4x4 WorldViewProjection : WORLDVIEWPROJECTION;
float4x4 WorldInverseTranspose : WORLDINVERSETRANSPOSE;
float4 MaterialDiffuse : DIFFUSE < string Object = "Geometry"; >;
float3 MaterialAmbient : AMBIENT < string Object = "Geometry"; >;
float3 MaterialEmissive : EMISSIVE < string Object = "Geometry"; >;
float3 MainLightDirection : DIRECTION < string Object = "Light"; >;
float3 MainLightDiffuse : DIFFUSE < string Object = "Light"; >;
float3 MainLightAmbient : AMBIENT < string Object = "Light"; >;
texture ObjectTexture : MATERIALTEXTURE;
sampler ObjectSampler = sampler_state
{
    texture = <ObjectTexture>;
    MinFilter = LINEAR; MagFilter = LINEAR; MipFilter = LINEAR;
    AddressU = WRAP; AddressV = WRAP;
};
struct VSInput { float4 position : POSITION; float3 normal : NORMAL; float2 texcoord : TEXCOORD0; };
struct VSOutput { float4 position : POSITION; float3 worldPosition : TEXCOORD0; float3 worldNormal : TEXCOORD1; float2 texcoord : TEXCOORD2; };
VSOutput ReceiverVS(VSInput input)
{
    VSOutput output;
    output.position = mul(input.position, WorldViewProjection);
    output.worldPosition = mul(input.position, WorldMatrix).xyz;
    output.worldNormal = normalize(mul(float4(input.normal, 0), WorldInverseTranspose).xyz);
    output.texcoord = input.texcoord;
    return output;
}
float4 ReceiverPS(float3 worldPosition : TEXCOORD0, float3 worldNormal : TEXCOORD1, float2 texcoord : TEXCOORD2) : COLOR0
{
    float4 texel = tex2D(ObjectSampler, texcoord);
    float3 albedo = MaterialDiffuse.rgb * texel.rgb;
    float3 L = normalize(mLightPosition - worldPosition);
    float ndotl = saturate(dot(normalize(worldNormal), L));
    float band = smoothstep(SPOT_TOON_THRESHOLD - SPOT_TOON_TRANSITION,
                            SPOT_TOON_THRESHOLD + SPOT_TOON_TRANSITION, ndotl);
    float3 toonTint = lerp(SPOT_TOON_SHADOW_TINT, float3(1, 1, 1), band);
    float direct = EvaluateSpotCone(input.worldPosition) * EvaluateSpotAttenuation(input.worldPosition);
    float mainNdotL = saturate(dot(normalize(worldNormal), normalize(-MainLightDirection)));
    float mainBand = smoothstep(SPOT_TOON_THRESHOLD - SPOT_TOON_TRANSITION,
                                SPOT_TOON_THRESHOLD + SPOT_TOON_TRANSITION, mainNdotL);
    float3 mainToon = lerp(SPOT_TOON_SHADOW_TINT, float3(1, 1, 1), mainBand);
    float3 baseLighting = MainLightAmbient + MainLightDiffuse * mainToon;
    baseLighting += MaterialAmbient * SPOT_AMBIENT_STRENGTH;
    float3 color = albedo * baseLighting + MaterialEmissive
                 + albedo * GetSpotColor() * direct * toonTint;
    return float4(color, MaterialDiffuse.a * texel.a);
}
technique ToonSpotlight < string MMDPass = "object"; >
{
    pass P0
    {
        ZEnable = TRUE; ZWriteEnable = TRUE;
        AlphaBlendEnable = FALSE; AlphaTestEnable = FALSE; CullMode = CCW;
        VertexShader = compile vs_3_0 ReceiverVS();
        PixelShader = compile ps_3_0 ReceiverPS();
    }
}
technique ToonSpotlightSS < string MMDPass = "object_ss"; >
{
    pass P0
    {
        ZEnable = TRUE; ZWriteEnable = TRUE;
        AlphaBlendEnable = FALSE; AlphaTestEnable = FALSE; CullMode = CCW;
        VertexShader = compile vs_3_0 ReceiverVS();
        PixelShader = compile ps_3_0 ReceiverPS();
    }
}
technique Edge < string MMDPass = "edge"; > {}
technique Shadow < string MMDPass = "shadow"; > {}
technique ZPlot < string MMDPass = "zplot"; > {}
