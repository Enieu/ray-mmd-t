# Anime Toon Rendering (experimental foundation)

This folder contains reusable shading functions for an anime-character rendering
path. It is intentionally additive: Ray-MMD's existing physically based materials,
lighting passes, shadow maps, and post-processing remain the source of truth for
the environment and for light transport.

## Design goals

- **Character-first toon response:** hard or softly feathered diffuse bands,
  independent specular bands, and an optional Fresnel rim.
- **All existing light types:** evaluate the same material response once per
  light. The caller passes that light's radiance after the existing attenuation,
  cone/falloff, IES profile, and shadow visibility have been evaluated. This
  makes the response usable by directional, point, spot, disk, rectangle,
  sphere, tube, and IES light passes without pretending that a toon shader can
  discover or enumerate lights by itself.
- **Material-specific response:** use different ramp and specular parameters for
  skin, hair, eyes, cloth, and hard-surface accessories. The helpers expose
  independent controls rather than forcing one ramp on every material.
- **Hybrid scene:** keep background/environment materials on the existing PBR
  path; opt character materials into these helpers.
- **Dreamy highlight treatment:** retain the existing multi-scale bloom and
  diffusion passes. A future integration should feed a character-only mask or
  dedicated emissive/highlight buffer into a separate sharp bloom branch, then
  blend a lower-frequency diffusion contribution over the whole frame. This
  source-only foundation does not yet wire that render target into the frame
  graph.

## Files

- `anime_toon.fxsub` — small, composable HLSL/FX-subset helpers for toon ramps,
  thresholded specular, rim lighting, wrapped diffuse, and per-light evaluation.

## Integration contract

Include `anime_toon.fxsub` from a programmable material shader after the common
math/material headers. For each light already evaluated by Ray-MMD:

1. Compute its normal light vector and radiance using the existing light pass.
2. Include attenuation, spot/IES profile where applicable, and shadow visibility
   in `lightRadiance`.
3. Call `AnimeEvaluateToonLight` and accumulate the returned contribution.
4. Add the material's ambient/indirect term separately; do not quantize image-based
   lighting or the background unless explicitly desired.
5. Select ramp thresholds and specular parameters per material class.

The functions do not create light instances, shadow maps, material IDs, or new
render targets. Those require integration in the relevant Ray-MMD effect files
and must preserve the renderer's existing pass ordering.

## Initial tuning suggestions

| Material | Shadow level | Ramp softness | Specular |
| --- | ---: | ---: | --- |
| Skin | 0.55–0.7 | 0.06–0.12 | broad, low intensity |
| Hair | 0.35–0.5 | 0.015–0.05 | narrow, high contrast |
| Eyes | 0.5–0.65 | 0.02–0.06 | small, bright |
| Cloth | 0.4–0.6 | 0.03–0.08 | broad or disabled |
| Accessories | 0.25–0.5 | 0.01–0.04 | material dependent |

These are starting points in linear lighting space, not universal final values.

## Status and validation

This is an experimental shader foundation, not a complete drop-in replacement
for Ray-MMD's material pipeline. It has not been compiled in the MikuMikuDance /
Effect framework in this change. The next integration step is to connect material
selection and per-light accumulation in the actual material/light effect passes,
then add and validate the masked character bloom branch in the post-process graph.
