# PMX Toon Spotlight (standalone controller)

This package adds a standalone anime/toon spotlight path to Ray-MMD. It reuses the existing `Lighting/SpotLight.pmx` controller and its local morph controls and `Position` / `Direction` control-object bones. The standalone lighting shader no longer requires `ray_controller.pmx` or its `MultiLight+/-` morphs.

## Effect files

- `spot_lighting_anime_standalone.fx` — two-band anime lighting without a shadow map.
- `spot_lighting_anime_standalone_with_shadow.fx` — same lighting with spotlight shadow mapping.
- `spot_fog_anime_standalone.fx` — lightweight 12-step fake-volumetric beam, no volumetric shadow map.
- `spot_fog_anime_standalone_with_shadow.fx` — 16-step beam with volumetric shadow occlusion.

## Setup

1. Load `Lighting/SpotLight.pmx` once in MMD.
2. In MME Effect Mapping, assign one standalone lighting wrapper to the SpotLight PMX.
3. Optionally assign one of the standalone fog wrappers to the same PMX. Leave fog unassigned to disable it.
4. Use the PMX's existing morph sliders for hue, saturation, intensity, range, cone angle, radius, color temperature, attenuation, and blink.
5. Move `Position` to place the light and `Direction` to aim it. The shader computes the normalized direction from the position to the direction target.

## Light and shadow controls

The two lighting wrappers are the Light configuration choices: the first does not allocate a shadow map; the second does. MME does not provide a supported extension API for adding custom named tabs, so the files appear as separate choices in the existing Effect Mapping UI rather than new literal tabs. Shadow rendering is part of the shadow-enabled lighting wrapper.

## Per-model enable / disable

MME's shadow-map `DefaultEffect` assigns `spot_shadow.fx` to scene models. A model can be excluded from casting this spotlight's shadow by overriding its shadow-pass assignment to `hide`; it remains visible to the scene and can still receive light.

Per-model *light reception* is not yet implemented. The direct spotlight shader is a screen-space G-buffer pass over the scene, so assigning `hide` to a receiving model would hide the model itself rather than just remove this light. A dedicated receiver-mask render pass is needed to make that switch genuinely per-model. The current implementation does not claim otherwise.

## Toon response

The direct-light pass calls Ray-MMD's existing `AnimeToonDiffuse` two-band ramp for `SHADINGMODELID_ANIME` materials. The material's `CustomA` remains its toon threshold and `Custom2R/G/B` remains its shadow tint. Pre-integrated skin scattering is retained and tunable through `ANIME_SPOT_SSS_STRENGTH` and `ANIME_SPOT_SSS_PROFILE`. Other material models retain the shared Ray-MMD BRDF response.

## Standalone behavior and current limits

The standalone macro fixes the extra global multi-light multiplier at 1.0 and removes the external `ray_controller.pmx` morph bindings. The SpotLight PMX's own `V+` / `V-` morphs control intensity. This first iteration reuses the existing PMX unchanged, so it does not yet add dedicated morphs for toon threshold, independent master enable, or a separate shadow-strength slider. Those require a new PMX controller revision.

## Compatibility and validation

Requires the same Ray-MMD / MME runtime and Direct3D 9 shader model 3.0 support as the parent project. The shader source and effect mappings are prepared, but compilation and visual validation in MMD/MME are still required.
