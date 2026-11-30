# Anime Toon material preset

This preset opts a material into the experimental `SHADINGMODELID_ANIME` response.
It does not replace the scene renderer: the background and all other materials
continue to use their existing shading models.

## Apply in MikuMikuDance

1. Load Ray-MMD as usual, with `TOON_ENABLE 1` in `ray.conf` (the repository's
   current default already enables it).
2. Apply `material_anime.fx` to the character material(s) you want to toon shade.
3. Load `material_anime_1.pmx` as a controller model if you want live material
   adjustments. It is a copy of the existing Standard material editor controller
   with compatible slider names.
4. In the controller, tune:
   - `CustomA`: toon shadow threshold; start at **0.55**.
   - `Custom2R/G/B`: shadow tint; start around **0.55 / 0.45 / 0.50**.
   - `Smoothness`: controls the sharpness of the cel specular highlight.
   - `SpecularH/S/V`: controls highlight color and strength.
   - `AlbedoH/S/V`: adjusts the base material color.

## Lighting behavior

The anime response is evaluated inside Ray-MMD's existing `SurfaceEnergy`
function. It therefore receives each light's own light vector, attenuation, and
shadow visibility from the existing light passes; it is not limited to the sun.
The existing PBR/IBL environment contribution remains separate. With `ANIME_BLOOM_MODE 1` in `ray.conf`, the existing multi-scale bloom prefilter is masked to these anime materials; set it to `0` to restore whole-scene bloom. The bloom pyramid retains both tighter highlights and broad low-frequency glow, controlled by the usual Bloom Threshold and Bloom Radius controller settings.

## Notes

- Assign the effect only to character materials. Leave scenery on the standard
  PBR materials for the intended anime-character / realistic-background contrast.
- Use different controller instances/parameter values for skin, hair, eyes, and
  clothing as needed. Hair and eyes generally benefit from higher smoothness and
  stronger specular color; skin benefits from a softer highlight.
- This is an experimental DX9 / Shader Model 3.0 effect. Compile and visual
  validation in MikuMikuDance / MikuMikuEffect is still required.
