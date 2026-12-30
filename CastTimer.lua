local Hub = LH_Tweaks
local castBar = PlayerCastingBarFrame or CastingBarFrame
if not castBar then return end

-- A child of Blizzard's cast bar follows its position, scale, fading and visibility.
local timer = CreateFrame("Frame", nil, castBar)
timer:SetSize(1, 1)
timer:SetPoint("LEFT", castBar, "RIGHT", 8, 0)

local label = timer:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
label:SetPoint("LEFT", timer, "LEFT", 0, 0)
label:SetJustifyH("LEFT")

local function Plain(value)
    if issecretvalue and issecretvalue(value) then return nil end
    return value
end

local function SafeCall(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d, e = pcall(fn, ...)
    if ok then return a, b, c, d, e end
end

local function Update()
    if not LH_TweaksDB or not LH_TweaksDB.castBarTimer then label:SetText(""); return end
    -- The player cast bar shows the vehicle's casts while the player is in one.
    local unit = Plain(castBar.unit)
    if type(unit) ~= "string" then unit = "player" end
    local name, _, _, _, endTime = SafeCall(UnitCastingInfo, unit)
    local durationFunction = UnitCastingDuration
    if not name then
        name, _, _, _, endTime = SafeCall(UnitChannelInfo, unit)
        durationFunction = UnitChannelDuration
    end
    if not name then label:SetText(""); return end

    local duration = SafeCall(durationFunction, unit)
    if duration and duration.GetRemainingDuration then
        -- The value may be secret, so pass it to the font string without calculating.
        label:SetFormattedText("%.1f", duration:GetRemainingDuration())
        return
    end
    endTime = Plain(endTime)
    if type(endTime) ~= "number" then label:SetText(""); return end
    label:SetFormattedText("%.1f", math.max(0, endTime / 1000 - GetTime()))
end

-- OnUpdate only runs while the cast bar is visible.
timer:SetScript("OnUpdate", Update)
timer:SetScript("OnShow", Update)

function Hub:RefreshCastTimer()
    Update()
end
