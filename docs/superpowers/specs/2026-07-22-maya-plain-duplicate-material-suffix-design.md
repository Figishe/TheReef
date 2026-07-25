# Maya plain duplicate material suffix fallback

## Problem

Maya can import a 3DS material into a scene where the original name is already
occupied and append a plain decimal suffix. For example, the vanilla
`Surface.3ds` material `OWODFLTRGRASSLIDA` becomes
`OWODFLTRGRASSLIDA1`. The texture resolver currently handles `_1` and
`...13MATERIAL` artifacts, but does not use its existing plain-number duplicate
recognition while producing texture candidates.

## Design

Texture resolution remains exact-first. For each cleaned material-name
candidate it tries the complete name before adding a candidate with a trailing
plain decimal suffix removed. Therefore a real texture or PML material whose
name ends in digits keeps precedence; the stripped name is only a fallback when
the complete name cannot resolve to an available texture.

The fallback is implemented in the shared material-name utility so preview and
apply mode use identical behavior. Canonical material naming continues through
the existing PML/texture selection logic after a texture has been resolved.

## Verification

- Add a utility regression test proving candidate order for
  `OWODFLTRGRASSLIDA1`.
- Add a Maya integration test proving a material without a diffuse file node is
  normalized to the texture's canonical display name and linked to
  `OwOdFlTrGrassLiDa.tga`.
- Preserve the existing test proving a genuine trailing-digit material such as
  `OW_LOB_TREE_V9` is not stripped when it resolves exactly.
- Run the pure Python utility suite and the Maya standalone suite.
