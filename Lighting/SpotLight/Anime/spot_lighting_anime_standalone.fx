#define SHADOW_MAP_FROM 0
#define LIGHT_PARAMS_TYPE 0
#define ANIME_SPOTLIGHT 1
#define ANIME_SPOTLIGHT_STANDALONE 1

static const float3 lightRangeParams = float3(100.0, 0.0, 200.0);
static const float3 lightIntensityParams = float3(1000.0, 0.0, 20000.0);
static const float3 lightAttenuationBulbParams = float3(1.0, 0.0, 5.0);
static const float3 lightTemperatureLimits = float3(6600.0, 1000.0, 40000.0);
static const float3 lightRadiusLimits = float3(0.005, 0.002, 0.03);

#define ANIME_SPOT_SSS_STRENGTH 0.25
#define ANIME_SPOT_SSS_PROFILE 0.5

#include "../spot_lighting.fxsub"
