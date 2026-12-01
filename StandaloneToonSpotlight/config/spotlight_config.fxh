// Standalone Toon Spotlight configuration. No Ray-MMD dependency.
#ifndef STANDALONE_TOON_SPOTLIGHT_CONFIG
#define STANDALONE_TOON_SPOTLIGHT_CONFIG
#define SPOT_SHADOW_MAP_SIZE 1024
#define SPOT_SHADOW_BIAS 0.0015
#define SPOT_SHADOW_PCF_RADIUS 1
static const float SPOT_RANGE_MIN = 1.0;
static const float SPOT_RANGE_DEFAULT = 100.0;
static const float SPOT_RANGE_MAX = 200.0;
static const float SPOT_INTENSITY_MIN = 0.0;
static const float SPOT_INTENSITY_DEFAULT = 100.0;
static const float SPOT_INTENSITY_MAX = 2000.0;
static const float SPOT_CONE_MIN_DEG = 30.0;
static const float SPOT_CONE_DEFAULT_DEG = 45.0;
static const float SPOT_CONE_MAX_DEG = 60.0;
static const float SPOT_TOON_THRESHOLD = 0.52;
static const float SPOT_TOON_TRANSITION = 0.035;
static const float3 SPOT_TOON_SHADOW_TINT = float3(0.48, 0.52, 0.68);
static const float SPOT_AMBIENT_STRENGTH = 0.16;
static const float SPOT_BULB_ATTENUATION_DEFAULT = 1.0;
static const float SPOT_BULB_ATTENUATION_MAX = 5.0;
#define SPOT_CONTROLLER_FILE "SpotLight.pmx"
#endif
