local _, SG = ...
SG.warningSeconds = 4
SG.activeColor = {.43,1,.68}
SG.warningColor = {1,.59,.19}

-- Use a native step curve. The addon never reads the protected time.
local function colorOptions()
    local curve = C_CurveUtil.CreateColorCurve()
    curve:SetType(Enum.LuaCurveType.Step)
    curve:AddPoint(0,CreateColor(unpack(SG.warningColor)))
    curve:AddPoint(SG.warningSeconds,CreateColor(unpack(SG.activeColor)))
    return {textColor={curve=curve,property=Enum.DurationTextBindingProperty.RemainingDuration}}
end

local function bindTime(button,time)
    time:SetTextColor(unpack(SG.activeColor))
    if not SG.colorFallback then
        local ok = pcall(function() button:SetDurationText(time,colorOptions()) end)
        if ok then return end
        SG.colorFallback = true
    end
    -- Keep native timers working on clients that reject color options.
    button:SetDurationText(time,{})
end

-- Configure the player's three slots. Blizzard owns aura matching, visibility,
-- expiry and the countdown text, including when aura values are secret.
local function addTimer(c,s,x,w,h)
    local ids = {}
    for _,id in ipairs(s.ids) do ids[id] = true end
    local initialized = false
    c:AddAuraSlot(s.key,"HARMFUL|PLAYER",{
        candidateFilters = {includeSpellIDs=ids},
        initializeFrame = function(button)
            button:SetSize(w,h)
            button:SetPoint("TOPLEFT",c,"TOPLEFT",x,0)
            button:EnableMouse(false)
            local fill = button:CreateTexture(nil,"BACKGROUND")
            fill:SetAllPoints()
            fill:SetColorTexture(.055,.135,.145,1)
            local time = button:CreateFontString(nil,"OVERLAY","GameFontHighlight")
            time:SetAllPoints()
            time:SetJustifyH("CENTER")
            time:SetWordWrap(false)
            bindTime(button,time)
            initialized = true
        end,
    })
    assert(initialized,"Aura slot setup failed for "..s.key)
end

-- Match debuff IDs from any caster, including the triggered Freezing Trap
-- effect. Keep damage-tolerant effects such as stuns out of this list.
local breakable = {
    [118]=true, [12824]=true, [12825]=true, [12826]=true, -- Polymorph
    [28270]=true, [28271]=true, [28272]=true,            -- Cow, Turtle, Pig
    [6770]=true, [2070]=true, [11297]=true,              -- Sap
    [2094]=true,                                         -- Blind
    [1776]=true, [1777]=true, [8629]=true, [11285]=true, [11286]=true, -- Gouge
    [3355]=true, [14308]=true, [14309]=true,             -- Freezing Trap
    [19503]=true,                                        -- Scatter Shot
    [19386]=true, [24132]=true, [24133]=true,            -- Wyvern Sting
    [2637]=true, [18657]=true, [18658]=true,             -- Hibernate
    [9484]=true, [9485]=true, [10955]=true,              -- Shackle Undead
    [6358]=true,                                         -- Seduction
    [20066]=true,                                        -- Repentance
}

-- All warning regions belong to the aura button. Blizzard shows and clears
-- them together, even when the aura and its visibility are secret.
local function warning(button,x,w,h)
    button:SetSize(w,h)
    button:EnableMouse(false)

    local function fill(left,top,width,height,r,g,b)
        local t = button:CreateTexture(nil,"BACKGROUND")
        t:SetPoint("TOPLEFT",left,-top)
        t:SetSize(width,height)
        t:SetColorTexture(r,g,b,1)
    end
    fill(0,0,w,h,.32,.045,.02)
    fill(-x,-1,x+w,2,1,.62,.09)
    fill(-x,h-1,x+w,2,1,.62,.09)
    fill(-x,1,2,h-2,1,.62,.09)
    fill(w-2,1,2,h-2,1,.62,.09)

    local icon = button:CreateTexture(nil,"ARTWORK")
    icon:SetSize(h-4,h-4)
    icon:SetPoint("LEFT",3,0)
    icon:SetTexCoord(.07,.93,.07,.93)
    local label = button:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
    label:SetPoint("LEFT",h+3,0)
    label:SetTextColor(1,.83,.33)
    label:SetText("NO DOT")
    local time = button:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    time:SetPoint("RIGHT",-4,0)
    time:SetSize(40,h)
    time:SetWordWrap(false)
    return icon,time
end

function SG.addCC(row,x,pitch,h)
    local c = row.container
    local ready = false
    c:AddAuraSlot("BreakableCC","HARMFUL",{
        candidateFilters = {includeSpellIDs=breakable},
        sortMethod = AuraContainerSortMethod.ExpirationOnly,
        sortDirection = AuraContainerSortDirection.Reverse,
        initializeFrame = function(button)
            button:SetPoint("TOPLEFT",c,"TOPLEFT",0,0)
            button:SetFrameLevel(c:GetFrameLevel()+2)
            local icon,time = warning(button,x,3*pitch-2,h)
            button:SetIcon(icon)
            button:SetDurationText(time,{})
            ready = true
        end,
    })
    assert(ready,"CC warning setup failed")
end

function SG.previewCC(row,sample,x,pitch,h)
    if not sample then
        if row.ccPreview then row.ccPreview:Hide() end
        return
    end
    if not row.ccPreview then
        local f = CreateFrame("Frame",nil,row.frame)
        f:SetPoint("TOPLEFT",x,-1)
        f.icon,f.time = warning(f,x,3*pitch-2,h)
        row.ccPreview = f
    end
    local f = row.ccPreview
    f.icon:SetTexture(C_Spell.GetSpellTexture(sample.id) or 134400)
    f.time:SetText(sample.seconds.."s")
    f:Show()
end

function SG.makeTimers(row,x,pitch,h)
    local c = CreateFrame("AuraContainer",nil,row.frame,"CustomAuraContainerTemplate")
    row.container = c
    c:SetSize(3*pitch,h)
    c:SetPoint("TOPLEFT",row.frame,"TOPLEFT",x,-1)
    c:EnableMouse(false)
    c:SetUnit("none")
    for i,spell in ipairs(SG.spells) do
        addTimer(c,spell,(i-1)*pitch,pitch-2,h)
    end
    c:Hide()
    row.bound = "none"
end

function SG.bindTimers(row,unit,refresh)
    local c = row.container
    if not c then return end
    -- SetUnit queues an aura rebuild. Hide the whole container before
    -- detaching it so a removed enemy cannot leave a timer behind.
    if unit == "none" then
        c:Hide()
        if row.bound ~= "none" then
            c:SetUnit("none")
            row.bound = "none"
        end
    elseif unit ~= row.bound then
        c:Hide()
        c:SetUnit(unit)
        row.bound = unit
        c:Show()
        c:UpdateAllAuras()
    elseif refresh then
        c:UpdateAllAuras()
    end
end
