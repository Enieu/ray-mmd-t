# Anime spotlight alternative

Opt-in spotlight shader variants for materials using `SHADINGMODELID_ANIME`.

## Install / select

Assign one of these files as the lighting effect for the SpotLight PMX in
MikuMikuEffect:

- `spot_lighting_anime.fx` — no spotlight shadow map
- `spot_lighting_anime_with_shadow.fx` — spotlight shadow map enabled

Keep the existing `spot_fog.fx` / `spot_fog_with_shadow.fx` assignment if you
want the standard volumetric/fog contribution. This alternative replaces only
the direct spotlight lighting pass. Restore the original effect from
`Lighting/SpotLight/Default/` to return to standard PBR spotlight shading.

## Behavior

- Reuses `AnimeToonDiffuse`, the same two-step ramp used by the anime material's
  directional-light response, including spotlight shadow visibility.
- Preserves spotlight attenuation, cone falloff, light color/temperature, and
  optional shadow mapping.
- Adds the pre-integrated skin scattering LUT to the anime diffuse contribution.
- Leaves the anime specular response from the shared BRDF path intact.
- Only affects `SHADINGMODELID_ANIME` materials; other materials keep the normal
  spotlight BRDF response.

## Tuning

Each wrapper defines:

- `ANIME_SPOT_SSS_STRENGTH 0.25`: extra scattering strength. Try 0.15–0.35 for
  subtle skin softness; set to 0 to disable.
- `ANIME_SPOT_SSS_PROFILE 0.5`: profile row in the existing pre-integrated skin
  LUT, independent of the material's `CustomA` toon threshold.

The material's `CustomA` remains the toon shadow threshold and `Custom2R/G/B`
remains its shadow tint.

## Validation

This uses existing Ray-MMD functions and pass structure, but has not been
compiled or visually tested in MikuMikuDance / MikuMikuEffect.
