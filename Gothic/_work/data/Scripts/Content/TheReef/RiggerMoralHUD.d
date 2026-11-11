/**
 * Rigger moral HUD.
 *
 * Maps the raw fear/greed balance to the display range [-100, 100].
 * Negative values fill the red fear half to the left;
 * positive values fill the yellow greed half to the right. The HUD
 * never changes the story-owned moral value. Compact generated skull
 * and coin-purse icons flank the bar. Pixel dimensions use an explicit
 * 2x scale because LeGo pixel views do not inherit SystemPack UI scaling.
 * The displayed value animates from its current state to the new target.
 * Short ticks mark the ordinary thresholds; tall dividers mark the extremes.
 *
 * Public API:
 * - DisplayRiggerMoral(score, finalConfrontation) maps and displays the current balance.
 * - ShowRiggerMoral() displays the last cached value without changing it.
 * - HideRiggerMoral() hides the HUD immediately.
 *
 * Every display call restarts the visibility timeout.
 */

const int RIGGER_MORAL_HUD_FULL_SCORE = 150;
const int RIGGER_MORAL_HUD_PRE_FINAL_LIMIT = 90;
// Positions on each HUD half: 20% neutral, 50% ordinary, 30% extreme.
const int RIGGER_MORAL_HUD_NEAR_PERCENT = 20;
const int RIGGER_MORAL_HUD_EXTREME_PERCENT = 70;
const int RIGGER_MORAL_HUD_DURATION_MS = 7000;
const int RIGGER_MORAL_HUD_ANIMATION_DURATION_MS = 1500;
const int RIGGER_MORAL_HUD_SCALE = 2;

const int RIGGER_MORAL_HUD_WIDTH_PX = 360;
const int RIGGER_MORAL_HUD_HEIGHT_PX = 28;
const int RIGGER_MORAL_HUD_FILL_HALF_WIDTH_PX = 166;
const int RIGGER_MORAL_HUD_FILL_HEIGHT_PX = 22;
const int RIGGER_MORAL_HUD_Y_PERCENT = 18;
const int RIGGER_MORAL_HUD_ICON_SIZE_PX = 56;
const int RIGGER_MORAL_HUD_ICON_GAP_PX = 20;
const int RIGGER_MORAL_HUD_CENTER_WIDTH_PX = 8;
const int RIGGER_MORAL_HUD_CENTER_HEIGHT_PX = 22;
const int RIGGER_MORAL_HUD_DIVIDER_WIDTH_PX = 24;
const int RIGGER_MORAL_HUD_DIVIDER_HEIGHT_PX = 42;
const int RIGGER_MORAL_HUD_TICK_WIDTH_PX = 20;
const int RIGGER_MORAL_HUD_TICK_HEIGHT_PX = 32;

var int _RiggerMoralHUD_Back;
var int _RiggerMoralHUD_Fear;
var int _RiggerMoralHUD_Greed;
var int _RiggerMoralHUD_FearIcon;
var int _RiggerMoralHUD_GreedIcon;
var int _RiggerMoralHUD_Divider;
var int _RiggerMoralHUD_FearThreshold;
var int _RiggerMoralHUD_GreedThreshold;
var int _RiggerMoralHUD_FearExtremeThreshold;
var int _RiggerMoralHUD_GreedExtremeThreshold;
var int _RiggerMoralHUD_Value;
var int _RiggerMoralHUD_DisplayValue;
var int _RiggerMoralHUD_AnimationSourceValue;
var int _RiggerMoralHUD_AnimationStartMs;

func void _RiggerMoralHUD_DeleteViews()
{
    if (Hlp_IsValidHandle(_RiggerMoralHUD_Back))
    {
        View_Delete(_RiggerMoralHUD_Back);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_Fear))
    {
        View_Delete(_RiggerMoralHUD_Fear);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_Greed))
    {
        View_Delete(_RiggerMoralHUD_Greed);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_FearIcon))
    {
        View_Delete(_RiggerMoralHUD_FearIcon);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_GreedIcon))
    {
        View_Delete(_RiggerMoralHUD_GreedIcon);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_Divider))
    {
        View_Delete(_RiggerMoralHUD_Divider);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_GreedThreshold))
    {
        View_Delete(_RiggerMoralHUD_GreedThreshold);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_FearThreshold))
    {
        View_Delete(_RiggerMoralHUD_FearThreshold);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_FearExtremeThreshold))
    {
        View_Delete(_RiggerMoralHUD_FearExtremeThreshold);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_GreedExtremeThreshold))
    {
        View_Delete(_RiggerMoralHUD_GreedExtremeThreshold);
    };

    _RiggerMoralHUD_Back = 0;
    _RiggerMoralHUD_Fear = 0;
    _RiggerMoralHUD_Greed = 0;
    _RiggerMoralHUD_FearIcon = 0;
    _RiggerMoralHUD_GreedIcon = 0;
    _RiggerMoralHUD_Divider = 0;
    _RiggerMoralHUD_GreedThreshold = 0;
    _RiggerMoralHUD_FearThreshold = 0;
    _RiggerMoralHUD_FearExtremeThreshold = 0;
    _RiggerMoralHUD_GreedExtremeThreshold = 0;
};

func void _RiggerMoralHUD_EnsureCreated()
{
    if (Hlp_IsValidHandle(_RiggerMoralHUD_Back))
    && (Hlp_IsValidHandle(_RiggerMoralHUD_Fear))
    && (Hlp_IsValidHandle(_RiggerMoralHUD_Greed))
    && (Hlp_IsValidHandle(_RiggerMoralHUD_FearIcon))
    && (Hlp_IsValidHandle(_RiggerMoralHUD_GreedIcon))
    && (Hlp_IsValidHandle(_RiggerMoralHUD_Divider))
    && (Hlp_IsValidHandle(_RiggerMoralHUD_GreedThreshold))
    && (Hlp_IsValidHandle(_RiggerMoralHUD_FearThreshold))
    && (Hlp_IsValidHandle(_RiggerMoralHUD_FearExtremeThreshold))
    && (Hlp_IsValidHandle(_RiggerMoralHUD_GreedExtremeThreshold))
    {
        return;
    };

    _RiggerMoralHUD_DeleteViews();
    Print_GetScreenSize();

    _RiggerMoralHUD_Back = View_CreatePxl(0, 0, 1, 1);
    _RiggerMoralHUD_Fear = View_CreatePxl(0, 0, 1, 1);
    _RiggerMoralHUD_Greed = View_CreatePxl(0, 0, 1, 1);
    _RiggerMoralHUD_FearIcon = View_CreatePxl(0, 0, 1, 1);
    _RiggerMoralHUD_GreedIcon = View_CreatePxl(0, 0, 1, 1);
    _RiggerMoralHUD_Divider = View_CreatePxl(0, 0, 1, 1);
    _RiggerMoralHUD_GreedThreshold = View_CreatePxl(0, 0, 1, 1);
    _RiggerMoralHUD_FearThreshold = View_CreatePxl(0, 0, 1, 1);
    _RiggerMoralHUD_FearExtremeThreshold = View_CreatePxl(0, 0, 1, 1);
    _RiggerMoralHUD_GreedExtremeThreshold = View_CreatePxl(0, 0, 1, 1);

    View_SetTexture(_RiggerMoralHUD_Back, "BAR_BACK.TGA");
    View_SetTexture(_RiggerMoralHUD_Fear, "BAR_HEALTH.TGA");
    View_SetTexture(_RiggerMoralHUD_Greed, "BAR_MISC.TGA");
    View_SetTexture(
        _RiggerMoralHUD_FearIcon,
        "RF_UI_RIGGER_MORAL_FEAR.TGA"
    );
    View_SetTexture(
        _RiggerMoralHUD_GreedIcon,
        "RF_UI_RIGGER_MORAL_GREED.TGA"
    );
    View_SetTexture(
        _RiggerMoralHUD_Divider,
        "RF_UI_RIGGER_MORAL_CENTER.TGA"
    );
    View_SetTexture(
        _RiggerMoralHUD_GreedThreshold,
        "RF_UI_RIGGER_MORAL_DIVIDER.TGA"
    );
    View_SetTexture(
        _RiggerMoralHUD_FearThreshold,
        "RF_UI_RIGGER_MORAL_DIVIDER.TGA"
    );
    View_SetTexture(
        _RiggerMoralHUD_FearExtremeThreshold,
        "RF_UI_RIGGER_MORAL_DIVIDER.TGA"
    );
    View_SetTexture(
        _RiggerMoralHUD_GreedExtremeThreshold,
        "RF_UI_RIGGER_MORAL_DIVIDER.TGA"
    );

    View_Close(_RiggerMoralHUD_Back);
    View_Close(_RiggerMoralHUD_Fear);
    View_Close(_RiggerMoralHUD_Greed);
    View_Close(_RiggerMoralHUD_FearIcon);
    View_Close(_RiggerMoralHUD_GreedIcon);
    View_Close(_RiggerMoralHUD_Divider);
    View_Close(_RiggerMoralHUD_GreedThreshold);
    View_Close(_RiggerMoralHUD_FearThreshold);
    View_Close(_RiggerMoralHUD_FearExtremeThreshold);
    View_Close(_RiggerMoralHUD_GreedExtremeThreshold);
};

func int _RiggerMoralHUD_ScoreToPercent(var int score)
{
    var int sign; sign = 1;
    if score < 0
    {
        sign = -1;
        score = -score;
    };

    if score >= RIGGER_MORAL_HUD_FULL_SCORE { return (sign * 100); };
    if score <= RIGGER_MORAL_THRESHOLD
    {
        return (sign * ((score * RIGGER_MORAL_HUD_NEAR_PERCENT) / RIGGER_MORAL_THRESHOLD));
    };

    var int percent;
    if score <= RIGGER_MORAL_EXTREME_THRESHOLD
    {
        percent = RIGGER_MORAL_HUD_NEAR_PERCENT
            + (((score - RIGGER_MORAL_THRESHOLD)
                * (RIGGER_MORAL_HUD_EXTREME_PERCENT - RIGGER_MORAL_HUD_NEAR_PERCENT))
                / (RIGGER_MORAL_EXTREME_THRESHOLD - RIGGER_MORAL_THRESHOLD));
    }
    else
    {
        percent = RIGGER_MORAL_HUD_EXTREME_PERCENT
            + (((score - RIGGER_MORAL_EXTREME_THRESHOLD)
                * (100 - RIGGER_MORAL_HUD_EXTREME_PERCENT))
                / (RIGGER_MORAL_HUD_FULL_SCORE - RIGGER_MORAL_EXTREME_THRESHOLD));
    };
    return (sign * percent);
};

func void _RiggerMoralHUD_LayoutThreshold(var int view, var int score, var int width, var int height)
{
    var int percent; percent = _RiggerMoralHUD_ScoreToPercent(score);
    var int offset; offset = (RIGGER_MORAL_HUD_FILL_HALF_WIDTH_PX
        * RIGGER_MORAL_HUD_SCALE * percent) / 100;
    width *= RIGGER_MORAL_HUD_SCALE;
    height *= RIGGER_MORAL_HUD_SCALE;
    View_ResizePxl(view, width, height);
    View_MoveToPxl(
        view,
        (Print_Screen[PS_X] / 2) + offset - (width / 2),
        ((Print_Screen[PS_Y] * RIGGER_MORAL_HUD_Y_PERCENT) / 100) - (height / 2)
    );
};

func void _RiggerMoralHUD_Layout()
{
    var int left;
    var int top;
    var int iconTop;

    Print_GetScreenSize();

    left = (Print_Screen[PS_X]
        - (RIGGER_MORAL_HUD_WIDTH_PX * RIGGER_MORAL_HUD_SCALE)) / 2;
    top = ((Print_Screen[PS_Y] * RIGGER_MORAL_HUD_Y_PERCENT) / 100)
        - ((RIGGER_MORAL_HUD_HEIGHT_PX * RIGGER_MORAL_HUD_SCALE) / 2);
    iconTop = ((Print_Screen[PS_Y] * RIGGER_MORAL_HUD_Y_PERCENT) / 100)
        - ((RIGGER_MORAL_HUD_ICON_SIZE_PX * RIGGER_MORAL_HUD_SCALE) / 2);

    View_ResizePxl(
        _RiggerMoralHUD_Back,
        RIGGER_MORAL_HUD_WIDTH_PX * RIGGER_MORAL_HUD_SCALE,
        RIGGER_MORAL_HUD_HEIGHT_PX * RIGGER_MORAL_HUD_SCALE
    );
    View_MoveToPxl(_RiggerMoralHUD_Back, left, top);

    View_ResizePxl(
        _RiggerMoralHUD_FearIcon,
        RIGGER_MORAL_HUD_ICON_SIZE_PX * RIGGER_MORAL_HUD_SCALE,
        RIGGER_MORAL_HUD_ICON_SIZE_PX * RIGGER_MORAL_HUD_SCALE
    );
    View_MoveToPxl(
        _RiggerMoralHUD_FearIcon,
        left - (RIGGER_MORAL_HUD_ICON_GAP_PX * RIGGER_MORAL_HUD_SCALE)
            - (RIGGER_MORAL_HUD_ICON_SIZE_PX * RIGGER_MORAL_HUD_SCALE),
        iconTop
    );

    View_ResizePxl(
        _RiggerMoralHUD_GreedIcon,
        RIGGER_MORAL_HUD_ICON_SIZE_PX * RIGGER_MORAL_HUD_SCALE,
        RIGGER_MORAL_HUD_ICON_SIZE_PX * RIGGER_MORAL_HUD_SCALE
    );
    View_MoveToPxl(
        _RiggerMoralHUD_GreedIcon,
        left + (RIGGER_MORAL_HUD_WIDTH_PX * RIGGER_MORAL_HUD_SCALE)
            + (RIGGER_MORAL_HUD_ICON_GAP_PX * RIGGER_MORAL_HUD_SCALE),
        iconTop
    );

    _RiggerMoralHUD_LayoutThreshold(
        _RiggerMoralHUD_Divider,
        0,
        RIGGER_MORAL_HUD_CENTER_WIDTH_PX,
        RIGGER_MORAL_HUD_CENTER_HEIGHT_PX
    );
    _RiggerMoralHUD_LayoutThreshold(
        _RiggerMoralHUD_FearThreshold,
        -RIGGER_MORAL_THRESHOLD,
        RIGGER_MORAL_HUD_TICK_WIDTH_PX,
        RIGGER_MORAL_HUD_TICK_HEIGHT_PX
    );
    _RiggerMoralHUD_LayoutThreshold(
        _RiggerMoralHUD_GreedThreshold,
        RIGGER_MORAL_THRESHOLD,
        RIGGER_MORAL_HUD_TICK_WIDTH_PX,
        RIGGER_MORAL_HUD_TICK_HEIGHT_PX
    );
    _RiggerMoralHUD_LayoutThreshold(
        _RiggerMoralHUD_FearExtremeThreshold,
        -RIGGER_MORAL_EXTREME_THRESHOLD,
        RIGGER_MORAL_HUD_DIVIDER_WIDTH_PX,
        RIGGER_MORAL_HUD_DIVIDER_HEIGHT_PX
    );
    _RiggerMoralHUD_LayoutThreshold(
        _RiggerMoralHUD_GreedExtremeThreshold,
        RIGGER_MORAL_EXTREME_THRESHOLD,
        RIGGER_MORAL_HUD_DIVIDER_WIDTH_PX,
        RIGGER_MORAL_HUD_DIVIDER_HEIGHT_PX
    );

};

func void _RiggerMoralHUD_UpdateFill()
{
    var int centerX;
    var int fillY;
    var int magnitude;
    var int width;

    centerX = Print_Screen[PS_X] / 2;
    fillY = ((Print_Screen[PS_Y] * RIGGER_MORAL_HUD_Y_PERCENT) / 100)
        - ((RIGGER_MORAL_HUD_FILL_HEIGHT_PX
            * RIGGER_MORAL_HUD_SCALE) / 2);

    magnitude = _RiggerMoralHUD_DisplayValue;
    if (magnitude < 0)
    {
        magnitude = -magnitude;
    };

    width = (RIGGER_MORAL_HUD_FILL_HALF_WIDTH_PX
        * RIGGER_MORAL_HUD_SCALE * magnitude) / 100;

    View_Close(_RiggerMoralHUD_Fear);
    View_Close(_RiggerMoralHUD_Greed);

    if (_RiggerMoralHUD_DisplayValue < 0)
    {
        View_ResizePxl(
            _RiggerMoralHUD_Fear,
            width,
            RIGGER_MORAL_HUD_FILL_HEIGHT_PX * RIGGER_MORAL_HUD_SCALE
        );
        View_MoveToPxl(_RiggerMoralHUD_Fear, centerX - width, fillY);
        View_Open(_RiggerMoralHUD_Fear);
        View_Top(_RiggerMoralHUD_Fear);
    }
    else if (_RiggerMoralHUD_DisplayValue > 0)
    {
        View_ResizePxl(
            _RiggerMoralHUD_Greed,
            width,
            RIGGER_MORAL_HUD_FILL_HEIGHT_PX * RIGGER_MORAL_HUD_SCALE
        );
        View_MoveToPxl(_RiggerMoralHUD_Greed, centerX, fillY);
        View_Open(_RiggerMoralHUD_Greed);
        View_Top(_RiggerMoralHUD_Greed);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_Divider))
    {
        View_Top(_RiggerMoralHUD_Divider);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_GreedThreshold))
    {
        View_Top(_RiggerMoralHUD_GreedThreshold);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_FearThreshold))
    {
        View_Top(_RiggerMoralHUD_FearThreshold);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_FearExtremeThreshold))
    {
        View_Top(_RiggerMoralHUD_FearExtremeThreshold);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_GreedExtremeThreshold))
    {
        View_Top(_RiggerMoralHUD_GreedExtremeThreshold);
    };
};

func void _RiggerMoralHUD_UpdateAnimation()
{
    var int elapsed; elapsed = Timer() - _RiggerMoralHUD_AnimationStartMs;

    if (elapsed >= RIGGER_MORAL_HUD_ANIMATION_DURATION_MS)
    {
        _RiggerMoralHUD_DisplayValue = _RiggerMoralHUD_Value;
        _RiggerMoralHUD_UpdateFill();
        FF_RemoveAll(_RiggerMoralHUD_UpdateAnimation);
        return;
    };

    _RiggerMoralHUD_DisplayValue = _RiggerMoralHUD_AnimationSourceValue
        + (((_RiggerMoralHUD_Value - _RiggerMoralHUD_AnimationSourceValue)
            * elapsed) / RIGGER_MORAL_HUD_ANIMATION_DURATION_MS);

    _RiggerMoralHUD_UpdateFill();
};

func void _RiggerMoralHUD_StartAnimation()
{
    FF_RemoveAll(_RiggerMoralHUD_UpdateAnimation);

    _RiggerMoralHUD_AnimationSourceValue = _RiggerMoralHUD_DisplayValue;
    _RiggerMoralHUD_AnimationStartMs = Timer();
    _RiggerMoralHUD_UpdateFill();

    if (_RiggerMoralHUD_DisplayValue == _RiggerMoralHUD_Value)
    {
        return;
    };

    FF_ApplyExt(_RiggerMoralHUD_UpdateAnimation, 0, -1);
};

func void HideRiggerMoral()
{
    FF_RemoveAll(_RiggerMoralHUD_UpdateAnimation);

    if (Hlp_IsValidHandle(_RiggerMoralHUD_Back))
    {
        View_Close(_RiggerMoralHUD_Back);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_Fear))
    {
        View_Close(_RiggerMoralHUD_Fear);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_Greed))
    {
        View_Close(_RiggerMoralHUD_Greed);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_FearIcon))
    {
        View_Close(_RiggerMoralHUD_FearIcon);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_GreedIcon))
    {
        View_Close(_RiggerMoralHUD_GreedIcon);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_Divider))
    {
        View_Close(_RiggerMoralHUD_Divider);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_GreedThreshold))
    {
        View_Close(_RiggerMoralHUD_GreedThreshold);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_FearThreshold))
    {
        View_Close(_RiggerMoralHUD_FearThreshold);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_FearExtremeThreshold))
    {
        View_Close(_RiggerMoralHUD_FearExtremeThreshold);
    };

    if (Hlp_IsValidHandle(_RiggerMoralHUD_GreedExtremeThreshold))
    {
        View_Close(_RiggerMoralHUD_GreedExtremeThreshold);
    };
};

func void ShowRiggerMoral()
{
    _RiggerMoralHUD_EnsureCreated();
    _RiggerMoralHUD_Layout();

    View_Open(_RiggerMoralHUD_Back);
    View_Top(_RiggerMoralHUD_Back);
    View_Open(_RiggerMoralHUD_FearIcon);
    View_Top(_RiggerMoralHUD_FearIcon);
    View_Open(_RiggerMoralHUD_GreedIcon);
    View_Top(_RiggerMoralHUD_GreedIcon);
    _RiggerMoralHUD_StartAnimation();
    View_Open(_RiggerMoralHUD_Divider);
    View_Open(_RiggerMoralHUD_GreedThreshold);
    View_Open(_RiggerMoralHUD_FearThreshold);
    View_Open(_RiggerMoralHUD_FearExtremeThreshold);
    View_Open(_RiggerMoralHUD_GreedExtremeThreshold);
    View_Top(_RiggerMoralHUD_Divider);
    View_Top(_RiggerMoralHUD_FearThreshold);
    View_Top(_RiggerMoralHUD_GreedThreshold);
    View_Top(_RiggerMoralHUD_FearExtremeThreshold);
    View_Top(_RiggerMoralHUD_GreedExtremeThreshold);

    FF_RemoveAll(HideRiggerMoral);
    FF_ApplyExt(HideRiggerMoral, RIGGER_MORAL_HUD_DURATION_MS, 1);
};

func void DisplayRiggerMoral(var int score, var int finalConfrontation)
{
    var int value; value = _RiggerMoralHUD_ScoreToPercent(score);

    // Reserve the full bar for the final confrontation.
    if !finalConfrontation
    {
        if value > RIGGER_MORAL_HUD_PRE_FINAL_LIMIT
        {
            value = RIGGER_MORAL_HUD_PRE_FINAL_LIMIT;
        }
        else if value < -RIGGER_MORAL_HUD_PRE_FINAL_LIMIT
        {
            value = -RIGGER_MORAL_HUD_PRE_FINAL_LIMIT;
        };
    };

    _RiggerMoralHUD_Value = value;
    ShowRiggerMoral();
};
