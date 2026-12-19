local defaults = {
    width = 16, height = 28, leftGap = 5, rightGap = 5, questGap = 36,
    red = 1, green = 1, blue = 1, alpha = 1,
}
local config = {}
for k,v in pairs(defaults) do config[k] = v end
local addon = CreateFrame("Frame")
local brackets = CreateFrame("Frame", nil, UIParent)
brackets:SetFrameStrata("TOOLTIP")
brackets:EnableMouse(false)
brackets:Hide()
local function arrow(mirror)
    local t = brackets:CreateTexture(nil, "OVERLAY")
    t:SetTexture("Interface\\AddOns\\TargetBracketsForever\\Arrow.tga")
    t:SetSize(config.width, config.height)
    t:SetVertexColor(config.red, config.green, config.blue, config.alpha)
    if mirror then t:SetTexCoord(1, 0, 0, 1) end
    return t
end
local left, right = arrow(false), arrow(true)
-- v2 of BlizzThreatPlates parks the Blizzard UnitFrame and renders its
-- health bar in a separate anonymous root. Never measure restricted frames.
local function public(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end
local function read(object, method, ...)
    if not object or type(object[method]) ~= "function" then return nil end
    local ok, value = pcall(object[method], object, ...)
    if ok then return public(value) end
end
local function visible(icon)
    if not icon or read(icon, "IsVisible") ~= true then return false end
    local alpha = read(icon, "GetAlpha")
    return alpha == nil or alpha > 0
end
local function hasBTP()
    if type(ForeverNameplates) == "table" then return true end
    if C_AddOns and C_AddOns.IsAddOnLoaded then
        return C_AddOns.IsAddOnLoaded("BlizzThreatPlates-Forever") == true
    end
    return false
end
local function isType(region, kind)
    return read(region, "IsObjectType", kind) == true
end
local function looksLikeHealth(bar)
    if not isType(bar, "StatusBar") or not visible(bar) or bar.spell or bar.castShown then
        return false
    end
    -- Coherent health bars carry name and percentage FontStrings. Spell bars
    -- also have a spell field; absorb bars are nested inside the health bar.
    local count = 0
    for _, region in ipairs({bar:GetRegions()}) do
        if isType(region, "FontString") then count = count + 1 end
    end
    return count >= 2
end
local function coherentHealth(plate)
    local ok, bar, root = pcall(function()
        local found, owner
        for _, candidate in ipairs({plate:GetChildren()}) do
            if candidate ~= brackets and visible(candidate) then
                for _, child in ipairs({candidate:GetChildren()}) do
                    if looksLikeHealth(child) then
                        -- Do not guess if an unknown renderer has two candidates.
                        if found then return nil end
                        found, owner = child, candidate
                    end
                end
            end
        end
        return found, owner
    end)
    if ok then return bar, root end
end
local function healthBar(plate)
    local unit = plate.UnitFrame or plate.unitFrame
    local stock = unit and (unit.healthBar or unit.HealthBar) or plate.healthBar or plate.HealthBar
    -- Retain the established native/legacy path where Blizzard's bar is
    -- visible, including legacy ThreatPlates' overlays on that bar.
    if stock and read(stock, "IsVisible") == true then return stock, nil, "native" end
    if hasBTP() then
        local bar, root = coherentHealth(plate)
        if bar then return bar, root, "BTP 2.x Coherent" end
    end
    if not stock then return plate, nil, "plate fallback" end
    return nil, nil, "no visible health bar"
end

local function questIcon(icon)
    if not visible(icon) then return false end
    return read(icon, "GetTexture") == 1121272 or read(icon, "GetAtlas") == "QuestNormal"
end
local function findQuest(parent, plate, bar)
    if not parent then return nil end
    local ok, result = pcall(function()
        for _, child in ipairs({parent:GetChildren()}) do
            if visible(child) then
                -- BTP 2.x attaches its quest labels to the new root.
                if child.btpQuestPlate == plate and child.btpAnchor == bar
                    and visible(child.icon) then return child end
                if questIcon(child.icon) then return child end
                -- The dungeon quest renderer places its icon directly on a
                -- child frame; the cached anchor identifies this as its lane.
                if child.btpAnchor == bar and type(public(child.btpX)) == "number" then
                    for _, region in ipairs({child:GetRegions()}) do
                        if questIcon(region) then return child end
                    end
                end
            end
        end
    end)
    if ok then return result end
end
local function questIconVisible(plate, bar, root)
    local child = findQuest(root, plate, bar) or findQuest(plate, plate, bar)
    return child ~= nil, child
end

local function number(v, fallback)
    v = public(v)
    if type(v) == "number" and v == v and math.abs(v) < math.huge then return v end
    return fallback
end
local function coherentElite(root)
    -- The custom renderer owns this texture even when native dragon is parked.
    local ok, found = pcall(function()
        for _, region in ipairs({root:GetRegions()}) do
            if visible(region) and isType(region, "Texture") then
                local atlas = read(region, "GetAtlas")
                local texture = read(region, "GetTexture")
                if atlas == "nameplates-icon-elite-gold" or
                    texture == "Interface\\TargetingFrame\\UI-TargetingFrame-Elite" then
                    return true
                end
            end
        end
        return false
    end)
    return ok and found == true
end
local function coherentGaps(plate, bar, root)
    local l, r = config.leftGap, config.rightGap
    local quest, frame = questIconVisible(plate, bar, root)
    local db = type(ForeverNameplatesSettings) == "table" and ForeverNameplatesSettings or {}
    local extraL, extraR = 0, 0
    if coherentElite(root) then
        local e = type(db.eliteMobMarkerOptions) == "table" and db.eliteMobMarkerOptions or {}
        local size = math.max(8, math.min(40, number(e.size, 16)))
        local x = number(e.x, 1)
        local side = e.anchor or "LEFT"
        if side == "LEFT" then extraL = math.max(0, size + 3 - x)
        elseif side == "RIGHT" then extraR = math.max(0, size + 3 + x) end
    end
    l, r = l + math.max(0, extraL - 5), r + math.max(0, extraR - 5)
    if quest then
        -- The quest layout publishes x (icon right edge from bar left) and
        -- size. Use that cached layout, not GetLeft/GetRight on a live plate.
        local size = number(frame.btpSize, number(db.questIconSize, 24))
        local x = number(frame.btpX, nil)
        if db.questBasis == "right" then
            r = math.max(r, config.questGap + extraR)
        else
            l = math.max(l, config.questGap + extraL)
            if extraL > 0 and x then
                l = math.max(l, math.max(0, size - x) + config.leftGap)
            end
        end
    end
    return l, r
end
local function iconGaps(plate, bar, root)
    if root then return coherentGaps(plate, bar, root) end
    local l, r = config.leftGap, config.rightGap
    local quest, questFrame = questIconVisible(plate, bar)
    if quest then l = math.max(l, config.questGap) end
    local u = plate.UnitFrame or plate.unitFrame
    if u then
        local c = u.ClassificationFrame
        if c and visible(c.classificationIndicator) then l = l + 13 end
        local level = u.PlayerLevelDiffFrame
        if visible(level) then r = r + 30 end
    end
    local ok, extraL, extraR = pcall(function()
        local b = plate.btpEliteMarkerBounds
        if not b then return 0, 0 end
        return math.max(0, b.leftInset or 0), math.max(0, b.rightInset or 0)
    end)
    if ok then
        l, r = l + math.max(0, extraL - 5), r + math.max(0, extraR - 5)
        if quest and extraL > 0 then
            l = math.max(l, math.max(config.leftGap, config.questGap) + extraL)
            local layoutOK, clearance = pcall(function()
                local x, size = questFrame.btpX, questFrame.btpSize
                if type(x) == "number" and type(size) == "number" then
                    return math.max(0, size - x) + config.leftGap
                end
                return 0
            end)
            if layoutOK then l = math.max(l, clearance) end
        end
    end
    return l, r
end
local lastSpacingError
local function gapSafe(plate, bar, root)
    local ok, l, r = pcall(iconGaps, plate, bar, root)
    if ok then lastSpacingError = nil; return l, r end
    -- An optional indicator check must never prevent the target arrows
    -- themselves from appearing.
    lastSpacingError = public(l)
    return config.leftGap, config.rightGap
end
local function refresh()
    brackets:Hide()
    if not UnitExists("target") or not UnitCanAttack("player", "target") then return end
    if not C_NamePlate or not C_NamePlate.GetNamePlateForUnit then return end
    local plate = C_NamePlate.GetNamePlateForUnit("target")
    if not plate or not plate:IsVisible() then return end
    local bar, root = healthBar(plate)
    if not bar or read(bar, "IsVisible") ~= true then return end
    brackets:SetParent(plate)
    -- Keep the overlay outside the custom renderer's collapsed/flattened root.
    -- Match only its public local scale so the cached spacing is in bar units.
    brackets:SetScale(root and number(read(root, "GetScale"), 1) or 1)
    brackets:ClearAllPoints()
    brackets:SetAllPoints(bar)
    brackets:SetFrameStrata("TOOLTIP")
    left:ClearAllPoints()
    right:ClearAllPoints()
    local lg,rg = gapSafe(plate,bar,root)
    left:SetPoint("RIGHT", brackets, "LEFT", -lg, 0)
    right:SetPoint("LEFT", brackets, "RIGHT", rg, 0)
    brackets:Show()
end
local function update()
    refresh()
    -- Allow nameplate addons to finish their event-driven layout first.
    if C_Timer and C_Timer.After then C_Timer.After(0, refresh); C_Timer.After(0.15, refresh) end
end
addon:RegisterEvent("PLAYER_TARGET_CHANGED")
addon:RegisterEvent("PLAYER_ENTERING_WORLD")
addon:RegisterEvent("PLAYER_REGEN_ENABLED")
addon:RegisterEvent("NAME_PLATE_UNIT_ADDED")
addon:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
addon:RegisterEvent("ADDON_LOADED")
addon:RegisterEvent("QUEST_LOG_UPDATE")
addon:RegisterEvent("UNIT_CLASSIFICATION_CHANGED")
addon:RegisterEvent("CVAR_UPDATE")
addon:RegisterEvent("UNIT_QUEST_LOG_CHANGED")
addon:SetScript("OnEvent", function(self, event, name)
    if event == "ADDON_LOADED" then
        if name ~= "TargetBracketsForever" then return end
        if type(TargetBracketsForeverDB) ~= "table" then TargetBracketsForeverDB = {} end
        -- Migrate the old always-wide left spacing to quest-only spacing.
        if TargetBracketsForeverDB.questGap == nil then
            TargetBracketsForeverDB.questGap = TargetBracketsForeverDB.leftGap or defaults.questGap
            TargetBracketsForeverDB.leftGap = TargetBracketsForeverDB.rightGap or defaults.leftGap
        end
        for k,v in pairs(defaults) do
            if type(TargetBracketsForeverDB[k]) ~= "number" then TargetBracketsForeverDB[k] = v end
        end
        config = TargetBracketsForeverDB
        self:UnregisterEvent("ADDON_LOADED")
        left:SetSize(config.width, config.height)
        right:SetSize(config.width, config.height)
        left:SetVertexColor(config.red, config.green, config.blue, config.alpha)
        right:SetVertexColor(config.red, config.green, config.blue, config.alpha)
    end
    update()
end)
SLASH_TARGETBRACKETSFOREVER1 = "/tbf"
local function debugInfo()
    local plate = C_NamePlate and C_NamePlate.GetNamePlateForUnit("target")
    local bar, root, renderer
    if plate then bar, root, renderer = healthBar(plate) end
    print("TBF: renderer=" .. tostring(renderer or "no target plate"))
    print("TBF: quest icon visible=" .. tostring(plate and questIconVisible(plate, bar, root) or false))
    if root then print("TBF: Coherent elite icon visible=" .. tostring(coherentElite(root))) end
    if plate and bar then local l,r=gapSafe(plate,bar,root); print("TBF: effective gaps="..l..", "..r) end
    if lastSpacingError then print("TBF: indicator fallback active: " .. tostring(lastSpacingError)) end
    print("TBF: interface " .. tostring(select(4, GetBuildInfo())))
    print("TBF: plate=" .. tostring(plate) .. ", anchor=" .. tostring(bar) .. ", visible=" .. tostring(brackets:IsVisible()))
end

local panel
local function apply()
    for _,t in ipairs({left,right}) do
        t:SetSize(config.width, config.height)
        t:SetVertexColor(config.red, config.green, config.blue, config.alpha)
    end
    refresh()
    if panel then panel.updatePreview() end
end
local function openConfig()
    if panel then panel:SetShown(not panel:IsShown()); return end
    panel = CreateFrame("Frame", "TargetBracketsForeverOptions", UIParent, "BackdropTemplate")
    panel:SetSize(400, 515)
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:EnableMouse(true)
    panel:SetMovable(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", panel.StartMoving)
    panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
    if panel.SetBackdrop then
        panel:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8", edgeFile="Interface\\Tooltips\\UI-Tooltip-Border", edgeSize=14})
        panel:SetBackdropColor(0.06,0.06,0.06,0.98)
    else
        local bg=panel:CreateTexture(nil,"BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0.06,0.06,0.06,0.98)
    end
    local title=panel:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    title:SetPoint("TOP",0,-15); title:SetText("Target Brackets Forever")
    local close=CreateFrame("Button",nil,panel,"UIPanelCloseButton"); close:SetPoint("TOPRIGHT",-2,-2)
    local bar=panel:CreateTexture(nil,"ARTWORK"); bar:SetSize(130,20); bar:SetPoint("TOP",0,-58); bar:SetColorTexture(.7,.08,.08,1)
    local quest=panel:CreateFontString(nil,"OVERLAY","GameFontNormalLarge"); quest:SetPoint("RIGHT",bar,"LEFT",-14,0); quest:SetText("!")
    local questPreview = true
    local toggle = CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
    toggle:SetSize(150,22); toggle:SetPoint("TOP",0,-85); toggle:SetText("Preview: Quest mob")
    toggle:SetScript("OnClick",function()
        questPreview = not questPreview
        toggle:SetText(questPreview and "Preview: Quest mob" or "Preview: Normal mob")
        panel.updatePreview()
    end)
    local preview={}
    for i=1,2 do
        local t=panel:CreateTexture(nil,"OVERLAY"); t:SetTexture("Interface\\AddOns\\TargetBracketsForever\\Arrow.tga")
        if i==2 then t:SetTexCoord(1,0,0,1) end
        preview[i]=t
    end
    panel.updatePreview=function()
        for _,t in ipairs(preview) do t:SetSize(config.width,config.height); t:SetVertexColor(config.red,config.green,config.blue,config.alpha); t:ClearAllPoints() end
        quest:SetShown(questPreview)
        preview[1]:SetPoint("RIGHT",bar,"LEFT",-(questPreview and config.questGap or config.leftGap),0)
        preview[2]:SetPoint("LEFT",bar,"RIGHT",config.rightGap,0)
    end
    local sliders={}
    local specs={{"width","Arrow width",8,36},{"height","Arrow height",10,48},{"leftGap","Normal left spacing",0,60},{"rightGap","Right spacing",0,60},{"questGap","Quest left spacing",0,80},{"alpha","Opacity",20,100}}
    for i,spec in ipairs(specs) do
        local key,label,lo,hi=unpack(spec)
        local slider=CreateFrame("Slider", "TBFOptionSlider"..i,panel,"OptionsSliderTemplate")
        slider:SetPoint("TOP",0,-135-(i-1)*48); slider:SetWidth(260)
        slider:SetMinMaxValues(lo,hi); slider:SetValueStep(1)
        if slider.SetObeyStepOnDrag then slider:SetObeyStepOnDrag(true) end
        local name=slider:GetName(); _G[name.."Low"]:SetText(lo); _G[name.."High"]:SetText(hi)
        local function display(v) _G[name.."Text"]:SetText(label..": "..v..(key=="alpha" and "%" or "")) end
        slider:SetValue(key=="alpha" and config[key]*100 or config[key]); display(math.floor(slider:GetValue()+.5))
        slider:SetScript("OnValueChanged",function(self,v) v=math.floor(v+.5); config[key]=key=="alpha" and v/100 or v; display(v); apply() end)
        sliders[key]=slider
    end
    local colours={{1,1,1},{1,.85,0},{1,.25,.25},{.25,1,.45},{.25,.8,1}}
    for i,c in ipairs(colours) do
        local b=CreateFrame("Button",nil,panel); b:SetSize(25,25); b:SetPoint("TOPLEFT",108+(i-1)*40,-420)
        local t=b:CreateTexture(nil,"ARTWORK"); t:SetAllPoints(); t:SetColorTexture(c[1],c[2],c[3],1)
        b:SetScript("OnClick",function() config.red,config.green,config.blue=c[1],c[2],c[3]; apply() end)
    end
    local reset=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate"); reset:SetSize(160,25); reset:SetPoint("BOTTOM",0,20); reset:SetText("Reset to defaults")
    reset:SetScript("OnClick",function()
        for k,v in pairs(defaults) do config[k]=v end
        for k,slider in pairs(sliders) do slider:SetValue(k=="alpha" and config[k]*100 or config[k]) end
        apply()
    end)
    table.insert(UISpecialFrames,"TargetBracketsForeverOptions")
    panel.updatePreview()
    panel:Show()
end
SlashCmdList.TARGETBRACKETSFOREVER=function(msg)
    if msg and msg:lower():match("^%s*debug%s*$") then debugInfo() else openConfig() end
end
