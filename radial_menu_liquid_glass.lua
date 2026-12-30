-- RADIAL MENU: visual pistol & knife (no damage to anyone)
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local LP = Players.LocalPlayer
local parent = (gethui and gethui()) or game:GetService("CoreGui")
if parent:FindFirstChild("RadialVisual") then parent.RadialVisual:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.Parent = "RadialVisual", false, parent

local function goldenBomb()
-- GOLDEN BOMB JUMP (tiada GUI). Pegang bomb, tap screen.
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local LP = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G
if env.GoldBombStop then env.GoldBombStop() end

local NAME, GOLD = "Golden Bomb", Color3.fromRGB(255, 200, 40)
local busy, conn = false, nil

local function jump()
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if busy or not (hum and root) or hum.Health <= 0 then return end
    busy = true
    if hum.FloorMaterial ~= Enum.Material.Air then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
        task.wait(0.25)
    end

    local box = Instance.new("Part")
    box.Size, box.Color, box.Material = Vector3.new(2.2, 0.8, 1.6), GOLD, Enum.Material.Metal
    box.Anchored, box.CanCollide, box.CanQuery = true, false, false
    box.Position = root.Position - Vector3.new(0, 2.6, 0)
    box.Parent = workspace
    Debris:AddItem(box, 5)

    local v = root.AssemblyLinearVelocity
    hum:ChangeState(Enum.HumanoidStateType.Jumping)
    root.AssemblyLinearVelocity = Vector3.new(v.X, 50, v.Z)

    repeat task.wait(0.1) until hum.FloorMaterial ~= Enum.Material.Air or hum.Health <= 0
    busy = false
end

local function give()
    local backpack = LP:WaitForChild("Backpack", 10)
    if not backpack or backpack:FindFirstChild(NAME) then return end
    local tool = Instance.new("Tool")
    tool.Name, tool.CanBeDropped = NAME, false
    local h = Instance.new("Part")
    h.Name, h.Size, h.Color = "Handle", Vector3.new(1.6, 0.6, 1.2), GOLD
    h.Material, h.CanCollide, h.Massless, h.Parent = Enum.Material.Metal, false, true, tool
    tool.Activated:Connect(jump)
    tool.Parent = backpack
end

conn = LP.CharacterAdded:Connect(function()
    busy = false
    task.wait(0.5)
    give()
end)
give()

env.GoldBombStop = function()
    conn:Disconnect()
    for _, holder in ipairs({ LP.Character, LP:FindFirstChildOfClass("Backpack") }) do
        local t = holder:FindFirstChild(NAME)
        if t then t:Destroy() end
    end
end
end

local function shader()
-- SHADER: run sekali = ON, run lagi = OFF
local Lighting = game:GetService("Lighting")
local env = (getgenv and getgenv()) or _G
if env.ShaderOff then env.ShaderOff() return end

local old = { Lighting.Brightness, Lighting.GlobalShadows, Lighting.ExposureCompensation }
local made = {}
local function add(class, props)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = Lighting
    made[#made + 1] = o
end

add("ColorCorrectionEffect", { Saturation = 0.25, Contrast = 0.15, TintColor = Color3.fromRGB(255, 244, 232) })
add("BloomEffect", { Intensity = 0.4, Size = 18, Threshold = 1.2 })
add("SunRaysEffect", { Intensity = 0.08, Spread = 0.7 })
Lighting.Brightness, Lighting.GlobalShadows, Lighting.ExposureCompensation = 2.5, true, 0.1

env.ShaderOff = function()
    for _, o in ipairs(made) do o:Destroy() end
    Lighting.Brightness, Lighting.GlobalShadows, Lighting.ExposureCompensation = old[1], old[2], old[3]
    env.ShaderOff = nil
end
end

local function micHead()
-- MIC ATAS KEPALA: ikut mute/unmute voice chat
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local URL_ON = "https://files.catbox.moe/vgziqv.png"
local URL_OFF = "https://files.catbox.moe/ez48kl.png"

local function load(url, file)
    local ok, asset = pcall(function()
        writefile(file, game:HttpGet(url))
        return (getcustomasset or getsynasset)(file)
    end)
    if not ok then warn("Gambar gagal load: " .. url) end
    return ok and asset or ""
end
local ON, OFF = load(URL_ON, "mic_on.png"), load(URL_OFF, "mic_off.png")

local parent = (gethui and gethui()) or game:GetService("CoreGui")
if parent:FindFirstChild("MicHeadGui") then parent.MicHeadGui:Destroy() end

local gui = Instance.new("BillboardGui")
gui.Name, gui.Size, gui.StudsOffset = "MicHeadGui", UDim2.fromScale(2.2, 2.2), Vector3.new(0, 2.8, 0)
gui.AlwaysOnTop, gui.ResetOnSpawn, gui.Parent = true, false, parent

local img = Instance.new("ImageLabel")
img.Size, img.BackgroundTransparency, img.Image = UDim2.fromScale(1, 1), 1, OFF
img.ScaleType, img.Parent = Enum.ScaleType.Fit, gui

local function isMuted()
    local mic = LP:FindFirstChildOfClass("AudioDeviceInput")
    if mic then return mic.Muted or not mic.Active end
    local ok, paused = pcall(function()
        return game:GetService("VoiceChatInternal"):IsPublishPaused()
    end)
    if ok then return paused end
    return true
end

task.spawn(function()
    while gui.Parent do
        local char = LP.Character
        gui.Adornee = char and char:FindFirstChild("Head")
        img.Image = isMuted() and OFF or ON
        task.wait(0.15)
    end
end)
end

local function smoothCamera()
-- CAMERA LICIN: run sekali = ON, run lagi = OFF
local LICIN = 4 -- kecil = lagi licin (biasa 12, licin gila 4)
local RunService = game:GetService("RunService")
local env = (getgenv and getgenv()) or _G

if env.CameraLicinOff then
    env.CameraLicinOff()
    return
end

local real, smooth
local priority = Enum.RenderPriority.Camera.Value

-- pulangkan camera asal sebelum game update
RunService:BindToRenderStep("LicinRestore", priority - 1, function()
    if real then workspace.CurrentCamera.CFrame = real end
end)

RunService:BindToRenderStep("LicinApply", priority + 1, function(dt)
    local cam = workspace.CurrentCamera
    real = cam.CFrame
    local focus = cam.Focus.Position
    smooth = (smooth or real.Rotation):Lerp(real.Rotation, 1 - math.exp(-LICIN * dt))
    local offset = real:VectorToObjectSpace(real.Position - focus)
    cam.CFrame = smooth + (focus + smooth:VectorToWorldSpace(offset))
end)

env.CameraLicinOff = function()
    RunService:UnbindFromRenderStep("LicinRestore")
    RunService:UnbindFromRenderStep("LicinApply")
    if real then workspace.CurrentCamera.CFrame = real end
    env.CameraLicinOff = nil
end
end

local function coilGears()

if not game:IsLoaded() then game.Loaded:Wait() end
local Players=game:GetService("Players")
local Workspace=game:GetService("Workspace")
local TweenService=game:GetService("TweenService")
local player=Players.LocalPlayer
local PlayerGui=player:WaitForChild("PlayerGui")
local DEFAULT_SPEED=16
local DEFAULT_GRAVITY=196.2
local COLORS={Red={Main=Color3.fromRGB(255,0,0),Dark=Color3.fromRGB(180,25,25)},Blue={Main=Color3.fromRGB(0,150,255),Dark=Color3.fromRGB(0,90,190)},Green={Main=Color3.fromRGB(0,255,100),Dark=Color3.fromRGB(20,180,50)},Purple={Main=Color3.fromRGB(200,0,255),Dark=Color3.fromRGB(130,25,190)},Rainbow={Main=Color3.fromRGB(255,105,180),Dark=Color3.fromRGB(150,60,180)}}
local function makeRainbowSequence()
local keys={}
for i=0,6 do table.insert(keys,ColorSequenceKeypoint.new(i/6,Color3.fromHSV(i/6,1,1))) end
return ColorSequence.new(keys)
end
local Screen=Instance.new("ScreenGui")
Screen.Name="MolasSonic"
Screen.ResetOnSpawn=false
Screen.Parent=PlayerGui
local OpenButton=Instance.new("ImageButton")
OpenButton.Size=UDim2.new(0,60,0,60)
OpenButton.Position=UDim2.new(0.02,0,0.45,0)
OpenButton.BackgroundColor3=Color3.fromRGB(25,30,45)
OpenButton.Image="rbxassetid://6031097225"
OpenButton.ImageColor3=Color3.fromRGB(0,170,255)
OpenButton.Active=true
OpenButton.Draggable=true
OpenButton.Parent=Screen
Instance.new("UICorner",OpenButton).CornerRadius=UDim.new(0,16)
local MiniBorder=Instance.new("UIStroke",OpenButton)
MiniBorder.Color=Color3.fromRGB(0,150,255)
MiniBorder.Thickness=2
local Panel=Instance.new("Frame")
Panel.Size=UDim2.new(0,260,0,340)
Panel.Position=UDim2.new(0.02,70,0.45,-170)
Panel.BackgroundColor3=Color3.fromRGB(22,26,38)
Panel.Visible=false
Panel.Active=true
Panel.Draggable=true
Panel.Parent=Screen
Instance.new("UICorner",Panel).CornerRadius=UDim.new(0,18)
local Header=Instance.new("Frame")
Header.Size=UDim2.new(1,0,0,70)
Header.BackgroundColor3=Color3.fromRGB(30,40,60)
Header.Parent=Panel
Instance.new("UICorner",Header).CornerRadius=UDim.new(0,18)
local Title=Instance.new("TextLabel")
Title.Size=UDim2.new(1,0,1,0)
Title.BackgroundTransparency=1
Title.Font=Enum.Font.GothamBold
Title.Text="SONIC COILS"
Title.TextColor3=Color3.fromRGB(255,255,255)
Title.TextSize=18
Title.Parent=Header
local CloseButton=Instance.new("TextButton")
CloseButton.Size=UDim2.new(0,40,0,40)
CloseButton.Position=UDim2.new(1,-50,0,15)
CloseButton.BackgroundColor3=Color3.fromRGB(200,40,40)
CloseButton.Font=Enum.Font.GothamBold
CloseButton.Text="X"
CloseButton.TextColor3=Color3.fromRGB(255,255,255)
CloseButton.TextSize=16
CloseButton.Parent=Header
Instance.new("UICorner",CloseButton).CornerRadius=UDim.new(1,0)
local Content=Instance.new("Frame")
Content.Size=UDim2.new(1,-20,1,-80)
Content.Position=UDim2.new(0,10,0,75)
Content.BackgroundTransparency=1
Content.Parent=Panel
local Layout=Instance.new("UIListLayout",Content)
Layout.Padding=UDim.new(0,10)
OpenButton.MouseButton1Click:Connect(function() Panel.Visible=not Panel.Visible end)
CloseButton.MouseButton1Click:Connect(function() Panel.Visible=false end)
local function CreateCoil(Name,ColorData,EquipEffect,UnequipEffect,isRainbow)
local Backpack=player:FindFirstChild("Backpack")
if not Backpack then return end
if Backpack:FindFirstChild(Name) then Backpack[Name]:Destroy() end
if player.Character and player.Character:FindFirstChild(Name) then player.Character[Name]:Destroy() end
local Tool=Instance.new("Tool")
Tool.Name=Name
Tool.TextureId=""
Tool.Parent=Backpack
local Handle=Instance.new("Part")
Handle.Name="Handle"
Handle.Size=Vector3.new(0.1,0.1,0.1)
Handle.Transparency=1
Handle.Parent=Tool
local rings={}
local Model=Instance.new("Model",Handle)
for i=1,4 do
local Ring=Instance.new("Part",Model)
Ring.Shape=Enum.PartType.Cylinder
Ring.Size=Vector3.new(0.12,1.2,1.2)
if isRainbow then Ring.Color=Color3.fromHSV((i-1)/4,1,1) else Ring.Color=ColorData.Main end
Ring.Material=Enum.Material.Neon
Ring.CFrame=Handle.CFrame*CFrame.new(0,0,(i-2.5)*0.22)*CFrame.Angles(0,math.rad(90),0)
local Weld=Instance.new("WeldConstraint",Ring)
Weld.Part0=Handle
Weld.Part1=Ring
local Highlight=Instance.new("Highlight",Ring)
Highlight.Adornee=Ring
Highlight.FillTransparency=1
Highlight.OutlineColor=Color3.new(0,0,0)
Highlight.OutlineTransparency=0
table.insert(rings,Ring)
end
local A0=Instance.new("Attachment",Handle)
A0.Position=Vector3.new(0,0.6,0)
local A1=Instance.new("Attachment",Handle)
A1.Position=Vector3.new(0,-0.6,0)
local Trail=Instance.new("Trail",Handle)
Trail.Attachment0=A0
Trail.Attachment1=A1
if isRainbow then Trail.Color=makeRainbowSequence() Trail.Lifetime=0.8 else Trail.Color=ColorSequence.new(ColorData.Main) Trail.Lifetime=0.4 end
Trail.Enabled=false
local Particles=Instance.new("ParticleEmitter",Handle)
if isRainbow then Particles.Color=makeRainbowSequence() Particles.LightEmission=1 Particles.Rate=80 else Particles.Color=ColorSequence.new(ColorData.Main) Particles.Rate=40 end
Particles.Size=NumberSequence.new(0.3,0)
Particles.Enabled=false
local rainbowActive=false
Tool.Equipped:Connect(function()
Trail.Enabled=true
Particles.Enabled=true
EquipEffect()
if isRainbow then
rainbowActive=true
task.spawn(function()
local hue=0
while rainbowActive and Tool.Parent do
hue=(hue+0.02)%1
for idx,ring in ipairs(rings) do
if ring and ring.Parent then ring.Color=Color3.fromHSV((hue+idx*0.15)%1,1,1) end
end
task.wait(0.05)
end
end)
end
end)
Tool.Unequipped:Connect(function() Trail.Enabled=false Particles.Enabled=false rainbowActive=false UnequipEffect() end)
end
local function CreateCoilButton(Name,ColorData,EquipEffect,UnequipEffect,isRainbow)
local Box=Instance.new("Frame")
Box.Size=UDim2.new(1,0,0,65)
Box.BackgroundColor3=ColorData.Dark
Box.Parent=Content
Instance.new("UICorner",Box).CornerRadius=UDim.new(0,12)
local Text=Instance.new("TextLabel")
Text.Size=UDim2.new(1,-20,0,30)
Text.Position=UDim2.new(0,15,0,8)
Text.BackgroundTransparency=1
Text.Font=Enum.Font.GothamBold
Text.Text=Name
Text.TextColor3=ColorData.Main
Text.TextSize=15
Text.TextXAlignment=Enum.TextXAlignment.Left
Text.Parent=Box
local Button=Instance.new("TextButton")
Button.Size=UDim2.new(1,-30,0,25)
Button.Position=UDim2.new(0,15,0,38)
Button.BackgroundColor3=ColorData.Main
Button.Font=Enum.Font.GothamBold
Button.Text="Spawn"
Button.TextColor3=Color3.fromRGB(255,255,255)
Button.TextSize=13
Button.Parent=Box
Instance.new("UICorner",Button).CornerRadius=UDim.new(0,8)
Button.MouseButton1Click:Connect(function()
TweenService:Create(Header,TweenInfo.new(0.3),{BackgroundColor3=ColorData.Dark}):Play()
CreateCoil(Name,ColorData,EquipEffect,UnequipEffect,isRainbow)
Button.Text="OBTAINED"
task.wait(1.5)
Button.Text="Spawn"
end)
end
CreateCoilButton("Speed Coil",COLORS.Red,function() if player.Character and player.Character:FindFirstChild("Humanoid") then player.Character.Humanoid.WalkSpeed=50 end end,function() if player.Character and player.Character:FindFirstChild("Humanoid") then player.Character.Humanoid.WalkSpeed=DEFAULT_SPEED end end)
CreateCoilButton("Gravity Coil 🌈",COLORS.Rainbow,function() Workspace.Gravity=35 end,function() Workspace.Gravity=DEFAULT_GRAVITY end,true)
local regenActive=false
CreateCoilButton("Regen Coil",COLORS.Green,function()
regenActive=true
task.spawn(function()
while regenActive do
if player.Character and player.Character:FindFirstChild("Humanoid") then local h=player.Character.Humanoid if h.Health<h.MaxHealth then h.Health+=3 end end
task.wait(0.4)
end
end)
end,function() regenActive=false end)
local fullActive=false
CreateCoilButton("Full Tool",COLORS.Purple,function()
if player.Character and player.Character:FindFirstChild("Humanoid") then player.Character.Humanoid.WalkSpeed=55 end
Workspace.Gravity=35
fullActive=true
task.spawn(function()
while fullActive do
if player.Character and player.Character:FindFirstChild("Humanoid") then local h=player.Character.Humanoid if h.Health<h.MaxHealth then h.Health+=4 end end
task.wait(0.3)
end
end)
end,function()
if player.Character and player.Character:FindFirstChild("Humanoid") then player.Character.Humanoid.WalkSpeed=DEFAULT_SPEED end
Workspace.Gravity=DEFAULT_GRAVITY
fullActive=false
end)

end

local function recolorScope()

local Players=game:GetService("Players")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local PlayerGui=player:WaitForChild("PlayerGui")
local GUN_TOOL_NAME="Gun"
local TARGET_NAME="GunDisplay"
local RED_TEXTURE_ID="rbxassetid://84961185975751"
local BLUE_TEXTURE_ID="rbxassetid://82435090032680"
local PURPLE_TEXTURE_ID="rbxassetid://88934686234709"
local VOIDSCOPE_TEXTURE_ID="rbxassetid://119603354495392"
local ROSESCOPE_TEXTURE_ID="rbxassetid://102809990017058"
local WHITESCOPE_TEXTURE_ID="rbxassetid://87412774611144"
local RED_BEAM_COLOR=Color3.fromRGB(170,0,0)
local BLUE_BEAM_COLOR=Color3.fromRGB(20,45,110)
local PURPLE_BEAM_COLOR=Color3.fromRGB(115,35,170)
local ROSESCOPE_BEAM_COLOR=Color3.fromRGB(255,105,180)
local WHITE=Color3.fromRGB(255,255,255)
local CURRENT_STYLE="Normal"
local TEXTURE_ID=nil
local BEAM_COLOR=nil
local selectedGunDisplay=nil
local equippedGun=nil
local originalDisplayTextures={}
local originalGunProperties={}
local connectedTools={}
local gunDescendantConnections={}
local toolEffectConnections={}
local Styles={{Name="Normal",Texture=nil,Beam=nil},{Name="RedScope",Texture=RED_TEXTURE_ID,Beam=RED_BEAM_COLOR},{Name="BlueScope",Texture=BLUE_TEXTURE_ID,Beam=BLUE_BEAM_COLOR},{Name="Purple",Texture=PURPLE_TEXTURE_ID,Beam=PURPLE_BEAM_COLOR},{Name="VoidScope",Texture=VOIDSCOPE_TEXTURE_ID,Beam=WHITE,VoidFade=true},{Name="Rosescope",Texture=ROSESCOPE_TEXTURE_ID,Beam=ROSESCOPE_BEAM_COLOR},{Name="WhiteScope",Texture=WHITESCOPE_TEXTURE_ID,Beam=WHITE},{Name="GhostScope",Texture=nil,Beam=WHITE,Ghost=true}}
local FONT_STYLE=Enum.Font.FredokaOne
pcall(function() FONT_STYLE=Font.fromName("MatchaMint") or Enum.Font.FredokaOne end)
local TEXT_DARK_BLUE=Color3.fromRGB(15,30,60)
local function saveGunOriginal(o,p) if not originalGunProperties[o] then originalGunProperties[o]={} end if originalGunProperties[o][p]==nil then originalGunProperties[o][p]=o[p] end end
local function saveDisplayOriginal(o,p) if not originalDisplayTextures[o] then originalDisplayTextures[o]={} end if originalDisplayTextures[o][p]==nil then originalDisplayTextures[o][p]=o[p] end end
local function applyEffectColor(o)
if not o then return end
if not (o:IsA("Beam") or o:IsA("Trail")) then return end
saveGunOriginal(o,"Color")
if CURRENT_STYLE=="GhostScope" then saveGunOriginal(o,"Transparency") o.Color=ColorSequence.new(WHITE) o.Transparency=NumberSequence.new(0.5)
elseif CURRENT_STYLE=="VoidScope" then o.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(170,170,170)),ColorSequenceKeypoint.new(1,Color3.fromRGB(0,0,0))})
elseif BEAM_COLOR then o.Color=ColorSequence.new(BEAM_COLOR) end
end
local function changeGunObject(o)
if not equippedGun then return end
if equippedGun.Name~=GUN_TOOL_NAME then return end
if CURRENT_STYLE=="GhostScope" then
if o:IsA("BasePart") then saveGunOriginal(o,"Color") saveGunOriginal(o,"Transparency") o.Color=WHITE o.Transparency=0.5 if o:IsA("MeshPart") then saveGunOriginal(o,"TextureID") o.TextureID="" end
elseif o:IsA("SpecialMesh") then saveGunOriginal(o,"TextureId") o.TextureId="" local parent=o.Parent if parent and parent:IsA("BasePart") then saveGunOriginal(parent,"Color") saveGunOriginal(parent,"Transparency") parent.Color=WHITE parent.Transparency=0.5 end
elseif o:IsA("Decal") or o:IsA("Texture") then saveGunOriginal(o,"Transparency") o.Transparency=1
elseif o:IsA("Beam") or o:IsA("Trail") then saveGunOriginal(o,"Color") saveGunOriginal(o,"Transparency") o.Color=ColorSequence.new(WHITE) o.Transparency=NumberSequence.new(0.5) end
return end
if o:IsA("MeshPart") then saveGunOriginal(o,"TextureID") o.TextureID=TEXTURE_ID
elseif o:IsA("SpecialMesh") then saveGunOriginal(o,"TextureId") o.TextureId=TEXTURE_ID
elseif o:IsA("Decal") or o:IsA("Texture") then saveGunOriginal(o,"Texture") o.Texture=TEXTURE_ID
elseif o:IsA("Beam") or o:IsA("Trail") then applyEffectColor(o) end
end
local function applyStyleToGun(tool)
if not tool then return end
if not tool:IsA("Tool") then return end
if tool.Name~=GUN_TOOL_NAME then return end
equippedGun=tool
for _,o in ipairs(tool:GetDescendants()) do
if CURRENT_STYLE=="GhostScope" then
if o:IsA("BasePart") or o:IsA("SpecialMesh") or o:IsA("Decal") or o:IsA("Texture") or o:IsA("Beam") or o:IsA("Trail") then changeGunObject(o) end
elseif o:IsA("MeshPart") or o:IsA("SpecialMesh") or o:IsA("Decal") or o:IsA("Texture") then changeGunObject(o)
elseif o:IsA("Beam") or o:IsA("Trail") then applyEffectColor(o) end
end
end
local function restoreGun(tool)
if not tool then return end
for o,props in pairs(originalGunProperties) do if o and o.Parent then for p,v in pairs(props) do pcall(function() o[p]=v end) end end end
originalGunProperties={}
if equippedGun==tool then equippedGun=nil end
end
local function restoreDisplay()
for o,props in pairs(originalDisplayTextures) do if o and o.Parent then for p,v in pairs(props) do pcall(function() o[p]=v end) end end end
originalDisplayTextures={}
selectedGunDisplay=nil
end
local function getObjectPosition(o)
if o:IsA("BasePart") then return o.Position end
if o:IsA("Model") then local p=o.PrimaryPart or o:FindFirstChildWhichIsA("BasePart",true) if p then return p.Position end end
if o:IsA("Tool") then local h=o:FindFirstChild("Handle",true) if h and h:IsA("BasePart") then return h.Position end end
return nil
end
local function findNearestGunDisplay()
local character=player.Character
local root=character and character:FindFirstChild("HumanoidRootPart")
if not root then return nil end
local nearest,nearestDistance=nil,math.huge
for _,o in ipairs(workspace:GetDescendants()) do
if o.Name==TARGET_NAME then
local pos=getObjectPosition(o)
if pos then local d=(pos-root.Position).Magnitude if d<nearestDistance then nearestDistance=d nearest=o end end
end
end
return nearest
end
local function changeDisplayTextures(root)
if not root or not root.Parent then return end
local function change(o,p,v) pcall(function() saveDisplayOriginal(o,p) o[p]=v end) end
if CURRENT_STYLE=="GhostScope" then
local function ghostObject(o)
if o:IsA("BasePart") then change(o,"Color",WHITE) change(o,"Transparency",0.5) if o:IsA("MeshPart") then change(o,"TextureID","") end
elseif o:IsA("SpecialMesh") then change(o,"TextureId","") local p=o.Parent if p and p:IsA("BasePart") then change(p,"Color",WHITE) change(p,"Transparency",0.5) end
elseif o:IsA("Decal") or o:IsA("Texture") then change(o,"Transparency",1)
elseif o:IsA("Beam") or o:IsA("Trail") then change(o,"Color",ColorSequence.new(WHITE)) change(o,"Transparency",NumberSequence.new(0.5)) end
end
ghostObject(root)
for _,o in ipairs(root:GetDescendants()) do ghostObject(o) end
return end
if not TEXTURE_ID then return end
local function changeTexture(o)
if o:IsA("MeshPart") then change(o,"TextureID",TEXTURE_ID)
elseif o:IsA("SpecialMesh") then change(o,"TextureId",TEXTURE_ID)
elseif o:IsA("Decal") or o:IsA("Texture") then change(o,"Texture",TEXTURE_ID) end
end
changeTexture(root)
for _,o in ipairs(root:GetDescendants()) do changeTexture(o) end
end
if PlayerGui:FindFirstChild("MatrixVoidPanel") then PlayerGui.MatrixVoidPanel:Destroy() end
local screenGui=Instance.new("ScreenGui")
screenGui.Name="MatrixVoidPanel"
screenGui.ResetOnSpawn=false
screenGui.Parent=PlayerGui
local mainFrame=Instance.new("Frame")
mainFrame.Size=UDim2.new(0,260,0,390)
mainFrame.Position=UDim2.new(0.5,-130,0.4,-195)
mainFrame.BackgroundColor3=Color3.fromRGB(115,175,215)
mainFrame.BackgroundTransparency=0.25
mainFrame.BorderSizePixel=0
mainFrame.Active=true
mainFrame.ClipsDescendants=true
mainFrame.Parent=screenGui
Instance.new("UICorner",mainFrame).CornerRadius=UDim.new(0,16)
local mainStroke=Instance.new("UIStroke",mainFrame)
mainStroke.Color=Color3.fromRGB(255,255,255)
mainStroke.Thickness=2.5
local titleBar=Instance.new("Frame")
titleBar.Size=UDim2.new(1,0,0,35)
titleBar.BackgroundTransparency=1
titleBar.Active=true
titleBar.Parent=mainFrame
local titleLabel=Instance.new("TextLabel")
titleLabel.Size=UDim2.new(1,-35,1,0)
titleLabel.Position=UDim2.new(0,10,0,0)
titleLabel.BackgroundTransparency=1
titleLabel.Text="antonmvtwin • 28kxpehh & kywsam"
titleLabel.TextColor3=TEXT_DARK_BLUE
titleLabel.TextSize=13
titleLabel.TextXAlignment=Enum.TextXAlignment.Left
if typeof(FONT_STYLE)=="Font" then titleLabel.FontFace=FONT_STYLE else titleLabel.Font=FONT_STYLE end
titleLabel.Parent=titleBar
local minimizeBtn=Instance.new("TextButton")
minimizeBtn.Size=UDim2.new(0,22,0,22)
minimizeBtn.Position=UDim2.new(1,-28,0,6)
minimizeBtn.BackgroundColor3=Color3.fromRGB(200,40,40)
minimizeBtn.Text="-"
minimizeBtn.TextColor3=Color3.fromRGB(255,255,255)
minimizeBtn.TextSize=16
minimizeBtn.BorderSizePixel=0
minimizeBtn.Parent=titleBar
Instance.new("UICorner",minimizeBtn).CornerRadius=UDim.new(1,0)
local contentFrame=Instance.new("Frame")
contentFrame.Size=UDim2.new(1,-24,1,-65)
contentFrame.Position=UDim2.new(0,12,0,38)
contentFrame.BackgroundTransparency=1
contentFrame.Parent=mainFrame
local listLayout=Instance.new("UIListLayout",contentFrame)
listLayout.SortOrder=Enum.SortOrder.LayoutOrder
listLayout.Padding=UDim.new(0,8)
local function createButton(text)
local btn=Instance.new("TextButton")
btn.Size=UDim2.new(1,0,0,30)
btn.BackgroundColor3=Color3.fromRGB(255,255,255)
btn.BackgroundTransparency=0.4
btn.Text=text
btn.TextColor3=TEXT_DARK_BLUE
btn.TextSize=12
btn.BorderSizePixel=0
if typeof(FONT_STYLE)=="Font" then btn.FontFace=FONT_STYLE else btn.Font=FONT_STYLE end
Instance.new("UICorner",btn).CornerRadius=UDim.new(0,12)
local s=Instance.new("UIStroke",btn)
s.Color=Color3.fromRGB(255,255,255)
s.Thickness=1.5
return btn
end
local btnMatrix=createButton("MATRIXSCOPE: ON")
btnMatrix.Parent=contentFrame
local btnVoid=createButton("VOIDSCOPE: ON")
btnVoid.Parent=contentFrame
local texturesLabel=Instance.new("TextLabel")
texturesLabel.Size=UDim2.new(1,0,0,18)
texturesLabel.BackgroundTransparency=1
texturesLabel.Text="TEXTURES"
texturesLabel.TextColor3=TEXT_DARK_BLUE
texturesLabel.TextSize=12
if typeof(FONT_STYLE)=="Font" then texturesLabel.FontFace=FONT_STYLE else texturesLabel.Font=FONT_STYLE end
texturesLabel.TextXAlignment=Enum.TextXAlignment.Left
texturesLabel.Parent=contentFrame
local scrollFrame=Instance.new("ScrollingFrame")
scrollFrame.Size=UDim2.new(1,0,0,170)
scrollFrame.BackgroundTransparency=1
scrollFrame.BorderSizePixel=0
scrollFrame.ScrollBarThickness=4
scrollFrame.CanvasSize=UDim2.new(0,0,0,0)
scrollFrame.Parent=contentFrame
local scrollLayout=Instance.new("UIListLayout",scrollFrame)
scrollLayout.SortOrder=Enum.SortOrder.LayoutOrder
scrollLayout.Padding=UDim.new(0,6)
scrollLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() scrollFrame.CanvasSize=UDim2.new(0,0,0,scrollLayout.AbsoluteContentSize.Y+5) end)
local status=Instance.new("TextLabel")
status.Size=UDim2.new(0,1,0,1)
status.BackgroundTransparency=1
status.TextTransparency=1
status.Text="Ready."
status.Parent=mainFrame
local function selectStyle(styleName)
local selectedStyle=nil
for _,style in ipairs(Styles) do if style.Name==styleName then selectedStyle=style break end end
if not selectedStyle then return end
local gunToReapply=equippedGun
restoreDisplay()
if equippedGun then restoreGun(equippedGun) end
CURRENT_STYLE=selectedStyle.Name
TEXTURE_ID=selectedStyle.Texture
BEAM_COLOR=selectedStyle.Beam
if status then status.Text="Style: "..CURRENT_STYLE end
if CURRENT_STYLE=="Normal" then return end
local target=findNearestGunDisplay()
if not target then return end
selectedGunDisplay=target
changeDisplayTextures(target)
if CURRENT_STYLE=="GhostScope" and gunToReapply and gunToReapply.Parent then applyStyleToGun(gunToReapply) end
end
for index,style in ipairs(Styles) do
local colorBtn=createButton(string.upper(style.Name))
colorBtn.LayoutOrder=index
colorBtn.MouseButton1Click:Connect(function() selectStyle(style.Name) end)
colorBtn.Parent=scrollFrame
end
local footerLabel=Instance.new("TextLabel")
footerLabel.Size=UDim2.new(1,0,0,20)
footerLabel.Position=UDim2.new(0,0,1,-22)
footerLabel.BackgroundTransparency=1
footerLabel.Text="MADE BY ANTONMVTWIN & SAMMXQP2K"
footerLabel.TextColor3=TEXT_DARK_BLUE
footerLabel.TextSize=9
if typeof(FONT_STYLE)=="Font" then footerLabel.FontFace=FONT_STYLE else footerLabel.Font=FONT_STYLE end
footerLabel.Parent=mainFrame
local ballBtn=Instance.new("TextButton")
ballBtn.Size=UDim2.new(0,50,0,50)
ballBtn.Position=mainFrame.Position
ballBtn.BackgroundColor3=Color3.fromRGB(115,175,215)
ballBtn.BackgroundTransparency=0.2
ballBtn.Text="M&V"
ballBtn.TextColor3=TEXT_DARK_BLUE
ballBtn.TextSize=14
ballBtn.Active=true
ballBtn.Visible=false
ballBtn.BorderSizePixel=0
if typeof(FONT_STYLE)=="Font" then ballBtn.FontFace=FONT_STYLE else ballBtn.Font=FONT_STYLE end
ballBtn.Parent=screenGui
Instance.new("UICorner",ballBtn).CornerRadius=UDim.new(1,0)
local ballStroke=Instance.new("UIStroke",ballBtn)
ballStroke.Color=Color3.fromRGB(255,255,255)
ballStroke.Thickness=2.5
local function enableDrag(dragTarget,moveTarget)
local draggingL=false
local dragInput,dragStart,startPos
local function update(input)
local delta=input.Position-dragStart
moveTarget.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
end
dragTarget.InputBegan:Connect(function(input)
if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
draggingL=true
dragStart=input.Position
startPos=moveTarget.Position
input.Changed:Connect(function() if input.UserInputState==Enum.UserInputState.End then draggingL=false end end)
end
end)
dragTarget.InputChanged:Connect(function(input)
if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then dragInput=input end
end)
UserInputService.InputChanged:Connect(function(input) if input==dragInput and draggingL then update(input) end end)
end
enableDrag(titleBar,mainFrame)
enableDrag(ballBtn,ballBtn)
local isDraggingBall=false
ballBtn.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then isDraggingBall=false end end)
ballBtn.InputChanged:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then isDraggingBall=true end end)
minimizeBtn.MouseButton1Click:Connect(function()
ballBtn.Position=UDim2.new(mainFrame.Position.X.Scale,mainFrame.Position.X.Offset+(mainFrame.Size.X.Offset/2)-25,mainFrame.Position.Y.Scale,mainFrame.Position.Y.Offset+10)
mainFrame.Visible=false
ballBtn.Visible=true
end)
ballBtn.MouseButton1Up:Connect(function()
if not isDraggingBall then
mainFrame.Position=UDim2.new(ballBtn.Position.X.Scale,ballBtn.Position.X.Offset-(mainFrame.Size.X.Offset/2)+25,ballBtn.Position.Y.Scale,ballBtn.Position.Y.Offset)
ballBtn.Visible=false
mainFrame.Visible=true
end
end)
local function setupTool(tool)
if not tool:IsA("Tool") then return end
if tool.Name~=GUN_TOOL_NAME then return end
if connectedTools[tool] then return end
connectedTools[tool]=true
toolEffectConnections[tool]={}
local function prepareEffect(o)
if not (o:IsA("Beam") or o:IsA("Trail")) then return end
saveGunOriginal(o,"Color")
saveGunOriginal(o,"Transparency")
local connection=o:GetPropertyChangedSignal("Color"):Connect(function()
if equippedGun~=tool then return end
if CURRENT_STYLE=="Normal" then return end
if not o.Parent then return end
if CURRENT_STYLE=="GhostScope" then changeGunObject(o) else applyEffectColor(o) end
end)
table.insert(toolEffectConnections[tool],connection)
if equippedGun==tool and CURRENT_STYLE~="Normal" then changeGunObject(o) end
end
for _,o in ipairs(tool:GetDescendants()) do prepareEffect(o) end
gunDescendantConnections[tool]=tool.DescendantAdded:Connect(function(o)
if o:IsA("Beam") or o:IsA("Trail") then prepareEffect(o) end
if equippedGun==tool and CURRENT_STYLE~="Normal" then changeGunObject(o) end
end)
tool.Equipped:Connect(function()
equippedGun=tool
if CURRENT_STYLE~="Normal" then applyStyleToGun(tool) end
end)
tool.Unequipped:Connect(function() restoreGun(tool) end)
tool.Destroying:Connect(function()
connectedTools[tool]=nil
if toolEffectConnections[tool] then for _,c in ipairs(toolEffectConnections[tool]) do c:Disconnect() end toolEffectConnections[tool]=nil end
if gunDescendantConnections[tool] then gunDescendantConnections[tool]:Disconnect() gunDescendantConnections[tool]=nil end
end)
end
local function setupCharacter(character)
for _,o in ipairs(character:GetChildren()) do if o:IsA("Tool") then setupTool(o) end end
character.ChildAdded:Connect(function(o) if o:IsA("Tool") then setupTool(o) end end)
end
local function setupBackpack()
local backpack=player:WaitForChild("Backpack")
for _,o in ipairs(backpack:GetChildren()) do if o:IsA("Tool") then setupTool(o) end end
backpack.ChildAdded:Connect(function(o) if o:IsA("Tool") then setupTool(o) end end)
end
if player.Character then setupCharacter(player.Character) end
player.CharacterAdded:Connect(function(character)
equippedGun=nil
originalGunProperties={}
setupCharacter(character)
end)
setupBackpack()
workspace.DescendantAdded:Connect(function(o)
if o.Name~=TARGET_NAME then return end
task.spawn(function()
task.wait(0.15)
if CURRENT_STYLE=="Normal" then return end
local nearest=findNearestGunDisplay()
if not nearest then return end
selectedGunDisplay=nearest
changeDisplayTextures(nearest)
end)
end)
print("[antonmvtwin] Gun Customizer Loaded")

end

local cnpLoaded = false
local function cnpPanel()
if cnpLoaded then return end
cnpLoaded = true
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--// CONFIGS E ESTADOS
local enabledSpeed = false
local enabledOldQuality = false
local enabledOldAnim = false
local enabledOldGun = false
local enabledCameraShift = false

--// CACHE OLD QUALITY
local origLighting = {}

--// VARIÁVEIS OLD ANIMATION
local armOpenIdle = math.rad(8)
local armOpenJump = math.rad(18)
local wristTwist = math.rad(9)
local animChar, animHum, RS, LS, RW

--// VARIÁVEIS DA CÂMERA SHIFT LOCK
local shiftOffset = Vector3.new(1.2, 0.8, 0)
local normalOffset = Vector3.new(0, 0, 0)
local isShiftLocked = false
local cameraConn = nil

--// LÓGICA E VARIÁVEIS OLD GUN (SCRIPT PERSONALIZADO)
local SOUND_ID = "rbxassetid://6968135315"
local COOLDOWN_DURATION = 2

local actionSound = nil
local gunConnections = {}
local gunCharConnection = nil
local lastUnequippedTime = 0

local function isGun(tool)
    if not tool or not tool:IsA("Tool") then
        return false
    end

    local name = tool.Name:lower()

    -- EXCLUSÃO TOTAL (INCLUI BOMBAS, BRINQUEDOS E EXPLOSIVOS)
    local knifeKeywords = {
        "knife", "blade", "dagger", "sword", "katana", "machete",
        "vampire", "ghost", "ice", "flames", "hallow", "candy",
        "cookie", "ginger", "snow", "bat", "claw", "scythe",
        "axe", "hatchet", "cleaver", "shank", "shiv",
        "bomb", "bomba", "toy", "grenade", "granada", "explosive", 
        "c4", "dynamite", "dinamite", "throwable", "gadget", "booster"
    }

    for _, word in ipairs(knifeKeywords) do
        if name:find(word, 1, true) then
            return false
        end
    end

    local gunKeywords = {
        "gun", "matrixscope", "bunnyscope", "voidscope", "scope",
        "redscope", "bluescope", "greenscope", "purplescope", "goldscope",
        "silencer", "laser", "raygun", "blaster", "darkbringer", "lightbringer",
        "hero", "sheriff", "vintage", "luger", "revolver", "pistol",
        "ak", "m4", "m16", "scar", "awp", "sniper", "shotgun", "smg",
        "uzi", "mp5", "tec9", "mac10", "vector", "deagle", "glock",
        "desert", "eagle", "beretta", "colt", "winchester", "remington",
        "nova", "xm1014", "mag7", "sawed", "usp", "p250", "cz75",
        "famas", "aug", "galil", "m249", "negev", "p90", "bizon",
        "five", "seven", "dual", "kar98", "mosin", "sks", "rifle"
    }

    local isNameGun = false
    for _, word in ipairs(gunKeywords) do
        if name:find(word, 1, true) then
            isNameGun = true
            break
        end
    end

    local handle = tool:FindFirstChild("Handle")
    if not handle or not handle:IsA("BasePart") then
        return false
    end

    if isNameGun then
        return true
    end

    local score = 0
    for _, child in ipairs(tool:GetDescendants()) do
        local cname = child.Name:lower()

        if cname:find("muzzle") or cname:find("barrel") or cname:find("fire") then
            score += 3
        end
        if cname:find("ammo") or cname:find("clip") or cname:find("mag") or cname:find("damage") or cname:find("firerate") then
            score += 2
        end
        if child:IsA("Sound") then
            local sid = tostring(child.SoundId):lower()
            if sid:find("gun") or sid:find("shoot") or sid:find("fire") or sid:find("pistol") or sid:find("rifle") then
                score += 3
            end
        end
        if child:IsA("Attachment") and (cname:find("muzzle") or cname:find("fire") or cname:find("barrel")) then
            score += 3
        end
    end

    return score >= 5
end

local function setupGunSystem(character)
    if not enabledOldGun then return end

    local humanoid = character:WaitForChild("Humanoid", 10)
    local animator = humanoid and humanoid:WaitForChild("Animator", 10)
    lastUnequippedTime = 0

    if animator then
        local c1 = animator.AnimationPlayed:Connect(function(track)
            local tool = character:FindFirstChildOfClass("Tool")
            local isHoldingGun = (tool and isGun(tool))
            local timeSinceUnequip = os.clock() - lastUnequippedTime
            local withinCooldown = timeSinceUnequip <= COOLDOWN_DURATION

            if isHoldingGun or withinCooldown then
                if track.Priority == Enum.AnimationPriority.Action
                    or track.Priority == Enum.AnimationPriority.Action2
                    or track.Priority == Enum.AnimationPriority.Action3
                    or track.Priority == Enum.AnimationPriority.Action4 then
                    track:Stop(0)
                end
            end
        end)
        table.insert(gunConnections, c1)
    end

    local c2 = character.ChildAdded:Connect(function(child)
        if child:IsA("Tool") and isGun(child) then
            if actionSound then
                actionSound:Stop()
                actionSound.TimePosition = 0
                actionSound:Play()
            end
        end
    end)

    local c3 = character.ChildRemoved:Connect(function(child)
        if child:IsA("Tool") and isGun(child) then
            if actionSound then
                actionSound:Stop()
                actionSound.TimePosition = 0
                actionSound:Play()
            end
            lastUnequippedTime = os.clock()
        end
    end)

    table.insert(gunConnections, c2)
    table.insert(gunConnections, c3)
end

--// LÓGICA OLD QUALITY
local function aplicarOldQuality()
    origLighting.Technology = Lighting.Technology
    origLighting.Brightness = Lighting.Brightness
    origLighting.GlobalShadows = Lighting.GlobalShadows
    origLighting.Ambient = Lighting.Ambient
    origLighting.OutdoorAmbient = Lighting.OutdoorAmbient
    origLighting.FogEnd = Lighting.FogEnd
    origLighting.ClockTime = Lighting.ClockTime

    for _, v in pairs(Lighting:GetChildren()) do
        if v:IsA("PostEffect") or v:IsA("Atmosphere") then
            v:Destroy()
        end
    end

    Lighting.Technology = Enum.Technology.Compatibility
    Lighting.Brightness = 1.5
    Lighting.GlobalShadows = false
    Lighting.Ambient = Color3.fromRGB(150, 150, 150)
    Lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 150)
    Lighting.FogEnd = 100000
    Lighting.ClockTime = 14

    local cc = Lighting:FindFirstChild("12kxhyOldCC") or Instance.new("ColorCorrectionEffect")
    cc.Name = "12kxhyOldCC"
    cc.Saturation = -0.05
    cc.Contrast = 0
    cc.Parent = Lighting
end

local function removerOldQuality()
    local cc = Lighting:FindFirstChild("12kxhyOldCC")
    if cc then
        cc:Destroy()
    end

    if origLighting.Technology then
        Lighting.Technology = origLighting.Technology
        Lighting.Brightness = origLighting.Brightness
        Lighting.GlobalShadows = origLighting.GlobalShadows
        Lighting.Ambient = origLighting.Ambient
        Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
        Lighting.FogEnd = origLighting.FogEnd
        Lighting.ClockTime = origLighting.ClockTime
    end
end

--// LÓGICA OLD ANIMATION
local function updateAnimChar(newChar)
    if not newChar then return end

    animChar = newChar
    animHum = animChar:WaitForChild("Humanoid", 15)

    if not animHum then return end

    local RU = animChar:WaitForChild("RightUpperArm", 10) or animChar:FindFirstChild("Right Arm")
    local LU = animChar:WaitForChild("LeftUpperArm", 10) or animChar:FindFirstChild("Left Arm")
    local RH = animChar:WaitForChild("RightHand", 10) or animChar:FindFirstChild("Right Arm")

    RS = RU and RU:WaitForChild("RightShoulder", 10)
    LS = LU and LU:WaitForChild("LeftShoulder", 10)
    RW = RH and RH:FindFirstChildWhichIsA("Motor6D")
end

local function holdingTool()
    return animChar and animChar:FindFirstChildOfClass("Tool") ~= nil
end

--// LÓGICA CAMERA SHIFT LOCK
local function setupCameraShift()
    if cameraConn then cameraConn:Disconnect() end

    cameraConn = RunService.RenderStepped:Connect(function()
        if not enabledCameraShift then return end
        
        local hum = player.Character and player.Character:FindFirstChild("Humanoid")
        if not hum then return end

        if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
            if not isShiftLocked then
                isShiftLocked = true
                hum.CameraOffset = shiftOffset
            end
        else
            if isShiftLocked then
                isShiftLocked = false
                hum.CameraOffset = normalOffset
            end
        end
    end)
end

local function resetCameraShift()
    if cameraConn then
        cameraConn:Disconnect()
        cameraConn = nil
    end
    isShiftLocked = false
    local hum = player.Character and player.Character:FindFirstChild("Humanoid")
    if hum then
        hum.CameraOffset = normalOffset
    end
end

--// SETUP DE PERSONAGEM
local function setupListeners(char)
    if not char then return end
    updateAnimChar(char)
    
    local hum = char:WaitForChild("Humanoid", 10)
    if hum and not enabledCameraShift then
        hum.CameraOffset = normalOffset
    end
end

--// GUI PRINCIPAL
local gui = Instance.new("ScreenGui")
gui.Name = "PainelCNP"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 220, 0, 310)
main.Position = UDim2.new(0.5, -110, 0.5, -155)
main.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
main.BorderSizePixel = 0
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = main

--// CABEÇALHO PRINCIPAL
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -75, 0, 36)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Painel CNP"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 13
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

--// BOTÃO MINIMIZAR PRINCIPAL
local minimize = Instance.new("TextButton")
minimize.Size = UDim2.new(0, 29, 0, 29)
minimize.Position = UDim2.new(1, -68, 0, 4)
minimize.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
minimize.Text = "−"
minimize.TextColor3 = Color3.fromRGB(255, 255, 255)
minimize.TextSize = 20
minimize.Font = Enum.Font.GothamBold
minimize.Parent = main

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 6)
minCorner.Parent = minimize

--// BOTÃO FECHAR PRINCIPAL
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 29, 0, 29)
closeBtn.Position = UDim2.new(1, -34, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
closeBtn.Text = "×"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.TextSize = 20
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = main

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = closeBtn

--// BOTÕES DO MENU PRINCIPAL
local function criarBotao(texto, posY)
    local btn = Instance.new("TextButton")

    btn.Size = UDim2.new(1, -20, 0, 34)
    btn.Position = UDim2.new(0, 10, 0, posY)

    btn.BackgroundColor3 = Color3.fromRGB(205, 45, 45)
    btn.Text = texto .. ": Desativado"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamBold
    btn.Parent = main

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn

    return btn
end

local optionSpeed = criarBotao("Old Speed", 40)
local optionOldQuality = criarBotao("Old Qualidade", 78)
local optionOldAnim = criarBotao("Old Animation", 116)
local optionOldGun = criarBotao("Old Gun", 154)
local optionCameraShift = criarBotao("Old Shift", 192)

-- Botão para abrir o painel de molas
local optionMolas = Instance.new("TextButton")
optionMolas.Size = UDim2.new(1, -20, 0, 34)
optionMolas.Position = UDim2.new(0, 10, 0, 230)
optionMolas.BackgroundColor3 = Color3.fromRGB(45, 120, 210)
optionMolas.Text = "Molas"
optionMolas.TextColor3 = Color3.fromRGB(255, 255, 255)
optionMolas.TextSize = 12
optionMolas.Font = Enum.Font.GothamBold
optionMolas.Parent = main

local btnMolaCorner = Instance.new("UICorner")
btnMolaCorner.CornerRadius = UDim.new(0, 6)
btnMolaCorner.Parent = optionMolas

--// CRÉDITOS
local credits = Instance.new("TextLabel")
credits.Size = UDim2.new(1, 0, 0, 18)
credits.Position = UDim2.new(0, 0, 1, -20)
credits.BackgroundTransparency = 1
credits.Text = "feito por @afk.peh"
credits.TextColor3 = Color3.fromRGB(120, 120, 120)
credits.TextSize = 10
credits.Font = Enum.Font.Gotham
credits.Parent = main

--// FRAME MINIMIZADO PRINCIPAL
local miniBar = Instance.new("Frame")
miniBar.Size = UDim2.new(0, 200, 0, 38)
miniBar.Position = UDim2.new(0.5, -100, 0.2, 0)
miniBar.BackgroundColor3 = Color3.fromRGB(20, 20, 22)
miniBar.BorderSizePixel = 0
miniBar.Visible = false
miniBar.Parent = gui

local miniBarCorner = Instance.new("UICorner")
miniBarCorner.CornerRadius = UDim.new(0, 7)
miniBarCorner.Parent = miniBar

local miniTitle = Instance.new("TextLabel")
miniTitle.Size = UDim2.new(1, -45, 1, 0)
miniTitle.Position = UDim2.new(0, 10, 0, 0)
miniTitle.BackgroundTransparency = 1
miniTitle.Text = "Painel CNP"
miniTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
miniTitle.TextSize = 13
miniTitle.Font = Enum.Font.GothamBold
miniTitle.TextXAlignment = Enum.TextXAlignment.Left
miniTitle.Parent = miniBar

local miniButton = Instance.new("TextButton")
miniButton.Size = UDim2.new(0, 28, 0, 28)
miniButton.Position = UDim2.new(1, -33, 0.5, -14)
miniButton.BackgroundColor3 = Color3.fromRGB(35, 175, 85)
miniButton.Text = "+"
miniButton.TextColor3 = Color3.fromRGB(255, 255, 255)
miniButton.TextSize = 18
miniButton.Font = Enum.Font.GothamBold
miniButton.Parent = miniBar

local miniBtnCorner = Instance.new("UICorner")
miniBtnCorner.CornerRadius = UDim.new(0, 5)
miniBtnCorner.Parent = miniButton

--// ARRASTAR FRAMES
local function makeDraggable(frame, dragObject)
    local dragging = false
    local dragStart
    local startPos

    dragObject.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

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

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then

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

--// INTERFACE DAS MOLAS (SUB-PAINEL)
local molaFrame = Instance.new("Frame")
molaFrame.Size = UDim2.new(0, 200, 0, 140)
molaFrame.Position = UDim2.new(0.5, 120, 0.5, -70)
molaFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
molaFrame.BorderSizePixel = 0
molaFrame.Visible = false
molaFrame.ClipsDescendants = true
molaFrame.Parent = gui

local molaCorner = Instance.new("UICorner")
molaCorner.CornerRadius = UDim.new(0, 8)
molaCorner.Parent = molaFrame

local molaHeader = Instance.new("Frame", molaFrame)
molaHeader.Size = UDim2.new(1, 0, 0, 30)
molaHeader.BackgroundTransparency = 1

local molaTitle = Instance.new("TextLabel", molaHeader)
molaTitle.Size = UDim2.new(1, -60, 1, 0)
molaTitle.Position = UDim2.new(0, 10, 0, 0)
molaTitle.BackgroundTransparency = 1
molaTitle.Text = "Painel Molas"
molaTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
molaTitle.TextSize = 12
molaTitle.Font = Enum.Font.GothamBold
molaTitle.TextXAlignment = Enum.TextXAlignment.Left

-- BOTÃO MINIMIZAR DAS MOLAS
local molaMinBtn = Instance.new("TextButton", molaHeader)
molaMinBtn.Size = UDim2.new(0, 22, 0, 22)
molaMinBtn.Position = UDim2.new(1, -52, 0, 4)
molaMinBtn.Text = "−"
molaMinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
molaMinBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
molaMinBtn.Font = Enum.Font.GothamBold
molaMinBtn.TextSize = 14
Instance.new("UICorner", molaMinBtn).CornerRadius = UDim.new(0, 5)

-- BOTÃO FECHAR DAS MOLAS
local molaCloseBtn = Instance.new("TextButton", molaHeader)
molaCloseBtn.Size = UDim2.new(0, 22, 0, 22)
molaCloseBtn.Position = UDim2.new(1, -26, 0, 4)
molaCloseBtn.Text = "×"
molaCloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
molaCloseBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
molaCloseBtn.Font = Enum.Font.GothamBold
molaCloseBtn.TextSize = 14
Instance.new("UICorner", molaCloseBtn).CornerRadius = UDim.new(0, 5)

local molaContainer = Instance.new("Frame", molaFrame)
molaContainer.Size = UDim2.new(1, 0, 1, -35)
molaContainer.Position = UDim2.new(0, 0, 0, 35)
molaContainer.BackgroundTransparency = 1

local molaLayout = Instance.new("UIListLayout", molaContainer)
molaLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
molaLayout.Padding = UDim.new(0, 8)

makeDraggable(molaFrame, molaHeader)

-- EVENTO DE MINIMIZAR O PAINEL DE MOLAS
local molaMinimizado = false
molaMinBtn.MouseButton1Click:Connect(function()
    molaMinimizado = not molaMinimizado
    if molaMinimizado then
        molaContainer.Visible = false
        molaFrame.Size = UDim2.new(0, 200, 0, 30)
        molaMinBtn.Text = "+"
    else
        molaContainer.Visible = true
        molaFrame.Size = UDim2.new(0, 200, 0, 140)
        molaMinBtn.Text = "−"
    end
end)

molaCloseBtn.MouseButton1Click:Connect(function()
    molaFrame.Visible = false
end)

-- LÓGICA DE CRIAÇÃO DAS MOLAS (SEM EFEITOS DE FOGO/PARTÍCULAS)
local function criarMola(nome, cor, aoEquipar, aoDesequipar)
    local tool = Instance.new("Tool")
    tool.Name = nome
    tool.TextureId = ""
    tool.Parent = player:WaitForChild("Backpack")

    local handle = Instance.new("Part")
    handle.Name = "Handle"
    handle.Size = Vector3.new(0.1, 0.1, 0.1)
    handle.Transparency = 1
    handle.Parent = tool

    local model = Instance.new("Model", handle)
    for i = 1, 4 do 
        local ring = Instance.new("Part", model)
        ring.Shape = Enum.PartType.Cylinder
        ring.Size = Vector3.new(0.12, 1.2, 1.2)
        ring.Color = cor
        ring.Material = Enum.Material.Neon
        ring.CFrame = handle.CFrame * CFrame.new(0, 0, (i-2.5) * 0.22) * CFrame.Angles(0, math.rad(90), 0)

        local weld = Instance.new("WeldConstraint", ring)
        weld.Part0 = handle
        weld.Part1 = ring

        local highlight = Instance.new("Highlight")
        highlight.Adornee = ring
        highlight.FillTransparency = 1
        highlight.OutlineColor = Color3.new(0, 0, 0)
        highlight.OutlineTransparency = 0
        highlight.Parent = ring
    end

    tool.Equipped:Connect(function()
        aoEquipar()
    end)

    tool.Unequipped:Connect(function()
        aoDesequipar()
    end)

    return tool
end

local function btnToggleMola(txt, cor, acaoAtivar, acaoDesativar)
    local b = Instance.new("TextButton", molaContainer)
    b.Size = UDim2.new(0, 180, 0, 42)
    b.Text = txt .. " [OFF]"
    b.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

    local ativo = false
    local toolCriada = nil

    b.MouseButton1Click:Connect(function()
        ativo = not ativo
        if ativo then
            b.BackgroundColor3 = cor
            b.Text = txt .. " [ON]"
            toolCriada = acaoAtivar()
        else
            b.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
            b.Text = txt .. " [OFF]"
            if toolCriada then
                toolCriada:Destroy()
                toolCriada = nil
            end
            acaoDesativar()
        end
    end)
end

-- CRIAÇÃO DOS BOTÕES DENTRO DO PAINEL DAS MOLAS
btnToggleMola("Speed Coil", Color3.fromRGB(200, 0, 0), function()
    return criarMola("Speed Coil", Color3.fromRGB(255, 0, 0), function()
        if player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.WalkSpeed = 50
        end
    end, function()
        if player.Character and player.Character:FindFirstChild("Humanoid") then
            player.Character.Humanoid.WalkSpeed = 16
        end
    end)
end, function()
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        player.Character.Humanoid.WalkSpeed = 16
    end
end)

btnToggleMola("Gravity Coil", Color3.fromRGB(0, 100, 255), function()
    return criarMola("Gravity Coil", Color3.fromRGB(0, 150, 255), function()
        workspace.Gravity = 35
    end, function()
        workspace.Gravity = 196.2
    end)
end, function()
    workspace.Gravity = 196.2
end)

--// EVENTOS DOS BOTÕES PRINCIPAIS

optionSpeed.MouseButton1Click:Connect(function()
    enabledSpeed = not enabledSpeed

    if enabledSpeed then
        optionSpeed.BackgroundColor3 = Color3.fromRGB(35, 175, 85)
        optionSpeed.Text = "Old Speed: Ativado"
        warn("Old Speed: skrip luar dibuang")
    else
        optionSpeed.BackgroundColor3 = Color3.fromRGB(205, 45, 45)
        optionSpeed.Text = "Old Speed: Desativado"
    end
end)

optionOldQuality.MouseButton1Click:Connect(function()
    enabledOldQuality = not enabledOldQuality

    if enabledOldQuality then
        optionOldQuality.BackgroundColor3 = Color3.fromRGB(35, 175, 85)
        optionOldQuality.Text = "Old Qualidade: Ativado"
        aplicarOldQuality()
    else
        optionOldQuality.BackgroundColor3 = Color3.fromRGB(205, 45, 45)
        optionOldQuality.Text = "Old Qualidade: Desativado"
        removerOldQuality()
    end
end)

optionOldAnim.MouseButton1Click:Connect(function()
    enabledOldAnim = not enabledOldAnim

    if enabledOldAnim then
        optionOldAnim.BackgroundColor3 = Color3.fromRGB(35, 175, 85)
        optionOldAnim.Text = "Old Animation: Ativado"

        if player.Character then
            updateAnimChar(player.Character)
        end
    else
        optionOldAnim.BackgroundColor3 = Color3.fromRGB(205, 45, 45)
        optionOldAnim.Text = "Old Animation: Desativado"
    end
end)

optionOldGun.MouseButton1Click:Connect(function()
    enabledOldGun = not enabledOldGun

    if enabledOldGun then
        optionOldGun.BackgroundColor3 = Color3.fromRGB(35, 175, 85)
        optionOldGun.Text = "Old Gun: Ativado"

        if not actionSound then
            actionSound = Instance.new("Sound")
            actionSound.SoundId = SOUND_ID
            actionSound.Volume = 1
            actionSound.Parent = SoundService
        end

        if player.Character then
            setupGunSystem(player.Character)
        end
        gunCharConnection = player.CharacterAdded:Connect(setupGunSystem)
    else
        optionOldGun.BackgroundColor3 = Color3.fromRGB(205, 45, 45)
        optionOldGun.Text = "Old Gun: Desativado"

        if gunCharConnection then
            gunCharConnection:Disconnect()
            gunCharConnection = nil
        end

        for _, conn in ipairs(gunConnections) do
            conn:Disconnect()
        end
        table.clear(gunConnections)

        if actionSound then
            actionSound:Destroy()
            actionSound = nil
        end
    end
end)

optionCameraShift.MouseButton1Click:Connect(function()
    enabledCameraShift = not enabledCameraShift

    if enabledCameraShift then
        optionCameraShift.BackgroundColor3 = Color3.fromRGB(35, 175, 85)
        optionCameraShift.Text = "Old Shift: Ativado"
        setupCameraShift()
    else
        optionCameraShift.BackgroundColor3 = Color3.fromRGB(205, 45, 45)
        optionCameraShift.Text = "Old Shift: Desativado"
        resetCameraShift()
    end
end)

optionMolas.MouseButton1Click:Connect(function()
    molaFrame.Visible = not molaFrame.Visible
end)

--// MINIMIZAR PRINCIPAL
minimize.MouseButton1Click:Connect(function()
    main.Visible = false

    miniBar.Position = UDim2.new(
        main.Position.X.Scale,
        main.Position.X.Offset,
        main.Position.Y.Scale,
        main.Position.Y.Offset
    )

    miniBar.Visible = true
end)

--// MAXIMIZAR PRINCIPAL
miniButton.MouseButton1Click:Connect(function()
    miniBar.Visible = false

    main.Position = UDim2.new(
        miniBar.Position.X.Scale,
        miniBar.Position.X.Offset,
        miniBar.Position.Y.Scale,
        miniBar.Position.Y.Offset
    )

    main.Visible = true
end)

--// FECHAR PAINEL PRINCIPAL (DESTRUIR GUI)
closeBtn.MouseButton1Click:Connect(function()
    resetCameraShift()
    gui:Destroy()
end)

makeDraggable(main, title)
makeDraggable(miniBar, miniTitle)

--// INICIALIZAÇÃO
if player.Character then
    setupListeners(player.Character)
end

player.CharacterAdded:Connect(setupListeners)

--// LOOP OLD ANIMATION
RunService.PreSimulation:Connect(function()
    if not enabledOldAnim then return end

    if not (
        animChar
        and animHum
        and RS
        and LS
        and animChar:IsDescendantOf(workspace)
    ) then
        return
    end

    if animHum.Health <= 0 then return end

    local state = animHum:GetState()

    local isJumping =
        state == Enum.HumanoidStateType.Jumping
        or state == Enum.HumanoidStateType.Freefall

    local open = isJumping and armOpenJump or armOpenIdle

    RS.Transform = RS.Transform * CFrame.Angles(0, 0, open)
    LS.Transform = LS.Transform * CFrame.Angles(0, 0, -open)

    if RW and holdingTool() then
        RW.Transform = RW.Transform * CFrame.Angles(wristTwist, 0, 0)
    end
end)
end

local function part(tool, name, size, color, offset)
    local p = Instance.new("Part")
    p.Name, p.Size, p.Color, p.Material = name, size, color, Enum.Material.Metal
    p.CanCollide, p.Massless = false, true
    local handle = tool:FindFirstChild("Handle")
    if handle then
        p.CFrame = handle.CFrame * offset
        local w = Instance.new("WeldConstraint")
        w.Part0, w.Part1, w.Parent = handle, p, p
    end
    p.Parent = tool
    return p
end

local function shoot(tool)
    local from = tool.Handle.Position
    local to = LP:GetMouse().Hit.Position
    local beam = Instance.new("Part")
    beam.Anchored, beam.CanCollide, beam.CanQuery = true, false, false
    beam.Material, beam.Color = Enum.Material.Neon, Color3.fromRGB(255, 220, 120)
    beam.Size = Vector3.new(0.12, 0.12, (to - from).Magnitude)
    beam.CFrame = CFrame.lookAt((from + to) / 2, to)
    beam.Parent = workspace
    TweenService:Create(beam, TweenInfo.new(0.2), { Transparency = 1 }):Play()
    Debris:AddItem(beam, 0.25)
end

local function swing(tool)
    local grip = CFrame.new(0, -0.4, 0)
    tool.Grip = grip * CFrame.Angles(math.rad(-90), 0, 0)
    task.delay(0.2, function() tool.Grip = grip end)
end

local function give(name)
    local backpack = LP:FindFirstChildOfClass("Backpack")
    if not backpack or backpack:FindFirstChild(name) or (LP.Character and LP.Character:FindFirstChild(name)) then return end
    local tool = Instance.new("Tool")
    tool.Name, tool.CanBeDropped = name, false
    local black, silver = Color3.fromRGB(25, 25, 28), Color3.fromRGB(210, 215, 225)
    if name == "Visual Pistol" then
        part(tool, "Handle", Vector3.new(0.35, 0.9, 0.45), black, CFrame.new())
        part(tool, "Barrel", Vector3.new(0.35, 0.4, 1.5), black, CFrame.new(0, 0.5, -0.55))
        tool.Activated:Connect(function() shoot(tool) end)
    else
        part(tool, "Handle", Vector3.new(0.25, 0.9, 0.3), black, CFrame.new())
        part(tool, "Blade", Vector3.new(0.1, 1.6, 0.35), silver, CFrame.new(0, 1.2, 0))
        tool.Grip = CFrame.new(0, -0.4, 0)
        tool.Activated:Connect(function() swing(tool) end)
    end
    tool.Parent = backpack
end

local function circle(text, pos, size)
    local TS = game:GetService("TweenService")
    local b = Instance.new("TextButton")
    b.AnchorPoint, b.Position, b.Size = Vector2.new(0.5, 0.5), pos, UDim2.fromOffset(size, size)
    b.Text, b.AutoButtonColor = "", false
    b.BackgroundColor3, b.BackgroundTransparency = Color3.fromRGB(205, 225, 255), 0.72
    b.Parent = gui
    local function round(o) Instance.new("UICorner", o).CornerRadius = UDim.new(1, 0) end
    round(b)

    local body = Instance.new("UIGradient", b)
    body.Rotation = 90
    body.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(110, 135, 180))

    local rim = Instance.new("UIStroke", b)
    rim.Color, rim.Thickness, rim.ApplyStrokeMode = Color3.new(1, 1, 1), 1.5, Enum.ApplyStrokeMode.Border
    local shine = Instance.new("UIGradient", rim)
    shine.Rotation = 45
    shine.Color = ColorSequence.new(Color3.fromRGB(160, 215, 255), Color3.fromRGB(255, 175, 225))
    shine.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.85), NumberSequenceKeypoint.new(1, 0.15),
    })

    local gloss = Instance.new("Frame", b)
    gloss.AnchorPoint, gloss.Position = Vector2.new(0.5, 0), UDim2.fromScale(0.5, 0.06)
    gloss.Size, gloss.BorderSizePixel = UDim2.fromScale(0.72, 0.4), 0
    gloss.BackgroundColor3 = Color3.new(1, 1, 1)
    round(gloss)
    local fade = Instance.new("UIGradient", gloss)
    fade.Rotation, fade.Transparency = 90, NumberSequence.new(0.45, 1)

    local label = Instance.new("TextLabel", b)
    label.Size, label.BackgroundTransparency = UDim2.fromScale(1, 1), 1
    label.Text, label.Font, label.TextSize = text, Enum.Font.GothamBold, 9
    label.TextColor3, label.TextStrokeTransparency = Color3.new(1, 1, 1), 0.55

    local scale = Instance.new("UIScale", b)
    scale.Name = "Press"
    local function to(v)
        TS:Create(scale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = v }):Play()
    end
    b.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            to(0.86)
            TS:Create(shine, TweenInfo.new(0.5), { Rotation = shine.Rotation + 180 }):Play()
        end
    end)
    b.InputEnded:Connect(function() to(1) end)
    return b
end

local Lighting = game:GetService("Lighting")
local fontIndex, fonts = 0, setmetatable({}, { __mode = "k" })
local FONTS = { "ArialBold", "Arcade", "FredokaOne", "Cartoon", "Antique" }
local function nextFont()
    fontIndex = (fontIndex + 1) % (#FONTS + 1)
    for _, o in ipairs(LP.PlayerGui:GetDescendants()) do
        if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
            fonts[o] = fonts[o] or o.FontFace
            if fontIndex == 0 then o.FontFace = fonts[o] else o.Font = Enum.Font[FONTS[fontIndex]] end
        end
    end
end

-- tekan TIMER berulang: stopwatch > 30s > 1m > 5m > 10m > off
local timerLabel, timerId, mode = nil, 0, 0
local TIMES = { 0, 30, 60, 300, 600 }
local function timer()
    timerId = timerId + 1
    local mine = timerId
    mode = (mode + 1) % (#TIMES + 1)
    if timerLabel then timerLabel:Destroy() timerLabel = nil end
    if mode == 0 then return end
    local label = Instance.new("TextLabel")
    label.AnchorPoint, label.Position = Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 10)
    label.Size, label.Font, label.TextSize = UDim2.fromOffset(100, 30), Enum.Font.GothamBold, 16
    label.BackgroundColor3, label.TextColor3 = Color3.new(0, 0, 0), Color3.new(1, 1, 1)
    label.Parent, timerLabel = gui, label
    local start, length = os.clock(), TIMES[mode]
    task.spawn(function()
        while mine == timerId and label.Parent do
            local t = math.floor(os.clock() - start)
            if length > 0 then t = math.max(length - t, 0) end
            label.Text = string.format("%02d:%02d", math.floor(t / 60), t % 60)
            if length > 0 and t == 0 then label.Text = "TIME UP!" break end
            task.wait(0.2)
        end
    end)
end

local bright
local function fullbright()
    if bright then
        Lighting.Ambient, Lighting.Brightness = bright[1], bright[2]
        bright = nil
    else
        bright = { Lighting.Ambient, Lighting.Brightness }
        Lighting.Ambient, Lighting.Brightness = Color3.new(1, 1, 1), 2
    end
end

local function extraFeatures()
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local LocalPlayer = Players.LocalPlayer
local parent = (gethui and gethui()) or game:GetService("CoreGui")
local PINK, PINK_SOFT, PINK_TEXT, CUTE_FONT = Color3.fromRGB(110,110,110), Color3.fromRGB(25,25,25), Color3.new(1,1,1), Enum.Font.FredokaOne
local coverImage, mainFrame
local function makeDraggable(handle, target)
    local start, origin
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
            start, origin = i.Position, target.Position
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then start = nil end end)
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if start and (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement) then
            local d = i.Position - start
            target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X, origin.Y.Scale, origin.Y.Offset + d.Y)
        end
    end)
end

local jailModel
local jailReady = false

local function unjail()
    if jailModel then
        jailModel:Destroy()
        jailModel = nil
    end
end

local function jailMe()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    unjail()

    local model = Instance.new("Model")
    model.Name = "MyJail"

    local center = hrp.Position - Vector3.new(0, 3, 0) -- floor level at your feet
    local W, H, T = 4, 6.5, 1 -- inner width, inner height, wall thickness (player sized)

    local function part(size, pos, color, material, transparency)
        local p = Instance.new("Part")
        p.Anchored = true
        p.CanCollide = true
        p.Size = size
        p.Position = pos
        p.Color = color
        p.Material = material
        p.Transparency = transparency
        p.TopSurface = Enum.SurfaceType.Smooth
        p.BottomSurface = Enum.SurfaceType.Smooth
        p.Parent = model
    end

    local blue = Color3.fromRGB(170, 210, 255) -- pastel blue
    local black = Color3.fromRGB(0, 0, 0)
    local wallY = center.Y + H / 2

    -- black bottom and top
    part(Vector3.new(W + 2 * T, T, W + 2 * T), center - Vector3.new(0, T / 2, 0), black, Enum.Material.SmoothPlastic, 0)
    part(Vector3.new(W + 2 * T, T, W + 2 * T), center + Vector3.new(0, H + T / 2, 0), black, Enum.Material.SmoothPlastic, 0)

    -- thick pastel blue glass walls
    part(Vector3.new(W + 2 * T, H, T), Vector3.new(center.X, wallY, center.Z + W / 2 + T / 2), blue, Enum.Material.Glass, 0.45)
    part(Vector3.new(W + 2 * T, H, T), Vector3.new(center.X, wallY, center.Z - W / 2 - T / 2), blue, Enum.Material.Glass, 0.45)
    part(Vector3.new(T, H, W), Vector3.new(center.X + W / 2 + T / 2, wallY, center.Z), blue, Enum.Material.Glass, 0.45)
    part(Vector3.new(T, H, W), Vector3.new(center.X - W / 2 - T / 2, wallY, center.Z), blue, Enum.Material.Glass, 0.45)

    model.Parent = workspace
    jailModel = model
    hrp.CFrame = CFrame.new(center + Vector3.new(0, 3, 0))
end

local otherJails = {}
local function unjailOther(plr)
    local j = otherJails[plr]
    if not j then return end
    j.conn:Disconnect() j.model:Destroy() otherJails[plr] = nil
    local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
    if root then root.Anchored = false end
end

local function findPlayer(q)
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower():sub(1, #q) == q or p.DisplayName:lower():sub(1, #q) == q then return p end
    end
end

-- visual only: a see-through cage on YOUR screen that follows that player
local function jailOther(plr)
    unjailOther(plr)
    local model = Instance.new("Model")
    local function add(size, offset, color, trans)
        local p = Instance.new("Part")
        p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
        p.Size, p.Color, p.Transparency = size, color, trans
        p.Material = Enum.Material.Glass
        p:SetAttribute("Offset", offset)
        p.Parent = model
    end
    local glass, black = Color3.fromRGB(110, 110, 110), Color3.new(0, 0, 0)
    add(Vector3.new(6, 1, 6), Vector3.new(0, -3.5, 0), black, 0)
    add(Vector3.new(6, 1, 6), Vector3.new(0, 4, 0), black, 0)
    add(Vector3.new(6, 6.5, 0.4), Vector3.new(0, 0.25, 2.8), glass, 0.55)
    add(Vector3.new(6, 6.5, 0.4), Vector3.new(0, 0.25, -2.8), glass, 0.55)
    add(Vector3.new(0.4, 6.5, 6), Vector3.new(2.8, 0.25, 0), glass, 0.55)
    add(Vector3.new(0.4, 6.5, 6), Vector3.new(-2.8, 0.25, 0), glass, 0.55)
    model.Parent = workspace
    local conn = RunService.RenderStepped:Connect(function()
        local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        if root then root.Anchored = true end -- freeze on your screen only
        for _, p in ipairs(model:GetChildren()) do
            p.CFrame = root and CFrame.new(root.Position + p:GetAttribute("Offset")) or CFrame.new(0, -500, 0)
        end
    end)
    otherJails[plr] = { model = model, conn = conn }
end
Players.PlayerRemoving:Connect(unjailOther)

local function handleJailChat(text)
    local cmd, arg = text:lower():match("^/(%a+)%s*@?(%S*)")
    if cmd ~= "jail" and cmd ~= "unjail" then return end
    if arg == "" or arg == "me" then
        if cmd == "jail" then jailMe() else unjail() end
        return
    end
    local plr = findPlayer(arg)
    if not plr then warn("Player not found: " .. arg) return end
    if plr == LocalPlayer then
        if cmd == "jail" then jailMe() else unjail() end
    elseif cmd == "jail" then jailOther(plr) else unjailOther(plr) end
end

local function setupJail()
    if jailReady then return "JAIL READY: /jail name" end
    jailReady = true
    LocalPlayer.CharacterAdded:Connect(unjail)
    if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
        -- commands are not sent to other players
        for _, name in ipairs({ "jail", "unjail" }) do
            local old = TextChatService:FindFirstChild(name .. "Cmd")
            if old then old:Destroy() end
            local c = Instance.new("TextChatCommand")
            c.Name, c.PrimaryAlias, c.Parent = name .. "Cmd", "/" .. name, TextChatService
            c.Triggered:Connect(function(_, text) handleJailChat(text) end)
        end
    else
        LocalPlayer.Chatted:Connect(handleJailChat) -- old chat: others can see the message
    end
    return "JAIL READY: /jail name"
end

local EXTRA = {}
EXTRA.waterBow = [==[
local toolId=236438668
local Players=game:GetService("Players")
local Debris=game:GetService("Debris")
local UserInputService=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local player=Players.LocalPlayer
local character=player.Character or player.CharacterAdded:Wait()
local humanoid=character:WaitForChild("Humanoid")
local mouse=player:GetMouse()
local SHOT_SOUND_ID="rbxassetid://99204505"
local HIT_SOUND_ID="rbxassetid://58274204"
local function createWaterExplosion(point)
local scale=8+(4*math.random(1,3))
local terrain=workspace.Terrain
terrain:FillBall(point,scale,Enum.Material.Water)
task.delay(7,function() terrain:FillBall(point,scale,Enum.Material.Air) end)
end
local function createArrow()
local arrow=Instance.new("Part")
arrow.Name="SeaArrow"
arrow.Size=Vector3.new(0.2,0.2,2.5)
arrow.Transparency=0.25
arrow.Reflectance=0.5
arrow.CanCollide=false
arrow.Anchored=false
arrow.Material=Enum.Material.SmoothPlastic
arrow.BrickColor=BrickColor.new("Cyan")
local mesh=Instance.new("SpecialMesh")
mesh.MeshId="rbxassetid://235107348"
mesh.TextureId="rbxassetid://235107780"
mesh.Scale=Vector3.new(1,1,1)
mesh.Parent=arrow
local hitSound=Instance.new("Sound")
hitSound.Name="Hit"
hitSound.SoundId=HIT_SOUND_ID
hitSound.Volume=1
hitSound.Parent=arrow
return arrow
end
local success,objects=pcall(function() return game:GetObjects("rbxassetid://"..toolId) end)
if not(success and objects and objects[1] and objects[1]:IsA("Tool")) then warn("Failed to load Crossbow of the Sea.") return end
local tool=objects[1]
tool.Name="Crossbow of the Sea"
tool.Parent=player.Backpack
humanoid:EquipTool(tool)
for _,child in ipairs(tool:GetDescendants()) do if child:IsA("Script") or child:IsA("LocalScript") then child:Destroy() end end
local handle=tool:FindFirstChild("Handle") or tool:FindFirstChildWhichIsA("BasePart")
if handle then
local shotSound=Instance.new("Sound")
shotSound.Name="Shot"
shotSound.SoundId=SHOT_SOUND_ID
shotSound.Volume=0.5
shotSound.Parent=handle
end
local AttackAble=true
local AttackReloadTime=1.2
local ProjectileSpeed=120
tool.Activated:Connect(function()
if not AttackAble then return end
AttackAble=false
if handle and handle:FindFirstChild("Shot") then handle.Shot.Pitch=math.random(90,110)/100 handle.Shot:Play() end
local targetPoint=mouse.Hit.Position
local launchPoint=handle and handle.Position or character.PrimaryPart.Position
local arrow=createArrow()
arrow.CFrame=CFrame.new(launchPoint,targetPoint)
arrow.Velocity=arrow.CFrame.LookVector*ProjectileSpeed
arrow.Parent=workspace
local connection
connection=arrow.Touched:Connect(function(part)
if part:IsDescendantOf(character) then return end
createWaterExplosion(arrow.Position)
if arrow:FindFirstChild("Hit") then arrow.Hit:Play() end
arrow.Anchored=true
arrow.CanCollide=false
arrow.Transparency=1
if connection then connection:Disconnect() end
end)
Debris:AddItem(arrow,8)
task.delay(AttackReloadTime,function() AttackAble=true end)
end)
local JUMP_POWER=115
local BOOST_FRAMES=12
local function isInWater()
local state=humanoid:GetState()
return state==Enum.HumanoidStateType.Swimming or state==Enum.HumanoidStateType.GettingUp
end
UserInputService.JumpRequest:Connect(function()
if not isInWater() then return end
local root=character:FindFirstChild("HumanoidRootPart")
if not root then return end
humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
root.AssemblyLinearVelocity=Vector3.new(root.AssemblyLinearVelocity.X,JUMP_POWER,root.AssemblyLinearVelocity.Z)
task.spawn(function()
for i=1,BOOST_FRAMES do
if not root or not root.Parent then break end
if root.AssemblyLinearVelocity.Y<JUMP_POWER*0.7 then root.AssemblyLinearVelocity=Vector3.new(root.AssemblyLinearVelocity.X,math.max(root.AssemblyLinearVelocity.Y,JUMP_POWER*0.85),root.AssemblyLinearVelocity.Z) end
RunService.Heartbeat:Wait()
end
end)
end)
print("Crossbow of the Sea ready!")
]==]
EXTRA.magicCarpet = [==[
loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-Open-Source-227632"))()
]==]
EXTRA.darkPegasus = [==[
loadstring(game:HttpGet("https://pastefy.app/MVITXPKt/raw"))()
]==]

local function runExtra(key)
    local fn, err = loadstring(EXTRA[key])
    if not fn then error(err or "loadstring returned nil") end
    fn()
end


local SPEED_FAST = 120
local glitchOn = false
local glitchBoosted = false
local glitchNormal = 16
local glitchConns = {}

local function clearGlitchConns()
    for _, c in ipairs(glitchConns) do c:Disconnect() end
    glitchConns = {}
end

local function hookGlitch(char)
    local hum = char:WaitForChild("Humanoid", 5)
    if not hum then return end
    glitchNormal = hum.WalkSpeed
    glitchBoosted = false -- not fast until you jump
    table.insert(glitchConns, hum.StateChanged:Connect(function(_, new)
        if new == Enum.HumanoidStateType.Jumping then
            glitchBoosted = true
        end
    end))
    -- keep the speed locked even if the game tries to reset it
    table.insert(glitchConns, RunService.Heartbeat:Connect(function()
        hum.WalkSpeed = glitchBoosted and SPEED_FAST or glitchNormal
    end))
end

local function toggleSpeedGlitch()
    glitchOn = not glitchOn
    clearGlitchConns()
    local char = LocalPlayer.Character
    if glitchOn then
        if char then task.spawn(hookGlitch, char) end
        table.insert(glitchConns, LocalPlayer.CharacterAdded:Connect(function(c)
            task.spawn(hookGlitch, c)
        end))
        return "SPEED GLITCH: ON (jump first)"
    end
    glitchBoosted = false
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = glitchNormal end
    return "SPEED GLITCH: OFF"
end

----------------------------------------------------------------
-- BROOM FLY: only works in MM2 / MMV / MMS and only while the
-- "Broom" emote is playing. While it plays you float up and can steer.
-- If your game's name is different, add a word to BROOM_GAMES.
----------------------------------------------------------------
local MarketplaceService = game:GetService("MarketplaceService")
local BROOM_GAMES = { "murder mystery", "mm2", "mmv", "mms" }
local BROOM_SPEED, BROOM_VSPEED = 30, 40
local broomOn = false
local broomConn

local function broomGameAllowed()
    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(game.PlaceId)
    end)
    local name = (ok and info and info.Name or ""):lower()
    for _, key in ipairs(BROOM_GAMES) do
        if name:find(key, 1, true) then return true end
    end
    return false
end

local function broomEmotePlaying(hum)
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if not animator then return false end
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        local label = (track.Name .. " " .. (track.Animation and track.Animation.Name or "")):lower()
        if label:find("broom", 1, true) then return true end
    end
    return false
end

local function toggleBroom()
    if broomOn then
        broomOn = false
        if broomConn then broomConn:Disconnect() broomConn = nil end
        return "BROOM FLY: OFF"
    end
    if not broomGameAllowed() then
        return "BROOM: WRONG GAME"
    end
    broomOn = true
    broomConn = RunService.Heartbeat:Connect(function()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local cam = workspace.CurrentCamera
        if not (hum and root and cam) then return end
        if broomEmotePlaying(hum) then
            local dir = hum.MoveDirection -- flat (X/Z) direction from the joystick
            local vy = cam.CFrame.LookVector.Y * BROOM_VSPEED -- tilt camera up/down to rise/fall
            root.AssemblyLinearVelocity = Vector3.new(dir.X * BROOM_SPEED, vy, dir.Z * BROOM_SPEED)
        end
    end)
    return "BROOM FLY: ON (play Broom emote, look up/down to change height)"
end

----------------------------------------------------------------

local FX = {}

do
    local LightingSvc = game:GetService("Lighting")
    local cleanups = {}

    local function getHum()
        local c = LocalPlayer.Character
        return c and c:FindFirstChildOfClass("Humanoid")
    end
    local function getRoot()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    -- turns a function that returns an "off" function into an ON/OFF button
    local function makeToggle(name, onFn)
        return function()
            if cleanups[name] then
                pcall(cleanups[name])
                cleanups[name] = nil
                return name .. ": OFF"
            end
            local ok, offFn = pcall(onFn)
            if not ok then
                warn(name .. " error: " .. tostring(offFn))
                return name .. ": ERROR"
            end
            if type(offFn) == "function" then
                cleanups[name] = offFn
                return name .. ": ON"
            end
            return offFn or name
        end
    end

    function FX.runCleanups()
        for _, fn in pairs(cleanups) do pcall(fn) end
        cleanups = {}
    end

    ------------------------------------------------------------
    -- TIMER
    ------------------------------------------------------------
    local timerGui, timerLabel, timerConn

    function FX.stopTimer()
        if timerConn then timerConn:Disconnect() timerConn = nil end
        if timerGui then timerGui:Destroy() timerGui = nil timerLabel = nil end
    end

    local function fmtTime(t)
        t = math.max(t, 0)
        return ("%02d:%02d"):format(math.floor(t / 60), math.floor(t % 60))
    end

    local function ensureTimerGui()
        if timerGui then return end
        timerGui = Instance.new("ScreenGui")
        timerGui.Name = "StarTimer"
        timerGui.ResetOnSpawn = false
        timerGui.Parent = parent
        local frame = Instance.new("Frame")
        frame.Size = UDim2.fromOffset(160, 48)
        frame.AnchorPoint = Vector2.new(0.5, 0.5)
        frame.Position = UDim2.fromScale(0.5, 0.14)
        frame.BackgroundColor3 = PINK_SOFT
        frame.BorderSizePixel = 0
        frame.Parent = timerGui
        Instance.new("UICorner", frame).CornerRadius = UDim.new(1, 0)
        local st = Instance.new("UIStroke")
        st.Color = PINK
        st.Thickness = 3
        st.Parent = frame
        timerLabel = Instance.new("TextLabel")
        timerLabel.Size = UDim2.fromScale(1, 1)
        timerLabel.BackgroundTransparency = 1
        timerLabel.Font = CUTE_FONT
        timerLabel.TextSize = 22
        timerLabel.TextColor3 = PINK_TEXT
        timerLabel.Text = "★ 00:00 ★"
        timerLabel.Active = true
        timerLabel.Parent = frame
        makeDraggable(timerLabel, frame)
    end

    local function startCountdown(sec)
        FX.stopTimer()
        ensureTimerGui()
        local finish = tick() + sec
        timerConn = RunService.Heartbeat:Connect(function()
            local left = finish - tick()
            if left <= 0 then
                timerLabel.Text = "★ TIME UP! ★"
                if timerConn then timerConn:Disconnect() timerConn = nil end
                pcall(function()
                    game:GetService("StarterGui"):SetCore("SendNotification",
                        { Title = "★ Timer", Text = "Time is up!", Duration = 5 })
                end)
                task.delay(6, function()
                    if timerLabel and timerLabel.Text == "★ TIME UP! ★" then FX.stopTimer() end
                end)
            else
                timerLabel.Text = "★ " .. fmtTime(math.ceil(left)) .. " ★"
            end
        end)
    end

    function FX.timer30() startCountdown(30) return "TIMER 30s: GO" end
    function FX.timer60() startCountdown(60) return "TIMER 1 MIN: GO" end
    function FX.timer300() startCountdown(300) return "TIMER 5 MIN: GO" end
    function FX.timer600() startCountdown(600) return "TIMER 10 MIN: GO" end
    function FX.stopwatch()
        FX.stopTimer()
        ensureTimerGui()
        local began = tick()
        timerConn = RunService.Heartbeat:Connect(function()
            timerLabel.Text = "★ " .. fmtTime(tick() - began) .. " ★"
        end)
        return "STOPWATCH: GO"
    end
    function FX.timerStop() FX.stopTimer() return "TIMER: STOPPED" end

    ------------------------------------------------------------
    -- VISUAL
    ------------------------------------------------------------
    FX.fullbright = makeToggle("FULLBRIGHT", function()
        local L = LightingSvc
        local orig = { Brightness = L.Brightness, ClockTime = L.ClockTime, FogEnd = L.FogEnd,
            GlobalShadows = L.GlobalShadows, Ambient = L.Ambient, OutdoorAmbient = L.OutdoorAmbient }
        local conn = RunService.RenderStepped:Connect(function()
            L.Brightness = 2
            L.ClockTime = 14
            L.FogEnd = 1e6
            L.GlobalShadows = false
            L.Ambient = Color3.fromRGB(178, 178, 178)
            L.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
        end)
        return function()
            conn:Disconnect()
            for k, v in pairs(orig) do L[k] = v end
        end
    end)

    FX.noFog = makeToggle("NO FOG", function()
        local L = LightingSvc
        local origEnd, atm = L.FogEnd, {}
        for _, a in ipairs(L:GetChildren()) do
            if a:IsA("Atmosphere") then
                atm[a] = { a.Density, a.Haze }
                a.Density, a.Haze = 0, 0
            end
        end
        local conn = RunService.RenderStepped:Connect(function() L.FogEnd = 1e6 end)
        return function()
            conn:Disconnect()
            L.FogEnd = origEnd
            for a, v in pairs(atm) do
                if a.Parent then a.Density, a.Haze = v[1], v[2] end
            end
        end
    end)

    function FX.day() LightingSvc.ClockTime = 14 return "DAY SET" end
    function FX.night() LightingSvc.ClockTime = 0 return "NIGHT SET" end

    local fovSteps, fovIdx = { 70, 90, 110, 120 }, 0
    function FX.fov()
        fovIdx = fovIdx % #fovSteps + 1
        local cam = workspace.CurrentCamera
        if cam then cam.FieldOfView = fovSteps[fovIdx] end
        return "FOV: " .. fovSteps[fovIdx]
    end

    FX.fpsBoost = makeToggle("FPS BOOST", function()
        local disabled = {}
        for _, d in ipairs(workspace:GetDescendants()) do
            if (d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Smoke")
                or d:IsA("Fire") or d:IsA("Sparkles")) and d.Enabled then
                d.Enabled = false
                table.insert(disabled, d)
            end
        end
        local origShadows = LightingSvc.GlobalShadows
        LightingSvc.GlobalShadows = false
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        return function()
            for _, d in ipairs(disabled) do
                if d.Parent then d.Enabled = true end
            end
            LightingSvc.GlobalShadows = origShadows
            pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic end)
        end
    end)

    ------------------------------------------------------------
    -- MOVEMENT
    ------------------------------------------------------------
    FX.infJump = makeToggle("INFINITE JUMP", function()
        local conn = UserInputService.JumpRequest:Connect(function()
            local h = getHum()
            if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
        return function() conn:Disconnect() end
    end)

    FX.highJump = makeToggle("HIGH JUMP", function()
        local h = getHum()
        if not h then return "NO CHARACTER" end
        local usePower = h.UseJumpPower
        local orig = usePower and h.JumpPower or h.JumpHeight
        if usePower then h.JumpPower = 120 else h.JumpHeight = 40 end
        return function()
            local hh = getHum()
            if hh then
                if usePower then hh.JumpPower = orig else hh.JumpHeight = orig end
            end
        end
    end)

    FX.lowGravity = makeToggle("LOW GRAVITY", function()
        local orig = workspace.Gravity
        workspace.Gravity = 60
        return function() workspace.Gravity = orig end
    end)

    FX.spin = makeToggle("SPIN", function()
        local conn = RunService.Heartbeat:Connect(function()
            local r = getRoot()
            if r then r.CFrame = r.CFrame * CFrame.Angles(0, math.rad(25), 0) end
        end)
        return function() conn:Disconnect() end
    end)

    FX.noclip = makeToggle("NOCLIP", function()
        local conn = RunService.Stepped:Connect(function()
            local c = LocalPlayer.Character
            if c then
                for _, part in ipairs(c:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end)
        return function() conn:Disconnect() end
    end)

    ------------------------------------------------------------
    -- UTILITY
    ------------------------------------------------------------
    FX.antiAfk = makeToggle("ANTI AFK", function()
        local vu = game:GetService("VirtualUser")
        local conn = LocalPlayer.Idled:Connect(function()
            vu:CaptureController()
            vu:ClickButton2(Vector2.new())
        end)
        return function() conn:Disconnect() end
    end)

    function FX.rejoin()
        pcall(function()
            local ts = game:GetService("TeleportService")
            if #Players:GetPlayers() <= 1 then
                ts:Teleport(game.PlaceId, LocalPlayer)
            else
                ts:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
            end
        end)
        return "REJOINING..."
    end

    function FX.copyPlaceId()
        if setclipboard then
            setclipboard(tostring(game.PlaceId))
            return "COPIED PLACE ID"
        end
        return "NO CLIPBOARD"
    end

    function FX.copyJobId()
        if setclipboard then
            setclipboard(tostring(game.JobId))
            return "COPIED JOB ID"
        end
        return "NO CLIPBOARD"
    end

    ------------------------------------------------------------
    -- FUN (only you can see these)
    ------------------------------------------------------------
    FX.rainbow = makeToggle("RAINBOW BODY", function()
        local originals = {}
        local conn = RunService.Heartbeat:Connect(function()
            local c = LocalPlayer.Character
            if not c then return end
            local color = Color3.fromHSV((tick() % 4) / 4, 0.5, 1)
            for _, part in ipairs(c:GetDescendants()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                    if originals[part] == nil then originals[part] = part.Color end
                    part.Color = color
                end
            end
        end)
        return function()
            conn:Disconnect()
            for part, col in pairs(originals) do
                if part.Parent then part.Color = col end
            end
        end
    end)

    FX.sparkles = makeToggle("SPARKLES", function()
        local r = getRoot()
        if not r then return "NO CHARACTER" end
        local sp = Instance.new("Sparkles")
        sp.Name = "StarSparkles"
        sp.SparkleColor = Color3.fromRGB(110, 110, 110)
        sp.Parent = r
        return function() sp:Destroy() end
    end)

    function FX.sit()
        local h = getHum()
        if h then h.Sit = not h.Sit end
        return "SIT / STAND"
    end

    FX.farZoom = makeToggle("FAR ZOOM", function()
        local orig = LocalPlayer.CameraMaxZoomDistance
        LocalPlayer.CameraMaxZoomDistance = 1000
        return function() LocalPlayer.CameraMaxZoomDistance = orig end
    end)

    ------------------------------------------------------------
    -- SETTINGS (panel look)
    ------------------------------------------------------------
    local opacitySteps, opacityIdx = { 0.3, 0.6, 0.9, 0.1 }, 1
    function FX.opacity()
        opacityIdx = opacityIdx % #opacitySteps + 1
        if coverImage then coverImage.ImageTransparency = opacitySteps[opacityIdx] end
        return "OPACITY " .. opacityIdx .. "/4"
    end

    local starsHidden = false
    function FX.hideStars()
        starsHidden = not starsHidden
        if mainFrame then
            for _, c in ipairs(mainFrame:GetChildren()) do
                if c.Name:find("^Decor") then c.Visible = not starsHidden end
            end
        end
        return starsHidden and "STARS: HIDDEN" or "STARS: SHOWN"
    end

    local sizeSteps, sizeIdx = { 0.8, 0.9, 1, 1.15 }, 3
    function FX.panelSize()
        sizeIdx = sizeIdx % #sizeSteps + 1
        if mainFrame then
            local sc = mainFrame:FindFirstChildOfClass("UIScale")
            if not sc then sc = Instance.new("UIScale") sc.Parent = mainFrame end
            sc.Scale = sizeSteps[sizeIdx]
        end
        return "SIZE: " .. sizeSteps[sizeIdx] .. "x"
    end

    function FX.resetPos()
        if mainFrame then mainFrame.Position = UDim2.fromScale(0.5, 0.5) end
        return "POSITION RESET"
    end
end


local BOMB = { auto = false, height = 50, reload = 0.2 } -- 50 = normal jump
do
    local ICONS = { Biru = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAACTUlEQVR4nO3dPWpUURzG4RvRHdhYW1uL4A5MEdyArWRBwdYNSIq4A0Gsra1t3EOsBoIQyD3n3pk3vs9TJ3M//r85k/m6WRYAAAAAAAAAAAAA4HE72+qG3l7d3m51WzP+XL3ZfRvPL7/vvo2H+HZ5Nj2/p7M3kDL4RodzPxPCky12gNOamcNwAIafZXQeQwEYfqaRuUw9BPD4rQ7AvT/b2vlYAcoJoJwAygmgnADKCaCcAMoJoJwAyk2/HbyHY7ynP2Nm/1I+S3AQtwKkD39W2vFFBZB2cvaSdJwxASSdlGNIOd6YADgNAZSLfBZw18XPj6fehWnXrz6dehfuZQUoJ4ByAigngHICKCeAcgIoJ4ByAigngHLxLwUnv4z6P7AClBNAOQGUE0C5+D8C/3Vz/eVBP3d+8T7y99NYAcoJoJwAygmgnADKCaCcAMoJoNzqq0zvdaHIlO/KHdNeXxVfc/VwK0A5AZQTQDkBlIsJIO3aOXtLOd6YAJYl56TsLek4owJYlqyTs4e044v8QMjMSWr6t3FbiFsBOC4BlBNAOQGUE0A5AZQTQDkBlBNAudUB/P7xdY/9YCNr52MFKDcUgFUg08hchlcAEWQZncfUQ4AIMszMYfrt4MPGX7x+N3tTrLTFHXCzzwOkrAbPjrCNlGPdgmcB5QRQTgDlBFBOAOUEUE4A5QRQTgDlVgfw6/P56quKcDxr52MFKDcUgFUg08hchlcAEWQZncfUQ4AIMszMYfrt4MPGX3642eXycdzPHRAAAAAAAAAAAIA7/gJKKYYDVSDnjwAAAABJRU5ErkJggg==", Gold = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAACTklEQVR4nO3du21UURSG0WtEAQ5cBATkVECCA4saCKiCgCoIqAE5MAkVkBNAEQ7owEQjWUiWfM6+Z2abf63YnvvY35zxvK63DQAAAAAAAAAAAAB42s72uqG7Hy/u9rqtipfvz5dv49eXP8u38Rhnr3+X5/e8egNdBp/ocO4rITzbYwc4rcocpgMw/F5m5zEVgOH3NDOX0kMAT99wAO79vY3OxwoQTgDhBBBOAOEEEE4A4QQQTgDhBBCu/HbwCsd4T7+isn9dPktw0G4F6D78qm7H1yqAbidnlU7H2SaATiflGLocb5sAOA0BhGv5LOC+q58fTr0LZdevPp96Fx5kBQgngHACCCeAcAIIJ4BwAggngHACCCeAcO1fCu78Mur/wAoQTgDhBBBOAOHa/xH4r5vrr4/6ucurdy1/vxsrQDgBhBNAOAGEE0A4AYQTQDgBhBu+yvSqC0V2+a7cMa36qvjI1cOtAOEEEE4A4QQQrk0A3a6ds1qX420TwLb1OSmrdTrOVgFsW6+Ts0K342v5gZDKSUr6t3F7aLcCcFwCCCeAcAIIJ4BwAggngHACCCeAcMMBfPt+u2I/2MnofKwA4aYCsAr0NDOX6RVABL3MzqP0ECCCHipzKL8dfNj42zcX1Zti0B53wN0+D9BnNThfvoU+x1rnWUA4AYQTQDgBhBNAOAGEE0A4AYQTQLjhAC4/3g5fVYTjGZ2PFSDcVABWgZ5m5jK9Aoigl9l5lB4CRNBDZQ7lt4MPG7/5dLHk8nE8zB0QAAAAAAAAAACAe/4Cr02F+v6HzVEAAAAASUVORK5CYII=", Mic = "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" }
    local COLORS = { Biru = Color3.fromRGB(60, 150, 255), Gold = Color3.fromRGB(255, 200, 40) }
    local function decode(data)
        local c = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
        local map, out, buf, bits = {}, {}, 0, 0
        for i = 1, #c do map[c:sub(i, i)] = i - 1 end
        for ch in data:gmatch("[A-Za-z0-9+/]") do
            buf, bits = buf * 64 + map[ch], bits + 6
            if bits >= 8 then
                bits = bits - 8
                out[#out + 1] = string.char(math.floor(buf / 2 ^ bits))
                buf = buf % 2 ^ bits
            end
        end
        return table.concat(out)
    end
    local assets = {}
    for name, data in pairs(ICONS) do
        local ok, res = pcall(function()
            writefile("pink_" .. name .. ".png", decode(data))
            return (getcustomasset or getsynasset)("pink_" .. name .. ".png")
        end)
        assets[name] = ok and res or ""
    end

    local DELAY = 5 -- saat bomb tinggal kat tempat diletak

    local function screen(part, text)
        local gui = Instance.new("SurfaceGui")
        gui.Face, gui.CanvasSize = Enum.NormalId.Top, Vector2.new(120, 80)
        local label = Instance.new("TextLabel")
        label.Size, label.BackgroundColor3 = UDim2.fromScale(1, 1), Color3.fromRGB(30, 34, 46)
        label.TextColor3, label.Font, label.TextScaled = Color3.fromRGB(120, 255, 160), Enum.Font.Code, true
        label.Text, label.Parent = text, gui
        gui.Parent = part
        return label
    end

    local function place(kind, position)
        local box = Instance.new("Part")
        box.Size, box.Color, box.Material = Vector3.new(2.2, 0.8, 1.6), COLORS[kind], Enum.Material.SmoothPlastic
        box.Anchored, box.CanCollide, box.CanQuery = true, false, false
        box.Position = position
        box.Parent = workspace
        local label = screen(box, tostring(DELAY))
        task.spawn(function()
            for t = DELAY, 1, -1 do
                label.Text = tostring(t)
                task.wait(1)
            end
            box:Destroy()
        end)
    end

    local used, last = false, 0
    local function parts()
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if root and hum and hum.Health > 0 then return root, hum end
    end

    -- one bomb jump each time you are in the air (double jump)
    local function boost(kind)
        local root, hum = parts()
        if not root or used or os.clock() - last < BOMB.reload then return end
        used, last = true, os.clock()
        place(kind, root.Position - Vector3.new(0, 2.6, 0))
        local v = root.AssemblyLinearVelocity
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
        root.AssemblyLinearVelocity = Vector3.new(v.X, BOMB.height, v.Z)
    end

    -- screen tap while holding a bomb: jump first if on the ground, then bomb jump
    local function tapJump(kind)
        local root, hum = parts()
        if not root then return end
        if hum.FloorMaterial ~= Enum.Material.Air then
            used = false
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
            task.delay(0.25, function() boost(kind) end)
        else
            boost(kind)
        end
    end

    local hooked = setmetatable({}, { __mode = "k" })
    local function hook(tool)
        if not tool:IsA("Tool") or hooked[tool] then return end
        local n = tool.Name:lower()
        if not n:find("bomb") or n:find("c4") then return end
        hooked[tool] = true
        local kind = n:find("gold") and "Gold" or "Biru"
        tool.Activated:Connect(function() tapJump(kind) end)
    end

    local function makeBomb(kind, backpack)
        local name = "Bomb " .. kind
        if backpack:FindFirstChild(name) or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild(name)) then return end
        local tool = Instance.new("Tool")
        tool.Name, tool.TextureId, tool.CanBeDropped = name, assets[kind], false
        local h = Instance.new("Part")
        h.Name, h.Size = "Handle", Vector3.new(1.6, 0.6, 1.2)
        h.Color, h.Material = COLORS[kind], Enum.Material.SmoothPlastic
        h.CanCollide, h.Massless, h.Parent = false, true, tool
        screen(h, "PRANK")
        hook(tool)
        tool.Parent = backpack
    end

    local picked = {}
    function BOMB.give(kind)
        local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
        if not backpack then return end
        picked[kind] = true
        makeBomb(kind, backpack)
        return kind:upper() .. " BOMB DIAMBIL"
    end

    local billboard
    local function onChar(char)
        used = false
        local hum = char:WaitForChild("Humanoid", 10)
        local head = char:WaitForChild("Head", 10)
        local backpack = LocalPlayer:WaitForChild("Backpack", 10)
        if not (hum and head and backpack) then return end
        hum.StateChanged:Connect(function(_, new)
            if new == Enum.HumanoidStateType.Landed or new == Enum.HumanoidStateType.Running then used = false end
        end)
        backpack.ChildAdded:Connect(hook)
        char.ChildAdded:Connect(hook)
        for _, t in ipairs(backpack:GetChildren()) do hook(t) end
        for _, t in ipairs(char:GetChildren()) do hook(t) end
        for kind in pairs(picked) do makeBomb(kind, backpack) end
    end
    LocalPlayer.CharacterAdded:Connect(onChar)
    if LocalPlayer.Character then task.spawn(onChar, LocalPlayer.Character) end

    -- AUTO: tap jump again while in the air
    UserInputService.JumpRequest:Connect(function()
        local _, hum = parts()
        local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
        if BOMB.auto and hum and tool and tool.Name:lower():find("bomb") and not tool.Name:lower():find("c4")
            and hum:GetState() == Enum.HumanoidStateType.Freefall then
            boost(tool.Name:lower():find("gold") and "Gold" or "Biru")
        end
    end)

    function BOMB.toggle()
        BOMB.auto = not BOMB.auto
        return BOMB.auto and "AUTO BOMB: ON" or "AUTO BOMB: OFF"
    end
end


-- BUBBLE ATAS KEPALA (message 1)
local function loadBubble()
-- VOICE 2023 (Execução direta sem addButton, com respawn, Raycast e suavização)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer

local charConns = {}
local charAddedConn = nil
local activeAnchor = nil
local activeBillboard = nil
local isEnabled = true
local spawnToken = 0
local RENDER_BIND_NAME = "CustomVoice2023Step"

local VOICE_RAW_ASSET_ID = "137268795318668"
local VOICE_IMAGE_URI = "rbxthumb://type=Asset&id=" .. VOICE_RAW_ASSET_ID .. "&w=420&h=420"

-- CONFIGURAÇÕES
local BASE_HEIGHT_FROM_HRP = 3.00           -- altura base acima do HRP
local HEAD_MIN_CLEARANCE = 1.45             -- distância mínima garantida acima do centro da Head
local JUMP_EXTRA_LIFT = 0.0                -- subida curta só na impulsão do pulo (0 para tirar)
local MAX_HEIGHT_ABOVE_HRP = BASE_HEIGHT_FROM_HRP + 0.35
local BUBBLE_SIZE = UDim2.new(0, 240, 0, 96) -- tamanho fixo em pixels na tela
local CAMERA_FRONT_BIAS = 0.25
local MAX_VIEW_DISTANCE = 65

local function cleanupCharacterVoice()
	pcall(function()
		RunService:UnbindFromRenderStep(RENDER_BIND_NAME)
	end)

	for _, c in ipairs(charConns) do
		pcall(function() c:Disconnect() end)
	end
	charConns = {}

	if activeBillboard then
		pcall(function() activeBillboard:Destroy() end)
		activeBillboard = nil
	end

	if activeAnchor then
		pcall(function() activeAnchor:Destroy() end)
		activeAnchor = nil
	end

	for _, obj in ipairs(Workspace:GetChildren()) do
		if obj.Name == "CustomVoiceBubbleAnchor" then
			pcall(function() obj:Destroy() end)
		end
	end
end

local function cleanupAllVoice()
	spawnToken = spawnToken + 1
	if charAddedConn then
		pcall(function() charAddedConn:Disconnect() end)
		charAddedConn = nil
	end
	cleanupCharacterVoice()
end

local function isTargetVisible(camera, targetPos, character)
	if not camera or not character then
		return false
	end

	local camPos = camera.CFrame.Position
	local toTarget = targetPos - camPos
	local dist = toTarget.Magnitude

	if dist <= 0.1 or dist > MAX_VIEW_DISTANCE then
		return false
	end

	local viewportPoint, onScreen = camera:WorldToViewportPoint(targetPos)
	local vpSize = camera.ViewportSize
	if not onScreen then
		return false
	end
	if viewportPoint.X < 0 or viewportPoint.X > vpSize.X or viewportPoint.Y < 0 or viewportPoint.Y > vpSize.Y then
		return false
	end

	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { character }
	rayParams.IgnoreWater = true

	local result = Workspace:Raycast(camPos, toTarget, rayParams)
	if result and result.Instance then
		if result.Instance.Transparency < 0.9 and result.Instance.CanCollide then
			return false
		end
	end

	return true
end

local function voice2023Create(char)
	if not isEnabled or not char then
		return
	end

	spawnToken = spawnToken + 1
	local myToken = spawnToken

	cleanupCharacterVoice()

	local hrp = char:WaitForChild("HumanoidRootPart", 10)
	local hum = char:WaitForChild("Humanoid", 10)
	local head = char:FindFirstChild("Head")
	if not hrp or not hum or not isEnabled or myToken ~= spawnToken then
		return
	end

	RunService.Heartbeat:Wait()
	if not isEnabled or myToken ~= spawnToken or not char.Parent or not hrp.Parent or not hum.Parent then
		return
	end

	head = head or char:FindFirstChild("Head")
	local startY = hrp.Position.Y + BASE_HEIGHT_FROM_HRP
	if head then
		startY = math.max(startY, head.Position.Y + HEAD_MIN_CLEARANCE)
	end
	local startPos = Vector3.new(hrp.Position.X, startY, hrp.Position.Z)

	local anchor = Instance.new("Part")
	anchor.Name = "CustomVoiceBubbleAnchor"
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.Transparency = 1
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanTouch = false
	anchor.CanQuery = false
	anchor.Position = startPos
	anchor.Parent = Workspace
	activeAnchor = anchor

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "CustomVoiceBubble"
	billboard.Size = BUBBLE_SIZE
	billboard.MaxDistance = MAX_VIEW_DISTANCE
	billboard.StudsOffset = Vector3.new(0, 0, 0)
	billboard.AlwaysOnTop = false
	billboard.Active = true
	billboard.Enabled = true
	billboard.Adornee = anchor
	billboard.Parent = anchor
	activeBillboard = billboard

	local button = Instance.new("ImageButton")
	button.Name = "VoiceBubbleButton"
	button.Size = UDim2.new(1, 0, 1, 0)
	button.Position = UDim2.new(0, 0, 0, 0)
	button.BackgroundTransparency = 1
	button.BorderSizePixel = 0
	button.Image = VOICE_IMAGE_URI
	button.ImageColor3 = Color3.fromRGB(255, 255, 255)
	button.ScaleType = Enum.ScaleType.Fit
	button.AutoButtonColor = true
	button.Active = true
	button.Selectable = true
	button.Parent = billboard

	local isMuted = true
	local function toggleVisualState()
		isMuted = not isMuted
		button.ImageColor3 = isMuted
			and Color3.fromRGB(255, 255, 255)
			or Color3.fromRGB(120, 235, 165)
	end

	table.insert(charConns, button.MouseButton1Click:Connect(toggleVisualState))
	table.insert(charConns, button.TouchTap:Connect(toggleVisualState))

	table.insert(charConns, hum.Died:Connect(function()
		if myToken == spawnToken then
			cleanupCharacterVoice()
		end
	end))

	local smoothY = startPos.Y

	RunService:BindToRenderStep(RENDER_BIND_NAME, Enum.RenderPriority.Camera.Value + 1, function(dt)
		if not isEnabled or myToken ~= spawnToken or not char.Parent or not hrp.Parent or not hum.Parent or not anchor.Parent or not billboard.Parent then
			cleanupCharacterVoice()
			return
		end

		local clampedDt = math.min(dt, 0.05)
		local state = hum:GetState()
		local velY = hrp.AssemblyLinearVelocity.Y

		local lift = (state == Enum.HumanoidStateType.Jumping and velY > 2) and JUMP_EXTRA_LIFT or 0
		local targetY = hrp.Position.Y + BASE_HEIGHT_FROM_HRP + lift

		local isInAir = (state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Jumping)
		local followSpeed = isInAir and 12 or 16
		local alpha = 1 - math.exp(-followSpeed * clampedDt)
		smoothY = smoothY + (targetY - smoothY) * alpha

		local currentHead = head and head.Parent and head or char:FindFirstChild("Head")
		if currentHead then
			local minHeadY = currentHead.Position.Y + HEAD_MIN_CLEARANCE
			if smoothY < minHeadY then
				smoothY = minHeadY
			end
		end

		local maxHrpY = hrp.Position.Y + MAX_HEIGHT_ABOVE_HRP
		if smoothY > maxHrpY then
			smoothY = maxHrpY
		end

		local currentPos = Vector3.new(hrp.Position.X, smoothY, hrp.Position.Z)

		local camera = Workspace.CurrentCamera
		local visible = isTargetVisible(camera, currentPos, char)
		billboard.Enabled = visible

		if visible and camera then
			local towardCam = camera.CFrame.Position - currentPos
			if towardCam.Magnitude > 0.01 then
				anchor.Position = currentPos + towardCam.Unit * CAMERA_FRONT_BIAS
			else
				anchor.Position = currentPos
			end
		else
			anchor.Position = currentPos
		end
	end)
end

local function startVoice2023()
	if not Player then
		return
	end

	isEnabled = true
	cleanupAllVoice()

	if Player.Character then
		task.spawn(voice2023Create, Player.Character)
	end

	charAddedConn = Player.CharacterAdded:Connect(function(newChar)
		if isEnabled then
			task.spawn(voice2023Create, newChar)
		end
	end)
end

startVoice2023()
end

-- AUTO WALLHOP + FLICK
do
    local LP = game:GetService("Players").LocalPlayer
    local RunService = game:GetService("RunService")
    local parent = (gethui and gethui()) or game:GetService("CoreGui")
    if parent:FindFirstChild("WallHop") then parent.WallHop:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.Parent = "WallHop", false, parent
    local btn = Instance.new("TextButton")
    btn.Size, btn.Position = UDim2.fromOffset(84, 36), UDim2.new(1, -100, 0.4, 0)
    btn.BackgroundColor3, btn.TextColor3 = Color3.fromRGB(25, 25, 25), Color3.new(1, 1, 1)
    btn.Font, btn.TextSize, btn.Text, btn.Parent = Enum.Font.GothamBold, 11, "Wallhop: OFF", gui
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local on, last = false, 0
    btn.Activated:Connect(function()
        on = not on
        btn.Text = on and "Wallhop: ON" or "Wallhop: OFF"
        btn.BackgroundColor3 = on and Color3.fromRGB(110, 110, 110) or Color3.fromRGB(25, 25, 25)
    end)

    RunService.Heartbeat:Connect(function()
        if not on or not gui.Parent or os.clock() - last < 0.25 then return end
        local char = LP.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not (hum and root) or hum:GetState() ~= Enum.HumanoidStateType.Freefall then return end
        if root.AssemblyLinearVelocity.Y > 0 then return end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { char }
        local hit = workspace:Raycast(root.Position, root.CFrame.LookVector * 2.2, params)
        if not (hit and hit.Instance.CanCollide and math.abs(hit.Normal.Y) < 0.2) then return end
        if hit.Instance.Parent:FindFirstChildOfClass("Humanoid") then return end
        last = os.clock()
        local v = root.AssemblyLinearVelocity
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
        root.AssemblyLinearVelocity = Vector3.new(v.X, 50, v.Z)
        -- flick: pusing sekejap lepas tu balik
        root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(45), 0)
        task.delay(0.1, function()
            if root.Parent then root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(-45), 0) end
        end)
    end)
end

-- OLD FONT
do
    local LP = game:GetService("Players").LocalPlayer
    local StarterGui = game:GetService("StarterGui")
    local parent = (gethui and gethui()) or game:GetService("CoreGui")
    if parent:FindFirstChild("OldInv") then parent.OldInv:Destroy() end
    local gui = Instance.new("ScreenGui")
    gui.Name, gui.ResetOnSpawn, gui.Parent = "OldInv", false, parent

    local function box(holder, class, size, pos, text)
        local o = Instance.new(class)
        o.Size, o.Position, o.BorderSizePixel = size, pos, 0
        o.BackgroundColor3, o.BackgroundTransparency = Color3.fromRGB(60, 60, 60), 0.45
        if class ~= "Frame" and class ~= "ScrollingFrame" then
            o.Text, o.TextColor3, o.Font, o.TextSize, o.TextWrapped = text or "", Color3.new(1, 1, 1), Enum.Font.SourceSans, 14, true
        end
        o.Parent = holder
        return o
    end

    -- tekan untuk tukar font (game + panel)
    local LIST = { "ArialBold", "Arial", "Arcade", "FredokaOne", "Cartoon", "SourceSansBold", "Antique", "Asal" }
    local index = 0
    local fonts = setmetatable({}, { __mode = "k" })
    local fontBtn = box(gui, "TextButton", UDim2.fromOffset(90, 32), UDim2.new(0, 10, 0.35, 40), "Font")
    fontBtn.Activated:Connect(function()
        index = index % #LIST + 1
        local name = LIST[index]
        fontBtn.Text = name
        for _, holder in ipairs({ LP.PlayerGui, mainFrame }) do
            for _, o in ipairs(holder:GetDescendants()) do
                if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
                    fonts[o] = fonts[o] or o.FontFace
                    if name == "Asal" then
                        o.FontFace = fonts[o]
                    else
                        o.Font = Enum.Font[name]
                    end
                end
            end
        end
    end)

    pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, true) end) -- inventory asal
end


local done = {}
local function loadOnce(url)
    if done[url] then return "Sudah dimuat" end
    local fn, err = loadstring(game:HttpGet(url))
    if not fn then error(err) end
    fn()
    done[url] = true
end

local outlines, outlineFolder = false, nil
local function toggleOutline()
    outlines = not outlines

    if not outlines then
        if outlineFolder then
            outlineFolder:Destroy()
            outlineFolder = nil
        end
        return "White outline: OFF"
    end

    outlineFolder = Instance.new("Folder")
    outlineFolder.Name = "WhiteOutline"
    outlineFolder.Parent = parent

    local folder = outlineFolder
    local marks = {}

    local function addPlayer(p)
        if p == LocalPlayer then return end

        local function applyCharacter(character)
            if not outlines or not folder.Parent then return end

            local h = marks[p]
            if not h or not h.Parent then
                h = Instance.new("Highlight")
                h.Name = "WhiteBodyHighlight"
                h.FillTransparency = 1
                h.OutlineTransparency = 0
                h.OutlineColor = Color3.fromRGB(255, 255, 255)
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.Parent = folder
                marks[p] = h
            end

            h.Adornee = character
        end

        if p.Character then
            applyCharacter(p.Character)
        end

        p.CharacterAdded:Connect(function(character)
            task.wait(0.2)
            applyCharacter(character)
        end)
    end

    for _, p in ipairs(Players:GetPlayers()) do
        addPlayer(p)
    end

    local addedConn = Players.PlayerAdded:Connect(addPlayer)
    task.spawn(function()
        while outlines and folder.Parent do
            for p, h in pairs(marks) do
                if not p.Parent then
                    h:Destroy()
                    marks[p] = nil
                elseif p.Character and h.Adornee ~= p.Character then
                    h.Adornee = p.Character
                end
            end
            task.wait(0.5)
        end
        addedConn:Disconnect()
    end)

    return "White outline: ON"
end


local voiceOn = false
return {
    { { "SLEIGH\nGEAR", function() loadOnce("https://pastefy.app/0qmEteio/raw") end }, { "GRAVITY\nCOIL", function() loadOnce("https://pastefy.app/c22B9kIF/raw") end }, { "BODY\nSWAP", function() loadOnce("https://pastefy.app/7K8gDytW/raw") end }, { "SPEED\nCOIL", function() loadOnce("https://pastefy.app/LpciD4bc/raw") end }, { "SNOWY\nCOIL", function() loadOnce("https://pastefy.app/DeJfg6QY/raw") end }, { "DUAL\nGRAVITY\nCOIL", function() loadOnce("https://pastefy.app/xqencuKQ/raw") end }, { "NON-MAGIC\nCARPET", function() loadOnce("https://pastefy.app/oWQpyHwR/raw") end }, { "RAINBOW\nMAGIC\nCARPET", function() loadOnce("https://pastefy.app/tkFzaPpB/raw") end }, { "PORTAL\nGUN", function() loadOnce("https://pastefy.app/dYrT1Grx/raw") end }, { "BLOW\nDRYER", function() loadOnce("https://pastefy.app/HJScZ5b0/raw") end }, { "GOLD\nMAGIC\nCARPET", function() loadOnce("https://pastefy.app/8MjngUcx/raw") end }, { "MAGIC\nCARPET", function() runExtra("magicCarpet") end }, { "DARK\nPEGASUS", function() runExtra("darkPegasus") end } },
    { { "WATER\nBOW", function() runExtra("waterBow") end }, 
      { "BLUE\nBOMB", function() return BOMB.give("Biru") end },
      { "AUTO\nBOMB", BOMB.toggle }, { "BROOM", toggleBroom }, { "SPEED\nGLITCH", toggleSpeedGlitch }, { "JAIL", setupJail },
      { "OLD\nVOICE", function() if not voiceOn then voiceOn = true task.spawn(loadBubble) end end } },
    { { "30 SEC", FX.timer30 }, { "1 MIN", FX.timer60 }, { "5 MIN", FX.timer300 }, { "10 MIN", FX.timer600 },
      { "STOP\nWATCH", FX.stopwatch }, { "TIMER\nSTOP", FX.timerStop }, { "FULL\nBRIGHT", FX.fullbright },
      { "NO FOG", FX.noFog }, { "DAY", FX.day }, { "NIGHT", FX.night }, { "FOV+", FX.fov }, { "FPS\nBOOST", FX.fpsBoost } },
    { { "INF\nJUMP", FX.infJump }, { "HIGH\nJUMP", FX.highJump }, { "LOW\nGRAV", FX.lowGravity }, { "SPIN", FX.spin },
      { "NOCLIP", FX.noclip }, { "ANTI\nAFK", FX.antiAfk }, { "REJOIN", FX.rejoin }, { "PLACE\nID", FX.copyPlaceId },
      { "JOB ID", FX.copyJobId }, { "RAINBOW", FX.rainbow }, { "SPARKLE", FX.sparkles }, { "SIT", FX.sit }, { "WHITE\nOUTLINE", toggleOutline }, { "FAR\nZOOM", FX.farZoom } },
}
end


-- ROLE ESP (menu toggle)
local roleEspOn = false
local roleEspFolder = Instance.new("Folder")
roleEspFolder.Name = "RoleEspHighlights"
roleEspFolder.Parent = parent

local roleEspHighlights = {}
local ROLE_ESP_COLORS = {
    murderer = Color3.fromRGB(255, 0, 0),
    sheriff = Color3.fromRGB(0, 120, 255),
    innocent = Color3.fromRGB(0, 255, 0),
}

local function getEspRole(plr)
    local role = "innocent"
    local containers = {
        plr.Character,
        plr:FindFirstChildOfClass("Backpack")
    }

    for _, container in ipairs(containers) do
        if container then
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") then
                    local name = tool.Name:lower()
                    if name == "knife" then
                        return "murderer"
                    elseif name == "gun" or name == "revolver" then
                        role = "sheriff"
                    end
                end
            end
        end
    end

    return role
end

local function clearRoleEsp()
    for plr, highlight in pairs(roleEspHighlights) do
        if highlight then
            highlight:Destroy()
        end
        roleEspHighlights[plr] = nil
    end
end

local function updateRoleEsp()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local character = plr.Character
            if character and character:FindFirstChild("HumanoidRootPart") then
                local highlight = roleEspHighlights[plr]
                if not highlight or not highlight.Parent then
                    highlight = Instance.new("Highlight")
                    highlight.Name = "RoleESP"
                    highlight.FillTransparency = 0
                    highlight.OutlineTransparency = 0
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    highlight.Parent = roleEspFolder
                    roleEspHighlights[plr] = highlight
                end

                highlight.Adornee = character
                local color = ROLE_ESP_COLORS[getEspRole(plr)]
                highlight.FillColor = color
                highlight.OutlineColor = color
            elseif roleEspHighlights[plr] then
                roleEspHighlights[plr]:Destroy()
                roleEspHighlights[plr] = nil
            end
        end
    end
end

Players.PlayerRemoving:Connect(function(plr)
    local highlight = roleEspHighlights[plr]
    if highlight then
        highlight:Destroy()
        roleEspHighlights[plr] = nil
    end
end)

local function toggleRoleEsp()
    roleEspOn = not roleEspOn

    if roleEspOn then
        task.spawn(function()
            while roleEspOn do
                pcall(updateRoleEsp)
                task.wait(0.3)
            end
            clearRoleEsp()
        end)
        return "ROLE ESP: ON"
    else
        clearRoleEsp()
        return "ROLE ESP: OFF"
    end
end


local wide = false
local items = {
    { "PISTOL", function() give("Visual Pistol") end },
    { "KNIFE", function() give("Visual Knife") end },
    { "BOMB", goldenBomb },
    { "SHADER", shader },
    { "MIC", micHead },
    { "CAMERA", smoothCamera },
    { "TIMER", timer },
    { "DAY/\nNIGHT", function() Lighting.ClockTime = Lighting.ClockTime == 14 and 0 or 14 end },
    { "BRIGHT", fullbright },
    { "FOV", function()
        wide = not wide
        workspace.CurrentCamera.FieldOfView = wide and 100 or 70
    end },
    { "FONT", nextFont },
    { "COILS", coilGears },
    { "SCOPE", recolorScope },
    { "CNP", cnpPanel },
    { "ROLE\nESP", toggleRoleEsp },
    { "CLOSE", function() end },
}
local pages = { items }
for _, p in ipairs(extraFeatures()) do pages[#pages + 1] = p end
local ring, page = {}, 1
local open = circle("MENU", UDim2.new(0, 36, 0.5, 0), 40)
local Tween = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
for _, o in ipairs(Lighting:GetChildren()) do
    if o.Name == "RadialBlur" then o:Destroy() end
end
local blur = Instance.new("BlurEffect")
blur.Name, blur.Size, blur.Parent = "RadialBlur", 0, Lighting

local shown, turn = false, 0
local CENTER = UDim2.fromScale(0.5, 0.5)
local function show(v)
    shown, turn = v, turn + 1
    local mine = turn
    Tween:Create(blur, TweenInfo.new(0.25), { Size = v and 10 or 0 }):Play()
    disc.Visible = v
    for i, b in ipairs(ring) do
        local home = b:GetAttribute("Home")
        local size = b:FindFirstChild("Grow")
        if v then
            b.Visible, b.Position, size.Value = false, CENTER, 0
            task.delay((i - 1) * 0.018, function()
                if mine ~= turn or not b.Parent then return end
                b.Visible = true
                local info = TweenInfo.new(0.38, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                Tween:Create(b, info, { Position = home }):Play()
                Tween:Create(size, info, { Value = 38 }):Play()
            end)
        else
            local info = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            Tween:Create(b, info, { Position = CENTER }):Play()
            Tween:Create(size, info, { Value = 0 }):Play()
            task.delay(0.19, function()
                if mine == turn and b.Parent then b.Visible = false end
            end)
        end
    end
end
local all = {}
for _, p in ipairs(pages) do
    for _, item in ipairs(p) do
        if item[1] ~= "CLOSE" then all[#all + 1] = item end
    end
end
-- HIDE ESP FOR ME: matikan highlight yang kena badan sendiri (ON dari mula)
local hideMine, hidden = true, {}
local function mineHit(h)
    local char = game:GetService("Players").LocalPlayer.Character
    local target = h.Adornee or h.Parent
    return char and target and (target == char or target:IsDescendantOf(char) or char:IsDescendantOf(target))
end
local found = setmetatable({}, { __mode = "k" })
local function watch(o)
    if o:IsA("Highlight") then found[o] = true end
end
for _, root in ipairs({ workspace, game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui"), (gethui and gethui()) or game:GetService("CoreGui") }) do
    for _, o in ipairs(root:GetDescendants()) do watch(o) end
    root.DescendantAdded:Connect(watch)
end
game:GetService("RunService").RenderStepped:Connect(function()
    if not hideMine then return end
    for h in pairs(found) do
        if h.Enabled and mineHit(h) then
            h.Enabled = false
            hidden[h] = true
        end
    end
end)
table.insert(all, 1, { "HIDE MY\nESP", function()
    hideMine = not hideMine
    if not hideMine then
        for h in pairs(hidden) do h.Enabled = true end
        hidden = {}
    end
    return "Hide ESP for me: " .. (hideMine and "ON" or "OFF")
end })

pages = {}
for i, item in ipairs(all) do
    local n = math.ceil(i / 5)
    pages[n] = pages[n] or {}
    table.insert(pages[n], item)
end

local disc = Instance.new("Frame", gui)
disc.AnchorPoint, disc.Position = Vector2.new(0.5, 0.5), CENTER
disc.Size, disc.ZIndex, disc.Visible = UDim2.fromOffset(196, 196), 0, false
disc.BackgroundColor3, disc.BackgroundTransparency = Color3.fromRGB(20, 26, 48), 0.55
Instance.new("UICorner", disc).CornerRadius = UDim.new(1, 0)
local edge = Instance.new("UIStroke", disc)
edge.Color, edge.Thickness = Color3.new(1, 1, 1), 1.5
local tint = Instance.new("UIGradient", edge)
tint.Rotation = 45
tint.Color = ColorSequence.new(Color3.fromRGB(140, 200, 255), Color3.fromRGB(255, 160, 220))

local function build()
    for _, b in ipairs(ring) do b:Destroy() end
    ring = {}
    local list = table.clone(pages[page])
    table.insert(list, { "NEXT\n" .. page .. "/" .. #pages, function()
        page = page % #pages + 1
        build()
        show(true)
    end, true })
    for i, item in ipairs(list) do
        local a = math.rad(-90 + (i - 1) * 360 / #list)
        local home = UDim2.new(0.5, math.cos(a) * 75, 0.5, math.sin(a) * 75)
        local b = circle(item[1], CENTER, 38)
        b:SetAttribute("Home", home)
        b.Visible = false
        local grow = Instance.new("NumberValue")
        grow.Name, grow.Parent = "Grow", b
        grow.Changed:Connect(function(n) b.Size = UDim2.fromOffset(n, n) end)
        b.Activated:Connect(function()
            if not item[3] then show(false) end
            local ok, res = pcall(item[2])
            if not ok then
                warn(item[1] .. ": " .. tostring(res))
            elseif type(res) == "string" then
                pcall(function()
                    game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Menu", Text = res, Duration = 3 })
                end)
            end
        end)
        ring[i] = b
    end
end
build()
open.Activated:Connect(function() show(not shown) end)
