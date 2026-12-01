// Standalone MME spotlight receiver. Assign to models that should receive this light.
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
// Must match the shared target declared by spotlight_controller.fx.
shared texture SpotShadowMap : OFFSCREENRENDERTARGET;
sampler SpotShadowSampler = sampler_state
{
    texture = <SpotShadowMap>;
    MinFilter = POINT; MagFilter = POINT; MipFilter = NONE;
    AddressU = CLAMP; AddressV = CLAMP;
};
struct VSInput { float4 position : POSITION; float3 normal : NORMAL; float2 texcoord : TEXCOORD0; };
struct VSOutput
{
    float4 position : POSITION;
    float3 worldPosition : TEXCOORD0;
    float3 worldNormal : TEXCOORD1;
    float2 texcoord : TEXCOORD2;
};
VSOutput ReceiverVS(VSInput input)
{
    VSOutput output;
    float4 worldPosition = mul(input.position, WorldMatrix);
    output.position = mul(input.position, WorldViewProjection);
    output.worldPosition = worldPosition.xyz;
    output.worldNormal = normalize(mul(float4(input.normal, 0), WorldInverseTranspose).xyz);
    output.texcoord = input.texcoord;
    return output;
}
float SampleSpotShadow(float3 worldPosition)
{
    float4 lightClip = mul(float4(worldPosition, 1), GetSpotViewProjection());
    if (lightClip.w <= 0.0001) return 1.0;
    float3 projected = lightClip.xyz / lightClip.w;
    float2 uv = projected.xy * float2(0.5, -0.5) + 0.5;
    if (uv.x < 0 || uv.x > 1 || uv.y < 0 || uv.y > 1 ||
        projected.z < 0 || projected.z > 1) return 1.0;
    float visibility = 0.0;
    float penumbraRadius = lerp(2.0, 0.65, saturate(mHardness));
    float2 texel = penumbraRadius / SPOT_SHADOW_MAP_SIZE;
    [unroll]
    for (int x = -SPOT_SHADOW_PCF_RADIUS; x <= SPOT_SHADOW_PCF_RADIUS; ++x)
    {
        [unroll]
        for (int y = -SPOT_SHADOW_PCF_RADIUS; y <= SPOT_SHADOW_PCF_RADIUS; ++y)
        {
            float storedDepth = tex2D(SpotShadowSampler, uv + float2(x, y) * texel).r;
            visibility += (projected.z - SPOT_SHADOW_BIAS <= storedDepth) ? 1.0 : 0.0;
        }
    }
    float sampleCount = (SPOT_SHADOW_PCF_RADIUS * 2 + 1) *
                        (SPOT_SHADOW_PCF_RADIUS * 2 + 1);
    return visibility / sampleCount;
}
float4 ReceiverPS(float3 worldPosition : TEXCOORD0, float3 worldNormal : TEXCOORD1, float2 texcoord : TEXCOORD2) : COLOR0
{
    float4 texel = tex2D(ObjectSampler, texcoord);
    float3 albedo = MaterialDiffuse.rgb * texel.rgb;
    float3 N = normalize(worldNormal);
    float3 L = normalize(mLightPosition - worldPosition);
    float ndotl = saturate(dot(N, L));
    float toonBand = smoothstep(SPOT_TOON_THRESHOLD - SPOT_TOON_TRANSITION,
                                SPOT_TOON_THRESHOLD + SPOT_TOON_TRANSITION, ndotl);
    float3 toonTint = lerp(SPOT_TOON_SHADOW_TINT, float3(1, 1, 1), toonBand);
    float cone = EvaluateSpotCone(worldPosition);
    float attenuation = EvaluateSpotAttenuation(worldPosition);
    float shadow = SampleSpotShadow(worldPosition);
    float3 directLight = albedo * GetSpotColor() * cone * attenuation * shadow * toonTint;
    float mainNdotL = saturate(dot(N, normalize(-MainLightDirection)));
    float mainBand = smoothstep(SPOT_TOON_THRESHOLD - SPOT_TOON_TRANSITION,
                                SPOT_TOON_THRESHOLD + SPOT_TOON_TRANSITION, mainNdotL);
    float3 mainToon = lerp(SPOT_TOON_SHADOW_TINT, float3(1, 1, 1), mainBand);
    float3 baseLighting = MainLightAmbient + MainLightDiffuse * mainToon;
    baseLighting += MaterialAmbient * SPOT_AMBIENT_STRENGTH;
    return float4(albedo * baseLighting + MaterialEmissive + directLight, MaterialDiffuse.a * texel.a);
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
