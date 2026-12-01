// Assign this effect to SpotLight.pmx once.
// It owns the shared shadow map used by every receiver effect instance.
#include "spotlight_common.fxh"

shared texture SpotShadowMap : OFFSCREENRENDERTARGET <
    string Description = "Standalone Toon Spotlight Shared Shadow Map";
    string Format = "R32F";
    int2 Dimensions = { SPOT_SHADOW_MAP_SIZE, SPOT_SHADOW_MAP_SIZE };
    float4 ClearColor = { 1, 1, 1, 1 };
    float ClearDepth = 1.0;
    string DefaultEffect =
        "self = hide;"
        "*.pmx = spotlight_shadow_depth.fx;"
        "*.pmd = spotlight_shadow_depth.fx;"
        "* = hide";
>;

technique ControllerObject < string MMDPass = "object"; >
{
    pass InvisibleController
    {
        ColorWriteEnable = 0;
        ZEnable = FALSE;
        ZWriteEnable = FALSE;
        AlphaBlendEnable = FALSE;
    }
}
technique ControllerObjectSS < string MMDPass = "object_ss"; >
{
    pass InvisibleController
    {
        ColorWriteEnable = 0;
        ZEnable = FALSE;
        ZWriteEnable = FALSE;
        AlphaBlendEnable = FALSE;
    }
}
technique ControllerEdge < string MMDPass = "edge"; > {}
technique ControllerShadow < string MMDPass = "shadow"; > {}
technique ControllerZPlot < string MMDPass = "zplot"; > {}
