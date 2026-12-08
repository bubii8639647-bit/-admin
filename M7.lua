-- ============================================================================
-- ระบบ: ค่ายM7 (CAMP M7 STUDIO SYSTEM v9.0 - CUSTOM GUI STUDIO & EFFECTS EDITION)
-- อัปเดต: ปุ่มตั้งค่าปรับแต่ง GUI แบบป๊อปอัปเด้งข้างเมนู + เลือกตกแต่ง GUI ได้อิสระ + เอฟเฟกต์จัดเต็ม 10+ แบบ
-- ============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local ContentProvider = game:GetService("ContentProvider")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

local function randomName()
	return "M7_" .. string.sub(HttpService:GenerateGUID(false), 1, 10)
end

local function getGuiParent()
	local ok, gui = pcall(function()
		return gethui and gethui()
	end)
	if ok and gui then
		return gui
	end
	return player:FindFirstChildOfClass("PlayerGui") or player:WaitForChild("PlayerGui", 10)
end

local guiParent = getGuiParent()

if _G.CampM7ScreenGui then
	pcall(function() _G.CampM7ScreenGui:Destroy() end)
end
if _G.CampM7WallGui then
	pcall(function() _G.CampM7WallGui:Destroy() end)
end

-- ==========================================
-- 1. การตั้งค่าระบบทั้งหมด + ระบบบันทึกอัตโนมัติ
-- ==========================================
local CONFIG_FILE_NAME = "CampM7_v9_0_Config.json"
local RAW_SHADOW_ID = "121715937067494"
local DEFAULT_BG_ASSET = "rbxassetid://" .. RAW_SHADOW_ID
local THUMB_BG_ASSET = "rbxthumb://type=Asset&id=" .. RAW_SHADOW_ID .. "&w=768&h=768"

local DefaultConfig = {
	TargetLockEnabled = false,
	WarpBehindEnabled = false,
	WarpBehindDistance = 4.5,
	WarpCooldown = 0.12,
	WallCheck = true,
	StickyAim = true,
	InstantSnapLock = false,
	FOVRadius = 145,
	FOVFireEffect = true,
	FOVLockAura = true,
	FOVSnapLine = true,
	LockMaxDistance = 650,
	LockSpeed = 0.85,
	LockStrength = 750,
	LockFineSpeed = 0.10,
	PredictionFactor = 0.14,
	UIAccentColor = {255, 50, 90},
	UIRainbow = false,
	UIFireBorder = true,
	UILightningEffect = true,
	UIGalaxyCenter = true,
	UIStarburst = true,
	UISparkles = true,
	UIScanline = false,
	UIPlasmaWave = false,
	UIConstellation = false,
	UIPrismGlow = false,
	UIRainParticles = false,
	UIChromaticPulse = false,
	UIEffectIntensity = 1.0,
	UICornerRadius = 24,
	UIGuiScale = 1.0,
	UIThemePreset = "CyberGalaxy",
	UIImageId = DEFAULT_BG_ASSET,
	UIImageTransparency = 0.0,
	FOVColor = {255, 65, 95},
	FOVRainbow = false,

	CrosshairEnabled = true,
	CrosshairStyle = 1,
	CrosshairColor = {255, 70, 100},
	CrosshairSize = 24,

	TargetParts = {
		Head = true,
		Torso = true,
		LeftArm = false,
		RightArm = false,
		LeftLeg = false,
		RightLeg = false
	},

	AutoTeamEnabled = true,
	DuelMode = "OFF",
	ManualExcluded = {},
	ManualIncluded = {},

	BoxESPEnabled = true,
	CornerESPEnabled = true,
	TracerESPEnabled = false,
	HealthBarEnabled = true,
	NameESPEnabled = true,
	HighlightESPEnabled = true,
	LockRingESPEnabled = true,
	ESPMaxDistance = 2500,
	ESPColor = {255, 65, 95},
	ESPRainbow = false,

	AntiServerDetect = true,
	AntiBanGuard = true,
	StealthAntiScan = true,
	SecretExecution = true,

	HighFPSMode = true,
	TargetFPSCap = 240,
	PotatoSceneBoost = true,
	SpeedEnabled = false,
	JumpEnabled = false,
	WalkSpeed = 32,
	JumpPower = 85
}

local function rgbToColor3(t)
	if typeof(t) == "Color3" then return t end
	if type(t) == "table" and #t >= 3 then
		return Color3.fromRGB(t[1] or 255, t[2] or 50, t[3] or 90)
	end
	return Color3.fromRGB(255, 50, 90)
end

local function color3ToRgb(c)
	return {
		math.floor(c.R * 255 + 0.5),
		math.floor(c.G * 255 + 0.5),
		math.floor(c.B * 255 + 0.5)
	}
end

local function deepCopy(orig)
	if type(orig) ~= "table" then return orig end
	local copy = {}
	for k, v in pairs(orig) do
		copy[k] = deepCopy(v)
	end
	return copy
end

local savedData = deepCopy(DefaultConfig)

local function loadSavedConfig()
	local loaded = nil
	if type(isfile) == "function" and type(readfile) == "function" then
		local ok, exists = pcall(isfile, CONFIG_FILE_NAME)
		if ok and exists then
			local rOk, raw = pcall(readfile, CONFIG_FILE_NAME)
			if rOk and type(raw) == "string" and #raw > 2 then
				local dOk, decoded = pcall(function()
					return HttpService:JSONDecode(raw)
				end)
				if dOk and type(decoded) == "table" then
					loaded = decoded
				end
			end
		end
	end
	if not loaded and type(_G.CampM7SavedConfig_v90) == "table" then
		loaded = _G.CampM7SavedConfig_v90
	end
	if not loaded and type(_G.CampM7SavedConfig_v85) == "table" then
		loaded = _G.CampM7SavedConfig_v85
	end
	if type(loaded) == "table" then
		for k, v in pairs(DefaultConfig) do
			if loaded[k] ~= nil then
				if type(v) == "table" and k ~= "UIAccentColor" and k ~= "FOVColor" and k ~= "ESPColor" and k ~= "CrosshairColor" then
					local merged = deepCopy(v)
					for subK, subV in pairs(loaded[k]) do
						merged[tostring(subK)] = subV
						merged[subK] = subV
					end
					savedData[k] = merged
				else
					savedData[k] = loaded[k]
				end
			end
		end
	end
end

loadSavedConfig()

local function normalizeAssetId(rawId)
	local s = tostring(rawId or "")
	s = string.gsub(s, "%s+", "")
	if s == "" then
		return DEFAULT_BG_ASSET
	end
	if string.find(s, "rbxassetid://", 1, true) or string.find(s, "rbxthumb://", 1, true) then
		return s
	end
	if tonumber(s) then
		return "rbxassetid://" .. s
	end
	return s
end

local Config = {
	TargetLockEnabled = savedData.TargetLockEnabled == true,
	WarpBehindEnabled = savedData.WarpBehindEnabled == true,
	WarpBehindDistance = tonumber(savedData.WarpBehindDistance) or 4.5,
	WarpCooldown = tonumber(savedData.WarpCooldown) or 0.12,
	WallCheck = savedData.WallCheck ~= false,
	StickyAim = savedData.StickyAim ~= false,
	InstantSnapLock = savedData.InstantSnapLock == true,
	FOVRadius = tonumber(savedData.FOVRadius) or 145,
	FOVFireEffect = savedData.FOVFireEffect ~= false,
	FOVLockAura = savedData.FOVLockAura ~= false,
	FOVSnapLine = savedData.FOVSnapLine ~= false,
	LockMaxDistance = tonumber(savedData.LockMaxDistance) or 650,
	LockSpeed = 0.85,
	LockStrength = tonumber(savedData.LockStrength) or 750,
	LockFineSpeed = tonumber(savedData.LockFineSpeed) or 0.10,
	PredictionFactor = tonumber(savedData.PredictionFactor) or 0.14,
	UIAccentColor = rgbToColor3(savedData.UIAccentColor),
	UIRainbow = savedData.UIRainbow == true,
	UIFireBorder = savedData.UIFireBorder ~= false,
	UILightningEffect = savedData.UILightningEffect ~= false,
	UIGalaxyCenter = savedData.UIGalaxyCenter ~= false,
	UIStarburst = savedData.UIStarburst ~= false,
	UISparkles = savedData.UISparkles ~= false,
	UIScanline = savedData.UIScanline == true,
	UIPlasmaWave = savedData.UIPlasmaWave == true,
	UIConstellation = savedData.UIConstellation == true,
	UIPrismGlow = savedData.UIPrismGlow == true,
	UIRainParticles = savedData.UIRainParticles == true,
	UIChromaticPulse = savedData.UIChromaticPulse == true,
	UIEffectIntensity = math.clamp(tonumber(savedData.UIEffectIntensity) or 1.0, 0.2, 2.0),
	UICornerRadius = math.clamp(tonumber(savedData.UICornerRadius) or 24, 6, 36),
	UIGuiScale = math.clamp(tonumber(savedData.UIGuiScale) or 1.0, 0.75, 1.25),
	UIThemePreset = tostring(savedData.UIThemePreset or "CyberGalaxy"),
	UIImageId = normalizeAssetId(savedData.UIImageId),
	UIImageTransparency = tonumber(savedData.UIImageTransparency) or 0.0,
	FOVColor = rgbToColor3(savedData.FOVColor),
	FOVRainbow = savedData.FOVRainbow == true,

	CrosshairEnabled = savedData.CrosshairEnabled ~= false,
	CrosshairStyle = math.clamp(tonumber(savedData.CrosshairStyle) or 1, 1, 10),
	CrosshairColor = rgbToColor3(savedData.CrosshairColor),
	CrosshairSize = math.clamp(tonumber(savedData.CrosshairSize) or 24, 12, 64),

	TargetParts = {
		Head = savedData.TargetParts.Head ~= false,
		Torso = savedData.TargetParts.Torso ~= false,
		LeftArm = savedData.TargetParts.LeftArm == true,
		RightArm = savedData.TargetParts.RightArm == true,
		LeftLeg = savedData.TargetParts.LeftLeg == true,
		RightLeg = savedData.TargetParts.RightLeg == true
	},

	AutoTeamEnabled = savedData.AutoTeamEnabled ~= false,
	DuelMode = tostring(savedData.DuelMode or "OFF"),
	ManualExcluded = {},
	ManualIncluded = {},
	AutoTeamMap = {},

	BoxESPEnabled = savedData.BoxESPEnabled ~= false,
	CornerESPEnabled = savedData.CornerESPEnabled ~= false,
	TracerESPEnabled = savedData.TracerESPEnabled == true,
	HealthBarEnabled = savedData.HealthBarEnabled ~= false,
	NameESPEnabled = savedData.NameESPEnabled ~= false,
	HighlightESPEnabled = savedData.HighlightESPEnabled ~= false,
	LockRingESPEnabled = savedData.LockRingESPEnabled ~= false,
	ESPMaxDistance = tonumber(savedData.ESPMaxDistance) or 2500,
	ESPColor = rgbToColor3(savedData.ESPColor),
	ESPRainbow = savedData.ESPRainbow == true,

	AntiServerDetect = savedData.AntiServerDetect ~= false,
	AntiBanGuard = savedData.AntiBanGuard ~= false,
	StealthAntiScan = savedData.StealthAntiScan ~= false,
	SecretExecution = savedData.SecretExecution ~= false,

	HighFPSMode = savedData.HighFPSMode ~= false,
	TargetFPSCap = tonumber(savedData.TargetFPSCap) or 240,
	PotatoSceneBoost = savedData.PotatoSceneBoost ~= false,
	SpeedEnabled = savedData.SpeedEnabled == true,
	JumpEnabled = savedData.JumpEnabled == true,
	WalkSpeed = tonumber(savedData.WalkSpeed) or 32,
	JumpPower = tonumber(savedData.JumpPower) or 85
}

if type(savedData.ManualExcluded) == "table" then
	for k, v in pairs(savedData.ManualExcluded) do
		if v then Config.ManualExcluded[tonumber(k) or k] = true end
	end
end
if type(savedData.ManualIncluded) == "table" then
	for k, v in pairs(savedData.ManualIncluded) do
		if v then Config.ManualIncluded[tonumber(k) or k] = true end
	end
end

local function saveConfigNow()
	local payload = {
		TargetLockEnabled = Config.TargetLockEnabled,
		WarpBehindEnabled = Config.WarpBehindEnabled,
		WarpBehindDistance = Config.WarpBehindDistance,
		WarpCooldown = Config.WarpCooldown,
		WallCheck = Config.WallCheck,
		StickyAim = Config.StickyAim,
		InstantSnapLock = Config.InstantSnapLock,
		FOVRadius = Config.FOVRadius,
		FOVFireEffect = Config.FOVFireEffect,
		FOVLockAura = Config.FOVLockAura,
		FOVSnapLine = Config.FOVSnapLine,
		LockMaxDistance = Config.LockMaxDistance,
		LockStrength = Config.LockStrength,
		LockFineSpeed = Config.LockFineSpeed,
		PredictionFactor = Config.PredictionFactor,
		UIAccentColor = color3ToRgb(Config.UIAccentColor),
		UIRainbow = Config.UIRainbow,
		UIFireBorder = Config.UIFireBorder,
		UILightningEffect = Config.UILightningEffect,
		UIGalaxyCenter = Config.UIGalaxyCenter,
		UIStarburst = Config.UIStarburst,
		UISparkles = Config.UISparkles,
		UIScanline = Config.UIScanline,
		UIPlasmaWave = Config.UIPlasmaWave,
		UIConstellation = Config.UIConstellation,
		UIPrismGlow = Config.UIPrismGlow,
		UIRainParticles = Config.UIRainParticles,
		UIChromaticPulse = Config.UIChromaticPulse,
		UIEffectIntensity = Config.UIEffectIntensity,
		UICornerRadius = Config.UICornerRadius,
		UIGuiScale = Config.UIGuiScale,
		UIThemePreset = Config.UIThemePreset,
		UIImageId = Config.UIImageId,
		UIImageTransparency = Config.UIImageTransparency,
		FOVColor = color3ToRgb(Config.FOVColor),
		FOVRainbow = Config.FOVRainbow,
		CrosshairEnabled = Config.CrosshairEnabled,
		CrosshairStyle = Config.CrosshairStyle,
		CrosshairColor = color3ToRgb(Config.CrosshairColor),
		CrosshairSize = Config.CrosshairSize,
		TargetParts = deepCopy(Config.TargetParts),
		AutoTeamEnabled = Config.AutoTeamEnabled,
		DuelMode = Config.DuelMode,
		ManualExcluded = deepCopy(Config.ManualExcluded),
		ManualIncluded = deepCopy(Config.ManualIncluded),
		BoxESPEnabled = Config.BoxESPEnabled,
		CornerESPEnabled = Config.CornerESPEnabled,
		TracerESPEnabled = Config.TracerESPEnabled,
		HealthBarEnabled = Config.HealthBarEnabled,
		NameESPEnabled = Config.NameESPEnabled,
		HighlightESPEnabled = Config.HighlightESPEnabled,
		LockRingESPEnabled = Config.LockRingESPEnabled,
		ESPMaxDistance = Config.ESPMaxDistance,
		ESPColor = color3ToRgb(Config.ESPColor),
		ESPRainbow = Config.ESPRainbow,
		AntiServerDetect = Config.AntiServerDetect,
		AntiBanGuard = Config.AntiBanGuard,
		StealthAntiScan = Config.StealthAntiScan,
		SecretExecution = Config.SecretExecution,
		HighFPSMode = Config.HighFPSMode,
		TargetFPSCap = Config.TargetFPSCap,
		PotatoSceneBoost = Config.PotatoSceneBoost,
		SpeedEnabled = Config.SpeedEnabled,
		JumpEnabled = Config.JumpEnabled,
		WalkSpeed = Config.WalkSpeed,
		JumpPower = Config.JumpPower
	}

	_G.CampM7SavedConfig_v90 = payload
	_G.CampM7SavedConfig_v85 = payload

	if type(writefile) == "function" then
		pcall(function()
			writefile(CONFIG_FILE_NAME, HttpService:JSONEncode(payload))
		end)
	end
end

local NORMAL_SPEED = 16
local NORMAL_JUMP = 50

local ColorPalette = {
	{Name = "แดงเพลิงชาโดว์ (Shadow Crimson)", IsRainbow = false, Color = Color3.fromRGB(255, 50, 90)},
	{Name = "สีรุ้ง (Rainbow)", IsRainbow = true, Color = Color3.fromRGB(255, 100, 100)},
	{Name = "ฟ้าไซเบอร์ (Cyan)", IsRainbow = false, Color = Color3.fromRGB(0, 228, 255)},
	{Name = "เขียวนีออน (Neon Green)", IsRainbow = false, Color = Color3.fromRGB(55, 245, 130)},
	{Name = "เหลืองทอง (Gold)", IsRainbow = false, Color = Color3.fromRGB(255, 215, 60)},
	{Name = "ม่วงกาแล็กซี (Purple)", IsRainbow = false, Color = Color3.fromRGB(180, 90, 255)},
	{Name = "ชมพูสว่าง (Hot Pink)", IsRainbow = false, Color = Color3.fromRGB(255, 95, 200)},
	{Name = "ส้มลาวา (Orange)", IsRainbow = false, Color = Color3.fromRGB(255, 140, 50)},
	{Name = "ขาวบริสุทธิ์ (White)", IsRainbow = false, Color = Color3.fromRGB(255, 255, 255)}
}

-- ==========================================
-- 2. ระบบหลบซ่อนข้อมูล & กันเตะฝั่ง Client
-- ==========================================
local screenGui
local espWallGui

local function applyStealthProtection()
	if not Config.StealthAntiScan and not Config.SecretExecution then return end
	for _, g in ipairs({screenGui, espWallGui}) do
		if g then
			pcall(function()
				g.Name = randomName()
				if Config.StealthAntiScan and syn and syn.protect_gui then
					syn.protect_gui(g)
				elseif Config.StealthAntiScan and gethui then
					g.Parent = gethui()
				end
			end)
		end
	end
end

if hookmetamethod and getnamecallmethod then
	pcall(function()
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
			local method = getnamecallmethod()
			if Config.AntiBanGuard and self == player and (method == "Kick" or method == "kick") then
				return nil
			end
			return oldNamecall(self, ...)
		end)
	end)
end

if hookfunction and player and type(player.Kick) == "function" then
	pcall(function()
		local oldKick
		oldKick = hookfunction(player.Kick, function(self, ...)
			if Config.AntiBanGuard and self == player then
				return nil
			end
			return oldKick(self, ...)
		end)
	end)
end

-- ==========================================
-- 3. ระบบตรวจสอบทีมแม่นยำ 100% + โหมดดวล (1v1 / 2v2 / 3v3)
-- ==========================================
local function getPlayerTeamKey(targetPlayer)
	if not targetPlayer then return nil, "ไม่ทราบทีม", Color3.fromRGB(165, 182, 210) end
	if targetPlayer.Team then
		return "TEAM_" .. tostring(targetPlayer.Team.Name), targetPlayer.Team.Name, targetPlayer.Team.TeamColor.Color
	end
	local attrTeam = targetPlayer:GetAttribute("Team") or targetPlayer:GetAttribute("Squad") or targetPlayer:GetAttribute("Side")
	if attrTeam ~= nil and tostring(attrTeam) ~= "" then
		return "ATTR_" .. tostring(attrTeam), tostring(attrTeam), Color3.fromRGB(120, 210, 255)
	end
	if not targetPlayer.Neutral and targetPlayer.TeamColor then
		return "TC_" .. tostring(targetPlayer.TeamColor.Name), targetPlayer.TeamColor.Name, targetPlayer.TeamColor.Color
	end
	return "SOLO_" .. tostring(targetPlayer.UserId), "อิสระ / ดวล", Color3.fromRGB(185, 198, 224)
end

local function getPlayerTeamLabel(targetPlayer)
	local _, label, col = getPlayerTeamKey(targetPlayer)
	return label, col
end

local function isSameTeamStrict(targetPlayer)
	if not targetPlayer or targetPlayer == player then
		return false
	end

	local myKey = getPlayerTeamKey(player)
	local theirKey = getPlayerTeamKey(targetPlayer)

	if Config.DuelMode ~= "OFF" then
		if player.Team ~= nil and targetPlayer.Team ~= nil then
			return player.Team == targetPlayer.Team
		end
		if string.find(myKey, "TEAM_", 1, true) == 1 and string.find(theirKey, "TEAM_", 1, true) == 1 then
			return myKey == theirKey
		end
		return false
	end

	if player.Team ~= nil or targetPlayer.Team ~= nil then
		if player.Team ~= nil and targetPlayer.Team ~= nil then
			return player.Team == targetPlayer.Team
		end
		return false
	end

	if string.find(myKey, "ATTR_", 1, true) == 1 and string.find(theirKey, "ATTR_", 1, true) == 1 then
		return myKey == theirKey
	end

	if not player.Neutral and not targetPlayer.Neutral then
		return player.TeamColor == targetPlayer.TeamColor
	end

	return false
end

local function isFriendlyTarget(targetPlayer)
	if not targetPlayer or targetPlayer == player then
		return true
	end
	local uid = targetPlayer.UserId
	if Config.ManualIncluded[uid] then
		return false
	end
	if Config.ManualExcluded[uid] then
		return true
	end
	if Config.AutoTeamEnabled then
		return isSameTeamStrict(targetPlayer)
	end
	return false
end

local function styleTextLabel(lbl, txtSize, isBold)
	lbl.Font = isBold and Enum.Font.GothamBlack or Enum.Font.GothamBold
	lbl.TextSize = txtSize or 12
	lbl.TextStrokeTransparency = 0.15
	lbl.TextStrokeColor3 = Color3.fromRGB(8, 3, 14)
end

-- ==========================================
-- 4. สร้าง ScreenGui หลัก, ESP สวยจัดเต็ม, FOV สุดสวย + เส้นล็อค และเป้ากลางจอ 10 แบบ
-- ==========================================
screenGui = Instance.new("ScreenGui")
screenGui.Name = randomName()
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 1000
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = guiParent
_G.CampM7ScreenGui = screenGui

espWallGui = Instance.new("ScreenGui")
espWallGui.Name = randomName()
espWallGui.ResetOnSpawn = false
espWallGui.IgnoreGuiInset = true
espWallGui.DisplayOrder = 9999
espWallGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
espWallGui.Parent = guiParent
_G.CampM7WallGui = espWallGui

applyStealthProtection()

local espFolder = Instance.new("Folder")
espFolder.Name = randomName()
espFolder.Parent = espWallGui

local snapLine = Instance.new("Frame")
snapLine.Name = randomName()
snapLine.AnchorPoint = Vector2.new(0.5, 0.5)
snapLine.BackgroundColor3 = Color3.fromRGB(120, 235, 255)
snapLine.BorderSizePixel = 0
snapLine.Visible = false
snapLine.ZIndex = 7
snapLine.Parent = screenGui

local snapLineCorner = Instance.new("UICorner")
snapLineCorner.CornerRadius = UDim.new(1, 0)
snapLineCorner.Parent = snapLine

local fovCircle = Instance.new("Frame")
fovCircle.Name = randomName()
fovCircle.Size = UDim2.new(0, Config.FOVRadius * 2, 0, Config.FOVRadius * 2)
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCircle.BackgroundColor3 = Config.FOVColor
fovCircle.BackgroundTransparency = 0.96
fovCircle.Visible = Config.TargetLockEnabled
fovCircle.ZIndex = 5
fovCircle.Parent = screenGui

local fovCorner = Instance.new("UICorner")
fovCorner.CornerRadius = UDim.new(1, 0)
fovCorner.Parent = fovCircle

local fovStroke = Instance.new("UIStroke")
fovStroke.Color = Config.FOVColor
fovStroke.Thickness = 2.5
fovStroke.Transparency = 0.05
fovStroke.Parent = fovCircle

local fovOuterAura = Instance.new("Frame")
fovOuterAura.Name = randomName()
fovOuterAura.Size = UDim2.new(1, 26, 1, 26)
fovOuterAura.AnchorPoint = Vector2.new(0.5, 0.5)
fovOuterAura.Position = UDim2.new(0.5, 0, 0.5, 0)
fovOuterAura.BackgroundTransparency = 1
fovOuterAura.Visible = Config.FOVLockAura
fovOuterAura.ZIndex = 3
fovOuterAura.Parent = fovCircle

local fovOuterCorner = Instance.new("UICorner")
fovOuterCorner.CornerRadius = UDim.new(1, 0)
fovOuterCorner.Parent = fovOuterAura

local fovOuterStroke = Instance.new("UIStroke")
fovOuterStroke.Color = Color3.fromRGB(110, 225, 255)
fovOuterStroke.Thickness = 2.2
fovOuterStroke.Transparency = 0.65
fovOuterStroke.Parent = fovOuterAura

local fovOuterGrad = Instance.new("UIGradient")
fovOuterGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(90, 220, 255)),
	ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 85, 195)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(90, 220, 255))
})
fovOuterGrad.Parent = fovOuterStroke

local fovFireRing = Instance.new("Frame")
fovFireRing.Name = randomName()
fovFireRing.Size = UDim2.new(1, 14, 1, 14)
fovFireRing.AnchorPoint = Vector2.new(0.5, 0.5)
fovFireRing.Position = UDim2.new(0.5, 0, 0.5, 0)
fovFireRing.BackgroundTransparency = 1
fovFireRing.Visible = Config.FOVFireEffect
fovFireRing.ZIndex = 4
fovFireRing.Parent = fovCircle

local fovFireCorner = Instance.new("UICorner")
fovFireCorner.CornerRadius = UDim.new(1, 0)
fovFireCorner.Parent = fovFireRing

local fovFireStroke = Instance.new("UIStroke")
fovFireStroke.Color = Color3.fromRGB(255, 255, 255)
fovFireStroke.Thickness = 3.8
fovFireStroke.Transparency = 0.05
fovFireStroke.Parent = fovFireRing

local fovFireGrad = Instance.new("UIGradient")
fovFireGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(80, 225, 255)),
	ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 70, 145)),
	ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 235, 95)),
	ColorSequenceKeypoint.new(0.75, Color3.fromRGB(175, 90, 255)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(80, 225, 255))
})
fovFireGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0.00, 0.00),
	NumberSequenceKeypoint.new(0.35, 0.18),
	NumberSequenceKeypoint.new(0.70, 0.85),
	NumberSequenceKeypoint.new(1.00, 0.00)
})
fovFireGrad.Parent = fovFireStroke

local fovCenterDot = Instance.new("Frame")
fovCenterDot.Size = UDim2.new(0, 6, 0, 6)
fovCenterDot.AnchorPoint = Vector2.new(0.5, 0.5)
fovCenterDot.Position = UDim2.new(0.5, 0, 0.5, 0)
fovCenterDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
fovCenterDot.BackgroundTransparency = 0.1
fovCenterDot.BorderSizePixel = 0
fovCenterDot.ZIndex = 6
fovCenterDot.Parent = fovCircle

local fovDotCorner = Instance.new("UICorner")
fovDotCorner.CornerRadius = UDim.new(1, 0)
fovDotCorner.Parent = fovCenterDot

-- เป้ากลางจอ (Crosshair 10 รูปแบบ)
local crosshairHolder = Instance.new("Frame")
crosshairHolder.Name = randomName()
crosshairHolder.Size = UDim2.new(0, 64, 0, 64)
crosshairHolder.AnchorPoint = Vector2.new(0.5, 0.5)
crosshairHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
crosshairHolder.BackgroundTransparency = 1
crosshairHolder.Visible = Config.CrosshairEnabled
crosshairHolder.ZIndex = 8
crosshairHolder.Parent = screenGui

local chParts = {}

local function clearCrosshairParts()
	for _, obj in ipairs(chParts) do
		if obj and obj.Parent then
			obj:Destroy()
		end
	end
	table.clear(chParts)
end

local function makeChPart(className, parentObj, zVal)
	local inst = Instance.new(className)
	inst.Name = randomName()
	if inst:IsA("GuiObject") then
		inst.ZIndex = zVal or 9
	end
	inst.Parent = parentObj
	table.insert(chParts, inst)
	return inst
end

local function rebuildCrosshair()
	clearCrosshairParts()
	crosshairHolder.Visible = Config.CrosshairEnabled
	if not Config.CrosshairEnabled then return end

	local style = Config.CrosshairStyle
	local col = Config.CrosshairColor
	local sz = Config.CrosshairSize
	local half = math.floor(sz * 0.5)
	local gap = math.max(3, math.floor(sz * 0.22))
	local armLen = math.max(4, half - gap)
	local thick = 2

	local function addArm(xPos, yPos, w, h, rot)
		local bar = makeChPart("Frame", crosshairHolder, 9)
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Position = UDim2.new(0.5, xPos, 0.5, yPos)
		bar.Size = UDim2.new(0, w, 0, h)
		bar.Rotation = rot or 0
		bar.BackgroundColor3 = col
		bar.BorderSizePixel = 0
		local c = makeChPart("UICorner", bar)
		c.CornerRadius = UDim.new(1, 0)
		return bar
	end

	local function addRing(diam, strokeThick, rot)
		local ring = makeChPart("Frame", crosshairHolder, 9)
		ring.AnchorPoint = Vector2.new(0.5, 0.5)
		ring.Position = UDim2.new(0.5, 0, 0.5, 0)
		ring.Size = UDim2.new(0, diam, 0, diam)
		ring.Rotation = rot or 0
		ring.BackgroundTransparency = 1
		local c = makeChPart("UICorner", ring)
		c.CornerRadius = UDim.new(1, 0)
		local st = makeChPart("UIStroke", ring)
		st.Color = col
		st.Thickness = strokeThick or 1.8
		return ring
	end

	if style == 1 then
		addArm(0, -(gap + armLen * 0.5), thick, armLen, 0)
		addArm(0, (gap + armLen * 0.5), thick, armLen, 0)
		addArm(-(gap + armLen * 0.5), 0, armLen, thick, 0)
		addArm((gap + armLen * 0.5), 0, armLen, thick, 0)
		addArm(0, 0, 4, 4, 0)
	elseif style == 2 then
		addArm(0, 0, math.max(6, math.floor(sz * 0.28)), math.max(6, math.floor(sz * 0.28)), 0)
		addRing(math.max(10, math.floor(sz * 0.55)), 1.2, 0)
	elseif style == 3 then
		addRing(sz, 1.8, 0)
		addArm(0, 0, 4, 4, 0)
	elseif style == 4 then
		local d = math.floor(half * 0.65)
		addArm(-d, -d, thick, math.max(6, armLen), -45)
		addArm(d, -d, thick, math.max(6, armLen), 45)
		addArm(-d, d, thick, math.max(6, armLen), 45)
		addArm(d, d, thick, math.max(6, armLen), -45)
		addArm(0, 0, 3, 3, 0)
	elseif style == 5 then
		addRing(sz, 1.4, 0)
		addArm(0, -half - 4, 1.5, sz + 8, 0)
		addArm(-half - 4, 0, sz + 8, 1.5, 0)
	elseif style == 6 then
		local box = makeChPart("Frame", crosshairHolder, 9)
		box.AnchorPoint = Vector2.new(0.5, 0.5)
		box.Position = UDim2.new(0.5, 0, 0.5, 0)
		box.Size = UDim2.new(0, math.max(12, math.floor(sz * 0.65)), 0, math.max(12, math.floor(sz * 0.65)))
		box.Rotation = 45
		box.BackgroundTransparency = 1
		local st = makeChPart("UIStroke", box)
		st.Color = col
		st.Thickness = 1.8
		addArm(0, 0, 4, 4, 0)
	elseif style == 7 then
		local bSz = math.max(14, math.floor(sz * 0.8))
		local cornerFrame = makeChPart("Frame", crosshairHolder, 9)
		cornerFrame.AnchorPoint = Vector2.new(0.5, 0.5)
		cornerFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
		cornerFrame.Size = UDim2.new(0, bSz, 0, bSz)
		cornerFrame.BackgroundTransparency = 1
		local st = makeChPart("UIStroke", cornerFrame)
		st.Color = col
		st.Thickness = 1.6
		addArm(0, 0, 3, 3, 0)
	elseif style == 8 then
		addRing(sz, 1.5, 0)
		addRing(math.max(8, math.floor(sz * 0.45)), 1.5, 0)
	elseif style == 9 then
		addArm(0, 0, 1.5, sz + 10, 0)
		addArm(0, 0, sz + 10, 1.5, 0)
	else
		addRing(math.max(12, math.floor(sz * 0.72)), 1.8, 0)
		addArm(0, -half - 3, 2, 5, 0)
		addArm(0, half + 3, 2, 5, 0)
		addArm(-half - 3, 0, 5, 2, 0)
		addArm(half + 3, 0, 5, 2, 0)
		addArm(0, 0, 3, 3, 0)
	end
end

rebuildCrosshair()

local function makeDraggable(frame)
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	frame.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- ==========================================
-- 5. ปุ่มย่อ/ซ่อน UI โลโก้ "M7" สไตล์สายฟ้ากาแล็กซี
-- ==========================================
local m7Button = Instance.new("TextButton")
m7Button.Name = randomName()
m7Button.Size = UDim2.new(0, 80, 0, 80)
m7Button.Position = UDim2.new(0.04, 0, 0.2, 0)
m7Button.BackgroundColor3 = Color3.fromRGB(12, 8, 22)
m7Button.Text = ""
m7Button.Visible = false
m7Button.Active = true
m7Button.AutoButtonColor = false
m7Button.ClipsDescendants = true
m7Button.ZIndex = 20
m7Button.Parent = screenGui
makeDraggable(m7Button)

local m7Corner = Instance.new("UICorner")
m7Corner.CornerRadius = UDim.new(1, 0)
m7Corner.Parent = m7Button

local m7BgImg = Instance.new("ImageLabel")
m7BgImg.Size = UDim2.new(1, 0, 1, 0)
m7BgImg.BackgroundTransparency = 1
m7BgImg.Image = DEFAULT_BG_ASSET
m7BgImg.ImageTransparency = 0.08
m7BgImg.ScaleType = Enum.ScaleType.Crop
m7BgImg.ZIndex = 20
m7BgImg.Parent = m7Button

local m7Nebula = Instance.new("Frame")
m7Nebula.Size = UDim2.new(1, 0, 1, 0)
m7Nebula.BackgroundColor3 = Color3.fromRGB(115, 45, 255)
m7Nebula.BackgroundTransparency = 0.72
m7Nebula.BorderSizePixel = 0
m7Nebula.ZIndex = 20
m7Nebula.Parent = m7Button

local m7NebulaCorner = Instance.new("UICorner")
m7NebulaCorner.CornerRadius = UDim.new(1, 0)
m7NebulaCorner.Parent = m7Nebula

local m7NebulaGrad = Instance.new("UIGradient")
m7NebulaGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(65, 215, 255)),
	ColorSequenceKeypoint.new(0.50, Color3.fromRGB(185, 65, 255)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 75, 155))
})
m7NebulaGrad.Parent = m7Nebula

local m7OuterStroke = Instance.new("UIStroke")
m7OuterStroke.Color = Color3.fromRGB(110, 225, 255)
m7OuterStroke.Thickness = 3.6
m7OuterStroke.Parent = m7Button

local m7FireGrad = Instance.new("UIGradient")
m7FireGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(95, 230, 255)),
	ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.70, Color3.fromRGB(210, 90, 255)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(95, 230, 255))
})
m7FireGrad.Parent = m7OuterStroke

local m7InnerRing = Instance.new("Frame")
m7InnerRing.Size = UDim2.new(1, -10, 1, -10)
m7InnerRing.Position = UDim2.new(0, 5, 0, 5)
m7InnerRing.BackgroundTransparency = 1
m7InnerRing.ZIndex = 21
m7InnerRing.Parent = m7Button

local m7InnerCorner = Instance.new("UICorner")
m7InnerCorner.CornerRadius = UDim.new(1, 0)
m7InnerCorner.Parent = m7InnerRing

local m7InnerStroke = Instance.new("UIStroke")
m7InnerStroke.Color = Color3.fromRGB(160, 235, 255)
m7InnerStroke.Thickness = 1.5
m7InnerStroke.Transparency = 0.2
m7InnerStroke.Parent = m7InnerRing

local m7LogoText = Instance.new("TextLabel")
m7LogoText.Size = UDim2.new(1, 0, 1, 0)
m7LogoText.BackgroundTransparency = 1
m7LogoText.Text = "⚡M7"
m7LogoText.TextColor3 = Color3.fromRGB(255, 255, 255)
m7LogoText.TextStrokeTransparency = 0.05
m7LogoText.TextStrokeColor3 = Color3.fromRGB(75, 20, 145)
m7LogoText.Font = Enum.Font.GothamBlack
m7LogoText.TextSize = 21
m7LogoText.ZIndex = 22
m7LogoText.Parent = m7Button

-- ==========================================
-- 6. หน้าต่างเมนูหลัก (✦ ค่ายM7 v9.0) + เอฟเฟกต์ตกแต่ง GUI เต็มระบบ
-- ==========================================
local mainFrame = Instance.new("Frame")
mainFrame.Name = randomName()
mainFrame.Size = UDim2.new(0, 408, 0, 592)
mainFrame.Position = UDim2.new(0.04, 0, 0.10, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(10, 8, 20)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.ClipsDescendants = true
mainFrame.ZIndex = 10
mainFrame.Parent = screenGui
makeDraggable(mainFrame)

local mainUiScale = Instance.new("UIScale")
mainUiScale.Scale = Config.UIGuiScale
mainUiScale.Parent = mainFrame

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, Config.UICornerRadius)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Config.UIAccentColor
mainStroke.Thickness = 3.2
mainStroke.Parent = mainFrame

local mainFireBorderGrad = Instance.new("UIGradient")
mainFireBorderGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(95, 230, 255)),
	ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 65, 155)),
	ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 230, 95)),
	ColorSequenceKeypoint.new(0.75, Color3.fromRGB(175, 80, 255)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(95, 230, 255))
})
mainFireBorderGrad.Enabled = Config.UIFireBorder
mainFireBorderGrad.Parent = mainStroke

local mainBgImage = Instance.new("ImageLabel")
mainBgImage.Name = randomName()
mainBgImage.Size = UDim2.new(1, 0, 1, 0)
mainBgImage.Position = UDim2.new(0, 0, 0, 0)
mainBgImage.BackgroundTransparency = 1
mainBgImage.Image = Config.UIImageId
mainBgImage.ImageTransparency = Config.UIImageTransparency
mainBgImage.ScaleType = Enum.ScaleType.Crop
mainBgImage.ZIndex = 10
mainBgImage.Parent = mainFrame

-- เอฟเฟกต์แสงพลาสม่า / กรอบเรืองแสงปริซึม (Prism Glow & Plasma Wave)
local prismGlowHolder = Instance.new("Frame")
prismGlowHolder.Name = randomName()
prismGlowHolder.Size = UDim2.new(1, 0, 1, 0)
prismGlowHolder.BackgroundTransparency = 1
prismGlowHolder.BorderSizePixel = 0
prismGlowHolder.Visible = Config.UIPrismGlow
prismGlowHolder.ZIndex = 10
prismGlowHolder.Parent = mainFrame

local prismInnerFrame = Instance.new("Frame")
prismInnerFrame.Size = UDim2.new(1, -12, 1, -12)
prismInnerFrame.Position = UDim2.new(0, 6, 0, 6)
prismInnerFrame.BackgroundTransparency = 1
prismInnerFrame.ZIndex = 10
prismInnerFrame.Parent = prismGlowHolder

local prismInnerCorner = Instance.new("UICorner")
prismInnerCorner.CornerRadius = UDim.new(0, math.max(4, Config.UICornerRadius - 4))
prismInnerCorner.Parent = prismInnerFrame

local prismInnerStroke = Instance.new("UIStroke")
prismInnerStroke.Color = Color3.fromRGB(255, 255, 255)
prismInnerStroke.Thickness = 2.4
prismInnerStroke.Transparency = 0.25
prismInnerStroke.Parent = prismInnerFrame

local prismGrad = Instance.new("UIGradient")
prismGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0.00, Color3.fromRGB(75, 235, 255)),
	ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 95, 210)),
	ColorSequenceKeypoint.new(0.66, Color3.fromRGB(130, 255, 165)),
	ColorSequenceKeypoint.new(1.00, Color3.fromRGB(75, 235, 255))
})
prismGrad.Parent = prismInnerStroke

local plasmaWaveHolder = Instance.new("Frame")
plasmaWaveHolder.Name = randomName()
plasmaWaveHolder.Size = UDim2.new(1, 0, 1, 0)
plasmaWaveHolder.BackgroundTransparency = 1
plasmaWaveHolder.BorderSizePixel = 0
plasmaWaveHolder.ClipsDescendants = true
plasmaWaveHolder.Visible = Config.UIPlasmaWave
plasmaWaveHolder.ZIndex = 10
plasmaWaveHolder.Parent = mainFrame

local plasmaBandA = Instance.new("Frame")
plasmaBandA.Size = UDim2.new(1.4, 0, 0.34, 0)
plasmaBandA.AnchorPoint = Vector2.new(0.5, 0.5)
plasmaBandA.Position = UDim2.new(0.5, 0, 0.35, 0)
plasmaBandA.BackgroundColor3 = Color3.fromRGB(130, 70, 255)
plasmaBandA.BackgroundTransparency = 0.78
plasmaBandA.BorderSizePixel = 0
plasmaBandA.ZIndex = 10
plasmaBandA.Parent = plasmaWaveHolder

local plasmaBandAC = Instance.new("UICorner")
plasmaBandAC.CornerRadius = UDim.new(1, 0)
plasmaBandAC.Parent = plasmaBandA

local plasmaBandB = Instance.new("Frame")
plasmaBandB.Size = UDim2.new(1.3, 0, 0.28, 0)
plasmaBandB.AnchorPoint = Vector2.new(0.5, 0.5)
plasmaBandB.Position = UDim2.new(0.5, 0, 0.68, 0)
plasmaBandB.BackgroundColor3 = Color3.fromRGB(65, 220, 255)
plasmaBandB.BackgroundTransparency = 0.80
plasmaBandB.BorderSizePixel = 0
plasmaBandB.ZIndex = 10
plasmaBandB.Parent = plasmaWaveHolder

local plasmaBandBC = Instance.new("UICorner")
plasmaBandBC.CornerRadius = UDim.new(1, 0)
plasmaBandBC.Parent = plasmaBandB

-- กาแล็กซีตรงกลาง GUI (Galaxy Core & Swirl)
local galaxyCenterHolder = Instance.new("Frame")
galaxyCenterHolder.Name = randomName()
galaxyCenterHolder.Size = UDim2.new(0, 250, 0, 250)
galaxyCenterHolder.AnchorPoint = Vector2.new(0.5, 0.5)
galaxyCenterHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
galaxyCenterHolder.BackgroundTransparency = 1
galaxyCenterHolder.Visible = Config.UIGalaxyCenter
galaxyCenterHolder.ZIndex = 10
galaxyCenterHolder.Parent = mainFrame

local galaxyNebulaOuter = Instance.new("Frame")
galaxyNebulaOuter.Size = UDim2.new(1, 0, 1, 0)
galaxyNebulaOuter.AnchorPoint = Vector2.new(0.5, 0.5)
galaxyNebulaOuter.Position = UDim2.new(0.5, 0, 0.5, 0)
galaxyNebulaOuter.BackgroundColor3 = Color3.fromRGB(130, 55, 255)
galaxyNebulaOuter.BackgroundTransparency = 0.76
galaxyNebulaOuter.BorderSizePixel = 0
galaxyNebulaOuter.ZIndex = 10
galaxyNebulaOuter.Parent = galaxyCenterHolder

local galOuterCorner = Instance.new("UICorner")
galOuterCorner.CornerRadius = UDim.new(1, 0)
galOuterCorner.Parent = galaxyNebulaOuter

local galaxyArmA = Instance.new("Frame")
galaxyArmA.Size = UDim2.new(0.86, 0, 0.22, 0)
galaxyArmA.AnchorPoint = Vector2.new(0.5, 0.5)
galaxyArmA.Position = UDim2.new(0.5, 0, 0.5, 0)
galaxyArmA.BackgroundColor3 = Color3.fromRGB(125, 225, 255)
galaxyArmA.BackgroundTransparency = 0.80
galaxyArmA.BorderSizePixel = 0
galaxyArmA.ZIndex = 10
galaxyArmA.Parent = galaxyCenterHolder

local galArmAC = Instance.new("UICorner")
galArmAC.CornerRadius = UDim.new(1, 0)
galArmAC.Parent = galaxyArmA

local galaxyArmB = Instance.new("Frame")
galaxyArmB.Size = UDim2.new(0.22, 0, 0.86, 0)
galaxyArmB.AnchorPoint = Vector2.new(0.5, 0.5)
galaxyArmB.Position = UDim2.new(0.5, 0, 0.5, 0)
galaxyArmB.BackgroundColor3 = Color3.fromRGB(220, 95, 255)
galaxyArmB.BackgroundTransparency = 0.80
galaxyArmB.BorderSizePixel = 0
galaxyArmB.ZIndex = 10
galaxyArmB.Parent = galaxyCenterHolder

local galArmBC = Instance.new("UICorner")
galArmBC.CornerRadius = UDim.new(1, 0)
galArmBC.Parent = galaxyArmB

local galaxyCore = Instance.new("Frame")
galaxyCore.Size = UDim2.new(0, 56, 0, 56)
galaxyCore.AnchorPoint = Vector2.new(0.5, 0.5)
galaxyCore.Position = UDim2.new(0.5, 0, 0.5, 0)
galaxyCore.BackgroundColor3 = Color3.fromRGB(245, 210, 255)
galaxyCore.BackgroundTransparency = 0.55
galaxyCore.BorderSizePixel = 0
galaxyCore.ZIndex = 10
galaxyCore.Parent = galaxyCenterHolder

local galCoreC = Instance.new("UICorner")
galCoreC.CornerRadius = UDim.new(1, 0)
galCoreC.Parent = galaxyCore

local mainBgOverlay = Instance.new("Frame")
mainBgOverlay.Size = UDim2.new(1, 0, 1, 0)
mainBgOverlay.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
mainBgOverlay.BackgroundTransparency = 1
mainBgOverlay.BorderSizePixel = 0
mainBgOverlay.ZIndex = 10
mainBgOverlay.Parent = mainFrame

local mainBgGradient = Instance.new("UIGradient")
mainBgGradient.Color = ColorSequence.new{
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
}
mainBgGradient.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0.0, 0.72),
	NumberSequenceKeypoint.new(0.5, 0.88),
	NumberSequenceKeypoint.new(1.0, 0.65)
})
mainBgGradient.Rotation = 90
mainBgGradient.Parent = mainBgOverlay

local imgLoadStatusText = "กำลังโหลดรูป..."

local function preloadAndCheckImage(assetStr)
	imgLoadStatusText = "กำลังโหลด: " .. tostring(assetStr)
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({mainBgImage})
		end)
		task.wait(0.35)
		if mainBgImage.IsLoaded then
			imgLoadStatusText = "โหลดสำเร็จ (IsLoaded = true)"
		else
			imgLoadStatusText = "ยังไม่โหลดหรือรอระบบ (IsLoaded = false)"
		end
	end)
end

local function applyCustomUIImage()
	local asset = normalizeAssetId(Config.UIImageId)
	Config.UIImageId = asset
	mainBgImage.Image = asset
	mainBgImage.ImageTransparency = math.clamp(Config.UIImageTransparency, 0, 0.85)
	m7BgImg.Image = asset
	preloadAndCheckImage(asset)
end
applyCustomUIImage()

-- เอฟเฟกต์ดวงดาวบีบ/พุ่งออกจากพื้นหลัง GUI (Starburst Effect)
local starburstHolder = Instance.new("Frame")
starburstHolder.Name = randomName()
starburstHolder.Size = UDim2.new(1, 0, 1, 0)
starburstHolder.BackgroundTransparency = 1
starburstHolder.BorderSizePixel = 0
starburstHolder.ClipsDescendants = true
starburstHolder.Visible = Config.UIStarburst
starburstHolder.ZIndex = 10
starburstHolder.Parent = mainFrame

local starParticles = {}

local function createStarburstParticles(parentFrame, count)
	for i = 1, count do
		local star = Instance.new("Frame")
		star.Name = randomName()
		star.AnchorPoint = Vector2.new(0.5, 0.5)
		star.Position = UDim2.new(0.5, 0, 0.5, 0)
		star.Size = UDim2.new(0, 4, 0, 4)
		star.BackgroundColor3 = (i % 3 == 0) and Color3.fromRGB(255, 230, 125)
			or ((i % 2 == 0) and Color3.fromRGB(130, 225, 255) or Color3.fromRGB(255, 255, 255))
		star.BackgroundTransparency = 0.2
		star.BorderSizePixel = 0
		star.Rotation = math.random(0, 360)
		star.ZIndex = 10
		star.Parent = parentFrame

		local sCorner = Instance.new("UICorner")
		sCorner.CornerRadius = UDim.new(1, 0)
		sCorner.Parent = star

		local spikeH = Instance.new("Frame")
		spikeH.AnchorPoint = Vector2.new(0.5, 0.5)
		spikeH.Position = UDim2.new(0.5, 0, 0.5, 0)
		spikeH.Size = UDim2.new(2.2, 0, 0.45, 0)
		spikeH.BackgroundColor3 = star.BackgroundColor3
		spikeH.BackgroundTransparency = 0.35
		spikeH.BorderSizePixel = 0
		spikeH.ZIndex = 10
		spikeH.Parent = star

		local spHC = Instance.new("UICorner")
		spHC.CornerRadius = UDim.new(1, 0)
		spHC.Parent = spikeH

		local angle = (math.pi * 2 / count) * i + (math.random(-15, 15) * 0.01)
		table.insert(starParticles, {
			Frame = star,
			Angle = angle,
			Phase = (i / count) + (math.random(0, 20) * 0.01),
			Speed = math.random(28, 44) * 0.01,
			MaxSize = math.random(6, 11)
		})
	end
end

createStarburstParticles(starburstHolder, 24)

-- เอฟเฟกต์ประกายระยิบระยับ (Sparkle Dust)
local sparkleHolder = Instance.new("Frame")
sparkleHolder.Name = randomName()
sparkleHolder.Size = UDim2.new(1, 0, 1, 0)
sparkleHolder.BackgroundTransparency = 1
sparkleHolder.BorderSizePixel = 0
sparkleHolder.ClipsDescendants = true
sparkleHolder.Visible = Config.UISparkles
sparkleHolder.ZIndex = 13
sparkleHolder.Parent = mainFrame

local sparkleItems = {}
for i = 1, 22 do
	local sp = Instance.new("Frame")
	sp.AnchorPoint = Vector2.new(0.5, 0.5)
	sp.Position = UDim2.new(math.random(5, 95) * 0.01, 0, math.random(5, 95) * 0.01, 0)
	sp.Size = UDim2.new(0, 5, 0, 5)
	sp.Rotation = 45
	sp.BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(140, 240, 255) or Color3.fromRGB(255, 220, 120)
	sp.BackgroundTransparency = 0.4
	sp.BorderSizePixel = 0
	sp.ZIndex = 13
	sp.Parent = sparkleHolder

	local spC = Instance.new("UICorner")
	spC.CornerRadius = UDim.new(0, 2)
	spC.Parent = sp

	table.insert(sparkleItems, {
		Frame = sp,
		Phase = math.random() * math.pi * 2,
		Freq = math.random(22, 48) * 0.1,
		BaseX = math.random(6, 94) * 0.01,
		BaseY = math.random(6, 94) * 0.01
	})
end

-- เอฟเฟกต์เส้นกลุ่มดาวเชื่อมต่อกัน (Constellation Web)
local constellationHolder = Instance.new("Frame")
constellationHolder.Name = randomName()
constellationHolder.Size = UDim2.new(1, 0, 1, 0)
constellationHolder.BackgroundTransparency = 1
constellationHolder.BorderSizePixel = 0
constellationHolder.ClipsDescendants = true
constellationHolder.Visible = Config.UIConstellation
constellationHolder.ZIndex = 10
constellationHolder.Parent = mainFrame

local constNodes = {}
for i = 1, 8 do
	local node = Instance.new("Frame")
	node.AnchorPoint = Vector2.new(0.5, 0.5)
	node.Size = UDim2.new(0, 5, 0, 5)
	node.BackgroundColor3 = Color3.fromRGB(130, 235, 255)
	node.BackgroundTransparency = 0.25
	node.BorderSizePixel = 0
	node.ZIndex = 10
	node.Parent = constellationHolder

	local nc = Instance.new("UICorner")
	nc.CornerRadius = UDim.new(1, 0)
	nc.Parent = node

	table.insert(constNodes, {
		Frame = node,
		X = math.random(12, 88) * 0.01,
		Y = math.random(12, 88) * 0.01,
		Vx = (math.random(-15, 15)) * 0.004,
		Vy = (math.random(-15, 15)) * 0.004
	})
end

local constLinks = {}
for i = 1, #constNodes do
	local nextIdx = (i % #constNodes) + 1
	local link = Instance.new("Frame")
	link.AnchorPoint = Vector2.new(0.5, 0.5)
	link.BackgroundColor3 = Color3.fromRGB(145, 195, 255)
	link.BackgroundTransparency = 0.72
	link.BorderSizePixel = 0
	link.ZIndex = 10
	link.Parent = constellationHolder
	table.insert(constLinks, {
		Frame = link,
		A = constNodes[i],
		B = constNodes[nextIdx]
	})
end

-- เอฟเฟกต์ฝนดาวตก / แสงดิ่ง (Neon Rain)
local rainHolder = Instance.new("Frame")
rainHolder.Name = randomName()
rainHolder.Size = UDim2.new(1, 0, 1, 0)
rainHolder.BackgroundTransparency = 1
rainHolder.BorderSizePixel = 0
rainHolder.ClipsDescendants = true
rainHolder.Visible = Config.UIRainParticles
rainHolder.ZIndex = 10
rainHolder.Parent = mainFrame

local rainDrops = {}
for i = 1, 18 do
	local drop = Instance.new("Frame")
	drop.AnchorPoint = Vector2.new(0.5, 0.5)
	drop.Position = UDim2.new(math.random(4, 96) * 0.01, 0, math.random() * 1.0, 0)
	drop.Size = UDim2.new(0, 2, 0, math.random(14, 28))
	drop.BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(95, 235, 255) or Color3.fromRGB(220, 120, 255)
	drop.BackgroundTransparency = 0.55
	drop.BorderSizePixel = 0
	drop.ZIndex = 10
	drop.Parent = rainHolder

	local dc = Instance.new("UICorner")
	dc.CornerRadius = UDim.new(1, 0)
	dc.Parent = drop

	table.insert(rainDrops, {
		Frame = drop,
		X = math.random(4, 96) * 0.01,
		Y = math.random(),
		Speed = math.random(45, 95) * 0.01
	})
end

-- เอฟเฟกต์เส้นสแกนเลเซอร์วิ่งผ่าน GUI (Scanline Sweep)
local scanlineHolder = Instance.new("Frame")
scanlineHolder.Name = randomName()
scanlineHolder.Size = UDim2.new(1, 0, 1, 0)
scanlineHolder.BackgroundTransparency = 1
scanlineHolder.BorderSizePixel = 0
scanlineHolder.ClipsDescendants = true
scanlineHolder.Visible = Config.UIScanline
scanlineHolder.ZIndex = 13
scanlineHolder.Parent = mainFrame

local scanBeam = Instance.new("Frame")
scanBeam.Size = UDim2.new(1, 0, 0, 18)
scanBeam.Position = UDim2.new(0, 0, 0, 0)
scanBeam.BackgroundColor3 = Color3.fromRGB(115, 235, 255)
scanBeam.BackgroundTransparency = 0.72
scanBeam.BorderSizePixel = 0
scanBeam.ZIndex = 13
scanBeam.Parent = scanlineHolder

local scanGrad = Instance.new("UIGradient")
scanGrad.Rotation = 90
scanGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0.0, 1.0),
	NumberSequenceKeypoint.new(0.5, 0.25),
	NumberSequenceKeypoint.new(1.0, 1.0)
})
scanGrad.Parent = scanBeam

-- ระบบเอฟเฟกต์สายฟ้าตาม GUI (Lightning Bolts Overlay)
local lightningHolder = Instance.new("Frame")
lightningHolder.Name = randomName()
lightningHolder.Size = UDim2.new(1, 0, 1, 0)
lightningHolder.BackgroundTransparency = 1
lightningHolder.BorderSizePixel = 0
lightningHolder.ClipsDescendants = true
lightningHolder.Visible = Config.UILightningEffect
lightningHolder.ZIndex = 14
lightningHolder.Parent = mainFrame

local lightningBolts = {}
local SEGMENTS_PER_BOLT = 6

for b = 1, 5 do
	local segs = {}
	for s = 1, SEGMENTS_PER_BOLT do
		local seg = Instance.new("Frame")
		seg.AnchorPoint = Vector2.new(0.5, 0.5)
		seg.BackgroundColor3 = (b % 2 == 0) and Color3.fromRGB(130, 235, 255) or Color3.fromRGB(235, 190, 255)
		seg.BackgroundTransparency = 1
		seg.BorderSizePixel = 0
		seg.ZIndex = 14
		seg.Parent = lightningHolder

		local sc = Instance.new("UICorner")
		sc.CornerRadius = UDim.new(1, 0)
		sc.Parent = seg
		table.insert(segs, seg)
	end
	table.insert(lightningBolts, {
		Segments = segs,
		Timer = math.random() * 0.4,
		Life = 0
	})
end

local function drawLightningBolt(boltData)
	local w = math.max(mainFrame.AbsoluteSize.X, 260)
	local h = math.max(mainFrame.AbsoluteSize.Y, 360)
	local startX = math.random(24, w - 24)
	local startY = math.random(18, h - 18)
	local angle = math.random() * math.pi * 2
	local stepLen = math.random(16, 26)
	local curX, curY = startX, startY

	for i, seg in ipairs(boltData.Segments) do
		local jitter = (math.random() - 0.5) * 0.85
		local nextX = math.clamp(curX + math.cos(angle + jitter) * stepLen, 8, w - 8)
		local nextY = math.clamp(curY + math.sin(angle + jitter) * stepLen, 8, h - 8)

		local dx = nextX - curX
		local dy = nextY - curY
		local dist = math.max(math.sqrt(dx * dx + dy * dy), 2)
		local midX = (curX + nextX) * 0.5
		local midY = (curY + nextY) * 0.5
		local deg = math.deg(math.atan2(dy, dx))

		seg.Position = UDim2.new(0, midX, 0, midY)
		seg.Size = UDim2.new(0, dist, 0, (i == 1 and 2.5 or 1.8))
		seg.Rotation = deg
		local rawTransp = 0.08 + (i * 0.06)
		seg.BackgroundTransparency = math.clamp(1 - ((1 - rawTransp) * math.min(Config.UIEffectIntensity, 1.35)), 0.02, 0.95)

		curX, curY = nextX, nextY
	end
end

local function hideLightningBolt(boltData)
	for _, seg in ipairs(boltData.Segments) do
		seg.BackgroundTransparency = 1
	end
end

local header = Instance.new("Frame")
header.Size = UDim2.new(1, -16, 0, 58)
header.Position = UDim2.new(0, 8, 0, 8)
header.BackgroundColor3 = Color3.fromRGB(20, 11, 24)
header.BackgroundTransparency = 0.42
header.BorderSizePixel = 0
header.ZIndex = 11
header.Parent = mainFrame

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 16)
headerCorner.Parent = header

local headerStroke = Instance.new("UIStroke")
headerStroke.Color = Color3.fromRGB(255, 65, 105)
headerStroke.Thickness = 1.2
headerStroke.Transparency = 0.35
headerStroke.Parent = header

local headerAccentBar = Instance.new("Frame")
headerAccentBar.Size = UDim2.new(0, 5, 0, 30)
headerAccentBar.Position = UDim2.new(0, 12, 0.5, -15)
headerAccentBar.BackgroundColor3 = Config.UIAccentColor
headerAccentBar.BorderSizePixel = 0
headerAccentBar.ZIndex = 12
headerAccentBar.Parent = header

local headerAccentCorner = Instance.new("UICorner")
headerAccentCorner.CornerRadius = UDim.new(1, 0)
headerAccentCorner.Parent = headerAccentBar

local headerLine = Instance.new("Frame")
headerLine.Size = UDim2.new(1, -24, 0, 1.5)
headerLine.Position = UDim2.new(0, 12, 1, -2)
headerLine.BackgroundColor3 = Config.UIAccentColor
headerLine.BackgroundTransparency = 0.35
headerLine.BorderSizePixel = 0
headerLine.ZIndex = 12
headerLine.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0.42, 0, 1, 0)
title.Position = UDim2.new(0, 24, 0, 0)
title.BackgroundTransparency = 1
title.Text = "⚡ ค่ายM7 | v9.0"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
styleTextLabel(title, 15, true)
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 12
title.Parent = header

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 28, 0, 28)
minimizeBtn.Position = UDim2.new(1, -35, 0.5, -14)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(48, 24, 46)
minimizeBtn.BackgroundTransparency = 0.15
minimizeBtn.Text = "-"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.TextSize = 19
minimizeBtn.AutoButtonColor = false
minimizeBtn.ZIndex = 12
minimizeBtn.Parent = header

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 8)
minCorner.Parent = minimizeBtn

local resetAllBtn = Instance.new("TextButton")
resetAllBtn.Size = UDim2.new(0, 28, 0, 28)
resetAllBtn.Position = UDim2.new(1, -67, 0.5, -14)
resetAllBtn.BackgroundColor3 = Color3.fromRGB(232, 42, 74)
resetAllBtn.Text = "X"
resetAllBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
resetAllBtn.Font = Enum.Font.GothamBlack
resetAllBtn.TextSize = 13
resetAllBtn.AutoButtonColor = false
resetAllBtn.ZIndex = 12
resetAllBtn.Parent = header

local resetCorner = Instance.new("UICorner")
resetCorner.CornerRadius = UDim.new(0, 8)
resetCorner.Parent = resetAllBtn

local guiSettingsBtn = Instance.new("TextButton")
guiSettingsBtn.Name = randomName()
guiSettingsBtn.Size = UDim2.new(0, 30, 0, 28)
guiSettingsBtn.Position = UDim2.new(1, -101, 0.5, -14)
guiSettingsBtn.BackgroundColor3 = Color3.fromRGB(72, 34, 124)
guiSettingsBtn.BackgroundTransparency = 0.1
guiSettingsBtn.Text = "⚙"
guiSettingsBtn.TextColor3 = Color3.fromRGB(165, 240, 255)
guiSettingsBtn.Font = Enum.Font.GothamBlack
guiSettingsBtn.TextSize = 15
guiSettingsBtn.AutoButtonColor = false
guiSettingsBtn.ZIndex = 12
guiSettingsBtn.Parent = header

local guiSettingsCorner = Instance.new("UICorner")
guiSettingsCorner.CornerRadius = UDim.new(0, 8)
guiSettingsCorner.Parent = guiSettingsBtn

local guiSettingsStroke = Instance.new("UIStroke")
guiSettingsStroke.Color = Color3.fromRGB(125, 225, 255)
guiSettingsStroke.Thickness = 1.2
guiSettingsStroke.Parent = guiSettingsBtn

local cameraModeButton = Instance.new("TextButton")
cameraModeButton.Size = UDim2.new(0, 62, 0, 28)
cameraModeButton.Position = UDim2.new(1, -167, 0.5, -14)
cameraModeButton.BackgroundColor3 = Color3.fromRGB(48, 24, 46)
cameraModeButton.BackgroundTransparency = 0.15
cameraModeButton.Text = "มุมมอง: 3P"
cameraModeButton.TextColor3 = Color3.fromRGB(250, 238, 248)
cameraModeButton.Font = Enum.Font.GothamBold
cameraModeButton.TextSize = 10
cameraModeButton.AutoButtonColor = false
cameraModeButton.ZIndex = 12
cameraModeButton.Parent = header

local cameraModeCorner = Instance.new("UICorner")
cameraModeCorner.CornerRadius = UDim.new(0, 8)
cameraModeCorner.Parent = cameraModeButton

local firstPersonEnabled = false
cameraModeButton.MouseButton1Click:Connect(function()
	firstPersonEnabled = not firstPersonEnabled
	if firstPersonEnabled then
		player.CameraMode = Enum.CameraMode.LockFirstPerson
		cameraModeButton.Text = "มุมมอง: 1P"
		cameraModeButton.BackgroundColor3 = Color3.fromRGB(232, 42, 74)
	else
		player.CameraMode = Enum.CameraMode.Classic
		player.CameraMinZoomDistance = 0.5
		player.CameraMaxZoomDistance = 128
		cameraModeButton.Text = "มุมมอง: 3P"
		cameraModeButton.BackgroundColor3 = Color3.fromRGB(48, 24, 46)
	end
end)

local statusBar = Instance.new("Frame")
statusBar.Size = UDim2.new(1, -24, 0, 38)
statusBar.Position = UDim2.new(0, 12, 0, 72)
statusBar.BackgroundColor3 = Color3.fromRGB(18, 11, 22)
statusBar.BackgroundTransparency = 0.45
statusBar.BorderSizePixel = 0
statusBar.ZIndex = 11
statusBar.Parent = mainFrame

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(0, 12)
statusCorner.Parent = statusBar

local statusStroke = Instance.new("UIStroke")
statusStroke.Color = Color3.fromRGB(255, 65, 105)
statusStroke.Thickness = 1.1
statusStroke.Transparency = 0.35
statusStroke.Parent = statusBar

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.68, -8, 1, 0)
statusLabel.Position = UDim2.new(0, 10, 0, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "⚡ v9.0 GUI Studio พร้อม"
statusLabel.TextColor3 = Color3.fromRGB(150, 235, 255)
styleTextLabel(statusLabel, 10.5, true)
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.TextTruncate = Enum.TextTruncate.AtEnd
statusLabel.ZIndex = 12
statusLabel.Parent = statusBar

local clockPill = Instance.new("Frame")
clockPill.Size = UDim2.new(0, 96, 0, 24)
clockPill.Position = UDim2.new(1, -104, 0.5, -12)
clockPill.BackgroundColor3 = Color3.fromRGB(46, 16, 34)
clockPill.BackgroundTransparency = 0.22
clockPill.BorderSizePixel = 0
clockPill.ZIndex = 12
clockPill.Parent = statusBar

local clockCorner = Instance.new("UICorner")
clockCorner.CornerRadius = UDim.new(0, 8)
clockCorner.Parent = clockPill

local clockStroke = Instance.new("UIStroke")
clockStroke.Color = Color3.fromRGB(255, 65, 100)
clockStroke.Thickness = 1
clockStroke.Transparency = 0.3
clockStroke.Parent = clockPill

local clockLabel = Instance.new("TextLabel")
clockLabel.Size = UDim2.new(1, 0, 1, 0)
clockLabel.BackgroundTransparency = 1
clockLabel.Text = "🕒 00:00:00"
clockLabel.TextColor3 = Color3.fromRGB(255, 232, 238)
styleTextLabel(clockLabel, 10.5, true)
clockLabel.ZIndex = 13
clockLabel.Parent = clockPill

local scrollContainer = Instance.new("ScrollingFrame")
scrollContainer.Size = UDim2.new(1, 0, 1, -118)
scrollContainer.Position = UDim2.new(0, 0, 0, 116)
scrollContainer.BackgroundTransparency = 1
scrollContainer.BorderSizePixel = 0
scrollContainer.ScrollBarThickness = 4
scrollContainer.ScrollBarImageColor3 = Config.UIAccentColor
scrollContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollContainer.ZIndex = 11
scrollContainer.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scrollContainer

local listPadding = Instance.new("UIPadding")
listPadding.PaddingTop = UDim.new(0, 4)
listPadding.PaddingBottom = UDim.new(0, 22)
listPadding.Parent = scrollContainer

-- ==========================================
-- 7. หน้าต่างป๊อปอัปย่อย + ป๊อปอัปตั้งค่า GUI แบบปุ่มเลื่อนตกแต่งอิสระ (GUI STUDIO POPUP)
-- ==========================================
local subPopups = {}
local refreshPlayerWhitelistUI
local refreshGuiStudioSync
local teamSearchQuery = ""

local function closeAllPopupsExcept(activePopup)
	for _, p in ipairs(subPopups) do
		if p ~= activePopup then
			p.Visible = false
		end
	end
end

local function positionPopupSmart(popup)
	local vp = camera.ViewportSize
	local mainAbsPos = mainFrame.AbsolutePosition
	local mainAbsSize = mainFrame.AbsoluteSize
	local popWidth = popup.AbsoluteSize.X > 0 and popup.AbsoluteSize.X or popup.Size.X.Offset
	local popHeight = popup.AbsoluteSize.Y > 0 and popup.AbsoluteSize.Y or popup.Size.Y.Offset

	local targetX = mainAbsPos.X + mainAbsSize.X + 12
	if targetX + popWidth > vp.X - 10 then
		targetX = math.max(10, mainAbsPos.X - popWidth - 12)
	end

	local targetY = math.clamp(mainAbsPos.Y, 10, math.max(10, vp.Y - popHeight - 10))
	popup.Position = UDim2.new(0, targetX, 0, targetY)
end

local function createPopupBase(popupTitleText, height, width)
	local popup = Instance.new("Frame")
	popup.Name = randomName()
	popup.Size = UDim2.new(0, width or 312, 0, height)
	popup.Position = UDim2.new(0.04, 422, 0.10, 0)
	popup.BackgroundColor3 = Color3.fromRGB(14, 10, 20)
	popup.BorderSizePixel = 0
	popup.Visible = false
	popup.Active = true
	popup.ClipsDescendants = true
	popup.ZIndex = 15
	popup.Parent = screenGui
	makeDraggable(popup)

	local pCorner = Instance.new("UICorner")
	pCorner.CornerRadius = UDim.new(0, 18)
	pCorner.Parent = popup

	local pStroke = Instance.new("UIStroke")
	pStroke.Color = Config.UIAccentColor
	pStroke.Thickness = 2.2
	pStroke.Parent = popup

	local pBgImg = Instance.new("ImageLabel")
	pBgImg.Size = UDim2.new(1, 0, 1, 0)
	pBgImg.BackgroundTransparency = 1
	pBgImg.Image = DEFAULT_BG_ASSET
	pBgImg.ImageTransparency = 0.05
	pBgImg.ScaleType = Enum.ScaleType.Crop
	pBgImg.ZIndex = 15
	pBgImg.Parent = popup

	local pHeader = Instance.new("Frame")
	pHeader.Size = UDim2.new(1, 0, 0, 44)
	pHeader.BackgroundColor3 = Color3.fromRGB(24, 14, 28)
	pHeader.BackgroundTransparency = 0.35
	pHeader.BorderSizePixel = 0
	pHeader.ZIndex = 16
	pHeader.Parent = popup

	local pTitle = Instance.new("TextLabel")
	pTitle.Size = UDim2.new(0.82, 0, 1, 0)
	pTitle.Position = UDim2.new(0, 14, 0, 0)
	pTitle.BackgroundTransparency = 1
	pTitle.Text = popupTitleText
	pTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	styleTextLabel(pTitle, 12, true)
	pTitle.TextXAlignment = Enum.TextXAlignment.Left
	pTitle.ZIndex = 17
	pTitle.Parent = pHeader

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 26, 0, 26)
	closeBtn.Position = UDim2.new(1, -35, 0.5, -13)
	closeBtn.BackgroundColor3 = Color3.fromRGB(228, 46, 78)
	closeBtn.Text = "X"
	closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 12
	closeBtn.AutoButtonColor = false
	closeBtn.ZIndex = 17
	closeBtn.Parent = pHeader

	local cCorner = Instance.new("UICorner")
	cCorner.CornerRadius = UDim.new(0, 8)
	cCorner.Parent = closeBtn

	closeBtn.MouseButton1Click:Connect(function()
		popup.Visible = false
	end)

	table.insert(subPopups, popup)
	return popup
end

-- หน้าต่างป๊อปอัปตั้งค่า GUI & เอฟเฟกต์ตกแต่งแบบปุ่มเลื่อน (GUI Studio Popup)
local guiStudioPopup = createPopupBase("⚙ ตั้งค่า GUI & เอฟเฟกต์อิสระ", 540, 340)

local guiStudioBanner = Instance.new("TextLabel")
guiStudioBanner.Size = UDim2.new(1, -16, 0, 28)
guiStudioBanner.Position = UDim2.new(0, 8, 0, 48)
guiStudioBanner.BackgroundColor3 = Color3.fromRGB(24, 15, 38)
guiStudioBanner.BackgroundTransparency = 0.25
guiStudioBanner.Text = "✦ เลื่อนปุ่มไหน = เพิ่ม/ลดเอฟเฟกต์ตกแต่ง GUI ทันที!"
guiStudioBanner.TextColor3 = Color3.fromRGB(150, 240, 255)
styleTextLabel(guiStudioBanner, 10.5, true)
guiStudioBanner.ZIndex = 17
guiStudioBanner.Parent = guiStudioPopup

local gsBannerCorner = Instance.new("UICorner")
gsBannerCorner.CornerRadius = UDim.new(0, 8)
gsBannerCorner.Parent = guiStudioBanner

local guiStudioScroll = Instance.new("ScrollingFrame")
guiStudioScroll.Size = UDim2.new(1, -14, 1, -84)
guiStudioScroll.Position = UDim2.new(0, 7, 0, 80)
guiStudioScroll.BackgroundTransparency = 1
guiStudioScroll.BorderSizePixel = 0
guiStudioScroll.ScrollBarThickness = 4
guiStudioScroll.ScrollBarImageColor3 = Color3.fromRGB(125, 225, 255)
guiStudioScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
guiStudioScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
guiStudioScroll.ZIndex = 16
guiStudioScroll.Parent = guiStudioPopup

local gsLayout = Instance.new("UIListLayout")
gsLayout.Padding = UDim.new(0, 7)
gsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
gsLayout.SortOrder = Enum.SortOrder.LayoutOrder
gsLayout.Parent = guiStudioScroll

local gsOrder = 0
local function nextGsOrder()
	gsOrder += 1
	return gsOrder
end

local gsToggleSyncList = {}
local gsSliderSyncList = {}

local function addStudioSection(titleTxt)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, -6, 0, 24)
	f.BackgroundTransparency = 1
	f.LayoutOrder = nextGsOrder()
	f.ZIndex = 17
	f.Parent = guiStudioScroll

	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 1, 0)
	l.BackgroundTransparency = 1
	l.Text = titleTxt
	l.TextColor3 = Color3.fromRGB(255, 215, 115)
	styleTextLabel(l, 11, true)
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.ZIndex = 18
	l.Parent = f

	local line = Instance.new("Frame")
	line.Size = UDim2.new(1, 0, 0, 1)
	line.Position = UDim2.new(0, 0, 1, -1)
	line.BackgroundColor3 = Color3.fromRGB(130, 225, 255)
	line.BackgroundTransparency = 0.55
	line.BorderSizePixel = 0
	line.ZIndex = 17
	line.Parent = f
end

local function addStudioSlideSwitch(labelText, getValueFn, onToggleFn)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 42)
	row.BackgroundColor3 = Color3.fromRGB(22, 13, 30)
	row.BackgroundTransparency = 0.32
	row.LayoutOrder = nextGsOrder()
	row.ZIndex = 17
	row.Parent = guiStudioScroll

	local rc = Instance.new("UICorner")
	rc.CornerRadius = UDim.new(0, 10)
	rc.Parent = row

	local rs = Instance.new("UIStroke")
	rs.Color = Color3.fromRGB(125, 210, 255)
	rs.Thickness = 1
	rs.Transparency = 0.5
	rs.Parent = row

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.72, 0, 1, 0)
	lbl.Position = UDim2.new(0, 11, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = Color3.fromRGB(255, 250, 255)
	styleTextLabel(lbl, 11, false)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.ZIndex = 18
	lbl.Parent = row

	local slideTrack = Instance.new("TextButton")
	slideTrack.Size = UDim2.new(0, 50, 0, 24)
	slideTrack.Position = UDim2.new(1, -58, 0.5, -12)
	slideTrack.BackgroundColor3 = Color3.fromRGB(52, 36, 66)
	slideTrack.Text = ""
	slideTrack.AutoButtonColor = false
	slideTrack.ZIndex = 18
	slideTrack.Parent = row

	local stc = Instance.new("UICorner")
	stc.CornerRadius = UDim.new(1, 0)
	stc.Parent = slideTrack

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = UDim2.new(0, 3, 0.5, -9)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.ZIndex = 19
	knob.Parent = slideTrack

	local kc = Instance.new("UICorner")
	kc.CornerRadius = UDim.new(1, 0)
	kc.Parent = knob

	local function applyVisual(isOn, instant)
		local targetPos = isOn and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
		local targetCol = isOn and Color3.fromRGB(110, 215, 255) or Color3.fromRGB(52, 36, 66)
		if instant then
			knob.Position = targetPos
			slideTrack.BackgroundColor3 = targetCol
		else
			TweenService:Create(knob, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = targetPos}):Play()
			TweenService:Create(slideTrack, TweenInfo.new(0.14), {BackgroundColor3 = targetCol}):Play()
		end
	end

	local function setState(nextVal, instant)
		onToggleFn(nextVal)
		applyVisual(nextVal, instant)
		saveConfigNow()
	end

	slideTrack.MouseButton1Click:Connect(function()
		setState(not getValueFn(), false)
	end)

	local draggingSlide = false
	slideTrack.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingSlide = true
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if draggingSlide and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local relX = (input.Position.X - slideTrack.AbsolutePosition.X) / math.max(slideTrack.AbsoluteSize.X, 1)
			local nextVal = relX >= 0.5
			if nextVal ~= getValueFn() then
				setState(nextVal, false)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			draggingSlide = false
		end
	end)

	table.insert(gsToggleSyncList, function()
		applyVisual(getValueFn(), true)
	end)

	applyVisual(getValueFn(), true)
end

local function addStudioSlider(prefix, minV, maxV, getValFn, isFloat, onSetFn)
	local box = Instance.new("Frame")
	box.Size = UDim2.new(1, -6, 0, 52)
	box.BackgroundColor3 = Color3.fromRGB(22, 13, 30)
	box.BackgroundTransparency = 0.32
	box.LayoutOrder = nextGsOrder()
	box.ZIndex = 17
	box.Parent = guiStudioScroll

	local bc = Instance.new("UICorner")
	bc.CornerRadius = UDim.new(0, 10)
	bc.Parent = box

	local bs = Instance.new("UIStroke")
	bs.Color = Color3.fromRGB(125, 210, 255)
	bs.Thickness = 1
	bs.Transparency = 0.5
	bs.Parent = box

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -20, 0, 20)
	lbl.Position = UDim2.new(0, 10, 0, 4)
	lbl.BackgroundTransparency = 1
	lbl.TextColor3 = Color3.fromRGB(255, 250, 255)
	styleTextLabel(lbl, 10.5, false)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 18
	lbl.Parent = box

	local track = Instance.new("TextButton")
	track.Size = UDim2.new(1, -20, 0, 10)
	track.Position = UDim2.new(0, 10, 0, 32)
	track.BackgroundColor3 = Color3.fromRGB(48, 30, 58)
	track.Text = ""
	track.AutoButtonColor = false
	track.ZIndex = 18
	track.Parent = box

	local tc = Instance.new("UICorner")
	tc.CornerRadius = UDim.new(1, 0)
	tc.Parent = track

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(110, 225, 255)
	fill.BorderSizePixel = 0
	fill.ZIndex = 19
	fill.Parent = track

	local fc = Instance.new("UICorner")
	fc.CornerRadius = UDim.new(1, 0)
	fc.Parent = fill

	local thumb = Instance.new("Frame")
	thumb.Size = UDim2.new(0, 14, 0, 14)
	thumb.AnchorPoint = Vector2.new(0.5, 0.5)
	thumb.Position = UDim2.new(0, 0, 0.5, 0)
	thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	thumb.BorderSizePixel = 0
	thumb.ZIndex = 20
	thumb.Parent = track

	local thc = Instance.new("UICorner")
	thc.CornerRadius = UDim.new(1, 0)
	thc.Parent = thumb

	local function syncSliderUI(val)
		local ratio = math.clamp((val - minV) / math.max(maxV - minV, 0.0001), 0, 1)
		fill.Size = UDim2.new(ratio, 0, 1, 0)
		thumb.Position = UDim2.new(ratio, 0, 0.5, 0)
		lbl.Text = prefix .. ": " .. (isFloat and string.format("%.2f", val) or tostring(val))
	end

	local dragging = false
	local function applyInput(input)
		local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local raw = minV + rel * (maxV - minV)
		local finalVal = isFloat and (math.floor(raw * 100 + 0.5) / 100) or math.floor(raw + 0.5)
		onSetFn(finalVal)
		syncSliderUI(finalVal)
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			applyInput(input)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			applyInput(input)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if dragging then
				dragging = false
				saveConfigNow()
			end
		end
	end)

	table.insert(gsSliderSyncList, function()
		syncSliderUI(getValFn())
	end)

	syncSliderUI(getValFn())
end

local function addStudioPresetButtons()
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 74)
	row.BackgroundColor3 = Color3.fromRGB(22, 13, 30)
	row.BackgroundTransparency = 0.32
	row.LayoutOrder = nextGsOrder()
	row.ZIndex = 17
	row.Parent = guiStudioScroll

	local rc = Instance.new("UICorner")
	rc.CornerRadius = UDim.new(0, 10)
	rc.Parent = row

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -16, 0, 20)
	lbl.Position = UDim2.new(0, 8, 0, 4)
	lbl.BackgroundTransparency = 1
	lbl.Text = "✦ เลือกชุดเอฟเฟกต์สำเร็จรูป (กดแล้วจัดเต็มทันที)"
	lbl.TextColor3 = Color3.fromRGB(155, 240, 255)
	styleTextLabel(lbl, 10.5, true)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 18
	lbl.Parent = row

	local presets = {
		{
			Name = "⚡ สายฟ้า+กาแล็กซี",
			Apply = function()
				Config.UILightningEffect = true
				Config.UIGalaxyCenter = true
				Config.UIStarburst = true
				Config.UISparkles = true
				Config.UIFireBorder = true
				Config.UIPrismGlow = true
				Config.UIPlasmaWave = false
				Config.UIConstellation = false
				Config.UIRainParticles = false
				Config.UIScanline = false
				Config.UIEffectIntensity = 1.25
			end
		},
		{
			Name = "🌌 จักรวาลดวงดาว",
			Apply = function()
				Config.UIGalaxyCenter = true
				Config.UIStarburst = true
				Config.UISparkles = true
				Config.UIConstellation = true
				Config.UIRainParticles = true
				Config.UIPlasmaWave = true
				Config.UILightningEffect = false
				Config.UIScanline = false
				Config.UIEffectIntensity = 1.15
			end
		},
		{
			Name = "🔥 ไซเบอร์นีออน",
			Apply = function()
				Config.UIFireBorder = true
				Config.UIPrismGlow = true
				Config.UIScanline = true
				Config.UILightningEffect = true
				Config.UIChromaticPulse = true
				Config.UIPlasmaWave = true
				Config.UIEffectIntensity = 1.35
			end
		},
		{
			Name = "✦ ปิดเอฟเฟกต์ทั้งหมด",
			Apply = function()
				Config.UILightningEffect = false
				Config.UIGalaxyCenter = false
				Config.UIStarburst = false
				Config.UISparkles = false
				Config.UIScanline = false
				Config.UIPlasmaWave = false
				Config.UIConstellation = false
				Config.UIPrismGlow = false
				Config.UIRainParticles = false
				Config.UIChromaticPulse = false
			end
		}
	}

	for idx, pItem in ipairs(presets) do
		local b = Instance.new("TextButton")
		local colIdx = (idx - 1) % 2
		local rowIdx = math.floor((idx - 1) / 2)
		b.Size = UDim2.new(0.475, 0, 0, 22)
		b.Position = UDim2.new(0.015 + colIdx * 0.495, 0, 0, 26 + rowIdx * 25)
		b.BackgroundColor3 = Color3.fromRGB(48, 26, 72)
		b.Text = pItem.Name
		b.TextColor3 = Color3.fromRGB(255, 250, 255)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10
		b.AutoButtonColor = false
		b.ZIndex = 18
		b.Parent = row

		local bc = Instance.new("UICorner")
		bc.CornerRadius = UDim.new(0, 7)
		bc.Parent = b

		b.MouseButton1Click:Connect(function()
			pItem.Apply()
			lightningHolder.Visible = Config.UILightningEffect
			galaxyCenterHolder.Visible = Config.UIGalaxyCenter
			starburstHolder.Visible = Config.UIStarburst
			sparkleHolder.Visible = Config.UISparkles
			scanlineHolder.Visible = Config.UIScanline
			plasmaWaveHolder.Visible = Config.UIPlasmaWave
			constellationHolder.Visible = Config.UIConstellation
			prismGlowHolder.Visible = Config.UIPrismGlow
			rainHolder.Visible = Config.UIRainParticles
			mainFireBorderGrad.Enabled = Config.UIFireBorder
			refreshGuiStudioSync()
			saveConfigNow()
		end)
	end
end

addStudioPresetButtons()

addStudioSection("⚡ เอฟเฟกต์ตกแต่ง GUI (เลื่อนปุ่มเพื่อเปิด/ปิดทันที)")

addStudioSlideSwitch("1. สายฟ้าแลบตาม GUI (Lightning)", function() return Config.UILightningEffect end, function(v)
	Config.UILightningEffect = v
	lightningHolder.Visible = v
end)

addStudioSlideSwitch("2. กาแล็กซีหมุนตรงกลาง (Galaxy Core)", function() return Config.UIGalaxyCenter end, function(v)
	Config.UIGalaxyCenter = v
	galaxyCenterHolder.Visible = v
end)

addStudioSlideSwitch("3. ดวงดาวพุ่งกระจาย (Starburst)", function() return Config.UIStarburst end, function(v)
	Config.UIStarburst = v
	starburstHolder.Visible = v
end)

addStudioSlideSwitch("4. ประกายระยิบระยับ (Sparkle Dust)", function() return Config.UISparkles end, function(v)
	Config.UISparkles = v
	sparkleHolder.Visible = v
end)

addStudioSlideSwitch("5. คลื่นแสงพลาสม่า (Plasma Wave)", function() return Config.UIPlasmaWave end, function(v)
	Config.UIPlasmaWave = v
	plasmaWaveHolder.Visible = v
end)

addStudioSlideSwitch("6. เส้นกลุ่มดาวเชื่อมต่อ (Constellation)", function() return Config.UIConstellation end, function(v)
	Config.UIConstellation = v
	constellationHolder.Visible = v
end)

addStudioSlideSwitch("7. กรอบเรืองแสงปริซึม (Prism Glow)", function() return Config.UIPrismGlow end, function(v)
	Config.UIPrismGlow = v
	prismGlowHolder.Visible = v
end)

addStudioSlideSwitch("8. ขอบไฟวิ่งรอบ GUI (Fire Border)", function() return Config.UIFireBorder end, function(v)
	Config.UIFireBorder = v
	mainFireBorderGrad.Enabled = v
end)

addStudioSlideSwitch("9. ลำแสงสแกนเลเซอร์ (Scanline)", function() return Config.UIScanline end, function(v)
	Config.UIScanline = v
	scanlineHolder.Visible = v
end)

addStudioSlideSwitch("10. ฝนแสงนีออนร่วง (Neon Rain)", function() return Config.UIRainParticles end, function(v)
	Config.UIRainParticles = v
	rainHolder.Visible = v
end)

addStudioSlideSwitch("11. ชีพจรสีรุ้งเรืองแสง (Chromatic Pulse)", function() return Config.UIChromaticPulse end, function(v)
	Config.UIChromaticPulse = v
end)

addStudioSection("🎛 ปรับแต่งความแรง, ความโค้ง & ขนาดหน้าต่าง GUI")

addStudioSlider("ความแรงของเอฟเฟกต์", 0.2, 2.0, function() return Config.UIEffectIntensity end, true, function(val)
	Config.UIEffectIntensity = val
end)

addStudioSlider("ความโค้งมุมหน้าต่าง GUI", 6, 36, function() return Config.UICornerRadius end, false, function(val)
	Config.UICornerRadius = val
	mainCorner.CornerRadius = UDim.new(0, val)
	prismInnerCorner.CornerRadius = UDim.new(0, math.max(4, val - 4))
end)

addStudioSlider("ความโปร่งใสรูปพื้นหลัง", 0.0, 0.80, function() return Config.UIImageTransparency end, true, function(val)
	Config.UIImageTransparency = val
	mainBgImage.ImageTransparency = val
end)

addStudioSlider("ขนาดหน้าต่าง GUI (Scale)", 0.75, 1.25, function() return Config.UIGuiScale end, true, function(val)
	Config.UIGuiScale = val
	mainUiScale.Scale = val
end)

refreshGuiStudioSync = function()
	for _, fn in ipairs(gsToggleSyncList) do
		fn()
	end
	for _, fn in ipairs(gsSliderSyncList) do
		fn()
	end
end

guiSettingsBtn.MouseButton1Click:Connect(function()
	local willShow = not guiStudioPopup.Visible
	closeAllPopupsExcept(guiStudioPopup)
	if willShow then
		refreshGuiStudioSync()
		guiStudioPopup.Visible = true
		positionPopupSmart(guiStudioPopup)
	else
		guiStudioPopup.Visible = false
	end
end)

local function createSearchBox(parent, yPos, placeholderText, onChanged)
	local box = Instance.new("TextBox")
	box.Size = UDim2.new(1, -16, 0, 28)
	box.Position = UDim2.new(0, 8, 0, yPos)
	box.BackgroundColor3 = Color3.fromRGB(24, 17, 32)
	box.BackgroundTransparency = 0.25
	box.Text = ""
	box.PlaceholderText = placeholderText
	box.PlaceholderColor3 = Color3.fromRGB(175, 148, 166)
	box.TextColor3 = Color3.fromRGB(255, 250, 255)
	box.Font = Enum.Font.GothamMedium
	box.TextSize = 11
	box.ClearTextOnFocus = false
	box.ZIndex = 17
	box.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = box

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(130, 48, 74)
	stroke.Thickness = 1
	stroke.Parent = box

	box:GetPropertyChangedSignal("Text"):Connect(function()
		onChanged(string.lower(box.Text))
	end)

	return box
end

local function createColorPickerPopup(titleText, onSelect)
	local popup = createPopupBase(titleText, 342, 304)

	local listFrame = Instance.new("ScrollingFrame")
	listFrame.Size = UDim2.new(1, -16, 1, -54)
	listFrame.Position = UDim2.new(0, 8, 0, 48)
	listFrame.BackgroundTransparency = 1
	listFrame.BorderSizePixel = 0
	listFrame.ScrollBarThickness = 3
	listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	listFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
	listFrame.ZIndex = 16
	listFrame.Parent = popup

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.Parent = listFrame

	for _, item in ipairs(ColorPalette) do
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, -6, 0, 34)
		btn.BackgroundColor3 = Color3.fromRGB(26, 18, 34)
		btn.BackgroundTransparency = 0.28
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.ZIndex = 17
		btn.Parent = listFrame

		local bCorner = Instance.new("UICorner")
		bCorner.CornerRadius = UDim.new(0, 9)
		bCorner.Parent = btn

		local dot = Instance.new("Frame")
		dot.Size = UDim2.new(0, 18, 0, 18)
		dot.Position = UDim2.new(0, 10, 0.5, -9)
		dot.BackgroundColor3 = item.Color
		dot.ZIndex = 18
		dot.Parent = btn

		local dCorner = Instance.new("UICorner")
		dCorner.CornerRadius = UDim.new(1, 0)
		dCorner.Parent = dot

		if item.IsRainbow then
			local rbGrad = Instance.new("UIGradient")
			rbGrad.Color = ColorSequence.new{
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 50, 50)),
				ColorSequenceKeypoint.new(0.33, Color3.fromRGB(50, 255, 80)),
				ColorSequenceKeypoint.new(0.66, Color3.fromRGB(50, 150, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 50, 220))
			}
			rbGrad.Parent = dot
		end

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -40, 1, 0)
		lbl.Position = UDim2.new(0, 36, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = item.Name
		lbl.TextColor3 = Color3.fromRGB(250, 245, 255)
		styleTextLabel(lbl, 12, true)
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 18
		lbl.Parent = btn

		btn.MouseButton1Click:Connect(function()
			onSelect(item)
			saveConfigNow()
			popup.Visible = false
		end)
	end

	return popup
end

local fovColorPopup = createColorPickerPopup("✦ เลือกสีเป้ากลางจอ (FOV)", function(item)
	Config.FOVRainbow = item.IsRainbow
	if not item.IsRainbow then
		Config.FOVColor = item.Color
		fovStroke.Color = item.Color
		fovCircle.BackgroundColor3 = item.Color
	end
end)

local espColorPopup = createColorPickerPopup("✦ เลือกสี ESP", function(item)
	Config.ESPRainbow = item.IsRainbow
	if not item.IsRainbow then
		Config.ESPColor = item.Color
	end
end)

local uiColorPopup = createColorPickerPopup("✦ เปลี่ยนสีหน้าต่าง UI", function(item)
	Config.UIRainbow = item.IsRainbow
	if not item.IsRainbow then
		Config.UIAccentColor = item.Color
		mainStroke.Color = item.Color
		headerLine.BackgroundColor3 = item.Color
		headerAccentBar.BackgroundColor3 = item.Color
		headerStroke.Color = item.Color
		m7OuterStroke.Color = item.Color
		scrollContainer.ScrollBarImageColor3 = item.Color
		for _, popup in ipairs(subPopups) do
			local stroke = popup:FindFirstChildOfClass("UIStroke")
			if stroke then stroke.Color = item.Color end
		end
	end
end)

local bgImagePopup = createPopupBase("✦ ตั้งค่ารูปพื้นหลัง GUI (121715937067494)", 275, 324)

local bgHint = Instance.new("TextLabel")
bgHint.Size = UDim2.new(1, -20, 0, 56)
bgHint.Position = UDim2.new(0, 10, 0, 48)
bgHint.BackgroundColor3 = Color3.fromRGB(16, 10, 20)
bgHint.BackgroundTransparency = 0.35
bgHint.Text = "ID: " .. RAW_SHADOW_ID .. "\nสถานะ: " .. imgLoadStatusText
bgHint.TextColor3 = Color3.fromRGB(255, 220, 228)
styleTextLabel(bgHint, 10.5, false)
bgHint.TextWrapped = true
bgHint.TextXAlignment = Enum.TextXAlignment.Left
bgHint.ZIndex = 17
bgHint.Parent = bgImagePopup

local bgHintCorner = Instance.new("UICorner")
bgHintCorner.CornerRadius = UDim.new(0, 8)
bgHintCorner.Parent = bgHint

local bgInput = Instance.new("TextBox")
bgInput.Size = UDim2.new(1, -20, 0, 32)
bgInput.Position = UDim2.new(0, 10, 0, 110)
bgInput.BackgroundColor3 = Color3.fromRGB(26, 18, 34)
bgInput.Text = Config.UIImageId
bgInput.PlaceholderText = DEFAULT_BG_ASSET
bgInput.PlaceholderColor3 = Color3.fromRGB(165, 135, 150)
bgInput.TextColor3 = Color3.fromRGB(255, 255, 255)
bgInput.Font = Enum.Font.GothamMedium
bgInput.TextSize = 10.5
bgInput.ClearTextOnFocus = false
bgInput.ZIndex = 17
bgInput.Parent = bgImagePopup

local bgInputCorner = Instance.new("UICorner")
bgInputCorner.CornerRadius = UDim.new(0, 8)
bgInputCorner.Parent = bgInput

local applyBgBtn = Instance.new("TextButton")
applyBgBtn.Size = UDim2.new(0.47, 0, 0, 32)
applyBgBtn.Position = UDim2.new(0, 10, 0, 150)
applyBgBtn.BackgroundColor3 = Color3.fromRGB(228, 46, 78)
applyBgBtn.Text = "✓ ใส่รูปพื้นหลัง"
applyBgBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applyBgBtn.Font = Enum.Font.GothamBold
applyBgBtn.TextSize = 11
applyBgBtn.AutoButtonColor = false
applyBgBtn.ZIndex = 17
applyBgBtn.Parent = bgImagePopup

local applyBgCorner = Instance.new("UICorner")
applyBgCorner.CornerRadius = UDim.new(0, 8)
applyBgCorner.Parent = applyBgBtn

local tryThumbBtn = Instance.new("TextButton")
tryThumbBtn.Size = UDim2.new(0.47, 0, 0, 32)
tryThumbBtn.Position = UDim2.new(0.52, 0, 0, 150)
tryThumbBtn.BackgroundColor3 = Color3.fromRGB(48, 32, 62)
tryThumbBtn.Text = "⚡ ลองโหมด rbxthumb"
tryThumbBtn.TextColor3 = Color3.fromRGB(255, 215, 225)
tryThumbBtn.Font = Enum.Font.GothamBold
tryThumbBtn.TextSize = 10.5
tryThumbBtn.AutoButtonColor = false
tryThumbBtn.ZIndex = 17
tryThumbBtn.Parent = bgImagePopup

local tryThumbCorner = Instance.new("UICorner")
tryThumbCorner.CornerRadius = UDim.new(0, 8)
tryThumbCorner.Parent = tryThumbBtn

local resetBgBtn = Instance.new("TextButton")
resetBgBtn.Size = UDim2.new(1, -20, 0, 30)
resetBgBtn.Position = UDim2.new(0, 10, 0, 190)
resetBgBtn.BackgroundColor3 = Color3.fromRGB(36, 24, 44)
resetBgBtn.Text = "↻ ใช้ rbxassetid://121715937067494 + โหลดซ้ำ"
resetBgBtn.TextColor3 = Color3.fromRGB(255, 185, 200)
resetBgBtn.Font = Enum.Font.GothamBold
resetBgBtn.TextSize = 10.5
resetBgBtn.AutoButtonColor = false
resetBgBtn.ZIndex = 17
resetBgBtn.Parent = bgImagePopup

local resetBgCorner = Instance.new("UICorner")
resetBgCorner.CornerRadius = UDim.new(0, 8)
resetBgCorner.Parent = resetBgBtn

local function refreshBgStatusLabel()
	bgHint.Text = "ID: " .. RAW_SHADOW_ID .. "\nสถานะ: " .. imgLoadStatusText
end

applyBgBtn.MouseButton1Click:Connect(function()
	Config.UIImageId = normalizeAssetId(bgInput.Text)
	bgInput.Text = Config.UIImageId
	applyCustomUIImage()
	saveConfigNow()
	task.delay(0.4, refreshBgStatusLabel)
	refreshBgStatusLabel()
end)

tryThumbBtn.MouseButton1Click:Connect(function()
	Config.UIImageId = THUMB_BG_ASSET
	bgInput.Text = THUMB_BG_ASSET
	applyCustomUIImage()
	saveConfigNow()
	task.delay(0.4, refreshBgStatusLabel)
	refreshBgStatusLabel()
end)

resetBgBtn.MouseButton1Click:Connect(function()
	Config.UIImageId = DEFAULT_BG_ASSET
	Config.UIImageTransparency = 0.0
	bgInput.Text = DEFAULT_BG_ASSET
	applyCustomUIImage()
	saveConfigNow()
	task.delay(0.4, refreshBgStatusLabel)
	refreshBgStatusLabel()
end)

local crosshairPopup = createPopupBase("✦ เลือกเป้ากลางจอ (10 รูปแบบ)", 420, 316)
local crosshairStyleButtons = {}

local CrosshairCatalog = {
	{Id = 1, Name = "1. กากบาทมาตรฐาน + จุดกลาง"},
	{Id = 2, Name = "2. จุดศูนย์กลางคมชัด (Dot)"},
	{Id = 3, Name = "3. วงแหวนซ้อนจุดกลาง (Halo)"},
	{Id = 4, Name = "4. กากบาทเฉียง (Tactical X)"},
	{Id = 5, Name = "5. เป้าซุ่มยิง (Sniper)"},
	{Id = 6, Name = "6. ไดมอนด์ (Diamond)"},
	{Id = 7, Name = "7. กรอบมุมกลางจอ (Bracket)"},
	{Id = 8, Name = "8. วงกลมซ้อนสองชั้น (Dual Ring)"},
	{Id = 9, Name = "9. เส้นเล็งยาวบาง (Hairline)"},
	{Id = 10, Name = "10. วงแหวน 4 แฉก (Quad Ring)"}
}

local function refreshCrosshairButtons()
	for id, btn in pairs(crosshairStyleButtons) do
		local active = (Config.CrosshairStyle == id)
		btn.BackgroundColor3 = active and Color3.fromRGB(225, 45, 78) or Color3.fromRGB(26, 18, 34)
	end
end

local chList = Instance.new("ScrollingFrame")
chList.Size = UDim2.new(1, -16, 1, -54)
chList.Position = UDim2.new(0, 8, 0, 48)
chList.BackgroundTransparency = 1
chList.BorderSizePixel = 0
chList.ScrollBarThickness = 3
chList.AutomaticCanvasSize = Enum.AutomaticSize.Y
chList.CanvasSize = UDim2.new(0, 0, 0, 0)
chList.ZIndex = 16
chList.Parent = crosshairPopup

local chLayout = Instance.new("UIListLayout")
chLayout.Padding = UDim.new(0, 6)
chLayout.Parent = chList

for _, item in ipairs(CrosshairCatalog) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -6, 0, 34)
	btn.BackgroundColor3 = (Config.CrosshairStyle == item.Id) and Color3.fromRGB(225, 45, 78) or Color3.fromRGB(26, 18, 34)
	btn.BackgroundTransparency = 0.25
	btn.Text = "  " .. item.Name
	btn.TextColor3 = Color3.fromRGB(255, 250, 255)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11.5
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.AutoButtonColor = false
	btn.ZIndex = 17
	btn.Parent = chList

	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 9)
	c.Parent = btn

	crosshairStyleButtons[item.Id] = btn

	btn.MouseButton1Click:Connect(function()
		Config.CrosshairStyle = item.Id
		Config.CrosshairEnabled = true
		rebuildCrosshair()
		refreshCrosshairButtons()
		saveConfigNow()
	end)
end

local bodyPartPopup = createPopupBase("✦ เลือกจุดล็อคบนร่างกาย", 348, 304)

local bodyPartList = Instance.new("ScrollingFrame")
bodyPartList.Size = UDim2.new(1, -16, 1, -54)
bodyPartList.Position = UDim2.new(0, 8, 0, 48)
bodyPartList.BackgroundTransparency = 1
bodyPartList.BorderSizePixel = 0
bodyPartList.ScrollBarThickness = 3
bodyPartList.AutomaticCanvasSize = Enum.AutomaticSize.Y
bodyPartList.CanvasSize = UDim2.new(0, 0, 0, 0)
bodyPartList.ZIndex = 16
bodyPartList.Parent = bodyPartPopup

local bpLayout = Instance.new("UIListLayout")
bpLayout.Padding = UDim.new(0, 6)
bpLayout.Parent = bodyPartList

local bodyPartItems = {
	{Key = "Head", Label = "ล็อคศีรษะ (Head)"},
	{Key = "Torso", Label = "ล็อคลำตัว (Torso)"},
	{Key = "LeftArm", Label = "ล็อคแขนซ้าย (Left Arm)"},
	{Key = "RightArm", Label = "ล็อคแขนขวา (Right Arm)"},
	{Key = "LeftLeg", Label = "ล็อคขาซ้าย (Left Leg)"},
	{Key = "RightLeg", Label = "ล็อคขาขวา (Right Leg)"}
}

for _, bp in ipairs(bodyPartItems) do
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 40)
	row.BackgroundColor3 = Color3.fromRGB(26, 18, 34)
	row.BackgroundTransparency = 0.28
	row.ZIndex = 17
	row.Parent = bodyPartList

	local rCorner = Instance.new("UICorner")
	rCorner.CornerRadius = UDim.new(0, 9)
	rCorner.Parent = row

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.7, 0, 1, 0)
	lbl.Position = UDim2.new(0, 12, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = bp.Label
	lbl.TextColor3 = Color3.fromRGB(250, 245, 255)
	styleTextLabel(lbl, 12, false)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 18
	lbl.Parent = row

	local isOn = Config.TargetParts[bp.Key]
	local swBtn = Instance.new("TextButton")
	swBtn.Size = UDim2.new(0, 42, 0, 22)
	swBtn.Position = UDim2.new(1, -50, 0.5, -11)
	swBtn.BackgroundColor3 = isOn and Color3.fromRGB(228, 48, 82) or Color3.fromRGB(54, 42, 62)
	swBtn.Text = ""
	swBtn.AutoButtonColor = false
	swBtn.ZIndex = 18
	swBtn.Parent = row

	local swC = Instance.new("UICorner")
	swC.CornerRadius = UDim.new(1, 0)
	swC.Parent = swBtn

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 16, 0, 16)
	knob.Position = isOn and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.ZIndex = 19
	knob.Parent = swBtn

	local kC = Instance.new("UICorner")
	kC.CornerRadius = UDim.new(1, 0)
	kC.Parent = knob

	swBtn.MouseButton1Click:Connect(function()
		isOn = not isOn
		Config.TargetParts[bp.Key] = isOn
		saveConfigNow()
		TweenService:Create(knob, TweenInfo.new(0.14), {
			Position = isOn and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
		}):Play()
		TweenService:Create(swBtn, TweenInfo.new(0.14), {
			BackgroundColor3 = isOn and Color3.fromRGB(228, 48, 82) or Color3.fromRGB(54, 42, 62)
		}):Play()
	end)
end

local teamWhitelistPopup = createPopupBase("✦ แยกทีม & รายชื่อยกเว้นการล็อค", 456, 314)

local myTeamBanner = Instance.new("TextLabel")
myTeamBanner.Size = UDim2.new(1, -16, 0, 26)
myTeamBanner.Position = UDim2.new(0, 8, 0, 48)
myTeamBanner.BackgroundColor3 = Color3.fromRGB(24, 16, 32)
myTeamBanner.BackgroundTransparency = 0.28
myTeamBanner.Text = "ทีมของคุณ: กำลังตรวจสอบ..."
myTeamBanner.TextColor3 = Color3.fromRGB(255, 155, 175)
styleTextLabel(myTeamBanner, 11, true)
myTeamBanner.ZIndex = 17
myTeamBanner.Parent = teamWhitelistPopup

local teamBannerCorner = Instance.new("UICorner")
teamBannerCorner.CornerRadius = UDim.new(0, 7)
teamBannerCorner.Parent = myTeamBanner

local teamBtnRow = Instance.new("Frame")
teamBtnRow.Size = UDim2.new(1, -16, 0, 26)
teamBtnRow.Position = UDim2.new(0, 8, 0, 78)
teamBtnRow.BackgroundTransparency = 1
teamBtnRow.ZIndex = 17
teamBtnRow.Parent = teamWhitelistPopup

local resetTeamBtn = Instance.new("TextButton")
resetTeamBtn.Size = UDim2.new(0.49, 0, 1, 0)
resetTeamBtn.BackgroundColor3 = Color3.fromRGB(48, 24, 42)
resetTeamBtn.Text = "↻ รีเฟรชทีม"
resetTeamBtn.TextColor3 = Color3.fromRGB(255, 185, 200)
resetTeamBtn.Font = Enum.Font.GothamBold
resetTeamBtn.TextSize = 10.5
resetTeamBtn.AutoButtonColor = false
resetTeamBtn.ZIndex = 18
resetTeamBtn.Parent = teamBtnRow

local rtbC = Instance.new("UICorner")
rtbC.CornerRadius = UDim.new(0, 7)
rtbC.Parent = resetTeamBtn

local clearManualBtn = Instance.new("TextButton")
clearManualBtn.Size = UDim2.new(0.49, 0, 1, 0)
clearManualBtn.Position = UDim2.new(0.51, 0, 0, 0)
clearManualBtn.BackgroundColor3 = Color3.fromRGB(58, 22, 42)
clearManualBtn.Text = "✕ ล้างรายชื่อที่ติ๊กเอง"
clearManualBtn.TextColor3 = Color3.fromRGB(255, 155, 175)
clearManualBtn.Font = Enum.Font.GothamBold
clearManualBtn.TextSize = 10.5
clearManualBtn.AutoButtonColor = false
clearManualBtn.ZIndex = 18
clearManualBtn.Parent = teamBtnRow

local cmbC = Instance.new("UICorner")
cmbC.CornerRadius = UDim.new(0, 7)
cmbC.Parent = clearManualBtn

createSearchBox(teamWhitelistPopup, 108, "🔍 ค้นหาชื่อผู้เล่น...", function(q)
	teamSearchQuery = q
	refreshPlayerWhitelistUI()
end)

local playerScroll = Instance.new("ScrollingFrame")
playerScroll.Size = UDim2.new(1, -16, 1, -146)
playerScroll.Position = UDim2.new(0, 8, 0, 140)
playerScroll.BackgroundTransparency = 1
playerScroll.BorderSizePixel = 0
playerScroll.ScrollBarThickness = 3
playerScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
playerScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
playerScroll.ZIndex = 16
playerScroll.Parent = teamWhitelistPopup

local plLayout = Instance.new("UIListLayout")
plLayout.Padding = UDim.new(0, 6)
plLayout.SortOrder = Enum.SortOrder.LayoutOrder
plLayout.Parent = playerScroll

local function matchesQuery(targetPlayer, q)
	if q == "" then return true end
	return string.find(string.lower(targetPlayer.DisplayName), q, 1, true) ~= nil
		or string.find(string.lower(targetPlayer.Name), q, 1, true) ~= nil
end

local function syncTeamMap()
	local myTeamName, myTeamColor = getPlayerTeamLabel(player)
	local duelTag = (Config.DuelMode ~= "OFF") and (" | ดวล " .. Config.DuelMode) or ""
	myTeamBanner.Text = "✦ ทีมของคุณ: " .. myTeamName .. duelTag .. (Config.AutoTeamEnabled and " [Auto]" or "")
	if myTeamColor then
		myTeamBanner.TextColor3 = myTeamColor
	end

	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player then
			Config.AutoTeamMap[p.UserId] = isSameTeamStrict(p)
		end
	end
end

resetTeamBtn.MouseButton1Click:Connect(function()
	syncTeamMap()
	refreshPlayerWhitelistUI()
end)

clearManualBtn.MouseButton1Click:Connect(function()
	Config.ManualExcluded = {}
	Config.ManualIncluded = {}
	saveConfigNow()
	syncTeamMap()
	refreshPlayerWhitelistUI()
end)

local function addGroupDivider(textStr, orderNum, accentCol)
	local div = Instance.new("Frame")
	div.Size = UDim2.new(1, -6, 0, 22)
	div.BackgroundTransparency = 1
	div.LayoutOrder = orderNum
	div.ZIndex = 17
	div.Parent = playerScroll

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -8, 1, 0)
	lbl.Position = UDim2.new(0, 4, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = textStr
	lbl.TextColor3 = accentCol
	styleTextLabel(lbl, 11, true)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 18
	lbl.Parent = div

	local line = Instance.new("Frame")
	line.Size = UDim2.new(1, 0, 0, 1)
	line.Position = UDim2.new(0, 0, 1, -1)
	line.BackgroundColor3 = accentCol
	line.BackgroundTransparency = 0.65
	line.BorderSizePixel = 0
	line.ZIndex = 17
	line.Parent = div
end

local function createPlayerRow(targetPlayer, orderNum)
	local uid = targetPlayer.UserId
	local sameTeam = Config.AutoTeamMap[uid] == true
	local teamName = getPlayerTeamLabel(targetPlayer)
	local ignored = isFriendlyTarget(targetPlayer)

	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -6, 0, 50)
	row.BackgroundColor3 = sameTeam and Color3.fromRGB(20, 38, 35) or Color3.fromRGB(26, 18, 34)
	row.BackgroundTransparency = 0.28
	row.LayoutOrder = orderNum
	row.ZIndex = 17
	row.Parent = playerScroll

	local rCorner = Instance.new("UICorner")
	rCorner.CornerRadius = UDim.new(0, 9)
	rCorner.Parent = row

	local rStroke = Instance.new("UIStroke")
	rStroke.Color = sameTeam and Color3.fromRGB(55, 200, 135) or Color3.fromRGB(115, 48, 72)
	rStroke.Thickness = 1
	rStroke.Transparency = 0.3
	rStroke.Parent = row

	local avatarImg = Instance.new("ImageLabel")
	avatarImg.Size = UDim2.new(0, 36, 0, 36)
	avatarImg.Position = UDim2.new(0, 7, 0.5, -18)
	avatarImg.BackgroundColor3 = Color3.fromRGB(38, 28, 48)
	avatarImg.ZIndex = 18
	avatarImg.Parent = row

	local avCorner = Instance.new("UICorner")
	avCorner.CornerRadius = UDim.new(1, 0)
	avCorner.Parent = avatarImg

	task.spawn(function()
		local success, content = pcall(function()
			return Players:GetUserThumbnailAsync(
				uid,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size100x100
			)
		end)
		if success and content and avatarImg.Parent then
			avatarImg.Image = content
		end
	end)

	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(0.56, 0, 0, 19)
	nameLabel.Position = UDim2.new(0, 49, 0, 6)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = targetPlayer.DisplayName
	nameLabel.TextColor3 = Color3.fromRGB(255, 250, 255)
	styleTextLabel(nameLabel, 12, true)
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
	nameLabel.ZIndex = 18
	nameLabel.Parent = row

	local subLabel = Instance.new("TextLabel")
	subLabel.Size = UDim2.new(0.56, 0, 0, 16)
	subLabel.Position = UDim2.new(0, 49, 0, 26)
	subLabel.BackgroundTransparency = 1
	if ignored then
		subLabel.Text = "✓ ยกเว้นไม่ล็อค (" .. teamName .. ")"
		subLabel.TextColor3 = Color3.fromRGB(85, 245, 155)
	else
		subLabel.Text = "◆ เป้าหมายล็อค (" .. teamName .. ")"
		subLabel.TextColor3 = Color3.fromRGB(255, 120, 145)
	end
	styleTextLabel(subLabel, 10, false)
	subLabel.TextXAlignment = Enum.TextXAlignment.Left
	subLabel.TextTruncate = Enum.TextTruncate.AtEnd
	subLabel.ZIndex = 18
	subLabel.Parent = row

	local swBtn = Instance.new("TextButton")
	swBtn.Size = UDim2.new(0, 44, 0, 22)
	swBtn.Position = UDim2.new(1, -51, 0.5, -11)
	swBtn.BackgroundColor3 = ignored and Color3.fromRGB(50, 220, 135) or Color3.fromRGB(64, 38, 56)
	swBtn.Text = ""
	swBtn.AutoButtonColor = false
	swBtn.ZIndex = 18
	swBtn.Parent = row

	local swC = Instance.new("UICorner")
	swC.CornerRadius = UDim.new(1, 0)
	swC.Parent = swBtn

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 16, 0, 16)
	knob.Position = ignored and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.ZIndex = 19
	knob.Parent = swBtn

	local kC = Instance.new("UICorner")
	kC.CornerRadius = UDim.new(1, 0)
	kC.Parent = knob

	swBtn.MouseButton1Click:Connect(function()
		local nextIgnored = not ignored
		if nextIgnored then
			Config.ManualExcluded[uid] = true
			Config.ManualIncluded[uid] = nil
		else
			Config.ManualExcluded[uid] = nil
			if Config.AutoTeamEnabled and sameTeam then
				Config.ManualIncluded[uid] = true
			end
		end
		saveConfigNow()

		ignored = nextIgnored
		subLabel.Text = ignored and ("✓ ยกเว้นไม่ล็อค (" .. teamName .. ")") or ("◆ เป้าหมายล็อค (" .. teamName .. ")")
		subLabel.TextColor3 = ignored and Color3.fromRGB(85, 245, 155) or Color3.fromRGB(255, 120, 145)
		TweenService:Create(knob, TweenInfo.new(0.14), {
			Position = ignored and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
		}):Play()
		TweenService:Create(swBtn, TweenInfo.new(0.14), {
			BackgroundColor3 = ignored and Color3.fromRGB(50, 220, 135) or Color3.fromRGB(64, 38, 56)
		}):Play()
	end)
end

refreshPlayerWhitelistUI = function()
	syncTeamMap()

	for _, child in ipairs(playerScroll:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	local teammates = {}
	local enemies = {}

	for _, targetPlayer in ipairs(Players:GetPlayers()) do
		if targetPlayer ~= player and matchesQuery(targetPlayer, teamSearchQuery) then
			if Config.AutoTeamMap[targetPlayer.UserId] then
				table.insert(teammates, targetPlayer)
			else
				table.insert(enemies, targetPlayer)
			end
		end
	end

	local order = 1
	addGroupDivider("✦ ทีมเดียวกัน / ยกเว้น (" .. tostring(#teammates) .. ")", order, Color3.fromRGB(80, 240, 150))
	order += 1
	for _, p in ipairs(teammates) do
		createPlayerRow(p, order)
		order += 1
	end

	addGroupDivider("✦ เป้าหมายฝ่ายตรงข้าม (" .. tostring(#enemies) .. ")", order, Color3.fromRGB(255, 105, 130))
	order += 1
	for _, p in ipairs(enemies) do
		createPlayerRow(p, order)
		order += 1
	end
end

task.spawn(function()
	while screenGui.Parent do
		syncTeamMap()
		if teamWhitelistPopup.Visible then
			refreshPlayerWhitelistUI()
		end
		task.wait(1.2)
	end
end)

-- ==========================================
-- 8. ปุ่มย่อเป็นโลโก้ ⚡M7 & ปุ่ม X สีแดงรีเซ็ตค่าทั้งหมด
-- ==========================================
minimizeBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
	closeAllPopupsExcept(nil)
	m7Button.Position = mainFrame.Position
	m7Button.Visible = true
end)

m7Button.MouseButton1Click:Connect(function()
	m7Button.Visible = false
	mainFrame.Position = m7Button.Position
	mainFrame.Visible = true
end)

resetAllBtn.MouseButton1Click:Connect(function()
	Config.TargetLockEnabled = DefaultConfig.TargetLockEnabled
	Config.WarpBehindEnabled = DefaultConfig.WarpBehindEnabled
	Config.WarpBehindDistance = DefaultConfig.WarpBehindDistance
	Config.WarpCooldown = DefaultConfig.WarpCooldown
	Config.WallCheck = DefaultConfig.WallCheck
	Config.StickyAim = DefaultConfig.StickyAim
	Config.InstantSnapLock = DefaultConfig.InstantSnapLock
	Config.FOVRadius = DefaultConfig.FOVRadius
	Config.FOVFireEffect = DefaultConfig.FOVFireEffect
	Config.FOVLockAura = DefaultConfig.FOVLockAura
	Config.FOVSnapLine = DefaultConfig.FOVSnapLine
	Config.LockMaxDistance = DefaultConfig.LockMaxDistance
	Config.LockStrength = DefaultConfig.LockStrength
	Config.LockFineSpeed = DefaultConfig.LockFineSpeed
	Config.PredictionFactor = DefaultConfig.PredictionFactor
	Config.UIAccentColor = rgbToColor3(DefaultConfig.UIAccentColor)
	Config.UIRainbow = DefaultConfig.UIRainbow
	Config.UIFireBorder = DefaultConfig.UIFireBorder
	Config.UILightningEffect = DefaultConfig.UILightningEffect
	Config.UIGalaxyCenter = DefaultConfig.UIGalaxyCenter
	Config.UIStarburst = DefaultConfig.UIStarburst
	Config.UISparkles = DefaultConfig.UISparkles
	Config.UIScanline = DefaultConfig.UIScanline
	Config.UIPlasmaWave = DefaultConfig.UIPlasmaWave
	Config.UIConstellation = DefaultConfig.UIConstellation
	Config.UIPrismGlow = DefaultConfig.UIPrismGlow
	Config.UIRainParticles = DefaultConfig.UIRainParticles
	Config.UIChromaticPulse = DefaultConfig.UIChromaticPulse
	Config.UIEffectIntensity = DefaultConfig.UIEffectIntensity
	Config.UICornerRadius = DefaultConfig.UICornerRadius
	Config.UIGuiScale = DefaultConfig.UIGuiScale
	Config.UIImageId = DefaultConfig.UIImageId
	Config.UIImageTransparency = DefaultConfig.UIImageTransparency
	Config.FOVColor = rgbToColor3(DefaultConfig.FOVColor)
	Config.FOVRainbow = DefaultConfig.FOVRainbow
	Config.CrosshairEnabled = DefaultConfig.CrosshairEnabled
	Config.CrosshairStyle = DefaultConfig.CrosshairStyle
	Config.CrosshairColor = rgbToColor3(DefaultConfig.CrosshairColor)
	Config.CrosshairSize = DefaultConfig.CrosshairSize
	Config.TargetParts = deepCopy(DefaultConfig.TargetParts)
	Config.AutoTeamEnabled = DefaultConfig.AutoTeamEnabled
	Config.DuelMode = DefaultConfig.DuelMode
	Config.ManualExcluded = {}
	Config.ManualIncluded = {}
	Config.BoxESPEnabled = DefaultConfig.BoxESPEnabled
	Config.CornerESPEnabled = DefaultConfig.CornerESPEnabled
	Config.TracerESPEnabled = DefaultConfig.TracerESPEnabled
	Config.HealthBarEnabled = DefaultConfig.HealthBarEnabled
	Config.NameESPEnabled = DefaultConfig.NameESPEnabled
	Config.HighlightESPEnabled = DefaultConfig.HighlightESPEnabled
	Config.LockRingESPEnabled = DefaultConfig.LockRingESPEnabled
	Config.ESPMaxDistance = DefaultConfig.ESPMaxDistance
	Config.ESPColor = rgbToColor3(DefaultConfig.ESPColor)
	Config.ESPRainbow = DefaultConfig.ESPRainbow
	Config.HighFPSMode = DefaultConfig.HighFPSMode
	Config.TargetFPSCap = DefaultConfig.TargetFPSCap
	Config.PotatoSceneBoost = DefaultConfig.PotatoSceneBoost
	Config.SpeedEnabled = DefaultConfig.SpeedEnabled
	Config.JumpEnabled = DefaultConfig.JumpEnabled
	Config.WalkSpeed = DefaultConfig.WalkSpeed
	Config.JumpPower = DefaultConfig.JumpPower

	fovCircle.Visible = Config.TargetLockEnabled
	fovCircle.Size = UDim2.new(0, Config.FOVRadius * 2, 0, Config.FOVRadius * 2)
	fovFireRing.Visible = Config.FOVFireEffect
	fovOuterAura.Visible = Config.FOVLockAura
	fovStroke.Color = Config.FOVColor
	mainStroke.Color = Config.UIAccentColor
	mainFireBorderGrad.Enabled = Config.UIFireBorder
	mainCorner.CornerRadius = UDim.new(0, Config.UICornerRadius)
	prismInnerCorner.CornerRadius = UDim.new(0, math.max(4, Config.UICornerRadius - 4))
	mainUiScale.Scale = Config.UIGuiScale
	lightningHolder.Visible = Config.UILightningEffect
	galaxyCenterHolder.Visible = Config.UIGalaxyCenter
	starburstHolder.Visible = Config.UIStarburst
	sparkleHolder.Visible = Config.UISparkles
	scanlineHolder.Visible = Config.UIScanline
	plasmaWaveHolder.Visible = Config.UIPlasmaWave
	constellationHolder.Visible = Config.UIConstellation
	prismGlowHolder.Visible = Config.UIPrismGlow
	rainHolder.Visible = Config.UIRainParticles
	headerLine.BackgroundColor3 = Config.UIAccentColor
	headerAccentBar.BackgroundColor3 = Config.UIAccentColor
	headerStroke.Color = Config.UIAccentColor
	m7OuterStroke.Color = Config.UIAccentColor
	scrollContainer.ScrollBarImageColor3 = Config.UIAccentColor
	applyCustomUIImage()
	rebuildCrosshair()
	refreshCrosshairButtons()
	refreshGuiStudioSync()
	syncTeamMap()
	saveConfigNow()

	statusLabel.Text = "⚡ รีเซ็ตการตั้งค่าทั้งหมดเรียบร้อยแล้ว!"
	statusLabel.TextColor3 = Color3.fromRGB(150, 235, 255)
end)

-- ==========================================
-- 9. ตัวช่วยสร้าง UI บนหน้าต่างหลัก
-- ==========================================
local layoutOrderCounter = 0
local function nextOrder()
	layoutOrderCounter = layoutOrderCounter + 1
	return layoutOrderCounter
end

local function createSectionHeader(sectionTitle)
	local sec = Instance.new("Frame")
	sec.Size = UDim2.new(1, -24, 0, 26)
	sec.BackgroundTransparency = 1
	sec.LayoutOrder = nextOrder()
	sec.ZIndex = 12
	sec.Parent = scrollContainer

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = sectionTitle
	lbl.TextColor3 = Color3.fromRGB(145, 228, 255)
	styleTextLabel(lbl, 11, true)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 13
	lbl.Parent = sec

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(1, 0, 0, 1.5)
	bar.Position = UDim2.new(0, 0, 1, -2)
	bar.BackgroundColor3 = Config.UIAccentColor
	bar.BackgroundTransparency = 0.35
	bar.BorderSizePixel = 0
	bar.ZIndex = 12
	bar.Parent = sec
end

local function createToggle(labelText, defaultState, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -24, 0, 44)
	row.BackgroundColor3 = Color3.fromRGB(20, 11, 24)
	row.BackgroundTransparency = 0.45
	row.LayoutOrder = nextOrder()
	row.ZIndex = 12
	row.Parent = scrollContainer

	local rCorner = Instance.new("UICorner")
	rCorner.CornerRadius = UDim.new(0, 12)
	rCorner.Parent = row

	local rStroke = Instance.new("UIStroke")
	rStroke.Color = Color3.fromRGB(255, 65, 105)
	rStroke.Thickness = 1
	rStroke.Transparency = 0.45
	rStroke.Parent = row

	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(0.74, 0, 1, 0)
	text.Position = UDim2.new(0, 13, 0, 0)
	text.BackgroundTransparency = 1
	text.Text = labelText
	text.TextColor3 = Color3.fromRGB(255, 250, 255)
	styleTextLabel(text, 12, false)
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextTruncate = Enum.TextTruncate.AtEnd
	text.ZIndex = 13
	text.Parent = row

	local switchBtn = Instance.new("TextButton")
	switchBtn.Size = UDim2.new(0, 46, 0, 24)
	switchBtn.Position = UDim2.new(1, -56, 0.5, -12)
	switchBtn.BackgroundColor3 = defaultState and Color3.fromRGB(232, 42, 74) or Color3.fromRGB(54, 42, 62)
	switchBtn.Text = ""
	switchBtn.AutoButtonColor = false
	switchBtn.ZIndex = 13
	switchBtn.Parent = row

	local swCorner = Instance.new("UICorner")
	swCorner.CornerRadius = UDim.new(1, 0)
	swCorner.Parent = switchBtn

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = defaultState and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.ZIndex = 14
	knob.Parent = switchBtn

	local kCorner = Instance.new("UICorner")
	kCorner.CornerRadius = UDim.new(1, 0)
	kCorner.Parent = knob

	local state = defaultState
	switchBtn.MouseButton1Click:Connect(function()
		state = not state
		local targetPos = state and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
		local targetColor = state and Color3.fromRGB(232, 42, 74) or Color3.fromRGB(54, 42, 62)

		TweenService:Create(knob, TweenInfo.new(0.13), {Position = targetPos}):Play()
		TweenService:Create(switchBtn, TweenInfo.new(0.13), {BackgroundColor3 = targetColor}):Play()
		callback(state)
		saveConfigNow()
	end)
end

local function createPopupTriggerButton(labelText, badgeText, targetPopup, onOpenCallback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -24, 0, 44)
	btn.BackgroundColor3 = Color3.fromRGB(24, 13, 28)
	btn.BackgroundTransparency = 0.42
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.LayoutOrder = nextOrder()
	btn.ZIndex = 12
	btn.Parent = scrollContainer

	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(0, 12)
	bCorner.Parent = btn

	local bStroke = Instance.new("UIStroke")
	bStroke.Color = Color3.fromRGB(255, 65, 105)
	bStroke.Thickness = 1
	bStroke.Transparency = 0.4
	bStroke.Parent = btn

	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(0.68, 0, 1, 0)
	text.Position = UDim2.new(0, 13, 0, 0)
	text.BackgroundTransparency = 1
	text.Text = labelText
	text.TextColor3 = Color3.fromRGB(255, 250, 255)
	styleTextLabel(text, 12, false)
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.TextTruncate = Enum.TextTruncate.AtEnd
	text.ZIndex = 13
	text.Parent = btn

	local badge = Instance.new("TextLabel")
	badge.Size = UDim2.new(0, 84, 0, 25)
	badge.Position = UDim2.new(1, -94, 0.5, -12.5)
	badge.BackgroundColor3 = Color3.fromRGB(225, 42, 76)
	badge.Text = badgeText
	badge.TextColor3 = Color3.fromRGB(255, 255, 255)
	styleTextLabel(badge, 11, true)
	badge.ZIndex = 13
	badge.Parent = btn

	local bgCorner = Instance.new("UICorner")
	bgCorner.CornerRadius = UDim.new(0, 7)
	bgCorner.Parent = badge

	btn.MouseButton1Click:Connect(function()
		local willShow = not targetPopup.Visible
		closeAllPopupsExcept(targetPopup)
		if willShow then
			if onOpenCallback then onOpenCallback() end
			targetPopup.Visible = true
			positionPopupSmart(targetPopup)
		else
			targetPopup.Visible = false
		end
	end)
end

local function createModeSwitcher(leftText, rightText, startRight, leftColor, rightColor, onSelectLeft, onSelectRight)
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, -24, 0, 44)
	container.BackgroundColor3 = Color3.fromRGB(18, 12, 24)
	container.BackgroundTransparency = 0.45
	container.LayoutOrder = nextOrder()
	container.ZIndex = 12
	container.Parent = scrollContainer

	local cCorner = Instance.new("UICorner")
	cCorner.CornerRadius = UDim.new(0, 12)
	cCorner.Parent = container

	local cStroke = Instance.new("UIStroke")
	cStroke.Color = Color3.fromRGB(255, 65, 105)
	cStroke.Thickness = 1
	cStroke.Transparency = 0.45
	cStroke.Parent = container

	local indicator = Instance.new("Frame")
	indicator.Size = UDim2.new(0.48, 0, 1, -8)
	indicator.Position = startRight and UDim2.new(0.505, 0, 0, 4) or UDim2.new(0.015, 0, 0, 4)
	indicator.BackgroundColor3 = startRight and rightColor or leftColor
	indicator.ZIndex = 13
	indicator.Parent = container

	local indCorner = Instance.new("UICorner")
	indCorner.CornerRadius = UDim.new(0, 9)
	indCorner.Parent = indicator

	local btnLeft = Instance.new("TextButton")
	btnLeft.Size = UDim2.new(0.5, 0, 1, 0)
	btnLeft.BackgroundTransparency = 1
	btnLeft.Text = leftText
	btnLeft.TextColor3 = startRight and Color3.fromRGB(205, 182, 196) or Color3.fromRGB(255, 255, 255)
	btnLeft.Font = startRight and Enum.Font.GothamMedium or Enum.Font.GothamBold
	btnLeft.TextSize = 11
	btnLeft.ZIndex = 14
	btnLeft.Parent = container

	local btnRight = Instance.new("TextButton")
	btnRight.Size = UDim2.new(0.5, 0, 1, 0)
	btnRight.Position = UDim2.new(0.5, 0, 0, 0)
	btnRight.BackgroundTransparency = 1
	btnRight.Text = rightText
	btnRight.TextColor3 = startRight and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(205, 182, 196)
	btnRight.Font = startRight and Enum.Font.GothamBold or Enum.Font.GothamMedium
	btnRight.TextSize = 11
	btnRight.ZIndex = 14
	btnRight.Parent = container

	btnLeft.MouseButton1Click:Connect(function()
		TweenService:Create(indicator, TweenInfo.new(0.15), {
			Position = UDim2.new(0.015, 0, 0, 4),
			BackgroundColor3 = leftColor
		}):Play()
		btnLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
		btnLeft.Font = Enum.Font.GothamBold
		btnRight.TextColor3 = Color3.fromRGB(205, 182, 196)
		btnRight.Font = Enum.Font.GothamMedium
		onSelectLeft()
		saveConfigNow()
	end)

	btnRight.MouseButton1Click:Connect(function()
		TweenService:Create(indicator, TweenInfo.new(0.15), {
			Position = UDim2.new(0.505, 0, 0, 4),
			BackgroundColor3 = rightColor
		}):Play()
		btnRight.TextColor3 = Color3.fromRGB(255, 255, 255)
		btnRight.Font = Enum.Font.GothamBold
		btnLeft.TextColor3 = Color3.fromRGB(205, 182, 196)
		btnLeft.Font = Enum.Font.GothamMedium
		onSelectRight()
		saveConfigNow()
	end)
end

local function createDuelModeSelector()
	local box = Instance.new("Frame")
	box.Size = UDim2.new(1, -24, 0, 62)
	box.BackgroundColor3 = Color3.fromRGB(20, 11, 24)
	box.BackgroundTransparency = 0.45
	box.LayoutOrder = nextOrder()
	box.ZIndex = 12
	box.Parent = scrollContainer

	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(0, 12)
	bCorner.Parent = box

	local bStroke = Instance.new("UIStroke")
	bStroke.Color = Color3.fromRGB(255, 65, 105)
	bStroke.Thickness = 1
	bStroke.Transparency = 0.45
	bStroke.Parent = box

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -24, 0, 20)
	lbl.Position = UDim2.new(0, 12, 0, 5)
	lbl.BackgroundTransparency = 1
	lbl.Text = "โหมดดวล / แยกศัตรู (1v1 / 2v2 / 3v3)"
	lbl.TextColor3 = Color3.fromRGB(255, 250, 255)
	styleTextLabel(lbl, 11, true)
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 13
	lbl.Parent = box

	local modes = {
		{Key = "OFF", Label = "ปกติ"},
		{Key = "1v1", Label = "1v1"},
		{Key = "2v2", Label = "2v2"},
		{Key = "3v3", Label = "3v3"}
	}

	local btns = {}
	local function syncDuelBtns()
		for k, b in pairs(btns) do
			local sel = (Config.DuelMode == k)
			b.BackgroundColor3 = sel and Color3.fromRGB(232, 42, 74) or Color3.fromRGB(44, 28, 48)
			b.TextColor3 = sel and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(195, 175, 190)
		end
	end

	for idx, m in ipairs(modes) do
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0.23, 0, 0, 26)
		b.Position = UDim2.new(0.015 + (idx - 1) * 0.244, 0, 0, 30)
		b.BackgroundColor3 = (Config.DuelMode == m.Key) and Color3.fromRGB(232, 42, 74) or Color3.fromRGB(44, 28, 48)
		b.Text = m.Label
		b.TextColor3 = (Config.DuelMode == m.Key) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(195, 175, 190)
		b.Font = Enum.Font.GothamBold
		b.TextSize = 11
		b.AutoButtonColor = false
		b.ZIndex = 13
		b.Parent = box

		local bc = Instance.new("UICorner")
		bc.CornerRadius = UDim.new(0, 7)
		bc.Parent = b
		btns[m.Key] = b

		b.MouseButton1Click:Connect(function()
			Config.DuelMode = m.Key
			syncDuelBtns()
			syncTeamMap()
			if teamWhitelistPopup.Visible then
				refreshPlayerWhitelistUI()
			end
			saveConfigNow()
		end)
	end
end

local function createSlider(labelPrefix, minVal, maxVal, defaultVal, isFloat, onChanged)
	local box = Instance.new("Frame")
	box.Size = UDim2.new(1, -24, 0, 56)
	box.BackgroundColor3 = Color3.fromRGB(20, 11, 24)
	box.BackgroundTransparency = 0.45
	box.LayoutOrder = nextOrder()
	box.ZIndex = 12
	box.Parent = scrollContainer

	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(0, 12)
	bCorner.Parent = box

	local bStroke = Instance.new("UIStroke")
	bStroke.Color = Color3.fromRGB(255, 65, 105)
	bStroke.Thickness = 1
	bStroke.Transparency = 0.45
	bStroke.Parent = box

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -26, 0, 22)
	label.Position = UDim2.new(0, 13, 0, 4)
	label.BackgroundTransparency = 1
	label.Text = labelPrefix .. ": " .. (isFloat and string.format("%.2f", defaultVal) or tostring(defaultVal))
	label.TextColor3 = Color3.fromRGB(255, 250, 255)
	styleTextLabel(label, 11, false)
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.ZIndex = 13
	label.Parent = box

	local track = Instance.new("TextButton")
	track.Size = UDim2.new(1, -26, 0, 10)
	track.Position = UDim2.new(0, 13, 0, 34)
	track.BackgroundColor3 = Color3.fromRGB(48, 30, 52)
	track.Text = ""
	track.AutoButtonColor = false
	track.ZIndex = 13
	track.Parent = box

	local tCorner = Instance.new("UICorner")
	tCorner.CornerRadius = UDim.new(1, 0)
	tCorner.Parent = track

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1), 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(255, 55, 95)
	fill.BorderSizePixel = 0
	fill.ZIndex = 14
	fill.Parent = track

	local fCorner = Instance.new("UICorner")
	fCorner.CornerRadius = UDim.new(1, 0)
	fCorner.Parent = fill

	local fillGradient = Instance.new("UIGradient")
	fillGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(90, 220, 255)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(190, 80, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 85, 165))
	})
	fillGradient.Parent = fill

	local thumb = Instance.new("Frame")
	thumb.Size = UDim2.new(0, 14, 0, 14)
	thumb.AnchorPoint = Vector2.new(0.5, 0.5)
	thumb.Position = UDim2.new(math.clamp((defaultVal - minVal) / (maxVal - minVal), 0, 1), 0, 0.5, 0)
	thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	thumb.BorderSizePixel = 0
	thumb.ZIndex = 15
	thumb.Parent = track

	local thumbCorner = Instance.new("UICorner")
	thumbCorner.CornerRadius = UDim.new(1, 0)
	thumbCorner.Parent = thumb

	local thumbStroke = Instance.new("UIStroke")
	thumbStroke.Color = Color3.fromRGB(115, 225, 255)
	thumbStroke.Thickness = 2
	thumbStroke.Parent = thumb

	local dragging = false
	local function updateSlider(input)
		local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local rawVal = minVal + rel * (maxVal - minVal)
		local finalVal = isFloat and (math.floor(rawVal * 100 + 0.5) / 100) or math.floor(rawVal + 0.5)
		fill.Size = UDim2.new(rel, 0, 1, 0)
		thumb.Position = UDim2.new(rel, 0, 0.5, 0)
		label.Text = labelPrefix .. ": " .. (isFloat and string.format("%.2f", finalVal) or tostring(finalVal))
		onChanged(finalVal)
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			updateSlider(input)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateSlider(input)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if dragging then
				dragging = false
				saveConfigNow()
			end
		end
	end)
end

-- ==========================================
-- 10. ระบบเร่ง FPS เต็มสูบ
-- ==========================================
local fpsBoostApplied = false
local sceneBoostApplied = false

local function applyFPSCap(capVal)
	if type(setfpscap) == "function" then
		pcall(function()
			setfpscap(math.clamp(tonumber(capVal) or 240, 30, 360))
		end)
	end
end

local function applyPotatoSceneBoost(enabled)
	if enabled and not sceneBoostApplied then
		sceneBoostApplied = true
		for _, obj in ipairs(Workspace:GetDescendants()) do
			if obj:IsA("BasePart") then
				pcall(function()
					obj.CastShadow = false
					if obj.Material == Enum.Material.Glass or obj.Material == Enum.Material.Neon then
						obj.Material = Enum.Material.SmoothPlastic
					end
				end)
			elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
				pcall(function()
					obj.Enabled = false
				end)
			end
		end
	elseif not enabled and sceneBoostApplied then
		sceneBoostApplied = false
	end
end

local function applyHighFPSBoost(enabled)
	if enabled then
		applyFPSCap(Config.TargetFPSCap)
		if not fpsBoostApplied then
			fpsBoostApplied = true
			pcall(function()
				settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			end)
			pcall(function()
				Lighting.GlobalShadows = false
				Lighting.FogEnd = 9e9
				Lighting.EnvironmentDiffuseScale = 0
				Lighting.EnvironmentSpecularScale = 0
			end)
			pcall(function()
				Workspace.Terrain.WaterWaveSize = 0
				Workspace.Terrain.WaterWaveSpeed = 0
				Workspace.Terrain.WaterReflectance = 0
				Workspace.Terrain.WaterTransparency = 1
			end)
			for _, v in ipairs(Lighting:GetChildren()) do
				if v:IsA("BlurEffect") or v:IsA("SunRaysEffect") or v:IsA("BloomEffect") or v:IsA("DepthOfFieldEffect") or v:IsA("ColorCorrectionEffect") then
					pcall(function() v.Enabled = false end)
				end
			end
		end
		if Config.PotatoSceneBoost then
			applyPotatoSceneBoost(true)
		end
	elseif not enabled and fpsBoostApplied then
		fpsBoostApplied = false
		pcall(function()
			settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
			Lighting.GlobalShadows = true
			Lighting.EnvironmentDiffuseScale = 1
			Lighting.EnvironmentSpecularScale = 1
		end)
	end
end

applyHighFPSBoost(Config.HighFPSMode)

-- ==========================================
-- 11. จัดวางเมนูทั้งหมดลงในหน้าต่าง ค่ายM7
-- ==========================================
createSectionHeader("⚙ ปรับแต่ง GUI & เอฟเฟกต์ตกแต่งอิสระ (GUI STUDIO)")

createPopupTriggerButton("เปิดหน้าต่างตั้งค่า GUI & เอฟเฟกต์ (ปุ่มเลื่อน)", "ตั้งค่า ⚙", guiStudioPopup, function()
	refreshGuiStudioSync()
end)

createToggle("เอฟเฟกต์สายฟ้าตามหน้าต่าง GUI (Lightning)", Config.UILightningEffect, function(isOn)
	Config.UILightningEffect = isOn
	lightningHolder.Visible = isOn
	refreshGuiStudioSync()
end)

createToggle("กาแล็กซีหมุนวนตรงกลาง GUI (Galaxy Core)", Config.UIGalaxyCenter, function(isOn)
	Config.UIGalaxyCenter = isOn
	galaxyCenterHolder.Visible = isOn
	refreshGuiStudioSync()
end)

createToggle("ขอบไฟวิ่งรอบหน้าต่าง GUI (Fire Border)", Config.UIFireBorder, function(isOn)
	Config.UIFireBorder = isOn
	mainFireBorderGrad.Enabled = isOn
	refreshGuiStudioSync()
end)

createToggle("ดวงดาวบีบ/พุ่งออกจากพื้นหลัง GUI (Starburst)", Config.UIStarburst, function(isOn)
	Config.UIStarburst = isOn
	starburstHolder.Visible = isOn
	refreshGuiStudioSync()
end)

createSectionHeader("✦ ระบบวาปไปข้างหลังเป้าที่ล็อค (WARP BEHIND LOCK)")

createToggle("เปิดใช้งานวาปไปข้างหลังคนล็อคเป้า", Config.WarpBehindEnabled, function(isOn)
	Config.WarpBehindEnabled = isOn
end)

createSlider("ระยะห่างด้านหลังเป้า (2-12 studs)", 2, 12, Config.WarpBehindDistance, true, function(val)
	Config.WarpBehindDistance = val
end)

createSlider("ความถี่การวาปตาม (0.05-0.50s)", 0.05, 0.50, Config.WarpCooldown, true, function(val)
	Config.WarpCooldown = val
end)

createSectionHeader("✦ ระบบแยกทีมแม่นยำ & โหมดดวล (SMART TEAM & DUEL)")

createToggle("แยกทีมแม่นยำ & อัปเดตตลอดเวลา", Config.AutoTeamEnabled, function(isOn)
	Config.AutoTeamEnabled = isOn
	syncTeamMap()
	if teamWhitelistPopup.Visible then
		refreshPlayerWhitelistUI()
	end
end)

createDuelModeSelector()

createPopupTriggerButton("จัดการแยกทีม & รายชื่อยกเว้นการล็อค", "จัดการทีม ▸", teamWhitelistPopup, function()
	refreshPlayerWhitelistUI()
end)

createSectionHeader("✦ เป้ากลางจอ 10 แบบ, FOV จัดเต็ม & ระบบล็อคเป้า")

createToggle("เปิดใช้งานล็อคเป้า (เป้ากลางจอ)", Config.TargetLockEnabled, function(isOn)
	Config.TargetLockEnabled = isOn
	fovCircle.Visible = isOn
	if not isOn then
		snapLine.Visible = false
	end
end)

createToggle("เอฟเฟกต์ไฟวิ่งรอบขอบ FOV", Config.FOVFireEffect, function(isOn)
	Config.FOVFireEffect = isOn
	fovFireRing.Visible = isOn
end)

createToggle("ออร่าเรืองแสงตอนล็อคเป้า (Lock Aura)", Config.FOVLockAura, function(isOn)
	Config.FOVLockAura = isOn
	fovOuterAura.Visible = isOn
end)

createToggle("เส้นลากไปหาเป้าตอนล็อค (Lock Snap Line)", Config.FOVSnapLine, function(isOn)
	Config.FOVSnapLine = isOn
	if not isOn then
		snapLine.Visible = false
	end
end)

createSlider("ขนาดวงกลม FOV (คงขนาดตอนล็อค)", 50, 1000, Config.FOVRadius, false, function(val)
	Config.FOVRadius = val
	fovCircle.Size = UDim2.new(0, val * 2, 0, val * 2)
end)

createToggle("แสดงเป้ากลางจอ (Crosshair)", Config.CrosshairEnabled, function(isOn)
	Config.CrosshairEnabled = isOn
	rebuildCrosshair()
end)

createPopupTriggerButton("เลือกเป้ากลางจอ (10 รูปแบบ)", "10 แบบ ▸", crosshairPopup, function()
	refreshCrosshairButtons()
end)

createSlider("ขนาดเป้ากลางจอ (12-64)", 12, 64, Config.CrosshairSize, false, function(val)
	Config.CrosshairSize = val
	rebuildCrosshair()
end)

createModeSwitcher(
	"หมุนสมูท (Smooth)",
	"หมุนล็อคไวฉับพลัน (Snap)",
	Config.InstantSnapLock,
	Color3.fromRGB(225, 45, 78),
	Color3.fromRGB(255, 115, 45),
	function() Config.InstantSnapLock = false end,
	function() Config.InstantSnapLock = true end
)

createToggle("เกาะติดเป้าหมายต่อเนื่อง (Sticky Lock)", Config.StickyAim, function(isOn)
	Config.StickyAim = isOn
end)

createModeSwitcher(
	"ไม่ล็อคทะลุกำแพง",
	"ล็อคทะลุกำแพง",
	not Config.WallCheck,
	Color3.fromRGB(225, 45, 78),
	Color3.fromRGB(255, 115, 45),
	function() Config.WallCheck = true end,
	function() Config.WallCheck = false end
)

createPopupTriggerButton("เลือกจุดล็อคบนร่างกาย (หัว/ตัว/แขน/ขา)", "ตั้งค่า ▸", bodyPartPopup)

createSlider("ระยะล็อคเป้า (1-1000 studs)", 1, 1000, Config.LockMaxDistance, false, function(val)
	Config.LockMaxDistance = val
end)

local function updateLockSpeed()
	local base = 0.30 + (Config.LockStrength / 1000) * 0.69 + Config.LockFineSpeed
	Config.LockSpeed = math.clamp(base, 0.08, 1.0)
end
updateLockSpeed()

createSlider("ความเร็วในการหมุนไปล็อค (0-1000)", 0, 1000, Config.LockStrength, false, function(val)
	Config.LockStrength = val
	updateLockSpeed()
end)

createSlider("ปรับความเร็วหมุนล็อคแบบละเอียด (0.00-0.50)", 0, 0.5, Config.LockFineSpeed, true, function(val)
	Config.LockFineSpeed = val
	updateLockSpeed()
end)

createSlider("ทำนายการเคลื่อนที่ล่วงหน้า (0.00-0.50)", 0, 0.5, Config.PredictionFactor, true, function(val)
	Config.PredictionFactor = val
end)

createSectionHeader("✦ ระบบมองเห็น ESP สวยจัดเต็ม, พื้นหลัง & สี")

createPopupTriggerButton("รูปพื้นหลัง GUI (121715937067494)", "ตั้งค่า ▸", bgImagePopup, function()
	bgInput.Text = Config.UIImageId
	refreshBgStatusLabel()
end)

createSlider("ความโปร่งใสรูปพื้นหลัง (0.00-0.80)", 0, 0.80, Config.UIImageTransparency, true, function(val)
	Config.UIImageTransparency = val
	mainBgImage.ImageTransparency = val
end)

createToggle("ESP ไฮไลต์ 3D ทะลุกำแพง", Config.HighlightESPEnabled, function(isOn)
	Config.HighlightESPEnabled = isOn
end)

createToggle("ESP กรอบมุมแทคติคอล (Corner Brackets)", Config.CornerESPEnabled, function(isOn)
	Config.CornerESPEnabled = isOn
end)

createToggle("ESP วงแหวนเป้าที่กำลังถูกล็อค (Lock Ring)", Config.LockRingESPEnabled, function(isOn)
	Config.LockRingESPEnabled = isOn
end)

createToggle("ESP ป้ายชื่อ + แถบเลือด + ระยะเหนือหัว", Config.NameESPEnabled, function(isOn)
	Config.NameESPEnabled = isOn
end)

createToggle("ESP กรอบสี่เหลี่ยมรอบตัว (Pro Box)", Config.BoxESPEnabled, function(isOn)
	Config.BoxESPEnabled = isOn
end)

createToggle("ESP เส้นลากหาผู้เล่น (Tracer Line)", Config.TracerESPEnabled, function(isOn)
	Config.TracerESPEnabled = isOn
end)

createToggle("แสดงแถบเลือดข้างกรอบ (Health Bar)", Config.HealthBarEnabled, function(isOn)
	Config.HealthBarEnabled = isOn
end)

createSlider("ระยะมองเห็น ESP (1-10000 studs)", 1, 10000, Config.ESPMaxDistance, false, function(val)
	Config.ESPMaxDistance = val
end)

createPopupTriggerButton("เลือกสีวงกลม FOV", "เลือกสี ▸", fovColorPopup)
createPopupTriggerButton("เลือกสี ESP (กรอบและเส้น)", "เลือกสี ▸", espColorPopup)
createPopupTriggerButton("เปลี่ยนสีหน้าต่าง UI", "เปลี่ยนสี ▸", uiColorPopup)

createSectionHeader("✦ โหมด FPS ลื่นสุดขีด & การเคลื่อนที่ (ULTRA FPS & MOVE)")

createToggle("โหมด FPS ลื่นสุดขีด (100-240 FPS Ready)", Config.HighFPSMode, function(isOn)
	Config.HighFPSMode = isOn
	applyHighFPSBoost(isOn)
end)

createToggle("ลดเงา/เอฟเฟกต์ฉากรีดเฟรมเพิ่ม", Config.PotatoSceneBoost, function(isOn)
	Config.PotatoSceneBoost = isOn
	if isOn and Config.HighFPSMode then
		applyPotatoSceneBoost(true)
	end
end)

createSlider("เป้าหมายเพดาน FPS (60-240)", 60, 240, Config.TargetFPSCap, false, function(val)
	Config.TargetFPSCap = val
	if Config.HighFPSMode then
		applyFPSCap(val)
	end
end)

createToggle("วิ่งเร็ว (SPEED BOOST)", Config.SpeedEnabled, function(isOn)
	Config.SpeedEnabled = isOn
end)

createToggle("กระโดดสูง (HIGH JUMP)", Config.JumpEnabled, function(isOn)
	Config.JumpEnabled = isOn
end)

createSlider("ปรับความเร็ววิ่ง (16-500)", 16, 500, Config.WalkSpeed, false, function(val)
	Config.WalkSpeed = val
end)

createSlider("ปรับความสูงกระโดด (50-500)", 50, 500, Config.JumpPower, false, function(val)
	Config.JumpPower = val
end)

createSectionHeader("✦ ระบบป้องกันและหลบซ่อน (STEALTH & GUARD)")

createToggle("ลดความเสี่ยงตรวจจับการเคลื่อนที่", Config.AntiServerDetect, function(isOn)
	Config.AntiServerDetect = isOn
end)

createToggle("ดักจับการเตะฝั่ง Local (Anti-Kick Guard)", Config.AntiBanGuard, function(isOn)
	Config.AntiBanGuard = isOn
end)

createToggle("หลบซ่อนข้อมูล UI จากการสแกน", Config.StealthAntiScan, function(isOn)
	Config.StealthAntiScan = isOn
	if isOn then
		applyStealthProtection()
	end
end)

createToggle("โหมดทำงานแบบลับๆ (Secret Stealth Mode)", Config.SecretExecution, function(isOn)
	Config.SecretExecution = isOn
	if isOn then
		applyStealthProtection()
	end
end)

-- ==========================================
-- 12. ระบบ ESP เอฟเฟกต์จัดเต็ม (Box + Corner Brackets + Lock Ring + Tag)
-- ==========================================
local espCache = {}

local function createCornerBracket(parentFrame, anchorPt, posUdim, sizeUdim, col)
	local f = Instance.new("Frame")
	f.AnchorPoint = anchorPt
	f.Position = posUdim
	f.Size = sizeUdim
	f.BackgroundColor3 = col
	f.BorderSizePixel = 0
	f.ZIndex = 101
	f.Parent = parentFrame
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(1, 0)
	c.Parent = f
	return f
end

local function createPlayerESP(targetPlayer)
	if targetPlayer == player or espCache[targetPlayer] then return end

	local highlight = Instance.new("Highlight")
	highlight.Name = randomName()
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.FillTransparency = 0.68
	highlight.OutlineTransparency = 0.0
	highlight.Enabled = false
	highlight.Parent = espFolder

	local box = Instance.new("Frame")
	box.BackgroundColor3 = Config.ESPColor
	box.BackgroundTransparency = 0.92
	box.Visible = false
	box.ZIndex = 100
	box.Parent = espFolder

	local boxStroke = Instance.new("UIStroke")
	boxStroke.Color = Config.ESPColor
	boxStroke.Thickness = 1.8
	boxStroke.Transparency = 0.1
	boxStroke.Parent = box

	local boxCorner = Instance.new("UICorner")
	boxCorner.CornerRadius = UDim.new(0, 5)
	boxCorner.Parent = box

	local cornerHolder = Instance.new("Frame")
	cornerHolder.Size = UDim2.new(1, 6, 1, 6)
	cornerHolder.Position = UDim2.new(0, -3, 0, -3)
	cornerHolder.BackgroundTransparency = 1
	cornerHolder.Visible = false
	cornerHolder.ZIndex = 101
	cornerHolder.Parent = box

	local bLen = 10
	local bThick = 2.4
	local brackets = {
		createCornerBracket(cornerHolder, Vector2.new(0, 0), UDim2.new(0, 0, 0, 0), UDim2.new(0, bLen, 0, bThick), Config.ESPColor),
		createCornerBracket(cornerHolder, Vector2.new(0, 0), UDim2.new(0, 0, 0, 0), UDim2.new(0, bThick, 0, bLen), Config.ESPColor),
		createCornerBracket(cornerHolder, Vector2.new(1, 0), UDim2.new(1, 0, 0, 0), UDim2.new(0, bLen, 0, bThick), Config.ESPColor),
		createCornerBracket(cornerHolder, Vector2.new(1, 0), UDim2.new(1, 0, 0, 0), UDim2.new(0, bThick, 0, bLen), Config.ESPColor),
		createCornerBracket(cornerHolder, Vector2.new(0, 1), UDim2.new(0, 0, 1, 0), UDim2.new(0, bLen, 0, bThick), Config.ESPColor),
		createCornerBracket(cornerHolder, Vector2.new(0, 1), UDim2.new(0, 0, 1, 0), UDim2.new(0, bThick, 0, bLen), Config.ESPColor),
		createCornerBracket(cornerHolder, Vector2.new(1, 1), UDim2.new(1, 0, 1, 0), UDim2.new(0, bLen, 0, bThick), Config.ESPColor),
		createCornerBracket(cornerHolder, Vector2.new(1, 1), UDim2.new(1, 0, 1, 0), UDim2.new(0, bThick, 0, bLen), Config.ESPColor)
	}

	local lockRing = Instance.new("Frame")
	lockRing.AnchorPoint = Vector2.new(0.5, 0.5)
	lockRing.Size = UDim2.new(0, 44, 0, 44)
	lockRing.BackgroundTransparency = 1
	lockRing.Visible = false
	lockRing.ZIndex = 103
	lockRing.Parent = espFolder

	local lockRingCorner = Instance.new("UICorner")
	lockRingCorner.CornerRadius = UDim.new(1, 0)
	lockRingCorner.Parent = lockRing

	local lockRingStroke = Instance.new("UIStroke")
	lockRingStroke.Color = Color3.fromRGB(120, 235, 255)
	lockRingStroke.Thickness = 2.6
	lockRingStroke.Parent = lockRing

	local lockRingGrad = Instance.new("UIGradient")
	lockRingGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(115, 230, 255)),
		ColorSequenceKeypoint.new(0.50, Color3.fromRGB(255, 225, 85)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(115, 230, 255))
	})
	lockRingGrad.Parent = lockRingStroke

	local tracer = Instance.new("Frame")
	tracer.AnchorPoint = Vector2.new(0.5, 0.5)
	tracer.BackgroundColor3 = Config.ESPColor
	tracer.BorderSizePixel = 0
	tracer.Visible = false
	tracer.ZIndex = 99
	tracer.Parent = espFolder

	local hpBg = Instance.new("Frame")
	hpBg.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
	hpBg.BorderSizePixel = 0
	hpBg.Visible = false
	hpBg.ZIndex = 101
	hpBg.Parent = espFolder

	local hpBgCorner = Instance.new("UICorner")
	hpBgCorner.CornerRadius = UDim.new(1, 0)
	hpBgCorner.Parent = hpBg

	local hpFill = Instance.new("Frame")
	hpFill.Size = UDim2.new(1, 0, 1, 0)
	hpFill.BackgroundColor3 = Color3.fromRGB(60, 235, 115)
	hpFill.BorderSizePixel = 0
	hpFill.ZIndex = 102
	hpFill.Parent = hpBg

	local hpFillCorner = Instance.new("UICorner")
	hpFillCorner.CornerRadius = UDim.new(1, 0)
	hpFillCorner.Parent = hpFill

	local tagGui = Instance.new("BillboardGui")
	tagGui.Name = randomName()
	tagGui.AlwaysOnTop = true
	tagGui.LightInfluence = 0
	tagGui.Size = UDim2.new(0, 156, 0, 36)
	tagGui.StudsOffset = Vector3.new(0, 2.9, 0)
	tagGui.Enabled = false
	tagGui.Parent = espFolder

	local tagBg = Instance.new("Frame")
	tagBg.Size = UDim2.new(1, 0, 1, 0)
	tagBg.BackgroundColor3 = Color3.fromRGB(12, 10, 20)
	tagBg.BackgroundTransparency = 0.14
	tagBg.BorderSizePixel = 0
	tagBg.Parent = tagGui

	local tagCorner = Instance.new("UICorner")
	tagCorner.CornerRadius = UDim.new(0, 8)
	tagCorner.Parent = tagBg

	local tagStroke = Instance.new("UIStroke")
	tagStroke.Color = Config.ESPColor
	tagStroke.Thickness = 1.4
	tagStroke.Transparency = 0.15
	tagStroke.Parent = tagBg

	local tagLabel = Instance.new("TextLabel")
	tagLabel.Size = UDim2.new(1, -8, 0, 20)
	tagLabel.Position = UDim2.new(0, 4, 0, 2)
	tagLabel.BackgroundTransparency = 1
	tagLabel.Text = targetPlayer.DisplayName
	tagLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	styleTextLabel(tagLabel, 10.5, true)
	tagLabel.TextTruncate = Enum.TextTruncate.AtEnd
	tagLabel.Parent = tagBg

	local miniHpBg = Instance.new("Frame")
	miniHpBg.Size = UDim2.new(1, -10, 0, 4)
	miniHpBg.Position = UDim2.new(0, 5, 1, -7)
	miniHpBg.BackgroundColor3 = Color3.fromRGB(28, 22, 38)
	miniHpBg.BorderSizePixel = 0
	miniHpBg.Parent = tagBg

	local miniHpCorner = Instance.new("UICorner")
	miniHpCorner.CornerRadius = UDim.new(1, 0)
	miniHpCorner.Parent = miniHpBg

	local miniHpFill = Instance.new("Frame")
	miniHpFill.Size = UDim2.new(1, 0, 1, 0)
	miniHpFill.BackgroundColor3 = Color3.fromRGB(70, 245, 130)
	miniHpFill.BorderSizePixel = 0
	miniHpFill.Parent = miniHpBg

	local miniHpFillCorner = Instance.new("UICorner")
	miniHpFillCorner.CornerRadius = UDim.new(1, 0)
	miniHpFillCorner.Parent = miniHpFill

	espCache[targetPlayer] = {
		Highlight = highlight,
		Box = box,
		BoxStroke = boxStroke,
		CornerHolder = cornerHolder,
		Brackets = brackets,
		LockRing = lockRing,
		LockRingGrad = lockRingGrad,
		Tracer = tracer,
		HpBg = hpBg,
		HpFill = hpFill,
		TagGui = tagGui,
		TagBg = tagBg,
		TagStroke = tagStroke,
		TagLabel = tagLabel,
		MiniHpFill = miniHpFill
	}
end

local function removePlayerESP(targetPlayer)
	local data = espCache[targetPlayer]
	if data then
		data.Highlight:Destroy()
		data.Box:Destroy()
		data.LockRing:Destroy()
		data.Tracer:Destroy()
		data.HpBg:Destroy()
		data.TagGui:Destroy()
		espCache[targetPlayer] = nil
	end
end

for _, p in ipairs(Players:GetPlayers()) do
	createPlayerESP(p)
end

Players.PlayerAdded:Connect(function(p)
	createPlayerESP(p)
	p:GetPropertyChangedSignal("Team"):Connect(function()
		syncTeamMap()
		if teamWhitelistPopup.Visible then
			refreshPlayerWhitelistUI()
		end
	end)
	p:GetPropertyChangedSignal("TeamColor"):Connect(function()
		syncTeamMap()
		if teamWhitelistPopup.Visible then
			refreshPlayerWhitelistUI()
		end
	end)
	p.AttributeChanged:Connect(function()
		syncTeamMap()
	end)
	task.wait(0.2)
	syncTeamMap()
end)

Players.PlayerRemoving:Connect(function(p)
	removePlayerESP(p)
	Config.ManualExcluded[p.UserId] = nil
	Config.ManualIncluded[p.UserId] = nil
	Config.AutoTeamMap[p.UserId] = nil
	if teamWhitelistPopup.Visible then
		refreshPlayerWhitelistUI()
	end
end)

player:GetPropertyChangedSignal("Team"):Connect(function()
	syncTeamMap()
	if teamWhitelistPopup.Visible then
		refreshPlayerWhitelistUI()
	end
end)

player:GetPropertyChangedSignal("TeamColor"):Connect(function()
	syncTeamMap()
	if teamWhitelistPopup.Visible then
		refreshPlayerWhitelistUI()
	end
end)

player.AttributeChanged:Connect(function()
	syncTeamMap()
end)

task.defer(syncTeamMap)

-- ==========================================
-- 13. ระบบล็อคเป้าไวและแม่นยำ + วาปไปข้างหลังเป้าที่ล็อค
-- ==========================================
local partNameMapping = {
	Head = {"Head"},
	Torso = {"UpperTorso", "Torso", "HumanoidRootPart"},
	LeftArm = {"LeftUpperArm", "Left Arm"},
	RightArm = {"RightUpperArm", "Right Arm"},
	LeftLeg = {"LeftUpperLeg", "Left Leg"},
	RightLeg = {"RightUpperLeg", "Right Leg"}
}

local lockedTargetPlayer = nil
local lockedTargetPart = nil
local warpTimer = 0
local lastSafePos = nil
local recoveryCooldown = 0

local function getEnabledBodyParts(character)
	local parts = {}
	for key, enabled in pairs(Config.TargetParts) do
		if enabled and partNameMapping[key] then
			for _, partName in ipairs(partNameMapping[key]) do
				local found = character:FindFirstChild(partName)
				if found and found:IsA("BasePart") then
					table.insert(parts, found)
					break
				end
			end
		end
	end
	if #parts == 0 then
		local fallback = character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart")
		if fallback and fallback:IsA("BasePart") then
			table.insert(parts, fallback)
		end
	end
	return parts
end

local function isTargetVisible(targetPart, targetCharacter, rayParams)
	if not Config.WallCheck then return true end
	local origin = camera.CFrame.Position
	local direction = targetPart.Position - origin
	local result = Workspace:Raycast(origin, direction, rayParams)
	if result then
		return result.Instance:IsDescendantOf(targetCharacter)
	end
	return true
end

local function getPredictedAimPosition(targetPart, targetCharacter, camPos)
	local basePos = targetPart.Position
	if Config.PredictionFactor <= 0 then
		return basePos
	end
	local root = targetCharacter and (targetCharacter:FindFirstChild("HumanoidRootPart") or targetPart)
	if root and root:IsA("BasePart") then
		local vel = root.AssemblyLinearVelocity
		if vel.Magnitude > 0.35 then
			local dist = (basePos - camPos).Magnitude
			local travelTime = math.clamp(dist / 250, 0, 0.24)
			return basePos + (vel * travelTime * Config.PredictionFactor)
		end
	end
	return basePos
end

local function evaluatePlayerCandidate(targetPlayer, screenCenter, camPos, fovMultiplier, rayParams)
	if not targetPlayer or isFriendlyTarget(targetPlayer) or not targetPlayer.Character then
		return nil
	end

	local humanoid = targetPlayer.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then
		return nil
	end

	local bestPart = nil
	local bestAimPos = nil
	local bestScore = math.huge
	local maxFov = Config.FOVRadius * fovMultiplier

	local candidateParts = getEnabledBodyParts(targetPlayer.Character)
	for _, part in ipairs(candidateParts) do
		local aimPos = getPredictedAimPosition(part, targetPlayer.Character, camPos)
		local screenPos, onScreen = camera:WorldToViewportPoint(aimPos)
		if onScreen and screenPos.Z > 0 then
			local worldDistance = (part.Position - camPos).Magnitude
			local fovDist = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
			if worldDistance <= Config.LockMaxDistance and fovDist <= maxFov and isTargetVisible(part, targetPlayer.Character, rayParams) then
				local headPriority = (part.Name == "Head" and Config.TargetParts.Head) and -12 or 0
				local score = fovDist + (worldDistance * 0.05) + headPriority
				if score < bestScore then
					bestScore = score
					bestPart = part
					bestAimPos = aimPos
				end
			end
		end
	end

	if bestPart and bestAimPos then
		return {
			Player = targetPlayer,
			Part = bestPart,
			AimPos = bestAimPos,
			Score = bestScore
		}
	end
	return nil
end

local function getBestTargetInFOV()
	local viewport = camera.ViewportSize
	local screenCenter = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)
	local camPos = camera.CFrame.Position
	local validCount = 0

	local rayParams = nil
	if Config.WallCheck then
		rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.FilterDescendantsInstances = {player.Character, camera}
	end

	local bestCandidate = nil
	for _, targetPlayer in ipairs(Players:GetPlayers()) do
		local cand = evaluatePlayerCandidate(targetPlayer, screenCenter, camPos, 1.0, rayParams)
		if cand then
			validCount += 1
			if not bestCandidate or cand.Score < bestCandidate.Score then
				bestCandidate = cand
			end
		end
	end

	if Config.StickyAim and lockedTargetPlayer then
		local stickyCandidate = evaluatePlayerCandidate(lockedTargetPlayer, screenCenter, camPos, 1.45, rayParams)
		if stickyCandidate then
			return stickyCandidate.Part, stickyCandidate.AimPos, stickyCandidate.Player, validCount
		end
		lockedTargetPlayer = nil
	end

	if bestCandidate then
		lockedTargetPlayer = bestCandidate.Player
		return bestCandidate.Part, bestCandidate.AimPos, bestCandidate.Player, validCount
	end

	return nil, nil, nil, validCount
end

local function warpBehindTarget(targetPlr)
	if not targetPlr or not targetPlr.Character then return end
	local targetRoot = targetPlr.Character:FindFirstChild("HumanoidRootPart")
	local myChar = player.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if not targetRoot or not myRoot then return end

	local backDir = -targetRoot.CFrame.LookVector
	local flatBack = Vector3.new(backDir.X, 0, backDir.Z)
	if flatBack.Magnitude < 0.01 then
		flatBack = Vector3.new(0, 0, 1)
	else
		flatBack = flatBack.Unit
	end

	local behindPos = targetRoot.Position + (flatBack * Config.WarpBehindDistance) + Vector3.new(0, 0.5, 0)
	local lookAtTarget = CFrame.lookAt(behindPos, Vector3.new(targetRoot.Position.X, behindPos.Y, targetRoot.Position.Z))
	myRoot.AssemblyLinearVelocity = Vector3.zero
	myRoot.CFrame = lookAtTarget
	lastSafePos = myRoot.Position
end

-- ==========================================
-- 14. ระบบการเคลื่อนที่ + ป้องกันการพุ่งผิดปกติ
-- ==========================================
RunService.Heartbeat:Connect(function(dt)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp then return end

	if Config.WarpBehindEnabled and Config.TargetLockEnabled and lockedTargetPlayer then
		warpTimer += dt
		if warpTimer >= Config.WarpCooldown then
			warpTimer = 0
			warpBehindTarget(lockedTargetPlayer)
		end
	else
		warpTimer = 0
	end

	if recoveryCooldown > 0 then
		recoveryCooldown -= dt
		hum.WalkSpeed = NORMAL_SPEED
		hum.JumpPower = NORMAL_JUMP
		lastSafePos = hrp.Position
		return
	end

	local desiredSpeed = Config.SpeedEnabled and Config.WalkSpeed or NORMAL_SPEED
	local desiredJump = Config.JumpEnabled and Config.JumpPower or NORMAL_JUMP

	if Config.AntiServerDetect and lastSafePos and not Config.WarpBehindEnabled then
		local horizontalDist = (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(lastSafePos.X, 0, lastSafePos.Z)).Magnitude
		local expectedMaxDist = (desiredSpeed * dt * 2.4) + 3.2
		if horizontalDist > expectedMaxDist and hrp.AssemblyLinearVelocity.Magnitude < 5 then
			recoveryCooldown = 0.35
			hum.WalkSpeed = NORMAL_SPEED
			hum.JumpPower = NORMAL_JUMP
			return
		end
	end

	lastSafePos = hrp.Position
	if hum.WalkSpeed ~= desiredSpeed then
		hum.WalkSpeed = desiredSpeed
	end
	if not hum.UseJumpPower then
		hum.UseJumpPower = true
	end
	if hum.JumpPower ~= desiredJump then
		hum.JumpPower = desiredJump
	end
end)

-- ==========================================
-- 15. ลูปอัปเดตภาพ เอฟเฟกต์ GUI เต็มระบบ FOV ล็อคเป้า และ ESP เอฟเฟกต์
-- ==========================================
local statusAccum = 0
local espAccum = 0
local fpsCounterFrames = 0
local fpsCounterAccum = 0
local currentMeasuredFPS = 60
local animClock = 0

RunService.RenderStepped:Connect(function(dt)
	local safeDt = math.clamp(dt, 0.001, 0.05)
	local effDt = safeDt * Config.UIEffectIntensity
	animClock += effDt

	fpsCounterFrames += 1
	fpsCounterAccum += math.max(dt, 0.0001)
	if fpsCounterAccum >= 0.5 then
		currentMeasuredFPS = math.floor((fpsCounterFrames / fpsCounterAccum) + 0.5)
		fpsCounterFrames = 0
		fpsCounterAccum = 0
	end

	-- หมุนกาแล็กซีตรงกลาง GUI
	if Config.UIGalaxyCenter and mainFrame.Visible and galaxyCenterHolder.Visible then
		galaxyArmA.Rotation = (galaxyArmA.Rotation + (effDt * 135)) % 360
		galaxyArmB.Rotation = (galaxyArmB.Rotation + (effDt * 135)) % 360
		local corePulse = 1 + math.sin(animClock * 6) * (0.14 * math.min(Config.UIEffectIntensity, 1.5))
		galaxyCore.Size = UDim2.new(0, 56 * corePulse, 0, 56 * corePulse)
	end

	-- เอฟเฟกต์ดวงดาวบีบ/พุ่งออกจากพื้นหลัง GUI
	if Config.UIStarburst and mainFrame.Visible and starburstHolder.Visible then
		local frameW = math.max(mainFrame.AbsoluteSize.X * 0.52, 120)
		local frameH = math.max(mainFrame.AbsoluteSize.Y * 0.52, 160)
		for _, sp in ipairs(starParticles) do
			local t = (animClock * sp.Speed + sp.Phase) % 1
			local radialProgress = math.pow(t, 1.35)
			local distX = math.cos(sp.Angle) * radialProgress * frameW
			local distY = math.sin(sp.Angle) * radialProgress * frameH
			local sz = math.clamp(2 + math.sin(t * math.pi) * sp.MaxSize * math.min(Config.UIEffectIntensity, 1.4), 2, 16)
			local transp = 1 - math.sin(t * math.pi) * 0.85

			sp.Frame.Position = UDim2.new(0.5, distX, 0.5, distY)
			sp.Frame.Size = UDim2.new(0, sz, 0, sz)
			sp.Frame.BackgroundTransparency = math.clamp(transp, 0.1, 0.95)
			sp.Frame.Rotation = sp.Frame.Rotation + (effDt * 90)
		end
	end

	-- เอฟเฟกต์ประกายระยิบระยับ
	if Config.UISparkles and mainFrame.Visible and sparkleHolder.Visible then
		for _, sp in ipairs(sparkleItems) do
			local wave = (math.sin(animClock * sp.Freq + sp.Phase) + 1) * 0.5
			local sz = 2 + wave * 6 * math.min(Config.UIEffectIntensity, 1.4)
			sp.Frame.Size = UDim2.new(0, sz, 0, sz)
			sp.Frame.BackgroundTransparency = 1 - (wave * 0.85)
			sp.Frame.Rotation = sp.Frame.Rotation + (effDt * 120)
		end
	end

	-- เอฟเฟกต์คลื่นแสงพลาสม่า
	if Config.UIPlasmaWave and mainFrame.Visible and plasmaWaveHolder.Visible then
		local yA = 0.5 + math.sin(animClock * 2.2) * 0.28
		local yB = 0.5 + math.cos(animClock * 1.8) * 0.28
		plasmaBandA.Position = UDim2.new(0.5, math.sin(animClock * 1.4) * 28, yA, 0)
		plasmaBandA.Rotation = math.sin(animClock * 1.1) * 18
		plasmaBandB.Position = UDim2.new(0.5, math.cos(animClock * 1.6) * 28, yB, 0)
		plasmaBandB.Rotation = math.cos(animClock * 1.3) * -18
	end

	-- เอฟเฟกต์กลุ่มดาวเชื่อมต่อกัน
	if Config.UIConstellation and mainFrame.Visible and constellationHolder.Visible then
		local w = math.max(mainFrame.AbsoluteSize.X, 240)
		local h = math.max(mainFrame.AbsoluteSize.Y, 320)
		for _, nd in ipairs(constNodes) do
			nd.X = nd.X + nd.Vx * Config.UIEffectIntensity
			nd.Y = nd.Y + nd.Vy * Config.UIEffectIntensity
			if nd.X < 0.06 or nd.X > 0.94 then nd.Vx = -nd.Vx end
			if nd.Y < 0.06 or nd.Y > 0.94 then nd.Vy = -nd.Vy end
			nd.Frame.Position = UDim2.new(nd.X, 0, nd.Y, 0)
		end
		for _, lk in ipairs(constLinks) do
			local ax, ay = lk.A.X * w, lk.A.Y * h
			local bx, by = lk.B.X * w, lk.B.Y * h
			local dx, dy = bx - ax, by - ay
			local dist = math.sqrt(dx * dx + dy * dy)
			lk.Frame.Position = UDim2.new(0, (ax + bx) * 0.5, 0, (ay + by) * 0.5)
			lk.Frame.Size = UDim2.new(0, dist, 0, 1.4)
			lk.Frame.Rotation = math.deg(math.atan2(dy, dx))
		end
	end

	-- เอฟเฟกต์ฝนแสงนีออนร่วง
	if Config.UIRainParticles and mainFrame.Visible and rainHolder.Visible then
		for _, rd in ipairs(rainDrops) do
			rd.Y = (rd.Y + rd.Speed * effDt) % 1
			rd.Frame.Position = UDim2.new(rd.X, 0, rd.Y, 0)
		end
	end

	-- เอฟเฟกต์ลำแสงสแกนเลเซอร์วิ่งผ่าน GUI
	if Config.UIScanline and mainFrame.Visible and scanlineHolder.Visible then
		local h = math.max(mainFrame.AbsoluteSize.Y, 300)
		local scanY = ((animClock * 115) % (h + 40)) - 20
		scanBeam.Position = UDim2.new(0, 0, 0, scanY)
	end

	-- เอฟเฟกต์กรอบเรืองแสงปริซึม
	if Config.UIPrismGlow and mainFrame.Visible and prismGlowHolder.Visible then
		prismGrad.Rotation = (prismGrad.Rotation + (effDt * 180)) % 360
	end

	-- เอฟเฟกต์สายฟ้าตาม GUI
	if Config.UILightningEffect and mainFrame.Visible and lightningHolder.Visible then
		for _, bolt in ipairs(lightningBolts) do
			if bolt.Life > 0 then
				bolt.Life -= effDt
				if bolt.Life <= 0 then
					hideLightningBolt(bolt)
				end
			else
				bolt.Timer -= effDt
				if bolt.Timer <= 0 then
					bolt.Timer = math.random(12, 35) * 0.01
					bolt.Life = math.random(5, 11) * 0.01
					drawLightningBolt(bolt)
				end
			end
		end
	end

	-- หมุนขอบไฟ GUI และปุ่มย่อ M7
	if Config.UIFireBorder then
		mainFireBorderGrad.Rotation = (mainFireBorderGrad.Rotation + (effDt * 210)) % 360
	end
	m7FireGrad.Rotation = (m7FireGrad.Rotation + (safeDt * 320)) % 360

	if Config.FOVFireEffect and fovFireRing.Visible then
		fovFireGrad.Rotation = (fovFireGrad.Rotation + (safeDt * 460)) % 360
	end
	if Config.FOVLockAura and fovOuterAura.Visible then
		fovOuterGrad.Rotation = (fovOuterGrad.Rotation - (safeDt * 280)) % 360
	end

	local rainbowColor = Color3.fromHSV((tick() * 0.25) % 1, 0.85, 1)
	local baseFovColor = Config.FOVRainbow and rainbowColor or Config.FOVColor

	if Config.UIRainbow or Config.UIChromaticPulse then
		local pulseCol = Config.UIChromaticPulse and Color3.fromHSV((animClock * 0.35) % 1, 0.78, 1) or rainbowColor
		mainStroke.Color = pulseCol
		headerLine.BackgroundColor3 = pulseCol
		headerAccentBar.BackgroundColor3 = pulseCol
		headerStroke.Color = pulseCol
		m7OuterStroke.Color = pulseCol
		scrollContainer.ScrollBarImageColor3 = pulseCol
	end

	local hasLockedTarget = false
	local lockedName = ""
	local lockedScreenPos = nil
	lockedTargetPart = nil

	if Config.TargetLockEnabled then
		local bestPart, aimPos, targetPlr = getBestTargetInFOV()

		if aimPos then
			hasLockedTarget = true
			lockedTargetPart = bestPart
			lockedName = targetPlr and targetPlr.DisplayName or "Target"
			local scrPos, onScr = camera:WorldToViewportPoint(aimPos)
			if onScr and scrPos.Z > 0 then
				lockedScreenPos = Vector2.new(scrPos.X, scrPos.Y)
			end

			local currentPos = camera.CFrame.Position
			local currentLook = camera.CFrame.LookVector
			local toTarget = aimPos - currentPos
			if toTarget.Magnitude > 0.01 then
				local desiredLook = toTarget.Unit
				local angleDot = math.clamp(currentLook:Dot(desiredLook), -1, 1)
				if angleDot < 0.99997 then
					if Config.InstantSnapLock or Config.LockSpeed >= 0.98 then
						camera.CFrame = CFrame.lookAt(currentPos, aimPos)
					else
						local rate = math.clamp(Config.LockSpeed * 65, 10, 95)
						local alpha = 1 - math.exp(-rate * safeDt)
						local smoothLook = currentLook:Lerp(desiredLook, alpha)
						if smoothLook.Magnitude > 0.001 then
							camera.CFrame = CFrame.lookAt(currentPos, currentPos + smoothLook.Unit)
						end
					end
				end
			end
		end

		local pulse = 1 + math.sin(animClock * (hasLockedTarget and 14 or 5)) * (hasLockedTarget and 0.045 or 0.015)
		fovCircle.Size = UDim2.new(0, Config.FOVRadius * 2 * pulse, 0, Config.FOVRadius * 2 * pulse)
		fovCircle.BackgroundColor3 = hasLockedTarget and Color3.fromRGB(110, 225, 255) or baseFovColor
		fovCircle.BackgroundTransparency = hasLockedTarget and 0.89 or 0.96
		fovStroke.Color = hasLockedTarget and Color3.fromRGB(255, 220, 85) or baseFovColor
		fovStroke.Thickness = hasLockedTarget and 3.2 or 2.5
		fovOuterAura.Visible = Config.FOVLockAura
		fovOuterAura.Size = hasLockedTarget and UDim2.new(1, 34, 1, 34) or UDim2.new(1, 24, 1, 24)
		fovOuterStroke.Transparency = hasLockedTarget and 0.12 or 0.65
		fovCenterDot.Size = hasLockedTarget and UDim2.new(0, 9, 0, 9) or UDim2.new(0, 6, 0, 6)
		fovCenterDot.BackgroundColor3 = hasLockedTarget and Color3.fromRGB(130, 235, 255) or Color3.fromRGB(255, 255, 255)
	else
		lockedTargetPlayer = nil
		fovCircle.Size = UDim2.new(0, Config.FOVRadius * 2, 0, Config.FOVRadius * 2)
		fovCircle.BackgroundTransparency = 0.96
		fovStroke.Color = baseFovColor
		fovStroke.Thickness = 2.5
		fovOuterAura.Visible = false
		fovCenterDot.Size = UDim2.new(0, 6, 0, 6)
		fovCenterDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	end

	if Config.FOVSnapLine and Config.TargetLockEnabled and hasLockedTarget and lockedScreenPos then
		local vp = camera.ViewportSize
		local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
		local diff = lockedScreenPos - center
		local dist = diff.Magnitude
		if dist > 4 then
			local mid = (center + lockedScreenPos) * 0.5
			snapLine.Position = UDim2.new(0, mid.X, 0, mid.Y)
			snapLine.Size = UDim2.new(0, dist, 0, 2.2)
			snapLine.Rotation = math.deg(math.atan2(diff.Y, diff.X))
			snapLine.BackgroundColor3 = Color3.fromHSV((animClock * 0.6) % 1, 0.75, 1)
			snapLine.Visible = true
		else
			snapLine.Visible = false
		end
	else
		snapLine.Visible = false
	end

	statusAccum += safeDt
	if statusAccum >= 0.15 then
		statusAccum = 0
		clockLabel.Text = "🕒 " .. os.date("%H:%M:%S")
		local duelSuffix = (Config.DuelMode ~= "OFF") and (" [" .. Config.DuelMode .. "]") or ""
		local warpSuffix = Config.WarpBehindEnabled and " [Warp]" or ""

		if Config.TargetLockEnabled then
			if hasLockedTarget then
				statusLabel.Text = "⚡ ล็อค: " .. lockedName .. warpSuffix .. duelSuffix .. "  |  " .. tostring(currentMeasuredFPS) .. " FPS"
				statusLabel.TextColor3 = Color3.fromRGB(255, 220, 95)
			else
				statusLabel.Text = "● พร้อมล็อค" .. warpSuffix .. duelSuffix .. "  |  " .. tostring(currentMeasuredFPS) .. " FPS"
				statusLabel.TextColor3 = Color3.fromRGB(150, 235, 255)
			end
		else
			statusLabel.Text = "⚡ v9.0 Studio" .. warpSuffix .. duelSuffix .. "  |  " .. tostring(currentMeasuredFPS) .. " FPS"
			statusLabel.TextColor3 = Color3.fromRGB(150, 235, 255)
		end
	end

	local espInterval = Config.HighFPSMode and 0.012 or 0.008
	espAccum += safeDt
	if espAccum < espInterval then return end
	espAccum = 0

	local viewportSize = camera.ViewportSize
	local bottomCenter = Vector2.new(viewportSize.X * 0.5, viewportSize.Y)
	local activeESPColor = Config.ESPRainbow and rainbowColor or Config.ESPColor
	local camPos = camera.CFrame.Position

	for targetPlayer, data in pairs(espCache) do
		local char = targetPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local head = char and char:FindFirstChild("Head")

		if char and hum and hum.Health > 0 and hrp and head then
			local worldDist = (hrp.Position - camPos).Magnitude
			if worldDist <= Config.ESPMaxDistance then
				local isFriendly = isFriendlyTarget(targetPlayer)
				local isCurrentLock = hasLockedTarget and (targetPlayer == lockedTargetPlayer)
				local finalColor = isFriendly and Color3.fromRGB(70, 240, 140)
					or (isCurrentLock and Color3.fromRGB(120, 235, 255) or activeESPColor)
				local studsDist = math.floor(worldDist + 0.5)
				local hpRatio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)

				if Config.HighlightESPEnabled then
					data.Highlight.Adornee = char
					data.Highlight.FillColor = finalColor
					data.Highlight.OutlineColor = isCurrentLock and Color3.fromRGB(255, 235, 120) or finalColor
					data.Highlight.FillTransparency = isCurrentLock and 0.52 or 0.72
					data.Highlight.Enabled = true
				else
					data.Highlight.Enabled = false
				end

				if Config.NameESPEnabled then
					data.TagGui.Adornee = head
					data.TagGui.Enabled = true
					local prefix = isCurrentLock and "⚡ LOCKED | " or ""
					data.TagLabel.Text = prefix .. targetPlayer.DisplayName .. " [" .. tostring(studsDist) .. "m]"
					data.TagLabel.TextColor3 = isFriendly and Color3.fromRGB(115, 255, 175)
						or (isCurrentLock and Color3.fromRGB(150, 240, 255) or Color3.fromRGB(255, 255, 255))
					data.TagBg.BackgroundColor3 = isCurrentLock and Color3.fromRGB(16, 22, 42) or Color3.fromRGB(12, 10, 20)
					data.TagStroke.Color = finalColor
					data.TagStroke.Thickness = isCurrentLock and 2.1 or 1.3
					data.MiniHpFill.Size = UDim2.new(hpRatio, 0, 1, 0)
					data.MiniHpFill.BackgroundColor3 = Color3.fromHSV(hpRatio * 0.33, 0.85, 0.95)
				else
					data.TagGui.Enabled = false
				end

				local aimAnchorPart = isCurrentLock and lockedTargetPart or head
				local aimScreenPos, aimOnScreen = camera:WorldToViewportPoint(aimAnchorPart.Position)
				if Config.LockRingESPEnabled and isCurrentLock and aimOnScreen and aimScreenPos.Z > 0 then
					local ringPulse = 36 + math.sin(animClock * 16) * 8
					data.LockRing.Position = UDim2.new(0, aimScreenPos.X, 0, aimScreenPos.Y)
					data.LockRing.Size = UDim2.new(0, ringPulse, 0, ringPulse)
					data.LockRing.Rotation = (animClock * 240) % 360
					data.LockRingGrad.Rotation = (animClock * 360) % 360
					data.LockRing.Visible = true
				else
					data.LockRing.Visible = false
				end

				local needs2D = Config.BoxESPEnabled or Config.CornerESPEnabled or Config.TracerESPEnabled or Config.HealthBarEnabled
				if needs2D then
					local hrpPos, onScreen = camera:WorldToViewportPoint(hrp.Position)
					if onScreen and hrpPos.Z > 0 then
						local topPos = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 0.8, 0))
						local botPos = camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.0, 0))

						local boxHeight = math.max(math.abs(botPos.Y - topPos.Y), 12)
						local boxWidth = boxHeight * 0.62
						local boxX = hrpPos.X - (boxWidth * 0.5)
						local boxY = topPos.Y

						if Config.BoxESPEnabled or Config.CornerESPEnabled then
							data.Box.Position = UDim2.new(0, boxX, 0, boxY)
							data.Box.Size = UDim2.new(0, boxWidth, 0, boxHeight)
							data.Box.BackgroundColor3 = finalColor
							data.Box.BackgroundTransparency = isCurrentLock and 0.84 or 0.94
							data.BoxStroke.Enabled = Config.BoxESPEnabled
							data.BoxStroke.Color = finalColor
							data.BoxStroke.Thickness = isCurrentLock and 2.4 or 1.7
							data.Box.Visible = true

							data.CornerHolder.Visible = Config.CornerESPEnabled
							if Config.CornerESPEnabled then
								for _, br in ipairs(data.Brackets) do
									br.BackgroundColor3 = finalColor
								end
							end
						else
							data.Box.Visible = false
							data.CornerHolder.Visible = false
						end

						if Config.TracerESPEnabled then
							local targetFoot = Vector2.new(hrpPos.X, botPos.Y)
							local diff = targetFoot - bottomCenter
							local length = diff.Magnitude
							local mid = (bottomCenter + targetFoot) * 0.5
							local angle = math.deg(math.atan2(diff.Y, diff.X))

							data.Tracer.Position = UDim2.new(0, mid.X, 0, mid.Y)
							data.Tracer.Size = UDim2.new(0, length, 0, isCurrentLock and 2.4 or 1.5)
							data.Tracer.Rotation = angle
							data.Tracer.BackgroundColor3 = finalColor
							data.Tracer.Visible = true
						else
							data.Tracer.Visible = false
						end

						if Config.HealthBarEnabled then
							data.HpBg.Position = UDim2.new(0, boxX - 7, 0, boxY)
							data.HpBg.Size = UDim2.new(0, 4, 0, boxHeight)
							data.HpFill.Position = UDim2.new(0, 0, 1 - hpRatio, 0)
							data.HpFill.Size = UDim2.new(1, 0, hpRatio, 0)
							data.HpFill.BackgroundColor3 = Color3.fromHSV(hpRatio * 0.33, 0.85, 0.95)
							data.HpBg.Visible = true
						else
							data.HpBg.Visible = false
						end
					else
						data.Box.Visible = false
						data.CornerHolder.Visible = false
						data.Tracer.Visible = false
						data.HpBg.Visible = false
					end
				else
					data.Box.Visible = false
					data.CornerHolder.Visible = false
					data.Tracer.Visible = false
					data.HpBg.Visible = false
				end
			else
				data.Highlight.Enabled = false
				data.Box.Visible = false
				data.CornerHolder.Visible = false
				data.LockRing.Visible = false
				data.Tracer.Visible = false
				data.HpBg.Visible = false
				data.TagGui.Enabled = false
			end
		else
			data.Highlight.Enabled = false
			data.Box.Visible = false
			data.CornerHolder.Visible = false
			data.LockRing.Visible = false
			data.Tracer.Visible = false
			data.HpBg.Visible = false
			data.TagGui.Enabled = false
		end
	end
end)
