local addonName = ...
local Hub = LH_Tweaks
local overlay
local retry = CreateFrame("Frame")
local elapsed = 0

local function MannersLoaded()
    local isLoaded = C_AddOns and C_AddOns.IsAddOnLoaded or IsAddOnLoaded
    return isLoaded and isLoaded("Manners")
end

function Hub:RefreshMannersBorder()
    local enabled = LH_TweaksDB and LH_TweaksDB.mannersLHBorder == true and MannersLoaded()
    if not enabled then
        retry:SetScript("OnUpdate", nil)
        if overlay then overlay:Hide() end
        return
    end

    if InCombatLockdown and InCombatLockdown() then
        retry:SetScript("OnUpdate", nil)
        return
    end

    local prompt = _G.MannersPrompt
    if not prompt then
        -- Manners creates its secure prompt after its files have loaded.
        retry:SetScript("OnUpdate", function(_, delta)
            elapsed = elapsed + delta
            if elapsed < 0.25 then return end
            elapsed = 0
            Hub:RefreshMannersBorder()
        end)
        return
    end
    retry:SetScript("OnUpdate", nil)

    if not overlay then
        overlay = CreateFrame("Frame", nil, prompt, "BackdropTemplate")
        overlay:SetAllPoints(prompt)
        overlay:EnableMouse(false)
        overlay:SetFrameLevel(prompt:GetFrameLevel() + 20)
        overlay:SetBackdrop({
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize = 8,
        })
        overlay:SetBackdropBorderColor(0.65, 0.59, 0.45, 1)
    end
    overlay:Show()
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:SetScript("OnEvent", function(_, event, name)
    if (event == "ADDON_LOADED" and (name == addonName or name == "Manners"))
        or event == "PLAYER_LOGIN" or event == "PLAYER_REGEN_ENABLED" then
        Hub:RefreshMannersBorder()
    end
end)
