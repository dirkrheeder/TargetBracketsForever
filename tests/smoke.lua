-- Mock WoW UI objects to exercise addon selection and spacing without a client.
-- Run from repository root: lua tests/smoke.lua (or texlua tests/smoke.lua).
local objects, output = {}, {}
local methods = {}
local function make(kind,parent)
    local obj=setmetatable({kind=kind, parent=parent, children={}, regions={}, shown=true, alpha=1, scale=1},{__index=methods})
    if parent then
        local list=(kind=="Texture" or kind=="FontString") and parent.regions or parent.children
        list[#list+1]=obj
    end
    objects[#objects+1]=obj
    return obj
end
function methods:IsVisible() return self.shown and (not self.parent or self.parent:IsVisible()) end
function methods:GetAlpha() return self.alpha end
function methods:GetScale() return self.scale end
function methods:SetScale(s) self.scale=s end
function methods:IsObjectType(k) return self.kind==k end
function methods:GetChildren() return (table.unpack or unpack)(self.children) end
function methods:GetRegions() return (table.unpack or unpack)(self.regions) end
function methods:CreateTexture() return make("Texture",self) end
function methods:GetTexture() return self.texture end
function methods:GetAtlas() return self.atlas end
function methods:SetTexture(t) self.texture=t end
function methods:Hide() self.shown=false end
function methods:Show() self.shown=true end
function methods:SetParent(p)
    if self.parent then for i,child in ipairs(self.parent.children) do if child==self then table.remove(self.parent.children,i); break end end end
    self.parent=p;p.children[#p.children+1]=self
end
function methods:ClearAllPoints() self.point=nil end
function methods:SetAllPoints(bar) self.anchor=bar end
function methods:SetPoint(...) self.point={...} end
function methods:SetScript(_,fn) self.handler=fn end
for _,n in ipairs({"SetFrameStrata","EnableMouse","SetSize","SetVertexColor","SetTexCoord","RegisterEvent","UnregisterEvent"}) do methods[n]=function() end end
for _,n in ipairs({"GetLeft","GetRight","GetTop","GetBottom","GetCenter","GetWidth","GetHeight"}) do methods[n]=function() error("Restricted measurement called") end end
UIParent=make("Frame")
CreateFrame=function(kind,_,parent) return make(kind,parent) end
SlashCmdList={}
UnitExists=function() return true end
UnitCanAttack=function() return true end
GetBuildInfo=function() return "1.60.1","123","date",16001 end
local plate=make("Frame",UIParent)
local stockFrame=make("Frame",plate)
local stock=make("StatusBar",stockFrame)
plate.UnitFrame=stockFrame
stockFrame.healthBar=stock
C_NamePlate={GetNamePlateForUnit=function() return plate end}
C_AddOns={IsAddOnLoaded=function() return ForeverNameplates~=nil end}
local realPrint=print
print=function(...) local t={...}; for i,v in ipairs(t) do t[i]=tostring(v) end; output[#output+1]=table.concat(t," ") end
dofile(arg and arg[1] or "TargetBracketsForever.lua")
local addon, brackets=objects[5], objects[6]
assert(addon.handler and brackets.regions[1])
addon.handler(addon,"ADDON_LOADED","TargetBracketsForever")
local function check(name,anchor,l,r)
  addon.handler(addon,"PLAYER_TARGET_CHANGED")
  assert(brackets.shown,name.." not shown")
  assert(brackets.anchor==anchor,name.." wrong anchor")
  assert(brackets.regions[1].point[4]==-l, name.." left "..tostring(brackets.regions[1].point[4]))
  assert(brackets.regions[2].point[4]==r,name.." right "..tostring(brackets.regions[2].point[4]))
  realPrint("PASS",name)
end
check("native normal",stock,5,5)
local nativeQuest=make("Frame",plate)
nativeQuest.icon=make("Texture",nativeQuest); nativeQuest.icon.texture=1121272
check("native quest",stock,36,5)
nativeQuest:Hide()
stockFrame.ClassificationFrame=make("Frame",stockFrame)
stockFrame.ClassificationFrame.classificationIndicator=make("Texture",stockFrame.ClassificationFrame)
stockFrame.PlayerLevelDiffFrame=make("Frame",stockFrame)
check("native elite + level",stock,18,35)
stockFrame.ClassificationFrame:Hide();stockFrame.PlayerLevelDiffFrame:Hide()
plate.btpEliteMarkerBounds={leftInset=18,rightInset=0}
check("legacy BTP elite",stock,18,5)
nativeQuest:Show();nativeQuest.btpX=-24;nativeQuest.btpSize=24
check("legacy BTP elite quest",stock,54,5)
nativeQuest:Hide();plate.btpEliteMarkerBounds=nil
ForeverNameplates={}
ForeverNameplatesSettings={eliteMobMarkerOptions={size=16,x=1,anchor="LEFT"}}
stockFrame:Hide()
local root=make("Frame",plate); root.scale=0.8
local custom=make("StatusBar",root); make("FontString",custom); make("FontString",custom)
local cast=make("StatusBar",root); cast.spell=make("FontString",cast); make("FontString",cast)
local elite=make("Texture",root); elite.atlas="nameplates-icon-elite-gold"; elite:Hide()
check("BTP 2.0 normal",custom,5,5)
assert(brackets.scale==0.8)
elite:Show()
check("BTP 2.0 elite",custom,18,5)
local quest=make("Frame",root);quest.btpQuestPlate=plate;quest.btpAnchor=custom;quest.btpX=-20;quest.btpSize=24;quest.icon=make("Texture",quest); quest.icon.atlas="QuestNormal"
TargetBracketsForeverDB.questGap=26
check("BTP 2.0 combined reduced quest gap",custom,49,5)
elite:Hide()
check("BTP 2.0 quest only",custom,26,5)
quest:Hide()
elite:Show();ForeverNameplatesSettings.eliteMobMarkerOptions.anchor="RIGHT"
check("BTP 2.0 right elite",custom,5,20)
elite:Hide()
root:Hide()
stockFrame:Show()
check("BTP 2.0 stock fallback",stock,5,5)
assert(brackets.scale==1)
stockFrame:Hide()
addon.handler(addon,"PLAYER_TARGET_CHANGED")
assert(not brackets.shown)
realPrint("PASS invisible stock and no custom root")
