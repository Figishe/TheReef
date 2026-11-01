// Gothic 1 1.08k_mod: rebuild fog distance at CalcFog entry EVERY FRAME.
// ProcessZoneList may not run outside local zones (confirmed in runtime logs).
// Scale default first, blend local zones with the native GetActiveFarZ method,
// then let CalcFog determine fogFar with normal height/weather corrections.
// The post-CalcFog hook overrides fogNear; camera clipping has a separate margin.
//
// User intentions
// - Preserve the forest/scene atmosphere authored in Spacer: the visibility
//   setting must not stretch local fog. Keep that setting useful outdoors by
//   scaling only the default zone before blending with local zones.
// - Vanilla haze felt absent for too long, then changed abruptly into full fog.
//   With vanilla fogNear = 0.3*fogFar, halfway to fogFar gives only about 29%
//   fog. Start haze at the camera instead, so halfway to fogFar mixes 50% fog
//   colour and distant scenery visibly loses colour and contrast earlier.
// - Separate the haze from hard geometry clipping. Keep the current experiment
//   at clipFar = fogFar + 500 metres instead of vanilla's +5 metres.
// - The user approved this visual result in game. Keep the linear distance/fogFar
//   ramp; this is an earlier onset, not a nonlinear or perceptual colour curve.
const int RF_FOG_CLIP_PADDING_OPERAND = 6032492; // 0x005C0C6C
const int RF_FOG_CLIP_PADDING_DEFAULT = 8205196; // 0x007D338C: 500.0 units
var int RfFogClipPadding;

const int RF_FOG_CURVE_HOOK = 6032287; // 0x005C0B9F, after CalcFog
const int RF_FOG_RENDER_HOOK = 6029728; // 0x005C01A0, CalcFog entry
const int RF_FOG_LOCAL_VTABLE = 8242764; // 0x007DC64C, zCZoneZFog
const int RF_FOG_VISIBILITY_MULTIPLY = 6029982; // 0x005C029E

// GetActiveFarZ(defaultFar) uses the same camera weight / innerRangePerc
// interpolation as ProcessZoneList. Consume its floating-point return value.
func int _Rf_FogGetLocalFar(var int zone, var int defaultFar)
{
    var int result;
    const int call = 0;
    if (CALL_Begin(call))
    {
        CALL_FloatParam(_@(defaultFar));
        CALL_RetValIsFloat();
        CALL_PutRetValTo(_@(result));
        CALL__thiscall(_@(zone), 6340656); // 0x0060C030
        call = CALL_End();
    };
    return result;
};

func void _Rf_FogScaleDefault()
{
    // ECX is this sky controller. Resolve current-world pointers on each call;
    // neither the authored default nor any local VOB is modified or cached.
    if (ECX != MEM_World.skyControlerOutdoor) { return; };
    if (!MEM_World.bspTree_bspTreeMode) { return; };
    var int sky; sky = ECX;
    var int zone;
    var int i; i = 0;
    var int defaultZone; defaultZone = 0;
    var int localCount; localCount = 0;
    while (i < MEM_World.zoneGlobalList_numInArray);
        zone = MEM_ReadInt(MEM_World.zoneGlobalList_array + i * 4);
        if (zone)
        {
            if (MEM_ReadInt(zone) == zCZoneZFogDefault_vtbl)
            {
                defaultZone = zone;
                break;
            };
        };
        i += 1;
    end;
    if (!defaultZone) { return; };
    var int defaultFar;
    defaultFar = mulf(MEM_ReadInt(defaultZone + 260), MEM_ReadInt(sky + 1412));

    var int sum; sum = 0; // IEEE-754 0.0
    i = 0;
    while (i < MEM_World.zoneActiveList_numInArray);
        zone = MEM_ReadInt(MEM_World.zoneActiveList_array + i * 4);
        if (zone)
        {
            if (MEM_ReadInt(zone) == RF_FOG_LOCAL_VTABLE)
            {
                sum = addf(sum, _Rf_FogGetLocalFar(zone, defaultFar));
                localCount += 1;
            };
        };
        i += 1;
    end;
    var int far; far = defaultFar;
    if (localCount)
    {
        far = divf(sum, mkf(localCount));
    };
    MEM_WriteInt(sky + 1388, far); // userFogFar, before CalcFog reads it
};

func int _Rf_FogMultiplyIsOriginal()
{
    return (MEM_ReadByte(RF_FOG_VISIBILITY_MULTIPLY) == 216)
        && (MEM_ReadByte(RF_FOG_VISIBILITY_MULTIPLY + 1) == 142)
        && (MEM_ReadInt(RF_FOG_VISIBILITY_MULTIPLY + 2) == 1412);
};

func int _Rf_FogMultiplyIsPatched()
{
    return (MEM_ReadByte(RF_FOG_VISIBILITY_MULTIPLY + 0) == 144)
        && (MEM_ReadByte(RF_FOG_VISIBILITY_MULTIPLY + 1) == 144)
        && (MEM_ReadByte(RF_FOG_VISIBILITY_MULTIPLY + 2) == 144)
        && (MEM_ReadByte(RF_FOG_VISIBILITY_MULTIPLY + 3) == 144)
        && (MEM_ReadByte(RF_FOG_VISIBILITY_MULTIPLY + 4) == 144)
        && (MEM_ReadByte(RF_FOG_VISIBILITY_MULTIPLY + 5) == 144);
};

func void _Rf_FogInitClipPadding()
{
    // Redirect only this FADD operand; the engine's shared 500.0 stays intact.
    RfFogClipPadding = mkf(50000); // 500 metres, 100 world units per metre
    var int operand; operand = MEM_ReadInt(RF_FOG_CLIP_PADDING_OPERAND);
    if (MEM_ReadByte(RF_FOG_CLIP_PADDING_OPERAND - 2) != 216)
        || (MEM_ReadByte(RF_FOG_CLIP_PADDING_OPERAND - 1) != 5)
        || ((operand != RF_FOG_CLIP_PADDING_DEFAULT)
            && (operand != MEM_GetIntAddress(RfFogClipPadding)))
    {
        LogError("FOG_ZONE_VISIBILITY: incompatible far-plane code; padding unchanged");
        return;
    };
    MemoryProtectionOverride(RF_FOG_CLIP_PADDING_OPERAND, 4);
    MEM_WriteInt(RF_FOG_CLIP_PADDING_OPERAND, MEM_GetIntAddress(RfFogClipPadding));
};

// Haze fraction = distance / fogFar instead of
// (distance - 0.3*fogFar) / (0.7*fogFar). At half fogFar, mix 50% fog.
func void _Rf_FogApplyCurve()
{
    if (EBP != MEM_World.skyControlerOutdoor) { return; };
    // CalcFog has finished; overriding near does not alter fogFar or camera far.
    MEM_WriteInt(EBP + 1392, 0); // resultFogNear = 0.0
};

func void _Rf_FogInitCurve()
{
    if (!IsHooked(RF_FOG_CURVE_HOOK))
    {
        // mov ecx,[zrenderer] (6 bytes), immediately after CalcFog returns.
        if (MEM_ReadByte(RF_FOG_CURVE_HOOK) != 139)
            || (MEM_ReadByte(RF_FOG_CURVE_HOOK + 1) != 13)
            || (MEM_ReadInt(RF_FOG_CURVE_HOOK + 2) != 9199312)
        {
            LogError("FOG_ZONE_VISIBILITY: incompatible fog-curve code; hook disabled");
            return;
        };
    };
    HookEngineF(RF_FOG_CURVE_HOOK, 6, _Rf_FogApplyCurve);
};

func void InitFogZoneVisibility()
{
    // INIT_GLOBAL runs on save load/world change. Rebind LeGo's listener each
    // time; the machine-code patch survives, but no world/zone pointer is saved.
    if (!_Rf_FogMultiplyIsOriginal()) && (!_Rf_FogMultiplyIsPatched())
    {
        LogError("FOG_ZONE_VISIBILITY: incompatible CalcFog code; patch disabled");
        return;
    };
    if (!IsHooked(RF_FOG_RENDER_HOOK))
    {
        // sub esp,0x34; push esi; mov esi,ecx (6 bytes).
        if (MEM_ReadByte(RF_FOG_RENDER_HOOK) != 131)
            || (MEM_ReadByte(RF_FOG_RENDER_HOOK + 1) != 236)
            || (MEM_ReadByte(RF_FOG_RENDER_HOOK + 2) != 52)
            || (MEM_ReadByte(RF_FOG_RENDER_HOOK + 3) != 86)
            || (MEM_ReadByte(RF_FOG_RENDER_HOOK + 4) != 139)
            || (MEM_ReadByte(RF_FOG_RENDER_HOOK + 5) != 241)
        {
            LogError("FOG_ZONE_VISIBILITY: incompatible CalcFog entry; hook disabled");
            return;
        };
    };
    HookEngineF(RF_FOG_RENDER_HOOK, 6, _Rf_FogScaleDefault);

    MemoryProtectionOverride(RF_FOG_VISIBILITY_MULTIPLY, 6);
    // D8 8E 84 05 00 00: fmul dword ptr [esi+0x584]. NOPs preserve x87 depth.
    MEM_WriteByte(RF_FOG_VISIBILITY_MULTIPLY + 0, 144);
    MEM_WriteByte(RF_FOG_VISIBILITY_MULTIPLY + 1, 144);
    MEM_WriteByte(RF_FOG_VISIBILITY_MULTIPLY + 2, 144);
    MEM_WriteByte(RF_FOG_VISIBILITY_MULTIPLY + 3, 144);
    MEM_WriteByte(RF_FOG_VISIBILITY_MULTIPLY + 4, 144);
    MEM_WriteByte(RF_FOG_VISIBILITY_MULTIPLY + 5, 144);
    _Rf_FogInitClipPadding();
    _Rf_FogInitCurve();
};
