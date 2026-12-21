local _, SG = ...
local watchers = {}

-- Player cooldowns belong to the header. Each target has its own separate
-- aura display, which can remain active while the spell is cooling down.
local function addWatcher(frame,spell)
    local border = CreateFrame("Frame",nil,frame)
    border:SetAllPoints()
    border:EnableMouse(false)
    border:SetAlpha(0)
    local function fill(x,y,w,h,r,g,b,a)
        local texture = border:CreateTexture(nil,"ARTWORK")
        texture:SetPoint("TOPLEFT",x,-y)
        texture:SetSize(w,h)
        texture:SetColorTexture(r,g,b,a)
    end
    fill(0,0,23,23,.09,.015,.025,.56)
    fill(-1,-1,25,2,1,.28,.2,1)
    fill(-1,22,25,2,1,.28,.2,1)
    fill(-1,1,2,21,1,.28,.2,1)
    fill(22,1,2,21,1,.28,.2,1)

    local cd = CreateFrame("Cooldown",nil,frame,"CooldownFrameTemplate")
    cd:SetAllPoints()
    cd:EnableMouse(false)
    cd:SetDrawSwipe(true)
    cd:SetSwipeColor(.04,.01,.025,.55)
    cd:SetDrawEdge(false)
    cd:SetDrawBling(false)
    cd:SetCountdownFont("GameFontHighlightSmall")
    cd:SetHideCountdownNumbers(false)
    cd:SetMinimumCountdownDuration(0)
    watchers[#watchers+1] = {spell=spell,cd=cd,border=border}
end

function SG.watchCooldown(frame,spell)
    if spell.key ~= "Plague" and spell.key ~= "Embrace" then return end
    local ok,err = pcall(addWatcher,frame,spell)
    if not ok then SG.cooldownError = tostring(err) end
end

local function trainedRank(spell)
    for i=#spell.ids,1,-1 do
        if C_SpellBook.IsSpellKnown(spell.ids[i]) then return spell.ids[i] end
    end
    -- Resolve by localized name if the game uses a replacement rank.
    return spell.name
end

local function setCooldown(w,learnedChanged)
    if learnedChanged or not w.id then w.id = trainedRank(w.spell) end
    -- Passing true excludes the global cooldown. Never read or compare
    -- protected start times, durations or boolean values in Lua.
    local duration = C_Spell.GetSpellCooldownDuration(w.id,true)
    w.duration = duration
    if duration then
        w.cd:SetCooldownFromDurationObject(duration,true)
    else
        w.cd:Clear()
    end
end

local function paintBorder(w)
    if w.duration then
        w.border:SetAlphaFromBoolean(w.duration:IsActive(),1,0)
    else
        w.border:SetAlpha(0)
    end
end

function SG.refreshCooldowns(learnedChanged)
    for _,w in ipairs(watchers) do
        local ok,err = pcall(setCooldown,w,learnedChanged)
        if not ok then
            w.duration = nil
            SG.cooldownError = tostring(err)
            w.cd:Clear()
        end
    end
    SG.updateBorders()
end

-- The native swipe counts down on its own. Also clear the red border on
-- expiry if the client delays its next SPELL_UPDATE_COOLDOWN notification.
function SG.updateBorders()
    for _,w in ipairs(watchers) do
        if not w.borderFailed then
            local ok,err = pcall(paintBorder,w)
            if not ok then
                w.borderFailed = true
                w.border:Hide()
                SG.cooldownError = tostring(err)
            end
        end
    end
end
