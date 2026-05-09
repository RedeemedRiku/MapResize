MapResizeDB = MapResizeDB or {}

local moveDistance, mapLeft, mapTop, mapNormalScale, mapEffectiveScale = 0, 0, 0, 1, 1

local anchorFrame, scaleHandle, scaleMouse, dragOverlay

local function GetScaleDistance()
	local x, y = GetCursorPosition()
	x = x / mapEffectiveScale - mapLeft
	y = mapTop - y / mapEffectiveScale
	return math.sqrt(x * x + y * y)
end

local function OnDragUpdate()
	if moveDistance == 0 then return end
	local newScale = GetScaleDistance() / moveDistance * mapNormalScale
	newScale = math.max(0.3, math.min(3.0, newScale))
	WorldMapFrame:SetScale(newScale)
	if WorldMapScreenAnchor then
		WorldMapScreenAnchor:ClearAllPoints()
		WorldMapScreenAnchor:SetPoint("TOPLEFT", nil, "TOPLEFT", mapLeft, mapTop - UIParent:GetHeight())
	end
end

local function StopDrag()
	dragOverlay:SetScript("OnUpdate", nil)
	dragOverlay:Hide()
	MapResizeDB.scale = WorldMapFrame:GetScale()
end

local function InitHandle()
	anchorFrame = WorldMapDetailFrame or WorldMapFrame

	scaleHandle = CreateFrame("Frame", "MapResizeHandle", anchorFrame)
	scaleHandle:SetSize(50, 50)
	scaleHandle:SetAlpha(0.6)
	scaleHandle:SetPoint("BOTTOMRIGHT", anchorFrame, "BOTTOMRIGHT", 0, 0)
	scaleHandle:SetFrameStrata("FULLSCREEN_DIALOG")
	scaleHandle:SetFrameLevel(200)

	local tex = scaleHandle:CreateTexture(nil, "OVERLAY")
	tex:SetAllPoints()
	tex:SetTexture([[Interface\Buttons\UI-AutoCastableOverlay]])
	tex:SetTexCoord(0.619, 0.760, 0.612, 0.762)
	tex:SetDesaturated(true)
	scaleHandle.t = tex

	scaleMouse = CreateFrame("Frame", "MapResizeMouseFrame", anchorFrame)
	scaleMouse:SetFrameStrata("FULLSCREEN_DIALOG")
	scaleMouse:SetFrameLevel(201)
	scaleMouse:SetAllPoints(scaleHandle)
	scaleMouse:EnableMouse(true)
	scaleMouse:SetHitRectInsets(-20, 0, -20, 0)

	scaleMouse:SetScript("OnEnter", function()
		scaleHandle.t:SetDesaturated(false)
		scaleHandle:SetAlpha(1)
	end)
	scaleMouse:SetScript("OnLeave", function()
		scaleHandle.t:SetDesaturated(true)
		scaleHandle:SetAlpha(0.6)
	end)

	dragOverlay = CreateFrame("Frame", "MapResizeDragOverlay", UIParent)
	dragOverlay:SetAllPoints(UIParent)
	dragOverlay:SetFrameStrata("FULLSCREEN_DIALOG")
	dragOverlay:SetFrameLevel(500)
	dragOverlay:EnableMouse(true)
	dragOverlay:Hide()
	dragOverlay:SetScript("OnMouseUp", StopDrag)

	scaleMouse:SetScript("OnMouseDown", function()
		mapLeft           = WorldMapFrame:GetLeft()
		mapTop            = WorldMapFrame:GetTop()
		mapNormalScale    = WorldMapFrame:GetScale()
		mapEffectiveScale = WorldMapFrame:GetEffectiveScale()
		moveDistance      = GetScaleDistance()
		dragOverlay:SetScript("OnUpdate", OnDragUpdate)
		dragOverlay:Show()
	end)
	scaleMouse:SetScript("OnMouseUp", StopDrag)

	WorldMapFrame:HookScript("OnShow", function()
		scaleHandle:Show()
		scaleMouse:Show()
	end)

	if MapResizeDB.scale then
		WorldMapFrame:SetScale(MapResizeDB.scale)
	end
end

local initFrame = CreateFrame("Frame")
local initElapsed = 0
initFrame:SetScript("OnUpdate", function(self, elapsed)
	initElapsed = initElapsed + elapsed
	if initElapsed < 0.5 then return end
	self:SetScript("OnUpdate", nil)
	InitHandle()
end)