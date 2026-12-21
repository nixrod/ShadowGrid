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

-- Only configure the three slots. Blizzard owns aura matching, visibility,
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
