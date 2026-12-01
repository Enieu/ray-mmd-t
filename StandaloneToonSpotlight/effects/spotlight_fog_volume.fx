// Optional fake volumetric cone. Assign this effect to assets/spotlight_fog_cone.x.
#include "spotlight_common.fxh"
float4x4 ViewProjection : VIEWPROJECTION;
float3 CameraPosition : POSITION < string Object = "Camera"; >;
struct VSInput { float4 position : POSITION; float2 texcoord : TEXCOORD0; };
struct VSOutput { float4 position : POSITION; float3 worldPosition : TEXCOORD0; float2 texcoord : TEXCOORD1; };
VSOutput FogVS(VSInput input)
{
    VSOutput output;
    float3 direction = GetSpotDirection();
    float3 upReference = (abs(dot(direction, float3(0, 1, 0))) > 0.985)
                      ? float3(0, 0, 1) : float3(0, 1, 0);
    float3 right = normalize(cross(upReference, direction));
    float3 up = cross(direction, right);
    float axial = input.position.z;
    float radius = axial * GetSpotRange() * tan(radians(GetSpotConeDegrees()));
    float3 worldPosition = mLightPosition
                         + direction * (axial * GetSpotRange())
                         + right * (input.position.x * radius)
                         + up * (input.position.y * radius);
    output.worldPosition = worldPosition;
    output.position = mul(float4(worldPosition, 1), ViewProjection);
    output.texcoord = input.texcoord;
    return output;
}
float4 FogPS(float3 worldPosition : TEXCOORD0, float2 uv : TEXCOORD1) : COLOR0
{
    float density = GetSpotFogDensity();
    float phaseG = GetSpotMiePhase();
    float3 viewDirection = normalize(CameraPosition - worldPosition);
    float cosTheta = dot(GetSpotDirection(), viewDirection);
    float phaseDenom = max(0.025, 1.0 + phaseG * phaseG - 2.0 * phaseG * cosTheta);
    float miePhase = (1.0 - phaseG * phaseG) / pow(phaseDenom, 1.5);
    float axialFade = smoothstep(0.0, 0.055, uv.y) * (1.0 - smoothstep(0.82, 1.0, uv.y));
    float shafts = 0.82 + 0.18 * sin(uv.x * 190.0 + uv.y * 31.0 - gTime * 1.4);
    float amount = density * axialFade * miePhase * shafts * 0.018;
    float3 fogColor = GetSpotColor() * amount;
    return float4(fogColor, saturate(amount));
}
technique FogVolume < string MMDPass = "object"; >
{
    pass P0
    {
        ZEnable = TRUE;
        ZWriteEnable = FALSE;
        ZFunc = LESSEQUAL;
        AlphaBlendEnable = TRUE;
        SrcBlend = ONE;
        DestBlend = ONE;
        BlendOp = ADD;
        AlphaTestEnable = FALSE;
        CullMode = NONE;
        VertexShader = compile vs_3_0 FogVS();
        PixelShader = compile ps_3_0 FogPS();
    }
}
technique FogVolumeSS < string MMDPass = "object_ss"; >
{
    pass P0
    {
        ZEnable = TRUE;
        ZWriteEnable = FALSE;
        ZFunc = LESSEQUAL;
        AlphaBlendEnable = TRUE;
        SrcBlend = ONE;
        DestBlend = ONE;
        BlendOp = ADD;
        AlphaTestEnable = FALSE;
        CullMode = NONE;
        VertexShader = compile vs_3_0 FogVS();
        PixelShader = compile ps_3_0 FogPS();
    }
}
technique Edge < string MMDPass = "edge"; > {}
technique Shadow < string MMDPass = "shadow"; > {}
technique ZPlot < string MMDPass = "zplot"; > {}
