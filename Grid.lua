local _, SG = ...
local db, panel, listTitle, header
local rows, keys, icons = {}, {}, {}
local timerError,ccError
local fighting, preview = false,false
local width, pitch, cell = 336, 30, 43
local spellStart = width - cell*3 - 4
local colors = {
    text={.95,.94,1}, muted={.65,.66,.77}, accent={.78,.65,1}, hover={.42,.94,1},
    target={1,.84,.42}, missing={1,.41,.45},
}
local function chat(msg) print("|cffc8abffShadowGrid|r  "..msg) end
local function rect(owner,x,y,w,h,r,g,b,a)
    local t = owner:CreateTexture(nil,"BACKGROUND")
    t:SetPoint("TOPLEFT",x,-y)
    t:SetSize(w,h)
    t:SetColorTexture(r,g,b,a or 1)
    return t
end
local function label(owner,x,y,w,h,text,color,align,font)
    local f = owner:CreateFontString(nil,"OVERLAY",font or "GameFontNormalSmall")
    f:SetPoint("TOPLEFT",x,-y)
    f:SetSize(w,h)
    f:SetJustifyH(align or "CENTER")
    f:SetWordWrap(false)
    f:SetTextColor(unpack(colors[color or "text"]))
    f:SetText(text)
    return f
end

-- Remapping only a hostile mouse button avoids falling back to our
-- selected target when a friendly unit is under the pointer.
local function action(b,click,index)
    local key = index == 4 and "focus" or SG.spells[index].key
    b:SetAttribute(click,key)
    b:SetAttribute("*type-"..key,index == 4 and "focus" or "spell")
    if index ~= 4 then b:SetAttribute("*spell-"..key,SG.spells[index].name) end
end
local function secure(name,parent,unit)
    local b = CreateFrame("Button",name,parent,"SecureActionButtonTemplate")
    b:RegisterForClicks("AnyDown","AnyUp")
    b:SetAttribute("unit",unit)
    b:SetAttribute("useOnKeyDown",true)
    return b
end
local function configure()
    SG.loadSpells()
    for i=1,4 do action(keys[i],"*harmbutton1",i) end
    for i,spell in ipairs(SG.spells) do
        icons[i]:SetTexture(C_Spell.GetSpellTexture(spell.ids[1]) or 134400)
    end
end

local function spellHeader(i,spell)
    local f = CreateFrame("Frame",nil,header)
    f:SetPoint("TOPLEFT",spellStart+(i-1)*cell+9,-5)
    f:SetSize(23,23)
    f:EnableMouse(true)
    rect(f,0,0,23,23,.42,.34,.57)
    local icon = f:CreateTexture(nil,"ARTWORK")
    icon:SetSize(21,21)
    icon:SetPoint("CENTER")
    icon:SetTexCoord(.07,.93,.07,.93)
    icons[i] = icon
    SG.watchCooldown(f,spell)
    f:SetScript("OnEnter",function(self)
        GameTooltip:SetOwner(self,"ANCHOR_TOP")
        GameTooltip:AddLine(spell.name)
        GameTooltip:Show()
    end)
    f:SetScript("OnLeave",function() GameTooltip:Hide() end)
end

local function failure(row,err)
    if not timerError then
        timerError = tostring(err)
        chat("Native countdown setup failed. Use /shgrid debug for details.")
    end
    if row.container then row.container:Hide() end
    row.failed = true
end

local function makeRow(parent,y)
    local row = {cells={}}
    local f = CreateFrame("Frame",nil,parent)
    f:EnableMouse(false)
    row.frame = f
    f:SetPoint("TOPLEFT",parent,"TOPLEFT",0,-y)
    f:SetSize(width,pitch)
    rect(f,0,0,width,pitch,.033,.031,.071,.96)
    row.stripe = rect(f,1,1,3,pitch-3,.29,.26,.4)
    row.badge = label(f,4,0,16,pitch-2,"","target",nil,"GameFontNormal")
    local bar = CreateFrame("StatusBar",nil,f)
    bar:SetPoint("TOPLEFT",20,-1)
    bar:SetSize(spellStart-23,pitch-4)
    bar:SetStatusBarTexture("Interface\\Buttons\\WHITE8X8")
    bar:SetMinMaxValues(0,100)
    bar:SetStatusBarColor(.24,.18,.39)
    rect(bar,0,0,spellStart-23,pitch-4,.10,.09,.16)
    row.bar = bar
    row.mark = bar:CreateTexture(nil,"OVERLAY")
    row.mark:SetPoint("LEFT",bar,"LEFT",3,0)
    row.mark:SetSize(18,18)
    row.mark:Hide()
    row.name = label(bar,6,0,spellStart-74,pitch-4,"","text","LEFT","GameFontHighlight")
    row.health = label(bar,spellStart-68,0,40,pitch-4,"","text","RIGHT")
    for i=1,3 do
        local x = spellStart+(i-1)*cell
        row.cells[i] = {
            bg=rect(f,x,1,cell-2,pitch-4,.11,.12,.17),
            text=label(f,x,1,cell-2,pitch-4,"","text",nil,"GameFontHighlight")
        }

    end
    local ok,err = pcall(SG.makeTimers,row,spellStart,cell,pitch-4)
    if not ok then
        failure(row,err)
    else
        -- A problem with the warning must not disable the priest timers.
        local added,reason = pcall(SG.addCC,row,spellStart,cell,pitch-4)
        if not added and not ccError then
            ccError = tostring(reason)
            chat("CC warning setup failed. Use /shgrid debug for details.")
        end
    end
    return row
end

local function raidMark(unit)
    local ok,index = pcall(GetRaidTargetIndex,unit)
    if not ok or (issecretvalue and issecretvalue(index)) then return end
    if type(index) == "number" and index >= 1 and index <= 8 then return index end
end

local function paintMark(row,data)
    local index = data.mark
    if data.unit then
        index = raidMark(data.unit)
        if not index and data.current and data.unit ~= "target" then
            index = raidMark("target")
        end
    end
    if row.markIndex == index then return end
    row.markIndex = index
    if index then
        row.mark:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_"..index)
        row.mark:Show()
    else
        row.mark:Hide()
    end
    local offset = index and 18 or 0
    row.name:SetPoint("TOPLEFT",6+offset,0)
    row.name:SetWidth(spellStart-74-offset)
end

local function paint(row,data,refresh)
    if data and (data.dead or not (data.unit or data.sample)) then data = nil end
    if not row.failed then
        local ok,err = pcall(SG.bindTimers,row,data and data.unit or "none",refresh)
        if not ok then failure(row,err) end
    end
    SG.previewCC(row,data and data.cc,spellStart,cell,pitch-4)
    if not data then row.frame:Hide(); return end
    row.frame:Show()
    local selected = data.current
    local tone = selected and "target" or data.hover and "hover" or "muted"
    row.stripe:SetColorTexture(unpack(colors[tone]))
    row.badge:SetText(selected and ">" or "")
    paintMark(row,data)
    row.name:SetText(data.sample or UnitName(data.unit))
    row.name:SetTextColor(unpack(selected and colors.target or colors.text))
    local hp = data.hp or UnitHealthPercent(data.unit,false,CurveConstants.ScaleTo100)
    row.bar:SetValue(hp)
    if selected then row.bar:SetStatusBarColor(.38,.26,.12)
    elseif data.hover then row.bar:SetStatusBarColor(.08,.33,.39)
    else row.bar:SetStatusBarColor(.24,.18,.39) end
    row.health:SetFormattedText("%.0f%%",hp)
    for i,c in ipairs(row.cells) do
        local sample = data.sample and data.effects[i]
        if sample then
            c.bg:SetColorTexture(.055,.135,.145)
            c.text:SetTextColor(unpack(sample < SG.warningSeconds and SG.warningColor or SG.activeColor))
            c.text:SetText(sample.."s")
        else
            -- Native aura buttons cover this background only while active.
            c.bg:SetColorTexture(.215,.069,.102)
            c.text:SetTextColor(unpack(colors.missing))
            c.text:SetText(row.failed and "!" or "-")
        end
    end
end

local samples = {
    {sample="Scarlet Mage",hp=100,current=true,mark=8,effects={},cc={id=118,seconds=24}},
    {sample="Scarlet Guard",hp=54,mark=7,effects={12,2,nil}},
    {sample="Scarlet Guard",hp=100,effects={},cc={id=6770,seconds=8}},
}
local function update(refresh)
    local data,total
    if preview then data,total = samples,#samples
    else data,total = SG.collect(fighting,db.order) end
    for i,row in ipairs(rows) do
        local s = data[i]
        paint(row,s,refresh)
    end
    local count = ""
    if preview then count = "TEST"
    elseif total > 0 then
        if db.order == "tab" then count = #data.."/"..total
        elseif total > #rows then count = #rows.." +"..(total-#rows)
        else count = tostring(total) end
    end
    listTitle:SetText(count)
end

local function position()
    -- Saved offsets are UIParent units, including positions from 1.1.
    panel:ClearAllPoints()
    panel:SetScale(db.scale)
    panel:SetPoint("TOPLEFT",UIParent,"TOPLEFT",(db.x or 30)/db.scale,(db.y or -210)/db.scale)
end
local function create()
    panel = CreateFrame("Frame","ShadowGridPanel",UIParent)
    panel:SetSize(width,33)
    panel:SetMovable(true)
    panel:SetClampedToScreen(true)
    panel:SetFrameStrata("MEDIUM")
    position()
    header = CreateFrame("Frame",nil,panel)
    header:SetPoint("TOPLEFT")
    header:SetSize(width,33)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart",function()
        if not InCombatLockdown() then panel:StartMoving() end
    end)
    header:SetScript("OnDragStop",function()
        if not InCombatLockdown() then
            panel:StopMovingOrSizing()
            db.x = panel:GetLeft()*db.scale
            db.y = panel:GetTop()*db.scale-UIParent:GetTop()
            position()
        end
    end)
    rect(header,0,0,width,33,.062,.047,.107,.98)
    rect(header,0,0,width,2,.61,.41,.92)
    label(header,9,2,100,29,"ShadowGrid","text","LEFT","GameFontNormal")
    listTitle = label(header,102,2,53,29,"","accent","LEFT")
    label(header,spellStart-48,2,40,29,"HP","muted","RIGHT")
    for i,spell in ipairs(SG.spells) do spellHeader(i,spell) end

    -- Preserve existing optional mouseover bindings, independent of the grid.
    for i=1,4 do
        local key = i == 4 and "Focus" or SG.spells[i].key
        local b = secure("ShadowGrid"..key,UIParent,"mouseover")
        b:SetSize(1,1)
        b:SetPoint("BOTTOMLEFT",UIParent,"BOTTOMLEFT",-10,-10)
        b:EnableMouse(false)
        keys[i] = b
    end

    local pick = secure("ShadowGridSelect",UIParent,"mouseover")
    pick:SetSize(1,1)
    pick:SetPoint("BOTTOMLEFT",UIParent,"BOTTOMLEFT",-10,-10)
    pick:EnableMouse(false)
    pick:SetAttribute("*harmbutton1","enemy")
    pick:SetAttribute("*type-enemy","target")
    configure()
    for i=1,db.limit do
        rows[i] = makeRow(panel,33+(i-1)*pitch)
    end
end

local driver = CreateFrame("Frame")
local elapsed,pending,refresh = 0,false,false
local function start()
    if InCombatLockdown() then pending = true; return end
    pending = false
    if not panel then create() else configure() end
    SG.refreshCooldowns(true)
    update(true)
end
driver:RegisterEvent("PLAYER_LOGIN")
driver:SetScript("OnEvent",function(self,event,unit)
    if event == "PLAYER_LOGIN" then
        local _,class = UnitClass("player")
        if class ~= "PRIEST" then return end
        ShadowGridDB = ShadowGridDB or {}
        db = ShadowGridDB
        db.tags,db.party = nil,nil
        db.order = db.order == "tab" and "tab" or "all"
        db.scale = math.max(.5,math.min(2,tonumber(db.scale) or 1))
        db.limit = math.floor(math.max(1,math.min(40,tonumber(db.limit) or 16)))
        for _,name in ipairs({"PLAYER_REGEN_ENABLED","PLAYER_REGEN_DISABLED","PLAYER_TARGET_CHANGED",
              "PLAYER_ENTERING_WORLD","SPELLS_CHANGED","SPELL_UPDATE_COOLDOWN",
              "NAME_PLATE_UNIT_ADDED","NAME_PLATE_UNIT_REMOVED","UPDATE_MOUSEOVER_UNIT"}) do
            self:RegisterEvent(name)
        end
        fighting = UnitAffectingCombat("player")
        start()
        self:SetScript("OnUpdate",function(_,dt)
            elapsed = elapsed + dt
            if panel and elapsed >= (fighting and .12 or .3) then
                elapsed = 0
                SG.updateBorders()
                update(refresh)
                refresh = false
            end
        end)
        if not db.v12 then
            chat("Drag the title to move. Use /shgrid scale 0.8 to resize or /shgrid test to preview.")
            db.v12 = true
        end
    elseif event == "PLAYER_REGEN_ENABLED" or event == "PLAYER_REGEN_DISABLED" then
        fighting = event == "PLAYER_REGEN_DISABLED"
        preview = false
        SG.reset()
        if pending and not fighting then start() elseif panel then update(true) end
    elseif event == "SPELL_UPDATE_COOLDOWN" then
        if panel then SG.refreshCooldowns(false) end
    elseif event == "SPELLS_CHANGED" then
        start()
    elseif panel then
        if event == "PLAYER_TARGET_CHANGED" and fighting and db.order == "tab" then
            -- Do not lose intermediate selections between two paint ticks.
            SG.collect(true,"tab")
        end
        if event == "NAME_PLATE_UNIT_REMOVED" then
            SG.removed(unit)
            -- Unbind before this nameplate token can be recycled.
            for _,row in ipairs(rows) do
                if row.bound == unit and not row.failed then
                    row.frame:Hide()
                    local ok,err = pcall(SG.bindTimers,row,"none")
                    if not ok then failure(row,err) end
                end
            end
        end
        if event == "PLAYER_ENTERING_WORLD" then
            SG.refreshCooldowns(true)
            SG.reset()
            fighting = UnitAffectingCombat("player")
        end
        if event ~= "UPDATE_MOUSEOVER_UNIT" then refresh = true end
        elapsed = 1
    end
end)

SLASH_SHADOWGRID1 = "/shadowgrid"
SLASH_SHADOWGRID2 = "/shgrid"
SlashCmdList.SHADOWGRID = function(msg)
    if not panel then chat("Requires a priest and an out-of-combat login.") return end
    local cmd,arg = msg:lower():match("^%s*(%S*)%s*(%S*)")
    if cmd == "" or cmd == "help" then

        chat("Drag the title to move. Use /shgrid scale 0.8 to resize (0.5 to 2).")
        chat("/shgrid order all shows every tracked enemy. /shgrid order tab lists enemies as you first select them.")
        chat("Commands include /shgrid test, debug, reset and rows 1-40. Row changes apply after /reload.")
        return
    elseif cmd == "debug" then
        chat("v1.4.1   Native timers   "..(timerError or "configured").."   Rows   "..#rows)
        chat("CC warnings   "..(ccError or timerError or "configured"))
        chat("Order "..db.order.."   Header cooldowns   "..(SG.cooldownError or "configured"))
        chat("Scale "..db.scale.."   "..(SG.colorFallback and "Single-color fallback" or "Orange below 4 seconds"))
        for i,row in ipairs(rows) do
            if row.bound and row.bound ~= "none" then chat(i.."  "..row.bound) end
        end
        return
    end
    if InCombatLockdown() then chat("Change settings out of combat.") return end
    if cmd == "test" then
        preview = not preview
    elseif cmd == "order" then
        if arg ~= "all" and arg ~= "tab" then
            chat("Current order "..db.order..". Choose /shgrid order all or /shgrid order tab.")
            return
        end
        db.order = arg
        SG.reset()
        chat(arg == "tab" and "First selection order. The count shows selected / tracked." or "All enemies in discovery order.")
    elseif cmd == "scale" then
        local n = tonumber(arg)
        if not n or n < .5 or n > 2 then
            chat("Current scale "..db.scale..". Choose 0.5 to 2, e.g. /shgrid scale 0.8")
            return
        end
        db.scale = n
        position()
        chat("Scale set to "..db.scale)
    elseif cmd == "reset" then
        db.x,db.y,db.scale = nil,nil,1
        position()
    elseif cmd == "rows" and tonumber(arg) and tonumber(arg)>=1 and tonumber(arg)<=40 then
        db.limit = math.floor(tonumber(arg))
        chat("Enemy row limit set to "..db.limit..". Type /reload to apply.")
    else
        chat("Type /shadowgrid for commands.")
    end
    update()
end
