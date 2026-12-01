#ifndef STANDALONE_TOON_SPOTLIGHT_COMMON
#define STANDALONE_TOON_SPOTLIGHT_COMMON
#include "../config/spotlight_config.fxh"

// These names match the existing SpotLight.pmx controller.
float mRed : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "R+"; >;
float mGreen : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "G+"; >;
float mBlue : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "B+"; >;
float mBlink : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "Blink"; >;
float mRangePlus : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "Range+"; >;
float mRangeMinus : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "Range-"; >;
float mAnglePlus : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "Angle+"; >;
float mAngleMinus : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "Angle-"; >;
float mHardness : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "Hardness"; >;
float mMiePhasePlus : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "MiePhase+"; >;
float mMiePhaseMinus : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "MiePhase-"; >;
float mMieDensityPlus : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "MieDensity+"; >;
float mMieDensityMinus : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "MieDensity-"; >;
float mIntensityPlus : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "Intensity+"; >;
float mIntensityMinus : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "Intensity-"; >;
float mBulbPlus : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "AttenuationBulb+"; >;
float mBulbMinus : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "AttenuationBulb-"; >;
float3 mLightPosition : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "Position"; >;
float3 mLightTarget : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; string item = "Direction"; >;
bool mControllerVisible : CONTROLOBJECT < string name = SPOT_CONTROLLER_FILE; >;
float gTime : TIME;

float GetSpotRange()
{
    return max(lerp(lerp(SPOT_RANGE_DEFAULT, SPOT_RANGE_MAX, saturate(mRangePlus)),
                    SPOT_RANGE_MIN, saturate(mRangeMinus)), 1.0);
}
float GetSpotIntensity()
{
    return lerp(lerp(SPOT_INTENSITY_DEFAULT, SPOT_INTENSITY_MAX, saturate(mIntensityPlus)),
                SPOT_INTENSITY_MIN, saturate(mIntensityMinus));
}
float GetSpotConeDegrees()
{
    return lerp(lerp(SPOT_CONE_DEFAULT_DEG, SPOT_CONE_MAX_DEG, saturate(mAnglePlus)),
                SPOT_CONE_MIN_DEG, saturate(mAngleMinus));
}
float GetSpotFogDensity()
{
    return lerp(0.02, 0.45, saturate(mMieDensityPlus)) * (1.0 - saturate(mMieDensityMinus));
}
float GetSpotMiePhase()
{
    return lerp(lerp(0.15, 0.82, saturate(mMiePhasePlus)), -0.2, saturate(mMiePhaseMinus));
}
float GetSpotBulbAttenuation()
{
    return lerp(SPOT_BULB_ATTENUATION_DEFAULT, SPOT_BULB_ATTENUATION_MAX,
                saturate(mBulbPlus)) * (1.0 - saturate(mBulbMinus));
}
float3 GetSpotDirection()
{
    return normalize(mLightTarget - mLightPosition + float3(0.00001, 0.0, 0.0));
}
float3 GetSpotColor()
{
    float blink = 1.0;
    if (mBlink > 0.0001)
        blink = 0.5 + 0.5 * cos(gTime * mBlink * 6.2831853);
    return float3(saturate(mRed), saturate(mGreen), saturate(mBlue))
         * (GetSpotIntensity() / 100.0) * blink * (mControllerVisible ? 1.0 : 0.0);
}
float4x4 MakeSpotView(float3 eye, float3 target)
{
    float3 zaxis = normalize(target - eye);
    float3 up = (abs(dot(zaxis, float3(0, 1, 0))) > 0.985)
              ? float3(0, 0, 1) : float3(0, 1, 0);
    float3 xaxis = normalize(cross(up, zaxis));
    float3 yaxis = cross(zaxis, xaxis);
    return float4x4(
        xaxis.x, yaxis.x, zaxis.x, 0,
        xaxis.y, yaxis.y, zaxis.y, 0,
        xaxis.z, yaxis.z, zaxis.z, 0,
        -dot(xaxis, eye), -dot(yaxis, eye), -dot(zaxis, eye), 1);
}
float4x4 MakeSpotProjection(float fovDegrees, float nearPlane, float farPlane)
{
    float yScale = 1.0 / tan(radians(fovDegrees) * 0.5);
    float zScale = farPlane / (farPlane - nearPlane);
    return float4x4(
        yScale, 0, 0, 0,
        0, yScale, 0, 0,
        0, 0, zScale, 1,
        0, 0, -nearPlane * zScale, 0);
}
float4x4 GetSpotViewProjection()
{
    return mul(MakeSpotView(mLightPosition, mLightTarget),
               MakeSpotProjection(GetSpotConeDegrees() * 2.0, 1.0, GetSpotRange()));
}
float EvaluateSpotCone(float3 worldPosition)
{
    float3 fromLight = normalize(worldPosition - mLightPosition);
    float coneCos = dot(fromLight, GetSpotDirection());
    float angle = radians(GetSpotConeDegrees());
    return smoothstep(cos(angle * 1.08), cos(angle * 0.92), coneCos);
}
float EvaluateSpotAttenuation(float3 worldPosition)
{
    float distanceToLight = distance(worldPosition, mLightPosition);
    float rangeFade = saturate(1.0 - distanceToLight / GetSpotRange());
    return rangeFade * rangeFade /
           (1.0 + GetSpotBulbAttenuation() * distanceToLight * 0.02);
}
#endif
