// Hacky solution for [OVERRIDES] config reading bug in SteamWorkshop launcher
// Even then ENGINE.zVobFarClipZScale=3 is set in TheReef config, it is not applied,
// possibly due to language-specific ini copying issues.
// Solution: hardcode this option in runtime instead. 
// ENGINE.zVobFarClipZScale will be ignored when this hook is in use.

// Apply after MEM_InitAll on every world/save load, including test worlds.
// G1 zCWorld +0x84 is multiplied into the BSP VOB clip distance each frame
// (GothicMod.exe 1.08k_mod, 0x005F3F7D). Do not depend on INI overrides.
func void InitVobVisibility()
{
    MEM_World.vobFarClipZScalability = mkf(3);
};
