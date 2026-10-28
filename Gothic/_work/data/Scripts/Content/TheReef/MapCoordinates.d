/*
 * Binding a map image to world coordinates (Gothic 1 1.08k_mod).
 * This is kinda re-implementation of Doc_SetLevelCoords(id, left, top, right, bottom) from Gothic 2,
 * since original Gothic 1 map display code uses only world top-level bbox for computations and is hard to maintain.
 *
 * 1. Choosing the two reference points
 * ------------------------------------
 * Each reference describes THE SAME location in two coordinate systems:
 * its in-game position (X,Z) and its pixel position in the exported image.
 * The upper-left and lower-right corners of a reference rectangle are convenient.
 * Two recognizable landmarks also work, provided they are separated on BOTH axes.
 *
 * The function computes two independent linear mappings:
 * u = pixelX1 + (X-worldX1) * (pixelX2-pixelX1) / (worldX2-worldX1);
 * v = pixelY1 + (Z-worldZ1) * (pixelY2-pixelY1) / (worldZ2-worldZ1).
 * Image horizontal must therefore correspond to world X, and vertical to world Z.
 * The horizontal and vertical scales may differ.
 * The reference rectangle does NOT clip the arrow: the mapping extrapolates outside it. 
 *
 * 2. World coordinates
 * -----------------------------
 * Use world-space coordinates AFTER export to Gothic, in game units.
 *
 * The vanilla arrow assumes world +X points right and +Z points up, whereas
 * image pixel Y increases downward. To agree with that arrow direction, the
 * current calibration has du/dX > 0 and dv/dZ < 0. This hook changes position,
 * not arrow rotation.
 *
 * 3. Texture pixel coordinates
 * ----------------------------
 * The origin is the upper-left corner of the ENTIRE exported image:
 * X increases rightward and Y downward.
 *
 * 4. Source dimensions and the display rectangle
 * ----------------------------------------------
 * textureWidth/textureHeight must be the actual dimensions of the SAME TGA
 * used to measure pixelX/pixelY. 
 * 
 * The current source is 1024x762, with neither side above 1024. This is the chosen
 * asset format, not an API limit. Source dimensions need not be square or powers
 * of two. The hook normalizes u/textureWidth and v/textureHeight, then maps the
 * result into the page's actual display rectangle. The installed Union.patch
 * includes MAP - 4:3 aspect ratio, so that rectangle need not match the source
 * image's aspect ratio. Display stretching alone does not require changing
 * the reference pixels.
 *
 */

const int RF_MAP_DOCUMENT_MANAGER = 10327428; // 0x009D9584
const int RF_MAP_ARROW_HOOK = 7496304; // 0x00726270
const int RF_MAP_ARROW_HOOK_LENGTH = 6;

var int _RfMapHookReady;
var int _RfMapDocument;
var int _RfMapWorldX1;
var int _RfMapWorldZ1;
var int _RfMapPixelX1;
var int _RfMapPixelY1;
var int _RfMapPixelsPerX;
var int _RfMapPixelsPerZ;
var int _RfMapTextureWidth;
var int _RfMapTextureHeight;
var int _RfMapLogPending;

func int _Rf_MapHookIsCompatible()
{
    // mov ecx,[esi+28h]; mov edx,[esi+18h]. At this point the FPU stack
    // is empty, and [esp+58h/5Ch] holds the arrow's pixel top-left position.
    return
        (MEM_ReadByte(RF_MAP_ARROW_HOOK + 0) == 139)
        && (MEM_ReadByte(RF_MAP_ARROW_HOOK + 1) == 78)
        && (MEM_ReadByte(RF_MAP_ARROW_HOOK + 2) == 40)
        && (MEM_ReadByte(RF_MAP_ARROW_HOOK + 3) == 139)
        && (MEM_ReadByte(RF_MAP_ARROW_HOOK + 4) == 86)
        && (MEM_ReadByte(RF_MAP_ARROW_HOOK + 5) == 24)
        && (MEM_ReadByte(7496294) == 137) // 0x726266: mov [esp+58h],ecx
        && (MEM_ReadByte(7496297) == 88)
        && (MEM_ReadByte(7496300) == 137) // 0x72626C: mov [esp+5Ch],edi
        && (MEM_ReadByte(7496303) == 92);
};

func int _Rf_MapGetDocument(var int docID)
{
    if (docID < 0) { return 0; };

    // Same list traversal as oCDocumentManager::SetLevel (0x007249E0).
    var int listPtr;
    listPtr = MEM_ReadInt(RF_MAP_DOCUMENT_MANAGER + 4);
    if (!listPtr) { return 0; };

    var int node;
    node = MEM_ReadInt(listPtr + 8);
    while ((docID > 0) && (node != 0));
        node = MEM_ReadInt(node + 8);
        docID -= 1;
    end;
    if (!node) { return 0; };
    return MEM_ReadInt(node + 4);
};

func void Rf_MapSetCoordinates(
    var int docID,
    var int worldX1, var int worldZ1, var int pixelX1, var int pixelY1,
    var int worldX2, var int worldZ2, var int pixelX2, var int pixelY2,
    var int textureWidth, var int textureHeight)
{
    _RfMapDocument = 0;
    if (!_RfMapHookReady)
    {
        LogError("RF_MAP: coordinate hook is unavailable");
        return;
    };

    var int deltaX;
    var int deltaZ;
    deltaX = subf(mkf(worldX2), mkf(worldX1));
    deltaZ = subf(mkf(worldZ2), mkf(worldZ1));
    if (!absf(deltaX)) || (!absf(deltaZ))
        || (absf(deltaX) >= 2139095040)
        || (absf(deltaZ) >= 2139095040)
        || (pixelX1 == pixelX2) || (pixelY1 == pixelY2)
        || (textureWidth <= 0) || (textureHeight <= 0)
    {
        LogError("RF_MAP: invalid calibration points");
        return;
    };

    var int document;
    document = _Rf_MapGetDocument(docID);
    if (!document)
    {
        LogError("RF_MAP: invalid document ID");
        return;
    };

    _RfMapWorldX1 = mkf(worldX1);
    _RfMapWorldZ1 = mkf(worldZ1);
    _RfMapPixelX1 = pixelX1;
    _RfMapPixelY1 = pixelY1;
    _RfMapPixelsPerX = divf(mkf(pixelX2 - pixelX1), deltaX);
    _RfMapPixelsPerZ = divf(mkf(pixelY2 - pixelY1), deltaZ);
    _RfMapTextureWidth = textureWidth;
    _RfMapTextureHeight = textureHeight;
    _RfMapDocument = document;
    _RfMapLogPending = true;
};

func void _Rf_MapUpdateArrow()
{
    if (!_RfMapDocument) { return; };

    // The engine has overwritten EDI with arrow Y. Its saved arrow view at
    // esp+4Ch is the embedded oCViewDocument at map+FCh, not a separate pointer.
    var int mapPtr;
    mapPtr = MEM_ReadInt(ESP + 76) - 252;
    if (mapPtr != _RfMapDocument) { return; };

    var int page;
    page = MEM_ReadInt(mapPtr + 504); // map+1F8h: first page
    if (!page) { return; };
    var int pixelX;
    var int pixelY;
    // World-space player translation already copied by the engine to esp+84h.
    pixelX = addf(mkf(_RfMapPixelX1),
        mulf(subf(MEM_ReadInt(ESP + 132), _RfMapWorldX1), _RfMapPixelsPerX));
    pixelY = addf(mkf(_RfMapPixelY1),
        mulf(subf(MEM_ReadInt(ESP + 140), _RfMapWorldZ1), _RfMapPixelsPerZ));

    var int screenX;
    var int screenY;
    // Convert authored pixels to the page's actual display rectangle. This also
    // handles the Union 4:3 map patch and resolutions/aspect ratios of the screen.
    // EBX is the square arrow width; preserve the engine's centering convention.
    screenX = MEM_ReadInt(page + 56)
        + roundf(mulf(divf(pixelX, mkf(_RfMapTextureWidth)), mkf(MEM_ReadInt(page + 64))))
        - (EBX / 2);
    screenY = MEM_ReadInt(page + 60)
        + roundf(mulf(divf(pixelY, mkf(_RfMapTextureHeight)), mkf(MEM_ReadInt(page + 68))))
        - (EBX / 2);
    MEM_WriteInt(ESP + 88, screenX);
    MEM_WriteInt(ESP + 92, screenY);
    if (_RfMapLogPending)
    {
        _RfMapLogPending = false;
        var string message;
        message = ConcatStrings("RF_MAP: world X=", toStringf(MEM_ReadInt(ESP + 132)));
        message = ConcatStrings(message, " Z=");
        message = ConcatStrings(message, toStringf(MEM_ReadInt(ESP + 140)));
        message = ConcatStrings(message, " -> source pixel X=");
        message = ConcatStrings(message, toStringf(pixelX));
        message = ConcatStrings(message, " Y=");
        message = ConcatStrings(message, toStringf(pixelY));
        LogMessage(message);
        message = ConcatStrings("RF_MAP: source size=", IntToString(_RfMapTextureWidth));
        message = ConcatStrings(message, "x");
        message = ConcatStrings(message, IntToString(_RfMapTextureHeight));
        message = ConcatStrings(message, " page X,Y,W,H=");
        message = ConcatStrings(message, IntToString(MEM_ReadInt(page + 56)));
        message = ConcatStrings(message, ",");
        message = ConcatStrings(message, IntToString(MEM_ReadInt(page + 60)));
        message = ConcatStrings(message, ",");
        message = ConcatStrings(message, IntToString(MEM_ReadInt(page + 64)));
        message = ConcatStrings(message, ",");
        message = ConcatStrings(message, IntToString(MEM_ReadInt(page + 68)));
        LogMessage(message);
    };
    // Keep the engine's world-name check, direction texture and show/hide logic.
};

func void InitRfMapCoordinates()
{
    // INIT_GLOBAL runs on save load and world changes; never retain native pointers.
    _RfMapDocument = 0;
    _RfMapHookReady = false;
    if (!IsHooked(RF_MAP_ARROW_HOOK)) && (!_Rf_MapHookIsCompatible())
    {
        LogError("RF_MAP: incompatible GothicMod.exe; coordinate hook disabled");
        return;
    };
    HookEngineF(RF_MAP_ARROW_HOOK, RF_MAP_ARROW_HOOK_LENGTH, _Rf_MapUpdateArrow);
    _RfMapHookReady = true;
};
