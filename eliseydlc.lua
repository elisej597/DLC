local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local Lighting = game:GetService("Lighting")
local lp = Players.LocalPlayer
if not lp then return end
local pGui = lp:WaitForChild("PlayerGui")
if pGui:FindFirstChild("EliseyDLL_V20") then pGui.EliseyDLL_V20:Destroy() end
local ACCENT = Color3.fromRGB(255, 85, 175)
local ACCENT_DIM = Color3.fromRGB(160, 45, 105)
local ACCENT_DARK = Color3.fromRGB(130, 28, 82)
local PARTICLE_MAIN = Color3.fromRGB(255, 70, 170)
local PARTICLE_SEC = Color3.fromRGB(255, 200, 235)
local BG_DARK = Color3.fromRGB(11, 11, 15)
local BG_PANEL = Color3.fromRGB(17, 17, 23)
local BG_ELEM = Color3.fromRGB(24, 24, 32)
local BORDER = Color3.fromRGB(45, 45, 56)
local cfg = {
theme = "Pink",
espEnabled = true, box = true, fill = true, chams = true,
skeleton = true, headDot = true, tracers = false, info = true,
weaponEsp = true, visCheckEsp = true, useTeamColor = false, maxEspDist = 1200,
offscreenArrows = true, radar = true, lootEsp = false,
aim = true, flickOnShot = true, snapLine = true, aimPart = "Head",
wallCheck = true, showFov = true, fovRadius = 120, smooth = 0.16,
prediction = true, predAmount = 0.13, triggerbot = false,
hitboxExpand = false, hitboxSize = 6,
walkSpeed = 16, jumpPower = 50, infJump = true,
fly = false, flySpeed = 65, dash = true,
noclip = false, spinbot = false, spinSpeed = 25, hackerSkin = true, jumpRings = true,
customSky = true, skyTheme = "Anime Sakura", camFov = 70, freecam = false,
bulletTracers = true,
teamCheck = true, watermark = true, keybinds = true, hitLogs = true,
hitSound = true, hitSoundName = "Rust Crunch", hitEffect = true, hit3D = true, crosshair = true, unloaded = false
}
local HIT_SOUNDS = {
["Rust Crunch"] = "rbxassetid://4764109000",
["Meow"] = "rbxassetid://7148585764",
["Skeet Bell"] = "rbxassetid://4817809188",
["Rust Headshot"] = "rbxassetid://160432334",
["Cod Marker"] = "rbxassetid://5952120301",
["Anime Pop"] = "rbxassetid://9119713951",
["Laser Zap"] = "rbxassetid://138087017"
}
local binds = {
menu = { kind = "KeyCode", value = Enum.KeyCode.Insert, label = "Insert" },
aim = { kind = "UserInputType", value = Enum.UserInputType.MouseButton2, label = "RMB" },
espToggle = { kind = "KeyCode", value = Enum.KeyCode.F3, label = "F3" },
noclip = { kind = "KeyCode", value = Enum.KeyCode.N, label = "N" },
spin = { kind = "KeyCode", value = Enum.KeyCode.C, label = "C" },
fly = { kind = "KeyCode", value = Enum.KeyCode.F, label = "F" },
dash = { kind = "KeyCode", value = Enum.KeyCode.Q, label = "Q" },
freecam = { kind = "KeyCode", value = Enum.KeyCode.V, label = "V" }
}
local waitingBindFor, lastShotTime, lastDashTime, currentBestTarget = nil, 0, 0, nil
local conns, visuals, lootVisuals, themeUpdaters, savedHitboxes = {}, {}, {}, {}, {}
local function bind(c) table.insert(conns, c) return c end
local gui = Instance.new("ScreenGui")
gui.Name = "EliseyDLL_V20"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.Parent = pGui
local visualLayer = Instance.new("Folder", gui)
visualLayer.Name = "ESPLayer"
local savedLighting = {
ClockTime = Lighting.ClockTime, Brightness = Lighting.Brightness,
Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
ColorShift_Top = Lighting.ColorShift_Top, ColorShift_Bottom = Lighting.ColorShift_Bottom
}
local hiddenOldSky = {}
for _, obj in ipairs(Lighting:GetChildren()) do
if obj:IsA("Sky") or obj:IsA("Atmosphere") then table.insert(hiddenOldSky, obj) end
end
local customSkyObj = Instance.new("Sky")
customSkyObj.Name = "EliseyCustomSky"
customSkyObj.StarCount = 4500
customSkyObj.CelestialBodiesShown = true
local customAtmObj = Instance.new("Atmosphere")
customAtmObj.Name = "EliseyAtmosphere"
local customBloom = Instance.new("BloomEffect")
customBloom.Name = "EliseyBloom"
customBloom.Intensity = 0.45
customBloom.Size = 24
customBloom.Threshold = 1.15
local customCC = Instance.new("ColorCorrectionEffect")
customCC.Name = "EliseyColorCorrection"
customCC.Saturation = 0.2
customCC.Contrast = 0.08
local SKY_PRESETS = {
["Anime Sakura"] = {
clock = 17.6, brightness = 2.2, ambient = Color3.fromRGB(145, 95, 130), outdoor = Color3.fromRGB(185, 125, 165),
topShift = Color3.fromRGB(255, 175, 220), botShift = Color3.fromRGB(120, 75, 130),
atmDensity = 0.30, atmOffset = 0.45, atmColor = Color3.fromRGB(255, 180, 225), atmDecay = Color3.fromRGB(190, 105, 165),
atmGlare = 0.75, atmHaze = 1.8, ccTint = Color3.fromRGB(255, 235, 248),
Bk = "rbxassetid://271042516", Dn = "rbxassetid://271077243", Ft = "rbxassetid://271042556",
Lf = "rbxassetid://271042310", Rt = "rbxassetid://271042467", Up = "rbxassetid://271077958"
},
["Anime Midnight"] = {
clock = 22.4, brightness = 1.7, ambient = Color3.fromRGB(85, 65, 125), outdoor = Color3.fromRGB(115, 85, 160),
topShift = Color3.fromRGB(175, 135, 255), botShift = Color3.fromRGB(55, 40, 95),
atmDensity = 0.34, atmOffset = 0.3, atmColor = Color3.fromRGB(165, 130, 255), atmDecay = Color3.fromRGB(95, 55, 155),
atmGlare = 0.5, atmHaze = 1.5, ccTint = Color3.fromRGB(238, 232, 255),
Bk = "rbxassetid://159454299", Dn = "rbxassetid://159454296", Ft = "rbxassetid://159454293",
Lf = "rbxassetid://159454286", Rt = "rbxassetid://159454300", Up = "rbxassetid://159454288"
},
["Pink Night"] = {
clock = 21.2, brightness = 1.6, ambient = Color3.fromRGB(95, 55, 90), outdoor = Color3.fromRGB(130, 75, 120),
topShift = Color3.fromRGB(255, 110, 190), botShift = Color3.fromRGB(70, 35, 80),
atmDensity = 0.34, atmOffset = 0.25, atmColor = Color3.fromRGB(255, 120, 195), atmDecay = Color3.fromRGB(115, 35, 95),
atmGlare = 0.45, atmHaze = 1.6, ccTint = Color3.fromRGB(255, 232, 246),
Bk = "rbxassetid://159454299", Dn = "rbxassetid://159454296", Ft = "rbxassetid://159454293",
Lf = "rbxassetid://159454286", Rt = "rbxassetid://159454300", Up = "rbxassetid://159454288"
},
["Noir Black"] = {
clock = 0.0, brightness = 1.1, ambient = Color3.fromRGB(35, 35, 42), outdoor = Color3.fromRGB(48, 48, 56),
topShift = Color3.fromRGB(120, 120, 130), botShift = Color3.fromRGB(15, 15, 20),
atmDensity = 0.42, atmOffset = 0.15, atmColor = Color3.fromRGB(40, 40, 48), atmDecay = Color3.fromRGB(18, 18, 22),
atmGlare = 0.15, atmHaze = 2.0, ccTint = Color3.fromRGB(220, 220, 228),
Bk = "rbxassetid://159454299", Dn = "rbxassetid://159454296", Ft = "rbxassetid://159454293",
Lf = "rbxassetid://159454286", Rt = "rbxassetid://159454300", Up = "rbxassetid://159454288"
}
}
local function restoreDefaultSky()
customSkyObj.Parent, customAtmObj.Parent, customBloom.Parent, customCC.Parent = nil, nil, nil, nil
for _, old in ipairs(hiddenOldSky) do if old then old.Parent = Lighting end end
for prop, val in pairs(savedLighting) do pcall(function() Lighting[prop] = val end) end
end
local function applyCustomSky()
if not cfg.customSky or cfg.unloaded then restoreDefaultSky() return end
local preset = SKY_PRESETS[cfg.skyTheme] or SKY_PRESETS["Anime Sakura"]
for _, old in ipairs(hiddenOldSky) do if old and old.Parent == Lighting then old.Parent = nil end end
Lighting.ClockTime, Lighting.Brightness = preset.clock, preset.brightness
Lighting.Ambient, Lighting.OutdoorAmbient = preset.ambient, preset.outdoor
Lighting.ColorShift_Top, Lighting.ColorShift_Bottom = preset.topShift, preset.botShift
customSkyObj.SkyboxBk, customSkyObj.SkyboxDn = preset.Bk, preset.Dn
customSkyObj.SkyboxFt, customSkyObj.SkyboxLf = preset.Ft, preset.Lf
customSkyObj.SkyboxRt, customSkyObj.SkyboxUp = preset.Rt, preset.Up
customSkyObj.Parent = Lighting
customAtmObj.Density, customAtmObj.Offset = preset.atmDensity, preset.atmOffset
customAtmObj.Color, customAtmObj.Decay = preset.atmColor, preset.atmDecay
customAtmObj.Glare, customAtmObj.Haze = preset.atmGlare, preset.atmHaze
customAtmObj.Parent = Lighting
customCC.TintColor = preset.ccTint
customCC.Saturation = (cfg.theme == "Black") and -0.35 or 0.22
customBloom.Parent, customCC.Parent = Lighting, Lighting
end
pcall(applyCustomSky)
local function restoreHitboxes()
for part, data in pairs(savedHitboxes) do
if part and part.Parent then
part.Size, part.Transparency, part.CanCollide = data.size, data.trans, data.collide
part.Color, part.Material = data.color, data.mat
end
end
savedHitboxes = {}
end
local tracerRayParams = RaycastParams.new()
tracerRayParams.FilterType = Enum.RaycastFilterType.Exclude
local function spawnBulletTracer()
if not cfg.bulletTracers or cfg.unloaded then return end
local cam = workspace.CurrentCamera
local myChar = lp.Character
if not cam or not myChar then return end
local tool = myChar:FindFirstChildOfClass("Tool")
local handle = tool and tool:FindFirstChild("Handle")
local startPos = handle and handle.Position or (cam.CFrame * CFrame.new(0.6, -0.4, -1.5)).Position
local vp = cam.ViewportSize
local aim2D = (UIS.MouseBehavior == Enum.MouseBehavior.LockCenter) and Vector2.new(vp.X / 2, vp.Y / 2) or UIS:GetMouseLocation()
local unitRay = cam:ViewportPointToRay(aim2D.X, aim2D.Y)
tracerRayParams.FilterDescendantsInstances = {myChar, cam}
local res = workspace:Raycast(unitRay.Origin, unitRay.Direction * 900, tracerRayParams)
local endPos = res and res.Position or (unitRay.Origin + unitRay.Direction * 500)
local dist = (endPos - startPos).Magnitude
if dist < 1 then return end
local beam = Instance.new("Part", workspace)
beam.Name = "EliseyBulletTracer"
beam.Anchored, beam.CanCollide, beam.CastShadow = true, false, false
beam.Material = Enum.Material.Neon
beam.Color = ACCENT
beam.Transparency = 0.1
beam.Size = Vector3.new(0.12, 0.12, dist)
beam.CFrame = CFrame.new((startPos + endPos) / 2, endPos)
TweenService:Create(beam, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
Size = Vector3.new(0.01, 0.01, dist),
Transparency = 1
}):Play()
Debris:AddItem(beam, 0.37)
if res then
local spark = Instance.new("Part", workspace)
spark.Anchored, spark.CanCollide, spark.CastShadow = true, false, false
spark.Shape = Enum.PartType.Ball
spark.Material = Enum.Material.Neon
spark.Color = PARTICLE_SEC
spark.Size = Vector3.new(0.45, 0.45, 0.45)
spark.CFrame = CFrame.new(endPos)
TweenService:Create(spark, TweenInfo.new(0.28), { Size = Vector3.new(0.05, 0.05, 0.05), Transparency = 1 }):Play()
Debris:AddItem(spark, 0.3)
end
end
local phasedWalls = {}
local noclipOverlap = OverlapParams.new()
noclipOverlap.FilterType = Enum.RaycastFilterType.Exclude
local function restoreNoclipState()
for wall, _ in pairs(phasedWalls) do
if wall and wall.Parent then wall.CanCollide = true end
end
phasedWalls = {}
end
bind(RunService.Stepped:Connect(function()
if cfg.unloaded then return end
if not cfg.noclip then
if next(phasedWalls) ~= nil then restoreNoclipState() end
return
end
local char = lp.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not char or not root or not hum then return end
noclipOverlap.FilterDescendantsInstances = {char, workspace.Terrain}
local scanBox = root.CFrame * CFrame.new(0, 1.2, 0)
local nearby = workspace:GetPartBoundsInBox(scanBox, Vector3.new(4.8, 3.6, 4.8), noclipOverlap)
local currentTouch = {}
local feetY = root.Position.Y - (hum.HipHeight + (root.Size.Y * 0.5))
for _, obj in ipairs(nearby) do
if obj:IsA("BasePart") and not obj:IsA("Terrain") then
local topY = obj.Position.Y + (obj.Size.Y * 0.5)
if topY > (feetY + 0.6) and (obj.CanCollide or phasedWalls[obj]) then
currentTouch[obj] = true
phasedWalls[obj] = true
obj.CanCollide = false
end
end
end
for wall, _ in pairs(phasedWalls) do
if not currentTouch[wall] then
if wall and wall.Parent then wall.CanCollide = true end
phasedWalls[wall] = nil
end
end
end))
local flyVel, flyGyro = nil, nil
local function stopFly()
if flyVel then flyVel:Destroy(); flyVel = nil end
if flyGyro then flyGyro:Destroy(); flyGyro = nil end
local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
if hum then hum.PlatformStand = false end
end
local freecamCF = nil
local function toggleFreecam(state)
cfg.freecam = state
local cam = workspace.CurrentCamera
local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
if state and cam then
freecamCF = cam.CFrame
cam.CameraType = Enum.CameraType.Scriptable
if root then root.Anchored = true end
else
if cam then cam.CameraType = Enum.CameraType.Custom end
if root then root.Anchored = false end
freecamCF = nil
end
end
local function doDash()
if not cfg.dash or cfg.unloaded or tick() - lastDashTime < 0.7 then return end
local char = lp.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not root or not hum then return end
lastDashTime = tick()
local dir = hum.MoveDirection.Magnitude > 0 and hum.MoveDirection.Unit or root.CFrame.LookVector
local bv = Instance.new("BodyVelocity", root)
bv.MaxForce = Vector3.new(1e5, 0, 1e5)
bv.Velocity = dir * 85
Debris:AddItem(bv, 0.16)
for i = 1, 5 do
local ghost = Instance.new("Part", workspace)
ghost.Size, ghost.Anchored, ghost.CanCollide = Vector3.new(1.2, 2.2, 0.8), true, false
ghost.Material, ghost.Color, ghost.Transparency = Enum.Material.Neon, ACCENT, 0.45
ghost.CFrame = root.CFrame * CFrame.new(0, 0, i * 0.6)
TweenService:Create(ghost, TweenInfo.new(0.3), { Transparency = 1, Size = Vector3.new(0.2, 0.2, 0.2) }):Play()
Debris:AddItem(ghost, 0.32)
end
end
local savedBodyData, hiddenItems, savedTemplates, tempVisuals = {}, {}, {}, {}
local jumpConn = nil
local function clearMyCharEffects()
for _, obj in ipairs(tempVisuals) do if obj and obj.Parent then obj:Destroy() end end
tempVisuals = {}
for part, data in pairs(savedBodyData) do
if part and part.Parent then
part.Color, part.Material, part.Transparency = data.color, data.material, data.transparency
end
end
savedBodyData = {}
for item, oldTrans in pairs(hiddenItems) do if item and item.Parent then item.Transparency = oldTrans end end
hiddenItems = {}
for inst, oldVal in pairs(savedTemplates) do
if inst and inst.Parent then
if inst:IsA("Shirt") then inst.ShirtTemplate = oldVal
elseif inst:IsA("Pants") then inst.PantsTemplate = oldVal
elseif inst:IsA("ShirtGraphic") then inst.Graphic = oldVal end
end
end
savedTemplates = {}
end
local function attachBoxPart(parent, basePart, size, color, material, offset)
local p = Instance.new("Part")
p.Size, p.Color, p.Material = size, color, material or Enum.Material.SmoothPlastic
p.CanCollide, p.Massless, p.CastShadow = false, true, false
p.CFrame = basePart.CFrame * offset
p.Parent = parent
table.insert(tempVisuals, p)
local w = Instance.new("WeldConstraint")
w.Part0, w.Part1, w.Parent = basePart, p, p
return p
end
local function createShirtPlate(char, torso, isBack)
local plate = attachBoxPart(char, torso, Vector3.new(1.75, 1.55, 0.05), Color3.fromRGB(12, 12, 16), nil, CFrame.new(0, 0.05, isBack and 0.52 or -0.52))
local sGui = Instance.new("SurfaceGui", plate)
sGui.Face = isBack and Enum.NormalId.Back or Enum.NormalId.Front
sGui.AlwaysOnTop, sGui.LightInfluence = false, 0
table.insert(tempVisuals, sGui)
local bg = Instance.new("Frame", sGui)
bg.Size, bg.BackgroundColor3, bg.BorderSizePixel = UDim2.new(1, 0, 1, 0), Color3.fromRGB(12, 12, 16), 0
local topStripe = Instance.new("Frame", bg)
topStripe.Size, topStripe.Position, topStripe.BackgroundColor3, topStripe.BorderSizePixel = UDim2.new(0.84, 0, 0.04, 0), UDim2.new(0.08, 0, 0.16, 0), ACCENT, 0
local brand = Instance.new("TextLabel", bg)
brand.Size, brand.Position, brand.BackgroundTransparency = UDim2.new(0.9, 0, 0.30, 0), UDim2.new(0.05, 0, 0.24, 0), 1
brand.Font, brand.TextScaled, brand.TextColor3, brand.Text = Enum.Font.Code, true, ACCENT, "Elisey.dll"
local sub = Instance.new("TextLabel", bg)
sub.Size, sub.Position, sub.BackgroundTransparency = UDim2.new(0.86, 0, 0.14, 0), UDim2.new(0.07, 0, 0.58, 0), 1
sub.Font, sub.TextScaled, sub.TextColor3, sub.Text = Enum.Font.Code, true, Color3.fromRGB(220, 220, 235), "> root@hacker:~#"
local botStripe = Instance.new("Frame", bg)
botStripe.Size, botStripe.Position, botStripe.BackgroundColor3, botStripe.BorderSizePixel = UDim2.new(0.84, 0, 0.03, 0), UDim2.new(0.08, 0, 0.78, 0), ACCENT_DIM, 0
end
local function applyHackerSkin(char)
local root = char:FindFirstChild("HumanoidRootPart")
local head = char:FindFirstChild("Head")
local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
if not root then return end
for _, inst in ipairs(char:GetChildren()) do
if inst:IsA("Shirt") then savedTemplates[inst] = inst.ShirtTemplate; inst.ShirtTemplate = ""
elseif inst:IsA("Pants") then savedTemplates[inst] = inst.PantsTemplate; inst.PantsTemplate = ""
elseif inst:IsA("ShirtGraphic") then savedTemplates[inst] = inst.Graphic; inst.Graphic = ""
elseif inst:IsA("Accessory") then
local h = inst:FindFirstChild("Handle")
if h and h:IsA("BasePart") then hiddenItems[h] = h.Transparency; h.Transparency = 1 end
end
end
for _, part in ipairs(char:GetDescendants()) do
if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
savedBodyData[part] = { color = part.Color, material = part.Material, transparency = part.Transparency }
local n = part.Name
if n == "LeftHand" or n == "RightHand" then part.Material, part.Color = Enum.Material.SmoothPlastic, Color3.fromRGB(225, 200, 185)
elseif string.find(n, "Torso") or string.find(n, "Arm") then part.Material, part.Color = Enum.Material.Fabric, Color3.fromRGB(15, 15, 20)
else part.Material, part.Color = Enum.Material.SmoothPlastic, Color3.fromRGB(10, 10, 14) end
end
end
if torso then createShirtPlate(char, torso, false); createShirtPlate(char, torso, true) end
if head then
head.Transparency = 1
for _, d in ipairs(head:GetChildren()) do if d:IsA("Decal") then hiddenItems[d] = d.Transparency; d.Transparency = 1 end end
local cBlack, cHood = Color3.fromRGB(12, 12, 16), Color3.fromRGB(22, 22, 30)
local cSkin, cWhite = Color3.fromRGB(228, 202, 186), Color3.fromRGB(250, 250, 255)
attachBoxPart(char, head, Vector3.new(1.22, 1.22, 1.22), cSkin, Enum.Material.SmoothPlastic, CFrame.new(0, 0.05, 0))
attachBoxPart(char, head, Vector3.new(1.34, 0.24, 1.34), cHood, Enum.Material.Fabric, CFrame.new(0, 0.62, 0.02))
attachBoxPart(char, head, Vector3.new(1.34, 1.26, 0.24), cHood, Enum.Material.Fabric, CFrame.new(0, 0.05, 0.58))
attachBoxPart(char, head, Vector3.new(0.16, 1.26, 1.28), cHood, Enum.Material.Fabric, CFrame.new(-0.62, 0.05, 0.02))
attachBoxPart(char, head, Vector3.new(0.16, 1.26, 1.28), cHood, Enum.Material.Fabric, CFrame.new(0.62, 0.05, 0.02))
attachBoxPart(char, head, Vector3.new(1.36, 0.06, 0.08), ACCENT, Enum.Material.Neon, CFrame.new(0, 0.54, -0.64))
attachBoxPart(char, head, Vector3.new(1.24, 0.46, 0.08), cBlack, Enum.Material.Fabric, CFrame.new(0, -0.32, -0.61))
attachBoxPart(char, head, Vector3.new(1.25, 0.05, 0.09), ACCENT, Enum.Material.Neon, CFrame.new(0, -0.09, -0.61))
attachBoxPart(char, head, Vector3.new(1.32, 0.09, 0.09), cBlack, nil, CFrame.new(0, 0.26, -0.65))
attachBoxPart(char, head, Vector3.new(0.08, 0.09, 0.85), cBlack, nil, CFrame.new(-0.66, 0.26, -0.25))
attachBoxPart(char, head, Vector3.new(0.08, 0.09, 0.85), cBlack, nil, CFrame.new(0.66, 0.26, -0.25))
for side = -1, 1, 2 do
local cx = side * 0.31
attachBoxPart(char, head, Vector3.new(0.46, 0.11, 0.10), cBlack, nil, CFrame.new(cx, 0.22, -0.66))
attachBoxPart(char, head, Vector3.new(0.38, 0.10, 0.10), cBlack, nil, CFrame.new(cx, 0.12, -0.66))
attachBoxPart(char, head, Vector3.new(0.24, 0.08, 0.10), cBlack, nil, CFrame.new(cx, 0.04, -0.66))
attachBoxPart(char, head, Vector3.new(0.08, 0.08, 0.11), cWhite, Enum.Material.Neon, CFrame.new(cx - 0.11, 0.21, -0.665))
attachBoxPart(char, head, Vector3.new(0.08, 0.08, 0.11), cWhite, Enum.Material.Neon, CFrame.new(cx - 0.03, 0.13, -0.665))
attachBoxPart(char, head, Vector3.new(0.07, 0.07, 0.11), ACCENT, Enum.Material.Neon, CFrame.new(cx + 0.09, 0.18, -0.665))
end
end
end
local function applyMyCharacterStyle()
pcall(function()
clearMyCharEffects()
if cfg.unloaded or not cfg.hackerSkin then return end
if lp.Character then applyHackerSkin(lp.Character) end
end)
end
local lastJumpEffectTime = 0
local function spawnJumpWave()
if not cfg.jumpRings or cfg.unloaded or tick() - lastJumpEffectTime < 0.25 then return end
lastJumpEffectTime = tick()
local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
if not root then return end
local ring = Instance.new("Part", workspace)
ring.Anchored, ring.CanCollide, ring.Material = true, false, Enum.Material.Neon
ring.Color = (cfg.theme == "Black") and Color3.fromRGB(18, 18, 22) or ACCENT
ring.Transparency = 0.15
ring.Size, ring.Shape = Vector3.new(0.15, 1.2, 1.2), Enum.PartType.Cylinder
ring.CFrame = CFrame.new(root.Position - Vector3.new(0, 2.8, 0)) * CFrame.Angles(0, 0, math.rad(90))
TweenService:Create(ring, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = Vector3.new(0.05, 8.5, 8.5), Transparency = 1 }):Play()
Debris:AddItem(ring, 0.48)
local att = Instance.new("Attachment", ring)
local jumpStars = Instance.new("ParticleEmitter", att)
jumpStars.Texture = "rbxassetid://284205403"
jumpStars.Color = ColorSequence.new(PARTICLE_SEC, PARTICLE_MAIN)
jumpStars.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0) })
jumpStars.LightEmission = (cfg.theme == "Black") and 0.2 or 1
jumpStars.Lifetime, jumpStars.Speed = NumberRange.new(0.35, 0.6), NumberRange.new(4, 9)
jumpStars.SpreadAngle, jumpStars.Rate = Vector2.new(180, 180), 0
jumpStars:Emit(12)
end
local function setupCharacterHooks(char)
if jumpConn and jumpConn.Connected then jumpConn:Disconnect(); jumpConn = nil end
phasedWalls = {}; stopFly()
if not char then return end
local hum = char:WaitForChild("Humanoid", 5)
if hum then
jumpConn = hum.StateChanged:Connect(function(_, newState)
if newState == Enum.HumanoidStateType.Jumping then spawnJumpWave() end
end)
end
task.wait(0.35)
applyMyCharacterStyle()
end
if lp.Character then task.spawn(setupCharacterHooks, lp.Character) end
bind(lp.CharacterAdded:Connect(setupCharacterHooks))
bind(UIS.JumpRequest:Connect(function()
if cfg.unloaded or not cfg.infJump then return end
local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
if hum and hum.Health > 0 then
hum:ChangeState(Enum.HumanoidStateType.Jumping)
spawnJumpWave()
end
end))local hitSfx = Instance.new("Sound", gui)
hitSfx.SoundId = HIT_SOUNDS[cfg.hitSoundName] or HIT_SOUNDS["Rust Crunch"]
hitSfx.Volume = 1.2
local function showWelcomeBanner()
pcall(function()
local chime = Instance.new("Sound", gui)
chime.SoundId, chime.Volume = "rbxassetid://6026984224", 0.85
SoundService:PlayLocalSound(chime)
Debris:AddItem(chime, 4)
end)
local banner = Instance.new("Frame", gui)
banner.AnchorPoint, banner.Position, banner.Size = Vector2.new(1, 1), UDim2.new(1, 340, 1, -24), UDim2.fromOffset(315, 54)
banner.BackgroundColor3, banner.BorderSizePixel = BG_DARK, 0
local st = Instance.new("UIStroke", banner)
st.Color, st.Thickness = ACCENT, 1
local leftStrip = Instance.new("Frame", banner)
leftStrip.Size, leftStrip.BackgroundColor3, leftStrip.BorderSizePixel = UDim2.new(0, 3, 1, 0), ACCENT, 0
local topTitle = Instance.new("TextLabel", banner)
topTitle.Size, topTitle.Position, topTitle.BackgroundTransparency = UDim2.new(1, -18, 0, 22), UDim2.fromOffset(12, 6), 1
topTitle.Font, topTitle.TextSize, topTitle.TextColor3 = Enum.Font.Code, 13, ACCENT
topTitle.TextXAlignment, topTitle.Text = Enum.TextXAlignment.Left, "ДОБРО ПОЖАЛОВАТЬ  //  Elisey.dll"
local subText = Instance.new("TextLabel", banner)
subText.Size, subText.Position, subText.BackgroundTransparency = UDim2.new(1, -18, 0, 18), UDim2.fromOffset(12, 27), 1
subText.Font, subText.TextSize, subText.TextColor3 = Enum.Font.Code, 12, Color3.fromRGB(220, 220, 232)
subText.TextXAlignment, subText.Text = Enum.TextXAlignment.Left, string.format("User: %s  |  Menu: [%s]", lp.Name, binds.menu.label)
TweenService:Create(banner, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), { Position = UDim2.new(1, -18, 1, -24) }):Play()
task.delay(3.8, function()
if not banner or not banner.Parent then return end
local t = TweenService:Create(banner, TweenInfo.new(0.35), { Position = UDim2.new(1, 340, 1, -24) })
t:Play(); t.Completed:Wait()
if banner and banner.Parent then banner:Destroy() end
end)
end
local wmFrame = Instance.new("Frame", gui)
wmFrame.AnchorPoint, wmFrame.Position, wmFrame.Size = Vector2.new(1, 0), UDim2.new(1, -14, 0, 48), UDim2.fromOffset(295, 25)
wmFrame.BackgroundColor3, wmFrame.BorderSizePixel, wmFrame.Visible = BG_DARK, 0, cfg.watermark
Instance.new("UIStroke", wmFrame).Color = BORDER
local wmTop = Instance.new("Frame", wmFrame)
wmTop.Size, wmTop.BackgroundColor3, wmTop.BorderSizePixel = UDim2.new(1, 0, 0, 2), ACCENT, 0
local wmText = Instance.new("TextLabel", wmFrame)
wmText.Size, wmText.Position, wmText.BackgroundTransparency = UDim2.new(1, -14, 1, -2), UDim2.fromOffset(7, 2), 1
wmText.Font, wmText.TextSize, wmText.TextColor3 = Enum.Font.Code, 12, Color3.fromRGB(238, 238, 246)
wmText.TextXAlignment, wmText.Text = Enum.TextXAlignment.Right, "Elisey.dll | " .. lp.Name .. " | 60 fps"
local kbFrame = Instance.new("Frame", gui)
kbFrame.AnchorPoint, kbFrame.Position, kbFrame.Size = Vector2.new(1, 0), UDim2.new(1, -14, 0, 79), UDim2.fromOffset(185, 92)
kbFrame.BackgroundColor3, kbFrame.BackgroundTransparency, kbFrame.BorderSizePixel, kbFrame.Visible = BG_DARK, 0.08, 0, cfg.keybinds
Instance.new("UIStroke", kbFrame).Color = BORDER
local kbTop = Instance.new("Frame", kbFrame)
kbTop.Size, kbTop.BackgroundColor3, kbTop.BorderSizePixel = UDim2.new(1, 0, 0, 2), ACCENT, 0
local kbHeader = Instance.new("TextLabel", kbFrame)
kbHeader.Size, kbHeader.Position, kbHeader.BackgroundTransparency = UDim2.new(1, -12, 0, 18), UDim2.fromOffset(6, 3), 1
kbHeader.Font, kbHeader.TextSize, kbHeader.TextColor3, kbHeader.TextXAlignment, kbHeader.Text = Enum.Font.Code, 11, ACCENT, Enum.TextXAlignment.Left, "KEYBINDS"
local kbBody = Instance.new("TextLabel", kbFrame)
kbBody.Size, kbBody.Position, kbBody.BackgroundTransparency = UDim2.new(1, -12, 1, -22), UDim2.fromOffset(6, 21), 1
kbBody.Font, kbBody.TextSize, kbBody.TextColor3 = Enum.Font.Code, 11, Color3.fromRGB(205, 205, 218)
kbBody.TextXAlignment, kbBody.TextYAlignment, kbBody.Text = Enum.TextXAlignment.Left, Enum.TextYAlignment.Top, ""
local radarFrame = Instance.new("Frame", gui)
radarFrame.Position, radarFrame.Size = UDim2.fromOffset(16, 56), UDim2.fromOffset(145, 145)
radarFrame.BackgroundColor3, radarFrame.BackgroundTransparency, radarFrame.BorderSizePixel = BG_DARK, 0.12, 0
radarFrame.ClipsDescendants = true
radarFrame.Visible = cfg.radar
Instance.new("UIStroke", radarFrame).Color = BORDER
local radarTop = Instance.new("Frame", radarFrame)
radarTop.Size, radarTop.BackgroundColor3, radarTop.BorderSizePixel = UDim2.new(1, 0, 0, 2), ACCENT, 0
local rLineH = Instance.new("Frame", radarFrame)
rLineH.Size, rLineH.Position, rLineH.BackgroundColor3, rLineH.BorderSizePixel = UDim2.new(1, 0, 0, 1), UDim2.new(0, 0, 0.5, 0), BORDER, 0
local rLineV = Instance.new("Frame", radarFrame)
rLineV.Size, rLineV.Position, rLineV.BackgroundColor3, rLineV.BorderSizePixel = UDim2.new(0, 1, 1, 0), UDim2.new(0.5, 0, 0, 0), BORDER, 0
local rCenter = Instance.new("TextLabel", radarFrame)
rCenter.AnchorPoint, rCenter.Position, rCenter.Size, rCenter.BackgroundTransparency = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0), UDim2.fromOffset(14, 14), 1
rCenter.Font, rCenter.TextSize, rCenter.TextColor3, rCenter.Text = Enum.Font.Code, 12, Color3.new(1, 1, 1), "▲"
local rLabel = Instance.new("TextLabel", radarFrame)
rLabel.Position, rLabel.Size, rLabel.BackgroundTransparency = UDim2.fromOffset(5, 3), UDim2.fromOffset(65, 12), 1
rLabel.Font, rLabel.TextSize, rLabel.TextColor3, rLabel.TextXAlignment, rLabel.Text = Enum.Font.Code, 10, ACCENT, Enum.TextXAlignment.Left, "RADAR 250m"
local snapLine = Instance.new("Frame", gui)
snapLine.AnchorPoint, snapLine.BackgroundColor3, snapLine.BackgroundTransparency, snapLine.BorderSizePixel, snapLine.Visible = Vector2.new(0.5, 0.5), ACCENT, 0.25, 0, false
local chHolder = Instance.new("Frame", gui)
chHolder.AnchorPoint, chHolder.Position, chHolder.Size, chHolder.BackgroundTransparency, chHolder.Visible = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0), UDim2.fromOffset(20, 20), 1, cfg.crosshair
local chBoxes = {}
for _, d in ipairs({{0,-6,2,5},{0,6,2,5},{-6,0,5,2},{6,0,5,2},{0,0,2,2}}) do
local p = Instance.new("Frame", chHolder)
p.AnchorPoint, p.Position, p.Size = Vector2.new(0.5, 0.5), UDim2.new(0.5, d, 0.5, d), UDim2.fromOffset(d, d)
p.BackgroundColor3, p.BorderSizePixel = ACCENT, 0
Instance.new("UIStroke", p).Thickness = 0.8
table.insert(chBoxes, p)
end
local hitCross = Instance.new("Frame", gui)
hitCross.AnchorPoint, hitCross.Size, hitCross.BackgroundTransparency, hitCross.Visible = Vector2.new(0.5, 0.5), UDim2.fromOffset(24, 24), 1, false
local crossLines = {}
for _, ang in ipairs({45, -45}) do
local line = Instance.new("Frame", hitCross)
line.AnchorPoint, line.Position, line.Size, line.Rotation = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 0), UDim2.fromOffset(18, 2), ang
line.BackgroundColor3, line.BorderSizePixel = ACCENT, 0
table.insert(crossLines, line)
end
local function spawn3DHitEffect(targetChar)
if not cfg.hit3D or cfg.unloaded or not targetChar then return end
local hitPart = targetChar:FindFirstChild("UpperTorso") or targetChar:FindFirstChild("Torso") or targetChar:FindFirstChild("HumanoidRootPart")
if not hitPart then return end
local att = Instance.new("Attachment", hitPart)
att.Position = Vector3.new(0, 0.25, 0)
local blood = Instance.new("ParticleEmitter", att)
blood.Texture = "rbxassetid://243098098"
blood.Color = ColorSequence.new(PARTICLE_MAIN, (cfg.theme == "Black") and Color3.fromRGB(5, 5, 8) or Color3.fromRGB(190, 20, 110))
blood.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0) })
blood.LightEmission = (cfg.theme == "Black") and 0 or 0.35
blood.Lifetime, blood.Speed, blood.SpreadAngle = NumberRange.new(0.45, 0.75), NumberRange.new(6, 13), Vector2.new(180, 180)
blood.Acceleration, blood.Drag, blood.Rate = Vector3.new(0, -28, 0), 1.5, 0
blood:Emit(18)
local stars = Instance.new("ParticleEmitter", att)
stars.Texture = "rbxassetid://284205403"
stars.Color = ColorSequence.new(PARTICLE_SEC, PARTICLE_MAIN)
stars.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 0) })
stars.LightEmission = (cfg.theme == "Black") and 0.25 or 1
stars.Lifetime, stars.Speed, stars.SpreadAngle = NumberRange.new(0.5, 0.85), NumberRange.new(5, 11), Vector2.new(180, 180)
stars.Drag, stars.Rate = 2.2, 0
stars:Emit(14)
local flashHl = Instance.new("Highlight", targetChar)
flashHl.FillColor, flashHl.OutlineColor = PARTICLE_MAIN, Color3.new(1, 1, 1)
flashHl.FillTransparency, flashHl.OutlineTransparency = 0.25, 0
TweenService:Create(flashHl, TweenInfo.new(0.35), { FillTransparency = 1, OutlineTransparency = 1 }):Play()
Debris:AddItem(flashHl, 0.36); Debris:AddItem(att, 1.0)
end
local function triggerHitFeedback(targetChar)
if cfg.hitSound then
hitSfx.SoundId = HIT_SOUNDS[cfg.hitSoundName] or HIT_SOUNDS["Rust Crunch"]
hitSfx.TimePosition = 0
SoundService:PlayLocalSound(hitSfx)
end
if cfg.hitEffect then
local mPos = UIS:GetMouseLocation()
hitCross.Position, hitCross.Visible, hitCross.Size = UDim2.fromOffset(mPos.X, mPos.Y), true, UDim2.fromOffset(30, 30)
for _, l in ipairs(crossLines) do
l.BackgroundTransparency = 0
TweenService:Create(l, TweenInfo.new(0.22), {BackgroundTransparency = 1}):Play()
end
TweenService:Create(hitCross, TweenInfo.new(0.22), {Size = UDim2.fromOffset(16, 16)}):Play()
task.delay(0.23, function() if hitCross and hitCross.Parent then hitCross.Visible = false end end)
end
if targetChar then spawn3DHitEffect(targetChar) end
end
local fovCircle = Instance.new("Frame", gui)
fovCircle.AnchorPoint, fovCircle.Size, fovCircle.BackgroundTransparency, fovCircle.Visible = Vector2.new(0.5, 0.5), UDim2.fromOffset(cfg.fovRadius * 2, cfg.fovRadius * 2), 1, cfg.showFov
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)
local fovStroke = Instance.new("UIStroke", fovCircle)
fovStroke.Color, fovStroke.Thickness, fovStroke.Transparency = ACCENT, 1, 0.45
local main = Instance.new("Frame", gui)
main.Size, main.Position = UDim2.fromOffset(475, 455), UDim2.new(0.5, -237, 0.5, -227)
main.BackgroundColor3, main.BorderSizePixel, main.Active, main.Draggable = BG_DARK, 0, true, true
Instance.new("UIStroke", main).Color = BORDER
local topLine = Instance.new("Frame", main)
topLine.Size, topLine.BackgroundColor3, topLine.BorderSizePixel = UDim2.new(1, 0, 0, 2), ACCENT, 0
local topBar = Instance.new("Frame", main)
topBar.Size, topBar.Position, topBar.BackgroundColor3, topBar.BorderSizePixel = UDim2.new(1, 0, 0, 30), UDim2.fromOffset(0, 2), BG_PANEL, 0
local title = Instance.new("TextLabel", topBar)
title.Size, title.Position, title.BackgroundTransparency = UDim2.new(1, -16, 1, 0), UDim2.fromOffset(10, 0), 1
title.Text = "Elisey.dll  //  V20  [" .. binds.menu.label .. "]"
title.TextColor3, title.Font, title.TextSize, title.TextXAlignment = Color3.fromRGB(232, 232, 240), Enum.Font.Code, 13, Enum.TextXAlignment.Left
local tabBar = Instance.new("Frame", main)
tabBar.Size, tabBar.Position, tabBar.BackgroundColor3, tabBar.BorderSizePixel = UDim2.new(1, -16, 0, 28), UDim2.fromOffset(8, 38), BG_PANEL, 0
Instance.new("UIStroke", tabBar).Color = BORDER
local content = Instance.new("Frame", main)
content.Size, content.Position, content.BackgroundColor3, content.BorderSizePixel = UDim2.new(1, -16, 1, -80), UDim2.fromOffset(8, 72), BG_PANEL, 0
Instance.new("UIStroke", content).Color = BORDER
local pages, tabBtns = {}, {}
local tabNames = {"ESP", "AIM", "PLAYER", "MISC"}
for i, name in ipairs(tabNames) do
local w = 1 / #tabNames
local btn = Instance.new("TextButton", tabBar)
btn.Size, btn.Position = UDim2.new(w, 0, 1, 0), UDim2.new(w * (i - 1), 0, 0, 0)
btn.BackgroundColor3, btn.BorderSizePixel, btn.Text = (i == 1 and BG_ELEM or BG_PANEL), 0, name
btn.TextColor3 = i == 1 and ACCENT or Color3.fromRGB(145, 145, 160)
btn.Font, btn.TextSize, btn.AutoButtonColor = Enum.Font.Code, 13, false
local ind = Instance.new("Frame", btn)
ind.Name, ind.Size, ind.Position = "Ind", UDim2.new(1, 0, 0, 2), UDim2.new(0, 0, 1, -2)
ind.BackgroundColor3, ind.BorderSizePixel, ind.Visible = ACCENT, 0, (i == 1)
local page = Instance.new("ScrollingFrame", content)
page.Size, page.Position, page.BackgroundTransparency, page.BorderSizePixel = UDim2.new(1, -12, 1, -12), UDim2.fromOffset(6, 6), 1, 0
page.ScrollBarThickness, page.ScrollBarImageColor3 = 2, ACCENT
page.CanvasSize, page.AutomaticCanvasSize, page.Visible = UDim2.new(0, 0, 0, 0), Enum.AutomaticSize.Y, (i == 1)
table.insert(themeUpdaters, function() page.ScrollBarImageColor3 = ACCENT end)
local list = Instance.new("UIListLayout", page)
list.Padding, list.SortOrder = UDim.new(0, 5), Enum.SortOrder.LayoutOrder
pages[name], tabBtns[name] = page, btn
btn.MouseButton1Click:Connect(function()
for k, p in pairs(pages) do
local active = (k == name)
p.Visible = active
tabBtns[k].BackgroundColor3 = active and BG_ELEM or BG_PANEL
tabBtns[k].TextColor3 = active and ACCENT or Color3.fromRGB(145, 145, 160)
tabBtns[k].Ind.Visible = active
end
end)
end
local function formatInputName(inp)
if inp.UserInputType == Enum.UserInputType.Keyboard then return inp.KeyCode.Name
elseif inp.UserInputType == Enum.UserInputType.MouseButton1 then return "LMB"
elseif inp.UserInputType == Enum.UserInputType.MouseButton2 then return "RMB"
elseif inp.UserInputType == Enum.UserInputType.MouseButton3 then return "MMB" end
return nil
end
local function isBindDown(b)
return (b.kind == "KeyCode" and UIS:IsKeyDown(b.value)) or (b.kind == "UserInputType" and UIS:IsMouseButtonPressed(b.value))
end
local function matchesBind(inp, b)
return (b.kind == "KeyCode" and inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode == b.value)
or (b.kind == "UserInputType" and inp.UserInputType == b.value)
end
local function addCheck(parent, text, state, callback)
local row = Instance.new("TextButton", parent)
row.Size, row.BackgroundColor3, row.BackgroundTransparency, row.BorderSizePixel, row.Text, row.AutoButtonColor = UDim2.new(1, -4, 0, 25), BG_ELEM, 0.45, 0, "", false
local box = Instance.new("Frame", row)
box.Size, box.Position, box.BackgroundColor3, box.BorderSizePixel = UDim2.fromOffset(12, 12), UDim2.fromOffset(8, 6), state and ACCENT or Color3.fromRGB(22, 22, 28), 0
local st = Instance.new("UIStroke", box)
st.Color, st.Thickness = state and ACCENT or BORDER, 1
local lbl = Instance.new("TextLabel", row)
lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, -30, 1, 0), UDim2.fromOffset(28, 0), 1
lbl.Text, lbl.TextColor3 = text, state and Color3.fromRGB(238, 238, 245) or Color3.fromRGB(160, 160, 175)
lbl.Font, lbl.TextSize, lbl.TextXAlignment = Enum.Font.Code, 13, Enum.TextXAlignment.Left
local function setVisual(s)
state = s
box.BackgroundColor3 = state and ACCENT or Color3.fromRGB(22, 22, 28)
st.Color = state and ACCENT or BORDER
lbl.TextColor3 = state and Color3.fromRGB(238, 238, 245) or Color3.fromRGB(160, 160, 175)
end
table.insert(themeUpdaters, function() setVisual(state) end)
row.MouseButton1Click:Connect(function() setVisual(not state); callback(state) end)
return setVisual
end
local function addKeybind(parent, text, bindKey, onChanged)
local row = Instance.new("Frame", parent)
row.Size, row.BackgroundColor3, row.BackgroundTransparency, row.BorderSizePixel = UDim2.new(1, -4, 0, 25), BG_ELEM, 0.45, 0
local lbl = Instance.new("TextLabel", row)
lbl.Size, lbl.Position, lbl.BackgroundTransparency, lbl.Text = UDim2.new(1, -95, 1, 0), UDim2.fromOffset(8, 0), 1, text
lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextXAlignment = Color3.fromRGB(220, 220, 230), Enum.Font.Code, 13, Enum.TextXAlignment.Left
local keyBtn = Instance.new("TextButton", row)
keyBtn.Size, keyBtn.Position, keyBtn.BackgroundColor3, keyBtn.BorderSizePixel = UDim2.fromOffset(78, 19), UDim2.new(1, -84, 0.5, -9), Color3.fromRGB(30, 30, 38), 0
keyBtn.Text, keyBtn.TextColor3, keyBtn.Font, keyBtn.TextSize = "[" .. binds[bindKey].label .. "]", ACCENT, Enum.Font.Code, 12
Instance.new("UIStroke", keyBtn).Color = BORDER
table.insert(themeUpdaters, function() keyBtn.TextColor3 = ACCENT end)
keyBtn.MouseButton1Click:Connect(function()
waitingBindFor = { key = bindKey, btn = keyBtn, callback = onChanged }
keyBtn.Text, keyBtn.TextColor3 = "[ ... ]", Color3.new(1, 1, 1)
end)
end
local function addCycle(parent, text, options, currentIndex, callback)
local row = Instance.new("TextButton", parent)
row.Size, row.BackgroundColor3, row.BackgroundTransparency, row.BorderSizePixel, row.Text, row.AutoButtonColor = UDim2.new(1, -4, 0, 25), BG_ELEM, 0.45, 0, "", false
local lbl = Instance.new("TextLabel", row)
lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, -12, 1, 0), UDim2.fromOffset(8, 0), 1
lbl.Text, lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextXAlignment = string.format("%s: [ %s ]", text, options[currentIndex]), ACCENT, Enum.Font.Code, 13, Enum.TextXAlignment.Left
table.insert(themeUpdaters, function() lbl.TextColor3 = ACCENT end)
row.MouseButton1Click:Connect(function()
currentIndex = (currentIndex % #options) + 1
lbl.Text = string.format("%s: [ %s ]", text, options[currentIndex])
callback(options[currentIndex])
end)
return function(newIdx)
currentIndex = newIdx
lbl.Text = string.format("%s: [ %s ]", text, options[currentIndex])
end
end
local function addStepper(parent, text, minVal, maxVal, step, current, suffix, callback)
local row = Instance.new("Frame", parent)
row.Size, row.BackgroundColor3, row.BackgroundTransparency, row.BorderSizePixel = UDim2.new(1, -4, 0, 26), BG_ELEM, 0.45, 0
local lbl = Instance.new("TextLabel", row)
lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, -74, 1, 0), UDim2.fromOffset(8, 0), 1
lbl.Text, lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextXAlignment = string.format("%s: %s%s", text, tostring(current), suffix), Color3.fromRGB(220, 220, 230), Enum.Font.Code, 13, Enum.TextXAlignment.Left
local function makeBtn(txt, xOff)
local b = Instance.new("TextButton", row)
b.Size, b.Position, b.BackgroundColor3, b.BorderSizePixel = UDim2.fromOffset(22, 20), UDim2.new(1, xOff, 0.5, -10), Color3.fromRGB(30, 30, 38), 0
b.Text, b.TextColor3, b.Font, b.TextSize = txt, ACCENT, Enum.Font.Code, 14
Instance.new("UIStroke", b).Color = BORDER
table.insert(themeUpdaters, function() b.TextColor3 = ACCENT end)
return b
end
local minus, plus = makeBtn("-", -54), makeBtn("+", -28)
local function update(val)
current = math.clamp(math.floor(val * 100 + 0.5) / 100, minVal, maxVal)
lbl.Text = string.format("%s: %s%s", text, tostring(current), suffix)
callback(current)
end
minus.MouseButton1Click:Connect(function() update(current - step) end)
plus.MouseButton1Click:Connect(function() update(current + step) end)
end
-- ВКЛАДКА ESP
local setEspToggleVisual = addCheck(pages["ESP"], "Enable ESP (Master)", cfg.espEnabled, function(v) cfg.espEnabled = v end)
addKeybind(pages["ESP"], "ESP Toggle Bind", "espToggle")
addCheck(pages["ESP"], "2D Box (Double Outline)", cfg.box, function(v) cfg.box = v end)
addCheck(pages["ESP"], "Box Fill", cfg.fill, function(v) cfg.fill = v end)
addCheck(pages["ESP"], "Chams (3D Through Walls)", cfg.chams, function(v) cfg.chams = v end)
addCheck(pages["ESP"], "Skeleton ESP (R6/R15)", cfg.skeleton, function(v) cfg.skeleton = v end)
addCheck(pages["ESP"], "Head Dot", cfg.headDot, function(v) cfg.headDot = v end)
addCheck(pages["ESP"], "Off-Screen Arrows", cfg.offscreenArrows, function(v) cfg.offscreenArrows = v end)
addCheck(pages["ESP"], "2D Mini-Radar", cfg.radar, function(v) cfg.radar = v; radarFrame.Visible = v end)
addCheck(pages["ESP"], "Item / Loot ESP", cfg.lootEsp, function(v)
cfg.lootEsp = v
if not v then
for obj, data in pairs(lootVisuals) do if data.lbl then data.lbl:Destroy() end end
lootVisuals = {}
end
end)
addCheck(pages["ESP"], "Tracers", cfg.tracers, function(v) cfg.tracers = v end)
addCheck(pages["ESP"], "Name / HP / Dist", cfg.info, function(v) cfg.info = v end)
addCheck(pages["ESP"], "Weapon ESP (Tool)", cfg.weaponEsp, function(v) cfg.weaponEsp = v end)
addCheck(pages["ESP"], "Visible Color Check", cfg.visCheckEsp, function(v) cfg.visCheckEsp = v end)
addCheck(pages["ESP"], "Use Team Color", cfg.useTeamColor, function(v) cfg.useTeamColor = v end)
addStepper(pages["ESP"], "Max Distance", 100, 3000, 100, cfg.maxEspDist, "m", function(v) cfg.maxEspDist = v end)
-- ВКЛАДКА AIM
addCheck(pages["AIM"], "Aim Assist (Hold Bind)", cfg.aim, function(v) cfg.aim = v end)
addKeybind(pages["AIM"], "Aim Assist Bind", "aim")
addCheck(pages["AIM"], "Hitbox Expander (Root + Head)", cfg.hitboxExpand, function(v) cfg.hitboxExpand = v; if not v then restoreHitboxes() end end)
addStepper(pages["AIM"], "Hitbox Size", 2, 16, 1, cfg.hitboxSize, "", function(v) cfg.hitboxSize = v end)
addCheck(pages["AIM"], "Velocity Prediction", cfg.prediction, function(v) cfg.prediction = v end)
addStepper(pages["AIM"], "Prediction Factor", 0.02, 0.35, 0.02, cfg.predAmount, "", function(v) cfg.predAmount = v end)
addCheck(pages["AIM"], "Triggerbot (Auto Fire)", cfg.triggerbot, function(v) cfg.triggerbot = v end)
addCheck(pages["AIM"], "Flick Assist [Click LMB]", cfg.flickOnShot, function(v) cfg.flickOnShot = v end)
addCheck(pages["AIM"], "Target Snap Line", cfg.snapLine, function(v) cfg.snapLine = v end)
addCycle(pages["AIM"], "Target Part", {"Head", "UpperTorso", "HumanoidRootPart"}, 1, function(val) cfg.aimPart = val end)
addCheck(pages["AIM"], "Wall Check (Raycast)", cfg.wallCheck, function(v) cfg.wallCheck = v end)
addCheck(pages["AIM"], "Draw FOV", cfg.showFov, function(v) cfg.showFov = v; fovCircle.Visible = v end)
addStepper(pages["AIM"], "FOV Size", 40, 350, 15, cfg.fovRadius, "px", function(v) cfg.fovRadius = v; fovCircle.Size = UDim2.fromOffset(v * 2, v * 2) end)
addStepper(pages["AIM"], "Smooth", 0.05, 0.6, 0.05, cfg.smooth, "", function(v) cfg.smooth = v end)
-- ВКЛАДКА PLAYER
addCheck(pages["PLAYER"], "Hacker Skin (MC Glasses + Shirt)", cfg.hackerSkin, function(v) cfg.hackerSkin = v; applyMyCharacterStyle() end)
addStepper(pages["PLAYER"], "WalkSpeed", 16, 120, 4, cfg.walkSpeed, "", function(v) cfg.walkSpeed = v end)
addStepper(pages["PLAYER"], "JumpPower", 50, 200, 10, cfg.jumpPower, "", function(v) cfg.jumpPower = v end)
addCheck(pages["PLAYER"], "Infinite Jump", cfg.infJump, function(v) cfg.infJump = v end)
local setFlyVisual = addCheck(pages["PLAYER"], "Fly Mode", cfg.fly, function(v) cfg.fly = v; if not v then stopFly() end end)
addKeybind(pages["PLAYER"], "Fly Toggle Bind", "fly")
addStepper(pages["PLAYER"], "Fly Speed", 20, 200, 10, cfg.flySpeed, "", function(v) cfg.flySpeed = v end)
addCheck(pages["PLAYER"], "Dash (Рывок)", cfg.dash, function(v) cfg.dash = v end)
addKeybind(pages["PLAYER"], "Dash Bind", "dash")
local setSpinVisual = addCheck(pages["PLAYER"], "Spinbot (Крутилка)", cfg.spinbot, function(v) cfg.spinbot = v end)
addKeybind(pages["PLAYER"], "Spinbot Toggle Bind", "spin")
addStepper(pages["PLAYER"], "Spin Speed", 5, 100, 5, cfg.spinSpeed, "", function(v) cfg.spinSpeed = v end)
local setNoclipVisual = addCheck(pages["PLAYER"], "Noclip (Walls Only)", cfg.noclip, function(v) cfg.noclip = v; if not v then restoreNoclipState() end end)
addKeybind(pages["PLAYER"], "Noclip Toggle Bind", "noclip")
addCheck(pages["PLAYER"], "Jump Wave Rings (Only Jump)", cfg.jumpRings, function(v) cfg.jumpRings = v end)
-- ВКЛАДКА MISC
local setSkyCycleVisual
local function applyVisualTheme(mode)
cfg.theme = mode
local isBlack = (mode == "Black")
ACCENT = isBlack and Color3.fromRGB(235, 235, 242) or Color3.fromRGB(255, 85, 175)
ACCENT_DIM = isBlack and Color3.fromRGB(55, 55, 65) or Color3.fromRGB(160, 45, 105)
ACCENT_DARK = isBlack and Color3.fromRGB(25, 25, 32) or Color3.fromRGB(130, 28, 82)
PARTICLE_MAIN = isBlack and Color3.fromRGB(15, 15, 20) or Color3.fromRGB(255, 70, 170)
PARTICLE_SEC = isBlack and Color3.fromRGB(215, 215, 225) or Color3.fromRGB(255, 200, 235)
topLine.BackgroundColor3 = ACCENT
wmTop.BackgroundColor3 = ACCENT
kbTop.BackgroundColor3 = ACCENT
radarTop.BackgroundColor3 = ACCENT
rLabel.TextColor3 = ACCENT
kbHeader.TextColor3 = ACCENT
fovStroke.Color = ACCENT
snapLine.BackgroundColor3 = ACCENT
for _, p in ipairs(chBoxes) do p.BackgroundColor3 = ACCENT end
for _, l in ipairs(crossLines) do l.BackgroundColor3 = ACCENT end
for k, btn in pairs(tabBtns) do
btn.Ind.BackgroundColor3 = ACCENT
if pages[k].Visible then btn.TextColor3 = ACCENT end
end
for _, fn in ipairs(themeUpdaters) do fn() end
applyMyCharacterStyle()
if isBlack and cfg.skyTheme ~= "Noir Black" then
cfg.skyTheme = "Noir Black"
if setSkyCycleVisual then setSkyCycleVisual(4) end
applyCustomSky()
elseif not isBlack and cfg.skyTheme == "Noir Black" then
cfg.skyTheme = "Anime Sakura"
if setSkyCycleVisual then setSkyCycleVisual(1) end
applyCustomSky()
end
end
addCycle(pages["MISC"], "Visual Theme", {"Pink", "Black"}, 1, function(val) applyVisualTheme(val) end)
addCheck(pages["MISC"], "Bullet Tracers (При выстреле)", cfg.bulletTracers, function(v) cfg.bulletTracers = v end)
addCheck(pages["MISC"], "Hit Sound", cfg.hitSound, function(v) cfg.hitSound = v end)
addCycle(pages["MISC"], "Hit Sound Type", {"Rust Crunch", "Meow", "Skeet Bell", "Rust Headshot", "Cod Marker", "Anime Pop", "Laser Zap"}, 1, function(val)
cfg.hitSoundName = val
hitSfx.SoundId = HIT_SOUNDS[val] or HIT_SOUNDS["Rust Crunch"]
hitSfx.TimePosition = 0
SoundService:PlayLocalSound(hitSfx)
end)
addStepper(pages["MISC"], "Camera FOV", 70, 120, 5, cfg.camFov, "", function(v) cfg.camFov = v end)
local setFreecamVisual = addCheck(pages["MISC"], "Freecam (Свободная камера)", cfg.freecam, function(v) toggleFreecam(v) end)
addKeybind(pages["MISC"], "Freecam Toggle Bind", "freecam")
addCheck(pages["MISC"], "Custom Aesthetic Sky", cfg.customSky, function(v) cfg.customSky = v; applyCustomSky() end)
setSkyCycleVisual = addCycle(pages["MISC"], "Sky Theme", {"Anime Sakura", "Anime Midnight", "Pink Night", "Noir Black"}, 1, function(val) cfg.skyTheme = val; applyCustomSky() end)
addKeybind(pages["MISC"], "Menu Toggle Bind", "menu", function(newLabel) title.Text = "Elisey.dll  //  V20  [" .. newLabel .. "]" end)
addCheck(pages["MISC"], "Watermark (Elisey.dll)", cfg.watermark, function(v) cfg.watermark = v; wmFrame.Visible = v end)
addCheck(pages["MISC"], "Keybind List", cfg.keybinds, function(v) cfg.keybinds = v; kbFrame.Visible = v end)
addCheck(pages["MISC"], "Team Check", cfg.teamCheck, function(v) cfg.teamCheck = v end)
addCheck(pages["MISC"], "3D Blood & Stars", cfg.hit3D, function(v) cfg.hit3D = v end)
addCheck(pages["MISC"], "Hit Logs", cfg.hitLogs, function(v) cfg.hitLogs = v end)
addCheck(pages["MISC"], "Hit Marker Effect", cfg.hitEffect, function(v) cfg.hitEffect = v end)
addCheck(pages["MISC"], "Center Crosshair", cfg.crosshair, function(v) cfg.crosshair = v; chHolder.Visible = v end)
local unloadBtn = Instance.new("TextButton", pages["MISC"])
unloadBtn.Size, unloadBtn.BackgroundColor3, unloadBtn.BorderSizePixel = UDim2.new(1, -4, 0, 26), Color3.fromRGB(28, 20, 26), 0
unloadBtn.Text, unloadBtn.TextColor3, unloadBtn.Font, unloadBtn.TextSize = "[ UNLOAD ]", ACCENT, Enum.Font.Code, 13
local uStroke = Instance.new("UIStroke", unloadBtn)
uStroke.Color = ACCENT
table.insert(themeUpdaters, function() unloadBtn.TextColor3 = ACCENT; uStroke.Color = ACCENT end)
bind(UIS.InputBegan:Connect(function(inp, gp)
if cfg.unloaded then return end
if waitingBindFor then
local name = formatInputName(inp)
if name then
local target = waitingBindFor
waitingBindFor = nil
if inp.KeyCode == Enum.KeyCode.Escape then
target.btn.Text, target.btn.TextColor3 = "[" .. binds[target.key].label .. "]", ACCENT; return
end
binds[target.key] = (inp.UserInputType == Enum.UserInputType.Keyboard)
and { kind = "KeyCode", value = inp.KeyCode, label = name }
or { kind = "UserInputType", value = inp.UserInputType, label = name }
target.btn.Text, target.btn.TextColor3 = "[" .. name .. "]", ACCENT
if target.callback then target.callback(name) end
end
return
end
if matchesBind(inp, binds.menu) or inp.KeyCode == Enum.KeyCode.RightShift then main.Visible = not main.Visible; return end
if not gp and matchesBind(inp, binds.espToggle) then cfg.espEnabled = not cfg.espEnabled; setEspToggleVisual(cfg.espEnabled); return end
if not gp and matchesBind(inp, binds.spin) then cfg.spinbot = not cfg.spinbot; setSpinVisual(cfg.spinbot); return end
if not gp and matchesBind(inp, binds.fly) then
cfg.fly = not cfg.fly; setFlyVisual(cfg.fly)
if not cfg.fly then stopFly() end
return
end
if not gp and matchesBind(inp, binds.dash) then doDash(); return end
if not gp and matchesBind(inp, binds.freecam) then
toggleFreecam(not cfg.freecam); setFreecamVisual(cfg.freecam); return
end
if not gp and matchesBind(inp, binds.noclip) then
cfg.noclip = not cfg.noclip; setNoclipVisual(cfg.noclip)
if not cfg.noclip then restoreNoclipState() end
return
end
if not gp and inp.UserInputType == Enum.UserInputType.MouseButton1 then
local hasTool = lp.Character and lp.Character:FindFirstChildOfClass("Tool")
if hasTool then
lastShotTime = tick()
spawnBulletTracer()
end
if cfg.flickOnShot and not main.Visible and currentBestTarget and currentBestTarget.Parent then
local cam = workspace.CurrentCamera
if cam then
local vel = cfg.prediction and currentBestTarget.AssemblyLinearVelocity * cfg.predAmount or Vector3.zero
cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, currentBestTarget.Position + vel), math.clamp(cfg.smooth * 2.5, 0.15, 0.85))
end
end
end
end))
local logBox = Instance.new("Frame", gui)
logBox.Size, logBox.Position, logBox.BackgroundTransparency = UDim2.fromOffset(340, 220), UDim2.new(0.5, -170, 0.74, 0), 1
local logLayout = Instance.new("UIListLayout", logBox)
logLayout.HorizontalAlignment, logLayout.Padding = Enum.HorizontalAlignment.Center, UDim.new(0, 4)
local function showLog(name, dmg, hp, targetChar)
triggerHitFeedback(targetChar)
if not cfg.hitLogs or cfg.unloaded then return end
local isBlack = (cfg.theme == "Black")
local badge = Instance.new("Frame", logBox)
badge.Size, badge.BackgroundColor3, badge.BackgroundTransparency, badge.BorderSizePixel = UDim2.fromOffset(315, 24), isBlack and Color3.fromRGB(10, 10, 13) or Color3.fromRGB(22, 12, 19), 0.08, 0
local st = Instance.new("UIStroke", badge)
st.Color, st.Thickness = ACCENT, 1
local leftBar = Instance.new("Frame", badge)
leftBar.Size, leftBar.BackgroundColor3, leftBar.BorderSizePixel = UDim2.new(0, 3, 1, 0), ACCENT, 0
local lbl = Instance.new("TextLabel", badge)
lbl.Size, lbl.Position, lbl.BackgroundTransparency = UDim2.new(1, -12, 1, 0), UDim2.fromOffset(8, 0), 1
lbl.Font, lbl.TextSize, lbl.TextXAlignment = Enum.Font.Code, 12, Enum.TextXAlignment.Left
lbl.TextColor3 = isBlack and Color3.fromRGB(235, 235, 242) or Color3.fromRGB(255, 215, 238)
lbl.Text = (hp <= 0) and string.format("[KILL] %s (-%d HP)", name, math.floor(dmg)) or string.format("[HIT] %s  -%d HP  (%d left)", name, math.floor(dmg), math.floor(hp))
task.delay(2.2, function()
if not badge or not badge.Parent then return end
TweenService:Create(badge, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
TweenService:Create(st, TweenInfo.new(0.3), {Transparency = 1}):Play()
TweenService:Create(leftBar, TweenInfo.new(0.3), {BackgroundTransparency = 1}):Play()
TweenService:Create(lbl, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
task.wait(0.3)
if badge and badge.Parent then badge:Destroy() end
end)
end
local function isEnemy(p) return p ~= lp and (lp.Team == nil or p.Team ~= lp.Team) end
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function isPartVisible(targetChar, targetPart)
local myChar = lp.Character
local originPart = (myChar and myChar:FindFirstChild("Head")) or workspace.CurrentCamera
if not originPart then return false end
rayParams.FilterDescendantsInstances = {myChar, targetChar, workspace.CurrentCamera}
return workspace:Raycast(originPart.Position, targetPart.Position - originPart.Position, rayParams) == nil
end
local R15_BONES = {
{a="Head",b="UpperTorso"},{a="UpperTorso",b="LowerTorso"},{a="UpperTorso",b="LeftUpperArm"},{a="LeftUpperArm",b="LeftLowerArm"},
{a="LeftLowerArm",b="LeftHand"},{a="UpperTorso",b="RightUpperArm"},{a="RightUpperArm",b="RightLowerArm"},{a="RightLowerArm",b="RightHand"},
{a="LowerTorso",b="LeftUpperLeg"},{a="LeftUpperLeg",b="LeftLowerLeg"},{a="LeftLowerLeg",b="LeftFoot"},{a="LowerTorso",b="RightUpperLeg"},
{a="RightUpperLeg",b="RightLowerLeg"},{a="RightLowerLeg",b="RightFoot"}
}
local R6_BONES = {
{a="Head",b="Torso"},{a="Torso",b="Left Arm"},{a="Torso",b="Right Arm"},{a="Torso",b="Left Leg"},{a="Torso",b="Right Leg"}
}
local function createVisual(p)
if visuals[p] then return visuals[p] end
local box = Instance.new("Frame", visualLayer)
box.BackgroundTransparency, box.BorderSizePixel, box.Visible = 0.85, 0, false
local outerBlack = Instance.new("UIStroke", box)
outerBlack.Color, outerBlack.Thickness, outerBlack.ApplyStrokeMode = Color3.new(0, 0, 0), 2.4, Enum.ApplyStrokeMode.Border
local innerBox = Instance.new("Frame", box)
innerBox.Size, innerBox.BackgroundTransparency, innerBox.BorderSizePixel = UDim2.new(1, 0, 1, 0), 1, 0
local bStroke = Instance.new("UIStroke", innerBox)
bStroke.Thickness, bStroke.ApplyStrokeMode = 1.2, Enum.ApplyStrokeMode.Border
local hpBg = Instance.new("Frame", visualLayer)
hpBg.BackgroundColor3, hpBg.BorderSizePixel, hpBg.Visible = Color3.fromRGB(15, 15, 18), 0, false
local hpBar = Instance.new("Frame", hpBg)
hpBar.BorderSizePixel, hpBar.AnchorPoint, hpBar.Position, hpBar.Size = 0, Vector2.new(0, 1), UDim2.new(0, 0, 1, 0), UDim2.new(1, 0, 1, 0)
local topLbl = Instance.new("TextLabel", visualLayer)
topLbl.BackgroundTransparency, topLbl.Font, topLbl.TextSize, topLbl.TextStrokeTransparency = 1, Enum.Font.Code, 12, 0.25
topLbl.TextColor3, topLbl.Size, topLbl.AnchorPoint, topLbl.Visible = Color3.fromRGB(245, 245, 250), UDim2.fromOffset(220, 15), Vector2.new(0.5, 1), false
local botLbl = Instance.new("TextLabel", visualLayer)
botLbl.BackgroundTransparency, botLbl.Font, botLbl.TextSize, botLbl.TextStrokeTransparency = 1, Enum.Font.Code, 11, 0.25
botLbl.TextColor3, botLbl.Size, botLbl.AnchorPoint, botLbl.Visible = ACCENT, UDim2.fromOffset(180, 14), Vector2.new(0.5, 0), false
local tracer = Instance.new("Frame", visualLayer)
tracer.BorderSizePixel, tracer.AnchorPoint, tracer.BackgroundTransparency, tracer.Visible = 0, Vector2.new(0.5, 0.5), 0.35, false
local headDot = Instance.new("Frame", visualLayer)
headDot.AnchorPoint, headDot.Size, headDot.BorderSizePixel, headDot.Visible = Vector2.new(0.5, 0.5), UDim2.fromOffset(5, 5), 0, false
Instance.new("UICorner", headDot).CornerRadius = UDim.new(1, 0)
local arrow = Instance.new("TextLabel", visualLayer)
arrow.AnchorPoint, arrow.Size, arrow.BackgroundTransparency = Vector2.new(0.5, 0.5), UDim2.fromOffset(16, 16), 1
arrow.Font, arrow.TextSize, arrow.Text, arrow.Visible = Enum.Font.Code, 15, "▲", false
local radarDot = Instance.new("Frame", radarFrame)
radarDot.AnchorPoint, radarDot.Size, radarDot.BorderSizePixel, radarDot.Visible = Vector2.new(0.5, 0.5), UDim2.fromOffset(6, 6), 0, false
Instance.new("UICorner", radarDot).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", radarDot).Thickness = 0.8
local bones = {}
for i = 1, 14 do
local line = Instance.new("Frame", visualLayer)
line.AnchorPoint, line.BorderSizePixel, line.Visible = Vector2.new(0.5, 0.5), 0, false
bones[i] = line
end
visuals[p] = { box=box, stroke=bStroke, outerBlack=outerBlack, hpBg=hpBg, hpBar=hpBar, topLbl=topLbl, botLbl=botLbl, tracer=tracer, headDot=headDot, arrow=arrow, radarDot=radarDot, bones=bones }
return visuals[p]
end
local function hideVisual(v, char)
if v then
v.box.Visible, v.hpBg.Visible, v.topLbl.Visible, v.botLbl.Visible, v.tracer.Visible, v.headDot.Visible, v.arrow.Visible, v.radarDot.Visible = false, false, false, false, false, false, false, false
for i = 1, 14 do v.bones[i].Visible = false end
end
if char and char:FindFirstChild("EliseyChams") then char.EliseyChams:Destroy() end
end
local function removeVisual(p)
local v = visuals[p]
if v then
v.box:Destroy(); v.hpBg:Destroy(); v.topLbl:Destroy(); v.botLbl:Destroy(); v.tracer:Destroy(); v.headDot:Destroy(); v.arrow:Destroy(); v.radarDot:Destroy()
for i = 1, 14 do v.bones[i]:Destroy() end
visuals[p] = nil
end
if p.Character and p.Character:FindFirstChild("EliseyChams") then p.Character.EliseyChams:Destroy() end
end
local fpsTimer, frameCount, lootTimer, trigCooldown = 0, 0, 0, 0
bind(RunService.RenderStepped:Connect(function(dt)
if cfg.unloaded then return end
local cam = workspace.CurrentCamera
if not cam then return end
cam.FieldOfView = cfg.camFov
local myChar = lp.Character
local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
if myHum and myHum.Health > 0 then
if cfg.walkSpeed ~= 16 then myHum.WalkSpeed = cfg.walkSpeed end
if cfg.jumpPower ~= 50 then myHum.UseJumpPower = true; myHum.JumpPower = cfg.jumpPower end
end
if cfg.freecam and freecamCF then
local moveVec = Vector3.zero
if UIS:IsKeyDown(Enum.KeyCode.W) then moveVec = moveVec + freecamCF.LookVector end
if UIS:IsKeyDown(Enum.KeyCode.S) then moveVec = moveVec - freecamCF.LookVector end
if UIS:IsKeyDown(Enum.KeyCode.D) then moveVec = moveVec + freecamCF.RightVector end
if UIS:IsKeyDown(Enum.KeyCode.A) then moveVec = moveVec - freecamCF.RightVector end
if UIS:IsKeyDown(Enum.KeyCode.E) then moveVec = moveVec + Vector3.new(0, 1, 0) end
if UIS:IsKeyDown(Enum.KeyCode.Q) then moveVec = moveVec - Vector3.new(0, 1, 0) end
local spd = UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 110 or 45
freecamCF = freecamCF + (moveVec * spd * dt)
cam.CFrame = freecamCF
end
if cfg.fly and myRoot and myHum and myHum.Health > 0 and not cfg.freecam then
myHum.PlatformStand = true
if not flyVel then
flyVel = Instance.new("BodyVelocity", myRoot)
flyVel.MaxForce = Vector3.new(1e6, 1e6, 1e6)
end
if not flyGyro then
flyGyro = Instance.new("BodyGyro", myRoot)
flyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
flyGyro.P = 9e4
end
local dir = Vector3.zero
if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
flyVel.Velocity = (dir.Magnitude > 0 and dir.Unit * cfg.flySpeed or Vector3.zero)
flyGyro.CFrame = cam.CFrame
elseif flyVel or flyGyro then
stopFly()
end
if cfg.spinbot and myRoot and myHum and myHum.Health > 0 then
myHum.AutoRotate = false
myRoot.CFrame = myRoot.CFrame * CFrame.Angles(0, math.rad(cfg.spinSpeed), 0)
elseif myHum and not myHum.AutoRotate then
myHum.AutoRotate = true
end
frameCount = frameCount + 1
fpsTimer = fpsTimer + dt
if fpsTimer >= 0.45 then
if cfg.watermark then
wmText.Text = string.format("Elisey.dll | %s | %d fps | %s", lp.Name, math.floor(frameCount / fpsTimer), os.date("%H:%M:%S"))
wmFrame.Size = UDim2.fromOffset(wmText.TextBounds.X + 18, 25)
end
if cfg.keybinds then
local activeLines = {}
if cfg.aim then table.insert(activeLines, "Aimbot      [" .. binds.aim.label .. "]") end
if cfg.hitboxExpand then table.insert(activeLines, "Hitboxes    [" .. cfg.hitboxSize .. "]") end
if cfg.triggerbot then table.insert(activeLines, "Triggerbot  [AUTO]") end
if cfg.fly then table.insert(activeLines, "Fly Mode    [" .. binds.fly.label .. "]") end
if cfg.noclip then table.insert(activeLines, "Noclip      [" .. binds.noclip.label .. "]") end
if cfg.spinbot then table.insert(activeLines, "Spinbot     [" .. binds.spin.label .. "]") end
if cfg.freecam then table.insert(activeLines, "Freecam     [" .. binds.freecam.label .. "]") end
kbBody.Text = #activeLines > 0 and table.concat(activeLines, "\n") or "None"
kbFrame.Size = UDim2.fromOffset(185, 26 + math.max(1, #activeLines) * 14)
end
fpsTimer, frameCount = 0, 0
end
lootTimer = lootTimer + dt
if cfg.lootEsp and cfg.espEnabled then
if lootTimer >= 1.2 then
lootTimer = 0
for _, obj in ipairs(workspace:GetDescendants()) do
if not lootVisuals[obj] and ((obj:IsA("Tool") and not obj.Parent:FindFirstChildOfClass("Humanoid")) or obj:IsA("ProximityPrompt")) then
local part = obj:IsA("Tool") and obj:FindFirstChild("Handle") or obj.Parent
if part and part:IsA("BasePart") then
local lbl = Instance.new("TextLabel", visualLayer)
lbl.Size, lbl.AnchorPoint, lbl.BackgroundTransparency = UDim2.fromOffset(140, 14), Vector2.new(0.5, 0.5), 1
lbl.Font, lbl.TextSize, lbl.TextStrokeTransparency = Enum.Font.Code, 11, 0.25
lbl.Text = "[LOOT] " .. (obj:IsA("Tool") and obj.Name or obj.ObjectText)
lootVisuals[obj] = { lbl = lbl, part = part }
end
end
end
end
for obj, data in pairs(lootVisuals) do
if not obj or not obj.Parent or not data.part or not data.part.Parent then
if data.lbl then data.lbl:Destroy() end
lootVisuals[obj] = nil
else
local sp, on = cam:WorldToViewportPoint(data.part.Position)
data.lbl.Visible = on and sp.Z > 0 and sp.Z < 400
if data.lbl.Visible then
data.lbl.Position = UDim2.fromOffset(sp.X, sp.Y)
data.lbl.TextColor3 = ACCENT
end
end
end
end
local vp = cam.ViewportSize
local aimOrigin2D = (UIS.MouseBehavior == Enum.MouseBehavior.LockCenter) and Vector2.new(vp.X / 2, vp.Y / 2) or UIS:GetMouseLocation()
fovCircle.Position = UDim2.fromOffset(aimOrigin2D.X, aimOrigin2D.Y)
chHolder.Position = UDim2.fromOffset(aimOrigin2D.X, aimOrigin2D.Y)
local bestTargetPart, bestTargetScreen, shortestDist = nil, nil, cfg.fovRadius
local isBlack = (cfg.theme == "Black")
local camLook = cam.CFrame.LookVector
local flatLook = Vector3.new(camLook.X, 0, camLook.Z)
if flatLook.Magnitude < 0.01 then flatLook = Vector3.new(0, 0, -1) else flatLook = flatLook.Unit end
local flatRight = Vector3.new(-flatLook.Z, 0, flatLook.X)
local radarOrigin = myRoot and myRoot.Position or cam.CFrame.Position
for _, p in ipairs(Players:GetPlayers()) do
if p ~= lp then
local v = createVisual(p)
local char = p.Character
local root, head, hum = char and char:FindFirstChild("HumanoidRootPart"), char and char:FindFirstChild("Head"), char and char:FindFirstChildOfClass("Humanoid")
local allowTeam = (not cfg.teamCheck or isEnemy(p))
local dist3D = (root and myRoot) and (myRoot.Position - root.Position).Magnitude or 0
local alive = root and head and hum and hum.Health > 0 and dist3D <= cfg.maxEspDist and allowTeam
local targetsToExpand = {}
if char then
if root then table.insert(targetsToExpand, root) end
if head then table.insert(targetsToExpand, head) end
end
if alive and cfg.hitboxExpand then
local sz = cfg.hitboxSize
for _, part in ipairs(targetsToExpand) do
if part:IsA("BasePart") then
if not savedHitboxes[part] then
savedHitboxes[part] = {
size = part.Size,
trans = part.Transparency,
collide = part.CanCollide,
color = part.Color,
mat = part.Material
}
end
part.Size = Vector3.new(sz, sz, sz)
part.Transparency = 0.82
part.Color = ACCENT
part.Material = Enum.Material.Neon
part.CanCollide = false
end
end
else
for _, part in ipairs(targetsToExpand) do
if savedHitboxes[part] then
local d = savedHitboxes[part]
part.Size, part.Transparency, part.CanCollide = d.size, d.trans, d.collide
part.Color, part.Material = d.color, d.mat
savedHitboxes[part] = nil
end
end
end
if not alive then
hideVisual(v, char)
else
local visibleNow = isPartVisible(char, head)
local aimPartObj = char:FindFirstChild(cfg.aimPart) or head
local predPos = aimPartObj.Position + (cfg.prediction and aimPartObj.AssemblyLinearVelocity * cfg.predAmount or Vector3.zero)
local aimPart2D, aimOn = cam:WorldToViewportPoint(predPos)
if (cfg.aim or cfg.flickOnShot) and aimOn and aimPart2D.Z > 0 then
local screenPt = Vector2.new(aimPart2D.X, aimPart2D.Y)
local d = (screenPt - aimOrigin2D).Magnitude
if d < shortestDist and (not cfg.wallCheck or isPartVisible(char, aimPartObj)) then
shortestDist, bestTargetPart, bestTargetScreen = d, aimPartObj, screenPt
end
end
if not cfg.espEnabled then
hideVisual(v, char)
else
local baseCol = (cfg.useTeamColor and p.TeamColor and p.TeamColor.Color) or ACCENT
local col = (cfg.visCheckEsp and not visibleNow) and ACCENT_DIM or baseCol
local fillCol = isBlack and Color3.fromRGB(10, 10, 14) or col
v.radarDot.Visible = cfg.radar
if v.radarDot.Visible then
local delta = root.Position - radarOrigin
local forward = delta:Dot(flatLook)
local right = delta:Dot(flatRight)
local scale = 64 / 250
local rx = math.clamp(right * scale, -64, 64)
local ry = math.clamp(-forward * scale, -64, 64)
v.radarDot.Position = UDim2.new(0.5, rx, 0.5, ry)
v.radarDot.BackgroundColor3 = visibleNow and col or ACCENT_DIM
end
local hl = char:FindFirstChild("EliseyChams")
if cfg.chams then
if not hl then
hl = Instance.new("Highlight", char)
hl.Name, hl.DepthMode, hl.FillTransparency, hl.OutlineTransparency = "EliseyChams", Enum.HighlightDepthMode.AlwaysOnTop, isBlack and 0.55 or 0.72, 0.1
end
hl.FillColor = fillCol
hl.OutlineColor = visibleNow and Color3.new(1, 1, 1) or col
elseif hl then hl:Destroy() end
local top2D, on1 = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.85, 0))
local bot2D, on2 = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3.05, 0))
local head2D, headOn = cam:WorldToViewportPoint(head.Position)
if (on1 or on2) and top2D.Z > 0 then
v.arrow.Visible = false
local h = math.abs(bot2D.Y - top2D.Y)
local w, cx, topY = h * 0.56, top2D.X, math.min(top2D.Y, bot2D.Y)
v.box.Visible = cfg.box or cfg.fill
if v.box.Visible then
v.box.Position, v.box.Size = UDim2.fromOffset(cx - w / 2, topY), UDim2.fromOffset(w, h)
v.box.BackgroundColor3 = fillCol
v.box.BackgroundTransparency = cfg.fill and (isBlack and 0.65 or 0.85) or 1
v.stroke.Enabled, v.outerBlack.Enabled, v.stroke.Color = cfg.box, cfg.box, col
end
v.headDot.Visible = cfg.headDot and headOn and head2D.Z > 0
if v.headDot.Visible then v.headDot.Position, v.headDot.BackgroundColor3 = UDim2.fromOffset(head2D.X, head2D.Y), col end
if cfg.skeleton then
local boneList = (hum.RigType == Enum.HumanoidRigType.R15) and R15_BONES or R6_BONES
for i = 1, 14 do
local pair, line = boneList[i], v.bones[i]
local p1, p2 = pair and char:FindFirstChild(pair.a), pair and char:FindFirstChild(pair.b)
if p1 and p2 then
local s1, vis1 = cam:WorldToViewportPoint(p1.Position)
local s2, vis2 = cam:WorldToViewportPoint(p2.Position)
if (vis1 or vis2) and s1.Z > 0 and s2.Z > 0 then
local v1, v2 = Vector2.new(s1.X, s1.Y), Vector2.new(s2.X, s2.Y)
local diff, mid = v2 - v1, (v1 + v2) / 2
line.Position, line.Size, line.Rotation = UDim2.fromOffset(mid.X, mid.Y), UDim2.fromOffset(diff.Magnitude, 1.3), math.deg(math.atan2(diff.Y, diff.X))
line.BackgroundColor3 = isBlack and (visibleNow and Color3.fromRGB(235,235,245) or Color3.fromRGB(90,90,100)) or (visibleNow and Color3.fromRGB(255,225,242) or Color3.fromRGB(190,150,175))
line.Visible = true
else line.Visible = false end
else line.Visible = false end
end
else for i = 1, 14 do v.bones[i].Visible = false end end
v.hpBg.Visible, v.topLbl.Visible = cfg.info, cfg.info
if cfg.info then
local ratio = hum.MaxHealth > 0 and math.clamp(hum.Health / hum.MaxHealth, 0, 1) or 0
v.hpBg.Position, v.hpBg.Size = UDim2.fromOffset(cx - w / 2 - 6, topY), UDim2.fromOffset(3, h)
v.hpBar.Size = UDim2.new(1, 0, ratio, 0)
v.hpBar.BackgroundColor3 = isBlack and Color3.fromRGB(220, 220, 230) or Color3.fromHSV(ratio * 0.33, 0.85, 1)
v.topLbl.Position = UDim2.fromOffset(cx, topY - 2)
v.topLbl.Text = string.format("%s [%dm] %dHP", p.Name, math.floor(dist3D > 0 and dist3D or top2D.Z), math.floor(hum.Health))
end
local heldTool = char:FindFirstChildOfClass("Tool")
v.botLbl.Visible = cfg.weaponEsp and (heldTool ~= nil)
if v.botLbl.Visible then
v.botLbl.Position, v.botLbl.TextColor3, v.botLbl.Text = UDim2.fromOffset(cx, topY + h + 2), ACCENT, "[" .. heldTool.Name .. "]"
end
v.tracer.Visible = cfg.tracers
if cfg.tracers then
local targetPt = Vector2.new(cx, topY + h)
local screenBottom = Vector2.new(vp.X / 2, vp.Y)
local diff, mid = targetPt - screenBottom, (screenBottom + targetPt) / 2
v.tracer.Position, v.tracer.Size, v.tracer.Rotation, v.tracer.BackgroundColor3 = UDim2.fromOffset(mid.X, mid.Y), UDim2.fromOffset(diff.Magnitude, 1), math.deg(math.atan2(diff.Y, diff.X)), col
end
else
hideVisual(v, nil)
if cfg.offscreenArrows then
local rel = cam.CFrame:PointToObjectSpace(root.Position)
local dir2D = Vector2.new(rel.X, -rel.Z)
if dir2D.Magnitude > 0.01 then
dir2D = dir2D.Unit
local rad = math.min(cfg.fovRadius + 22, math.min(vp.X, vp.Y) * 0.42)
v.arrow.Position = UDim2.fromOffset(aimOrigin2D.X + dir2D.X * rad, aimOrigin2D.Y + dir2D.Y * rad)
v.arrow.Rotation = math.deg(math.atan2(dir2D.Y, dir2D.X)) + 90
v.arrow.TextColor3 = col
v.arrow.Visible = true
end
end
end
end
end
end
end
currentBestTarget = bestTargetPart
if cfg.snapLine and bestTargetScreen and not main.Visible then
local diff, mid = bestTargetScreen - aimOrigin2D, (aimOrigin2D + bestTargetScreen) / 2
snapLine.Position, snapLine.Size, snapLine.Rotation, snapLine.Visible = UDim2.fromOffset(mid.X, mid.Y), UDim2.fromOffset(diff.Magnitude, 1.2), math.deg(math.atan2(diff.Y, diff.X)), true
else snapLine.Visible = false end
if cfg.aim and bestTargetPart and not main.Visible and isBindDown(binds.aim) then
local vel = cfg.prediction and bestTargetPart.AssemblyLinearVelocity * cfg.predAmount or Vector3.zero
cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, bestTargetPart.Position + vel), cfg.smooth)
end
trigCooldown = trigCooldown - dt
if cfg.triggerbot and not main.Visible and trigCooldown <= 0 and myChar then
local tool = myChar:FindFirstChildOfClass("Tool")
if tool then
local shouldFire = false
local unitRay = cam:ViewportPointToRay(aimOrigin2D.X, aimOrigin2D.Y)
rayParams.FilterDescendantsInstances = {myChar, cam}
local res = workspace:Raycast(unitRay.Origin, unitRay.Direction * 1000, rayParams)
if res and res.Instance then
local hitModel = res.Instance:FindFirstAncestorOfClass("Model")
local hitPlr = hitModel and Players:GetPlayerFromCharacter(hitModel)
local hitHum = hitModel and hitModel:FindFirstChildOfClass("Humanoid")
if hitPlr and hitHum and hitHum.Health > 0 and (not cfg.teamCheck or isEnemy(hitPlr)) then
shouldFire = true
end
end
if not shouldFire and bestTargetScreen and (bestTargetScreen - aimOrigin2D).Magnitude <= 18 then
shouldFire = true
end
if shouldFire then
tool:Activate()
for _, conn in ipairs(getconnections and getconnections(tool.Activated) or {}) do
pcall(function() conn:Fire() end)
end
local mouseObj = lp:GetMouse()
if mouseObj and getconnections then
for _, conn in ipairs(getconnections(mouseObj.Button1Down)) do
pcall(function() conn:Fire() end)
end
end
spawnBulletTracer()
lastShotTime = tick()
trigCooldown = 0.10
end
end
end
end))
local function trackChar(p, c)
if p == lp or cfg.unloaded then return end
local hum = c:FindFirstChildOfClass("Humanoid") or c:WaitForChild("Humanoid", 5)
if not hum or cfg.unloaded then return end
local lastHp = hum.Health
bind(hum.HealthChanged:Connect(function(hp)
if cfg.unloaded then return end
local diff = lastHp - hp; lastHp = hp
local root, cam = c:FindFirstChild("HumanoidRootPart"), workspace.CurrentCamera
if diff > 0 and (tick() - lastShotTime) <= 0.45 and isEnemy(p) and root and cam then
local dir = root.Position - cam.CFrame.Position
if dir.Magnitude > 0 and dir.Unit:Dot(cam.CFrame.LookVector) > 0.90 then showLog(p.Name, diff, hp, c) end
end
end))
end
local function bindPlayer(p)
if p == lp then return end
createVisual(p)
if p.Character then task.spawn(trackChar, p, p.Character) end
bind(p.CharacterAdded:Connect(function(c) trackChar(p, c) end))
end
for _, p in ipairs(Players:GetPlayers()) do bindPlayer(p) end
bind(Players.PlayerAdded:Connect(bindPlayer))
bind(Players.PlayerRemoving:Connect(removeVisual))
unloadBtn.MouseButton1Click:Connect(function()
cfg.unloaded, cfg.noclip, cfg.fly, cfg.hitboxExpand = true, false, false, false
if cfg.freecam then toggleFreecam(false) end
restoreHitboxes(); stopFly(); restoreNoclipState(); restoreDefaultSky(); clearMyCharEffects()
if jumpConn and jumpConn.Connected then jumpConn:Disconnect() end
if lp.Character then
local hum = lp.Character:FindFirstChildOfClass("Humanoid")
if hum then hum.AutoRotate = true; hum.WalkSpeed = 16; hum.JumpPower = 50 end
end
if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = 70 end
for _, c in ipairs(conns) do if c and c.Connected then c:Disconnect() end end
conns = {}
for p, _ in pairs(visuals) do removeVisual(p) end
for obj, data in pairs(lootVisuals) do if data.lbl then data.lbl:Destroy() end end
lootVisuals = {}
if gui and gui.Parent then gui:Destroy() end
if script and script.Parent then script:Destroy() end
end)
