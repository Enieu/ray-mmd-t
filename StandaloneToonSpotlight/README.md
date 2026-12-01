# Standalone Toon Spotlight for MMD + MME

A self-contained Direct3D 9 / HLSL spotlight for ordinary MikuMikuDance scenes using MikuMikuEffect. This folder is designed to run without Ray-MMD: it does not include or reference Ray-MMD shaders, G-buffers, buffers, macros, or runtime files.

## Included in this first implementation slice

- A native MME surface shader assigned directly to each receiving PMX/PMD model.
- PMX controller bindings for position, target, RGB, range, cone, intensity, blink, and attenuation morphs.
- Two-band toon lighting.
- Optional per-receiver shadow maps using MME OFFSCREENRENDERTARGET and a dedicated shadow-caster shader.
- A shadowless receiver variant for lower GPU cost.
- A standalone configuration include for shadow quality and toon defaults.

## Folder contents

- config/spotlight_config.fxh — editable shader quality and toon defaults.
- effects/spotlight_common.fxh — controller bindings and spotlight math.
- effects/spotlight_receiver.fx — toon receiver with shadow mapping.
- effects/spotlight_receiver_shadowless.fx — toon receiver without shadow mapping.
- effects/spotlight_shadow_depth.fx — shadow-caster pass used by the shadowed receiver.

## Controller model

The effect currently binds to the existing SpotLight.pmx asset at Lighting/SpotLight.pmx in this repository. Copy that PMX next to your MMD scene and keep its filename exactly SpotLight.pmx so the MME CONTROLOBJECT bindings resolve.

The shader reads the existing Position and Direction bones and these existing morph names:
R+, G+, B+, Blink, Range+, Range-, Angle+, Angle-, Hardness, Intensity+, Intensity-, AttenuationBulb+, and AttenuationBulb-.

The PMX asset has not yet been modified. A dedicated IK aiming target and additional toon/fog controls still need to be verified or added in a later controller-model pass.

## Setup

1. Load SpotLight.pmx into a normal MMD scene.
2. Use the Position and Direction bones to place and aim the spotlight.
3. In MME Effect Mapping, assign effects/spotlight_receiver.fx to each model that should receive the light.
4. Use effects/spotlight_receiver_shadowless.fx when you prefer the lower-cost version.
5. Models left on their original effects do not receive this spotlight.
6. In the shadowed receiver's off-screen effect mapping, spotlight_shadow_depth.fx is assigned to PMX/PMD objects by default. Override a model to hide in that off-screen mapping if it should not cast this spotlight's shadow.

## Current limitations

- MME effect mapping is the per-model light-receive switch: assign the receiver shader only to models that should be lit. Shadow casting is controlled separately in the shadow render target mapping.
- The shadow map is rendered once per receiving model because the render target belongs to each receiver effect instance. This is functional but not optimal for many receivers; a shared controller-owned shadow resource is a later optimization.
- Fake volumetric fog/light shafts are not included in this first source slice.
- Dedicated PMX morphs for master enable, toon threshold, shadow tint/strength, and fog controls are not yet present.
- The shader files have not been compiled or visually tested in MMD/MME here. They target Direct3D 9 / Shader Model 3.0 and still require runtime validation.

## Independence check

All shader includes in this folder resolve within this folder. The standalone effect requires MMD, MME, and the SpotLight.pmx controller asset only. It does not require Ray-MMD to be installed or loaded.
