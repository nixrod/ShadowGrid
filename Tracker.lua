local _, SG = ...
local secret = issecretvalue or function() return false end
local function readable(value)
    if not secret(value) then return value end
end

SG.spells = {
    { key="Pain", short="SW:P", en="Shadow Word: Pain", ids={589,594,970,992,2767,10892,10893,10894} },
    { key="Plague", short="DP", en="Devouring Plague", ids={2944,19276,19277,19278,19279,19280} },
    { key="Embrace", short="VE", en="Vampiric Embrace", ids={15286} },
}

BINDING_HEADER_SHADOWGRID = "ShadowGrid"
_G["BINDING_NAME_CLICK ShadowGridSelect:LeftButton"] = "Mouseover - Select enemy"
_G["BINDING_NAME_CLICK ShadowGridFocus:LeftButton"] = "Mouseover - Set focus"
for _, s in ipairs(SG.spells) do
    _G["BINDING_NAME_CLICK ShadowGrid"..s.key..":LeftButton"] = "Mouseover - "..s.en
end

function SG.loadSpells()
    for _, s in ipairs(SG.spells) do
        s.name = C_Spell.GetSpellName(s.ids[1]) or s.en
    end
end

function SG.enemy(u)
    return UnitExists(u) and UnitCanAttack("player",u) and not UnitIsDeadOrGhost(u)
end

-- Keep the order of first appearance. Nameplate token numbers are
-- temporary handles. Prefer GUIDs and fall back to the uninterrupted
-- lifetime of each nameplate when GUIDs are restricted.
local slots, byGuid, byPlate, visits = {}, {}, {}, {}
local function guidOf(u)
    local ok, value = pcall(UnitGUID,u)
    if ok then return readable(value) end
end
local function plateOf(u)
    local ok,p = pcall(C_NamePlate.GetNamePlateForUnit,u)
    if ok and p and not p:IsForbidden() then return p end
end
local function sameTarget(u)
    local ok,value = pcall(UnitIsUnit,u,"target")
    return ok and readable(value)
end

function SG.reset()
    wipe(slots)
    wipe(visits)
    wipe(byGuid)
    wipe(byPlate)
end

function SG.removed(u)
    local s = byPlate[u]
    if s and UnitExists(u) and UnitIsDeadOrGhost(u) then s.dead = true end
    byPlate[u] = nil
end

local function allocate(guid)
    local n = #slots + 1
    local s = {}
    slots[n] = s
    if guid then byGuid[guid] = s; s.guid = guid end
    return s
end

-- Only compact after scanning all tokens. A surviving enemy can move to
-- another nameplate in this same update. New records have already been
-- appended to the tail and can never jump ahead of a surviving enemy.
local function compact(list)
    local write = 1
    for read=1,#list do
        local s = list[read]
        if s.unit and not s.dead then
            list[write] = s
            write = write + 1
        elseif s.guid and byGuid[s.guid] == s then
            byGuid[s.guid] = nil
        end
    end
    for i=#list,write,-1 do list[i] = nil end
end

local function involved(u)
    if not UnitAffectingCombat(u) then return false end
    if readable(UnitThreatSituation("player",u)) ~= nil then return true end
    local v = u.."target"
    if UnitExists(v) and (readable(UnitIsUnit(v,"player")) or
        readable(UnitPlayerOrPetInParty(v)) or readable(UnitPlayerOrPetInRaid(v))) then
        return true
    end
    -- Threat and victim identity can both be restricted in Forever.
    return not UnitIsTapDenied(u)
end

function SG.collect(fighting,order)
    if not fighting then SG.reset() end
    local opening = #slots == 0
    for _,s in ipairs(slots) do
        s.unit,s.current,s.hover = nil,nil,nil
    end
    local target = SG.enemy("target")
    local targetGuid = target and guidOf("target")
    local targetPlate = target and plateOf("target")
    local mouse = plateOf("mouseover")
    local found = false
    if fighting then
        for n=1,40 do
            local u = "nameplate"..n
            local previous = byPlate[u]
            if UnitExists(u) then
                local id = guidOf(u)
                if previous and previous.guid and id and previous.guid ~= id then
                    byPlate[u],previous = nil,nil
                end
                local s = (id and byGuid[id]) or previous
                if UnitIsDeadOrGhost(u) then
                    if s then s.dead = true end
                elseif UnitCanAttack("player",u) then
                    local p = plateOf(u)
                    local selected = target and ((id and id == targetGuid) or
                        (p and p == targetPlate) or sameTarget(u))
                    if selected or s or involved(u) then
                        id = id or (selected and targetGuid) or nil
                        s = (id and byGuid[id]) or s or allocate(id)
                        if id and not s.guid then s.guid = id; byGuid[id] = s end
                        byPlate[u] = s
                        s.unit,s.dead = u,false
                        s.current,s.hover = selected,p and p == mouse
                        if selected then found = true end
                    end
                end
            else
                byPlate[u] = nil
            end
        end
    end
    -- A target beyond plate range is trackable if it has a stable identity.
    if target and not found and (not fighting or targetGuid) then
        local s = (targetGuid and byGuid[targetGuid]) or allocate(targetGuid)
        s.unit,s.current,s.dead = "target",true,false
        s.hover = targetPlate and mouse == targetPlate
    end
    compact(slots)
    for token,s in pairs(byPlate) do
        if s.unit ~= token or s.dead then byPlate[token] = nil end
    end

    -- The game reveals the current target, never the future Tab cycle.
    -- In tab mode, publish a row only after the first actual selection.
    if order == "tab" then
        compact(visits)
        for _,s in ipairs(slots) do
            if s.current and not s.visited then
                visits[#visits+1] = s
                s.visited = true
            end
        end
        return visits,#slots
    end
    -- Prioritize the opening target only before the first list is drawn.
    if opening then
        for i,s in ipairs(slots) do
            if s.current then
                for j=i,2,-1 do slots[j] = slots[j-1] end
                slots[1] = s
                break
            end
        end
    end
    return slots,#slots
end
