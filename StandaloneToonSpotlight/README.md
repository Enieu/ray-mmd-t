# Standalone Toon Spotlight for MMD + MME

A self-contained Direct3D 9 / HLSL spotlight for ordinary MikuMikuDance scenes using MikuMikuEffect. This folder is designed to run without Ray-MMD: it does not include or reference Ray-MMD shaders, G-buffers, buffers, macros, or runtime files.

## Included in this first implementation slice

- A native MME surface shader assigned directly to each receiving PMX/PMD model.
- One controller-owned shared shadow map, rendered once and sampled by all receiver effects.
- PMX controller bindings for position, target, RGB, range, cone, intensity, blink, and attenuation morphs.
- Two-band toon lighting.
- One shared controller-owned shadow map using MME OFFSCREENRENDERTARGET and a dedicated shadow-caster shader.
- A shadowless receiver variant for lower GPU cost.
- An optional additive cone-volume accessory for fake volumetric shafts, driven by the controller Mie morphs.
- A standalone configuration include for shadow quality and toon defaults.

## Folder contents

- config/spotlight_config.fxh — editable shader quality and toon defaults.
- effects/spotlight_common.fxh — controller bindings and spotlight math.
- effects/spotlight_controller.fx — attach once to SpotLight.pmx; owns the shared shadow map.
- effects/spotlight_receiver.fx — toon receiver with shadow mapping.
- effects/spotlight_receiver_shadowless.fx — toon receiver without shadow mapping.
- effects/spotlight_shadow_depth.fx — shadow-caster pass used by the shared shadow map.
- effects/spotlight_fog_volume.fx — optional Mie-scattering-style beam effect.
- assets/spotlight_fog_cone.x — simple cone mesh used by the optional fog effect.
- assets/SpotLight.pmx.base64 and assets/extract_controller.ps1 — bundled controller model and Windows extraction script.

## Controller model

The effect bundles the existing SpotLight.pmx controller as base64 in assets/SpotLight.pmx.base64. Run assets/extract_controller.ps1 once to create assets/SpotLight.pmx, then copy that PMX next to your MMD scene and keep its filename exactly SpotLight.pmx so the MME CONTROLOBJECT bindings resolve.

The shader reads the existing Position and Direction bones and these existing morph names:
R+, G+, B+, Blink, Range+, Range-, Angle+, Angle-, Hardness, Intensity+, Intensity-, AttenuationBulb+, AttenuationBulb-, MiePhase+, MiePhase-, MieDensity+, and MieDensity-.

The PMX asset does not need modification for aiming: its existing 光源方向 IK bone targets Direction and links the Direction/Position chain. The existing MiePhase and MieDensity morph pairs are used by the optional fog volume. The PMX remains unchanged.

## Setup

1. Run assets/extract_controller.ps1 once, then load the generated SpotLight.pmx into a normal MMD scene.
2. In MME Effect Mapping, assign effects/spotlight_controller.fx to SpotLight.pmx once. This creates the shared shadow map.
3. Use the Position and Direction bones to place and aim the spotlight.
4. Assign effects/spotlight_receiver.fx to each model that should receive the light.
5. Use effects/spotlight_receiver_shadowless.fx when you prefer the lower-cost version.
6. Models left on their original effects do not receive this spotlight.
7. The controller's off-screen mapping assigns spotlight_shadow_depth.fx to PMX/PMD objects by default. Override a model to hide in that off-screen mapping if it should not cast this spotlight's shadow.
8. For fake volumetric shafts, load assets/spotlight_fog_cone.x as an accessory and assign effects/spotlight_fog_volume.fx to it. Adjust MieDensity and MiePhase on the PMX controller. Remove the accessory or clear its effect to disable the volume.

## Current limitations

- MME effect mapping is the per-model light-receive switch: assign the receiver shader only to models that should be lit. Shadow casting is controlled separately in the shadow render target mapping.
- The volumetric pass is a lightweight transparent cone-shell approximation, not physically integrated participating media. It uses the existing MiePhase and MieDensity morphs and depth-tests against the scene.
- Dedicated PMX morphs for master enable, toon threshold, and shadow tint/strength are not yet present. Hiding the controller disables the light contribution.
- The shader files have not been compiled or visually tested in MMD/MME here. They target Direct3D 9 / Shader Model 3.0 and still require runtime validation.

## Independence check

All shader includes in this folder resolve within this folder. The standalone folder includes the controller model source and an extraction script. At runtime it requires only MMD, MME, and the extracted SpotLight.pmx controller; it does not require Ray-MMD to be installed or loaded.
