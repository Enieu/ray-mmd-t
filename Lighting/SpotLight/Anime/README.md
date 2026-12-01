# PMX Toon Spotlight (standalone controller)

This package adds a standalone anime/toon spotlight path to Ray-MMD. It reuses the existing `Lighting/SpotLight.pmx` controller, its local morph controls, and its `Position` / `Direction` control-object bones. The standalone shader no longer requires `ray_controller.pmx` or its `MultiLight+/-` morphs.

## Files

- `spot_lighting_anime_standalone.fx` — two-tone anime lighting, no shadow map.
- `spot_lighting_anime_standalone_with_shadow.fx` — same light with the spot shadow map.
- `spot_fog.fx` / `spot_fog_with_shadow.fx` — existing optional volumetric spot fog.
- `../spot_shadow.fx` and `../spot_lighting.fxsub` — shared Ray-MMD implementation.

## Setup

1. Load `Lighting/SpotLight.pmx` once in MMD.
2. In MME Effect Mapping, assign exactly one standalone lighting wrapper to the SpotLight PMX: choose the no-shadow or with-shadow version.
3. For volumetrics, assign the matching `spot_fog.fx` variant to the same PMX. Leave it unassigned to disable fog.
4. Use the PMX's existing morph sliders for hue, saturation, intensity, range, cone angle, radius, color temperature, attenuation, and blink.
5. Move the `Position` control bone to place the source and the `Direction` control bone to aim it. The shader computes the normalized direction from `Position` to `Direction`.

## Per-model control

MME's Effect Mapping is the per-model/per-material switchboard. Assign `hide` to a model/material to exclude it from the corresponding pass. The shadowed wrapper renders its own shadow map using `spot_shadow.fx`; models can therefore be excluded from shadow casting through that map's DefaultEffect mapping, while remaining visible to the direct-light pass.

MME does not expose a supported API for adding custom tabs to its UI. These separate effect files provide distinct Light / Shadow configurations in the existing Effect Mapping interface. The shadow map is technically part of the shadow-enabled lighting effect, not a separately attachable MME tab.

## Toon response

The direct light calls the existing `AnimeToonDiffuse` two-band ramp for `SHADINGMODELID_ANIME` materials. Their `CustomA` remains the toon threshold and `Custom2R/G/B` remains the shadow tint. The pre-integrated skin LUT is retained with `ANIME_SPOT_SSS_STRENGTH` and `ANIME_SPOT_SSS_PROFILE` tuning. Other material models retain the shared Ray-MMD BRDF response.

## Standalone behavior

The standalone macro sets the extra global multi-light intensity multiplier to 1.0 and removes the external `ray_controller.pmx` morph bindings. The PMX's own `V+` / `V-` controls remain the intensity control. The existing PMX is reused without binary changes, so this first implementation deliberately stays within its existing morph/bone inventory; extra independent PMX sliders (for example a dedicated toon-threshold override or separate master enable morph) require a newly authored PMX controller revision.

## Compatibility and validation

Requires the same Ray-MMD / MME runtime and Direct3D 9 shader model 3.0 support as the parent project. Shader source and effect mappings are prepared, but compilation and visual validation in MMD/MME are still required.
