repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer

-- ==========================================
-- 1. CẤU HÌNH & LƯU TRẠNG THÁI (V5 LITE)
-- ==========================================
local ConfigFile = "BF_EventHunter_V5.json"
local Config = {
    ComboLowEvent   = false,
    AutoTweenBerry  = false,
    AutoTweenFruit  = false,
    TweenSpeed      = 280,

    ESPEnabled      = false,
    ESPPlayer       = false,
    ESPIsland       = false,

    AutoAttack      = false,
    AttackMode      = "Fast",
    AttackSpeed     = 14,
    MeleeRange      = 95,
    GunRange        = 240,
    GunNoCD         = false,
    DragonstormFix  = true,
    AutoBuso        = false,
    AutoObservation = false,
    AutoRaceV4      = false,
    AutoCollectChest= false,
    AutoStoreFruit  = false,
    AntiAFK         = true,

    -- FPS Boost Noel
    RemoveFog       = false,
    RemoveParticles = false,
    FastTexture     = false,

    FlyBoat         = false,
    FlyBoatSpeed    = 140,

    NearFullMoon    = false,
    Server4Hours    = false,
    BigBosses       = false,
    MirageIsland    = false,
    RareHaki        = false,
    RareBerry       = false,
    HasFruit        = false,
    MinPlayers      = 1
}

if isfile and readfile and isfile(ConfigFile) then
    local ok, saved = pcall(function() return HttpService:JSONDecode(readfile(ConfigFile)) end)
    if ok and type(saved) == "table" then
        for k, v in pairs(saved) do
            if Config[k] ~= nil then Config[k] = v end
        end
    end
end

Config.TweenSpeed = math.clamp(tonumber(Config.TweenSpeed) or 280, 50, 1000)
Config.AttackSpeed = math.clamp(tonumber(Config.AttackSpeed) or 14, 1, 35)
Config.MeleeRange = math.clamp(tonumber(Config.MeleeRange) or 95, 30, 180)
Config.GunRange = math.clamp(tonumber(Config.GunRange) or 240, 60, 450)
Config.FlyBoatSpeed = math.clamp(tonumber(Config.FlyBoatSpeed) or 140, 20, 500)

local function SaveConfig()
    if writefile then
        pcall(function() writefile(ConfigFile, HttpService:JSONEncode(Config)) end)
    end
end

local function CopyToClipboard(text)
    if setclipboard then pcall(function() setclipboard(text) end); return true
    elseif toclipboard then pcall(function() toclipboard(text) end); return true end
    return false
end

-- ==========================================
-- 2. GUI V5 GỌN SẠCH (NO STROKE/CORNER, ĐỠ LAG)
-- ==========================================
if CoreGui:FindFirstChild("BFEventHopGUI") then
    CoreGui.BFEventHopGUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui", CoreGui)
ScreenGui.Name = "BFEventHopGUI"
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 308, 0, 510)
MainFrame.Position = UDim2.new(0.5, -154, 0.04, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(17, 21, 29)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, -36, 0, 32)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "BF Event Hunter V5 [LITE]"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12
Title.TextXAlignment = Enum.TextXAlignment.Left

local MinBtn = Instance.new("TextButton", MainFrame)
MinBtn.Size = UDim2.new(0, 24, 0, 24)
MinBtn.Position = UDim2.new(1, -28, 0, 4)
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 52, 65)
MinBtn.BorderSizePixel = 0
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14

local TabBar = Instance.new("Frame", MainFrame)
TabBar.Size = UDim2.new(1, -12, 0, 24)
TabBar.Position = UDim2.new(0, 6, 0, 34)
TabBar.BackgroundTransparency = 1

local function MakeTabBtn(text, xScale, xOff)
    local b = Instance.new("TextButton", TabBar)
    b.Size = UDim2.new(1/3, -3, 1, 0)
    b.Position = UDim2.new(xScale, xOff, 0, 0)
    b.BackgroundColor3 = Color3.fromRGB(32, 39, 54)
    b.BorderSizePixel = 0
    b.TextColor3 = Color3.fromRGB(220, 230, 245)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Text = text
    return b
end

local TabHopBtn = MakeTabBtn("Hop & Event", 0, 0)
local TabCombatBtn = MakeTabBtn("Combat V5", 1/3, 2)
local TabExtraBtn = MakeTabBtn("Hub / FPS", 2/3, 4)

local function MakeScrollPage()
    local sf = Instance.new("ScrollingFrame", MainFrame)
    sf.Size = UDim2.new(1, -6, 1, -88)
    sf.Position = UDim2.new(0, 3, 0, 64)
    sf.BackgroundTransparency = 1
    sf.BorderSizePixel = 0
    sf.ScrollBarThickness = 3
    sf.ScrollBarImageColor3 = Color3.fromRGB(80, 105, 145)
    sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
    sf.CanvasSize = UDim2.new(0, 0, 0, 0)
    sf.Visible = false

    local ll = Instance.new("UIListLayout", sf)
    ll.Padding = UDim.new(0, 5)
    ll.HorizontalAlignment = Enum.HorizontalAlignment.Center
    ll.SortOrder = Enum.SortOrder.LayoutOrder

    local pad = Instance.new("UIPadding", sf)
    pad.PaddingTop = UDim.new(0, 2)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 4)
    pad.PaddingRight = UDim.new(0, 4)
    return sf
end

local PageHop = MakeScrollPage()
local PageCombat = MakeScrollPage()
local PageExtra = MakeScrollPage()
PageHop.Visible = true

local StatusLabel = Instance.new("TextLabel", MainFrame)
StatusLabel.Size = UDim2.new(1, -12, 0, 20)
StatusLabel.Position = UDim2.new(0, 6, 1, -22)
StatusLabel.BackgroundColor3 = Color3.fromRGB(24, 30, 42)
StatusLabel.BorderSizePixel = 0
StatusLabel.Text = "V5 Lite sẵn sàng"
StatusLabel.TextColor3 = Color3.fromRGB(150, 240, 185)
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextSize = 11
StatusLabel.TextTruncate = Enum.TextTruncate.AtEnd

local function BuildHelpers(parent)
    local order = 0
    local function nextOrder() order += 1; return order end

    local function btn(text, bg, h)
        local b = Instance.new("TextButton", parent)
        b.LayoutOrder = nextOrder()
        b.Size = UDim2.new(1, -4, 0, h or 27)
        b.BackgroundColor3 = bg
        b.BorderSizePixel = 0
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 11
        b.Text = text
        return b
    end

    local function sec(text, col)
        local l = Instance.new("TextLabel", parent)
        l.LayoutOrder = nextOrder()
        l.Size = UDim2.new(1, -4, 0, 16)
        l.BackgroundTransparency = 1
        l.Text = text
        l.TextColor3 = col or Color3.fromRGB(150, 240, 185)
        l.Font = Enum.Font.GothamBold
        l.TextSize = 10
        l.TextXAlignment = Enum.TextXAlignment.Left
        return l
    end

    local function row(h)
        local r = Instance.new("Frame", parent)
        r.LayoutOrder = nextOrder()
        r.Size = UDim2.new(1, -4, 0, h or 27)
        r.BackgroundTransparency = 1
        return r
    end

    local function inputRow(labelText, defaultVal, minV, maxV, onChanged)
        local r = Instance.new("Frame", parent)
        r.LayoutOrder = nextOrder()
        r.Size = UDim2.new(1, -4, 0, 25)
        r.BackgroundColor3 = Color3.fromRGB(28, 34, 46)
        r.BorderSizePixel = 0

        local lbl = Instance.new("TextLabel", r)
        lbl.Size = UDim2.new(1, -78, 1, 0)
        lbl.Position = UDim2.new(0, 8, 0, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = Color3.fromRGB(210, 225, 245)
        lbl.Font = Enum.Font.GothamSemibold
        lbl.TextSize = 11
        lbl.TextXAlignment = Enum.TextXAlignment.Left

        local box = Instance.new("TextBox", r)
        box.Size = UDim2.new(0, 66, 0, 19)
        box.Position = UDim2.new(1, -70, 0.5, -9)
        box.BackgroundColor3 = Color3.fromRGB(45, 55, 75)
        box.BorderSizePixel = 0
        box.TextColor3 = Color3.fromRGB(255, 255, 255)
        box.Font = Enum.Font.GothamBold
        box.TextSize = 11
        box.Text = tostring(defaultVal)
        box.ClearTextOnFocus = false

        box.FocusLost:Connect(function()
            local val = tonumber(box.Text)
            if val then
                val = math.clamp(math.floor(val), minV, maxV)
                onChanged(val)
                box.Text = tostring(val)
            else
                box.Text = tostring(defaultVal)
            end
        end)
        return box
    end

    return btn, sec, row, inputRow
end

-- ==========================================
-- PAGE 1: HOP & EVENT (NÚT BẤM SĂN SỰ KIỆN)
-- ==========================================
local hBtn, hSec, hRow, hInput = BuildHelpers(PageHop)
local NormalHopBtn = hBtn("Hop SV Ít Người Thường (1 Lần)", Color3.fromRGB(40, 115, 225), 29)
local HuntNowBtn = hBtn("Săn Sự Kiện Ngay (Bấm 1 Lần)", Color3.fromRGB(35, 175, 95), 31)
local ComboHopBtn = hBtn(Config.ComboLowEvent and "SV Ít + SK (<=5): ĐANG BẬT" or "SV Ít + SK (<=5): ĐANG TẮT", Config.ComboLowEvent and Color3.fromRGB(215, 115, 30) or Color3.fromRGB(68, 56, 78), 27)
local MinPlayerBtn = hBtn(string.format("Số người tối thiểu: %d+ (Đổi 1/3)", Config.MinPlayers), Color3.fromRGB(50, 58, 76), 25)
local CopyLowJobBtn = hBtn("Copy JobId SV Ít Người Nhất", Color3.fromRGB(70, 95, 165), 25)

hInput("Tốc độ Tween (stud/s):", Config.TweenSpeed, 50, 1000, function(v) Config.TweenSpeed = v; SaveConfig() end)

local tRow = hRow(27)
local TweenBerryBtn = Instance.new("TextButton", tRow)
TweenBerryBtn.Size = UDim2.new(0.5, -2, 1, 0); TweenBerryBtn.BorderSizePixel = 0
TweenBerryBtn.TextColor3 = Color3.fromRGB(255, 255, 255); TweenBerryBtn.Font = Enum.Font.GothamBold; TweenBerryBtn.TextSize = 11
local TweenFruitBtn = Instance.new("TextButton", tRow)
TweenFruitBtn.Size = UDim2.new(0.5, -2, 1, 0); TweenFruitBtn.Position = UDim2.new(0.5, 2, 0, 0); TweenFruitBtn.BorderSizePixel = 0
TweenFruitBtn.TextColor3 = Color3.fromRGB(255, 255, 255); TweenFruitBtn.Font = Enum.Font.GothamBold; TweenFruitBtn.TextSize = 11

hSec("--- ĐIỀU KIỆN SỰ KIỆN ---", Color3.fromRGB(150, 240, 185))
local ToggleList = {
    {label = "Chuẩn bị Full Moon (Đang sáng)",      key = "NearFullMoon"},
    {label = "Server hơn 4 tiếng (>4h)",            key = "Server4Hours"},
    {label = "Boss Lớn (Indra/Kata/Dough/Tyrant)",  key = "BigBosses"},
    {label = "Đảo Bí Ẩn (Mirage Island)",           key = "MirageIsland"},
    {label = "Haki Hiếm (Trắng / Hồng / Đỏ)",       key = "RareHaki"},
    {label = "Berry Hiếm (Hồng / Đỏ / Trắng)",      key = "RareBerry"},
    {label = "Server có Trái Ác Quỷ (Fruit)",       key = "HasFruit"}
}
for _, item in ipairs(ToggleList) do
    local b = hBtn((Config[item.key] and "[✓] " or "[  ] ") .. item.label, Config[item.key] and Color3.fromRGB(40, 140, 100) or Color3.fromRGB(30, 35, 45), 26)
    b.TextColor3 = Config[item.key] and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(185, 190, 200)
    b.Font = Enum.Font.GothamSemibold; b.TextXAlignment = Enum.TextXAlignment.Left
    b.MouseButton1Click:Connect(function()
        Config[item.key] = not Config[item.key]; SaveConfig()
        b.BackgroundColor3 = Config[item.key] and Color3.fromRGB(40, 140, 100) or Color3.fromRGB(30, 35, 45)
        b.TextColor3 = Config[item.key] and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(185, 190, 200)
        b.Text = (Config[item.key] and "[✓] " or "[  ] ") .. item.label
    end)
end

-- ==========================================
-- PAGE 2: COMBAT V5 (NO AIM, FAST ATTACK STYLE)
-- ==========================================
local cBtn, cSec, cRow, cInput = BuildHelpers(PageCombat)
cSec("--- AUTO ATTACK V5 (NO AIM / MULTI HIT) ---", Color3.fromRGB(255, 195, 120))
local AutoAttackBtn = cBtn("", Color3.fromRGB(55, 42, 46), 29)

local mRow = cRow(26)
local function mkMode(txt, xs, xo, mode)
    local b = Instance.new("TextButton", mRow)
    b.Size = UDim2.new(1/3, -2, 1, 0); b.Position = UDim2.new(xs, xo, 0, 0); b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold; b.TextSize = 10; b.Text = txt; b.TextColor3 = Color3.fromRGB(255, 255, 255)
    return b
end
local ModeNormalBtn = mkMode("Normal", 0, 0, "Normal")
local ModeFastBtn = mkMode("Fast", 1/3, 2, "Fast")
local ModeSuperBtn = mkMode("Super Fast", 2/3, 3, "SuperFast")

local AttackSpeedBox = cInput("Tốc độ đánh (1-35 hits/s):", Config.AttackSpeed, 1, 35, function(v) Config.AttackSpeed = v; SaveConfig() end)
local MeleeRangeBox = cInput("Tầm Melee (30-180 stud):", Config.MeleeRange, 30, 180, function(v) Config.MeleeRange = v; SaveConfig() end)
local GunRangeBox = cInput("Tầm Súng (60-450 stud):", Config.GunRange, 60, 450, function(v) Config.GunRange = v; SaveConfig() end)

local GunNoCDBtn = cBtn("", Color3.fromRGB(48, 38, 62), 27)
local DragonFixBtn = cBtn("", Color3.fromRGB(56, 46, 36), 27)

cSec("--- HAKI / RACE V4 ---", Color3.fromRGB(160, 225, 255))
local BusoBtn = cBtn("", Color3.fromRGB(36, 44, 58), 26)
local KenBtn = cBtn("", Color3.fromRGB(36, 44, 58), 26)
local RaceV4Btn = cBtn("", Color3.fromRGB(44, 38, 60), 26)

-- ==========================================
-- PAGE 3: HUB / FPS BOOST NOEL
-- ==========================================
local eBtn, eSec, eRow, eInput = BuildHelpers(PageExtra)
eSec("--- GIẢM LAG NOEL (MẠNH) ---", Color3.fromRGB(140, 255, 190))
local RemoveFogBtn = eBtn("", Color3.fromRGB(36, 50, 48), 26)
local RemoveParticlesBtn = eBtn("", Color3.fromRGB(36, 50, 48), 26)
local FastTextureBtn = eBtn("", Color3.fromRGB(36, 50, 48), 26)

eSec("--- THUYỀN BAY ---", Color3.fromRGB(130, 210, 255))
local FlyBoatBtn = eBtn("", Color3.fromRGB(38, 48, 64), 27)
eInput("Tốc độ thuyền bay (20-500):", Config.FlyBoatSpeed, 20, 500, function(v) Config.FlyBoatSpeed = v; SaveConfig() end)

eSec("--- ESP (CACHE LITE) ---", Color3.fromRGB(120, 235, 245))
local ESPBtn = eBtn("", Color3.fromRGB(40, 48, 62), 26)
local ESPPlayerBtn = eBtn("", Color3.fromRGB(36, 46, 54), 26)
local ESPIslandBtn = eBtn("", Color3.fromRGB(38, 42, 60), 26)

eSec("--- TIỆN ÍCH ---", Color3.fromRGB(240, 210, 130))
local ChestBtn = eBtn("", Color3.fromRGB(52, 48, 34), 26)
local StoreFruitBtn = eBtn("", Color3.fromRGB(36, 52, 44), 26)
local AntiAFKBtn = eBtn("", Color3.fromRGB(38, 46, 58), 26)

-- ==========================================
-- 3. GIẢM LAG NOEL (TUYẾT / PARTICLE / TEXTURE)
-- ==========================================
local savedFogEnd, savedFogStart = Lighting.FogEnd, Lighting.FogStart
local function ApplyRemoveFog(enabled)
    if enabled then
        Lighting.FogEnd = 1e6; Lighting.FogStart = 1e6; Lighting.GlobalShadows = false
        for _, obj in ipairs(Lighting:GetChildren()) do
            if obj:IsA("Atmosphere") or obj:IsA("BloomEffect") or obj:IsA("BlurEffect") or obj:IsA("SunRaysEffect") then
                pcall(function()
                    if obj:IsA("Atmosphere") then obj.Density = 0; obj.Haze = 0 else obj.Enabled = false end
                end)
            end
        end
    else
        Lighting.FogEnd = savedFogEnd; Lighting.FogStart = savedFogStart; Lighting.GlobalShadows = true
    end
end

local function KillParticle(obj)
    if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") or obj:IsA("Beam") then
        pcall(function() obj.Enabled = false end)
    end
end

local particleConn = nil
local function ApplyRemoveParticles(enabled)
    if enabled then
        for _, root in ipairs({ workspace:FindFirstChild("Map"), workspace:FindFirstChild("_WorldOrigin"), workspace }) do
            if root then
                for _, d in ipairs(root:GetDescendants()) do
                    KillParticle(d)
                end
            end
        end
        if not particleConn then
            particleConn = workspace.DescendantAdded:Connect(function(d)
                if Config.RemoveParticles then KillParticle(d) end
            end)
        end
    elseif particleConn then
        particleConn:Disconnect(); particleConn = nil
    end
end

local function ApplyFastTexture(enabled)
    if not enabled then return end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("BasePart") then
            pcall(function() d.Material = Enum.Material.SmoothPlastic; d.Reflectance = 0 end)
        elseif d:IsA("Decal") or d:IsA("Texture") then
            pcall(function() d.Transparency = 1 end)
        end
    end
end

if Config.RemoveFog then ApplyRemoveFog(true) end
if Config.RemoveParticles then task.defer(function() ApplyRemoveParticles(true) end) end
if Config.FastTexture then task.defer(function() ApplyFastTexture(true) end) end

-- ==========================================
-- 4. TWEEN & ESP CACHE
-- ==========================================
local ActiveTween = nil
local lastBerryScan = 0
local cachedBerryMatched, cachedBerryMsg, cachedBerryTarget = false, "", nil

local function GetWorldPositionFromObj(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then return obj.Position
    elseif obj:IsA("Model") then
        local p = obj.PrimaryPart or obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart", true)
        return p and p.Position or nil
    elseif obj:IsA("Tool") then
        local h = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart", true)
        return h and h.Position or nil
    elseif obj:IsA("StringValue") and obj.Parent then
        return GetWorldPositionFromObj(obj.Parent)
    end
    return nil
end

local function StopActiveTween()
    if ActiveTween then pcall(function() ActiveTween:Cancel() end); ActiveTween = nil end
end

local function TweenToPosition(targetPos)
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false, "Không thấy HRP" end
    StopActiveTween()
    local speed = math.clamp(tonumber(Config.TweenSpeed) or 280, 50, 1000)
    local dest = targetPos + Vector3.new(0, 4, 0)
    local dist = (hrp.Position - dest).Magnitude
    local dur = math.clamp(dist / speed, 0.25, 180)
    ActiveTween = TweenService:Create(hrp, TweenInfo.new(dur, Enum.EasingStyle.Linear), { CFrame = CFrame.new(dest) })
    ActiveTween:Play()
    return true, string.format("Tween %.0fm", dist)
end

local function ScanRareBerry(force)
    local now = os.clock()
    if not force and (now - lastBerryScan < 10) then return cachedBerryMatched, cachedBerryMsg, cachedBerryTarget end
    lastBerryScan = now
    local rare = { "pink pig", "red cherry", "white cloud" }
    for _, root in ipairs({ workspace:FindFirstChild("Map"), workspace:FindFirstChild("_WorldOrigin") }) do
        if root then
            for _, obj in ipairs(root:GetDescendants()) do
                if obj:IsA("StringValue") then
                    local v = string.lower(obj.Value)
                    for _, b in ipairs(rare) do
                        if string.find(v, b) then
                            cachedBerryMatched, cachedBerryMsg, cachedBerryTarget = true, "Berry Hiếm: " .. obj.Value, obj
                            return true, cachedBerryMsg, cachedBerryTarget
                        end
                    end
                end
            end
        end
    end
    cachedBerryMatched, cachedBerryMsg, cachedBerryTarget = false, "", nil
    return false, "", nil
end

local function ScanSpawnedFruits()
    local out = {}
    for _, obj in ipairs(workspace:GetChildren()) do
        if (obj:IsA("Tool") or obj:IsA("Model")) and string.find(string.lower(obj.Name), "fruit") then
            local pos = GetWorldPositionFromObj(obj)
            if pos then table.insert(out, { obj = obj, name = obj.Name, pos = pos }) end
        end
    end
    return out
end

local ESPFolder = Instance.new("Folder"); ESPFolder.Name = "BFEventHunter_ESP"; ESPFolder.Parent = CoreGui
local ESPCache = {}

local function ClearESP()
    for _, entry in pairs(ESPCache) do if entry.bb then pcall(function() entry.bb:Destroy() end) end end
    table.clear(ESPCache)
end

local function UpsertESP(key, adornee, text, color)
    if not adornee then return end
    local entry = ESPCache[key]
    if entry and entry.bb and entry.bb.Parent and entry.bb.Adornee == adornee then
        entry.lbl.Text = text; entry.lbl.TextColor3 = color; entry.seen = true; return
    end
    if entry and entry.bb then pcall(function() entry.bb:Destroy() end) end
    local bb = Instance.new("BillboardGui", ESPFolder)
    bb.Size = UDim2.new(0, 145, 0, 20); bb.StudsOffset = Vector3.new(0, 3.2, 0); bb.AlwaysOnTop = true; bb.Adornee = adornee
    local lbl = Instance.new("TextLabel", bb)
    lbl.Size = UDim2.new(1, 0, 1, 0); lbl.BackgroundTransparency = 1; lbl.Text = text; lbl.TextColor3 = color
    lbl.TextStrokeTransparency = 0.35; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 10
    ESPCache[key] = { bb = bb, lbl = lbl, seen = true }
end

local function RefreshESP()
    for _, entry in pairs(ESPCache) do entry.seen = false end
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if Config.ESPEnabled then
        for _, f in ipairs(ScanSpawnedFruits()) do
            local ad = f.obj:FindFirstChild("Handle") or f.obj:FindFirstChildWhichIsA("BasePart", true)
            if ad then UpsertESP(f.obj, ad, string.format("[TRÁI] %s (%dm)", f.name, hrp and math.floor((hrp.Position - f.pos).Magnitude) or 0), Color3.fromRGB(255, 200, 70)) end
        end
        local enemies = workspace:FindFirstChild("Enemies")
        if enemies then
            local bosses = { "rip_indra", "cake prince", "dough king", "tyrant of the skies" }
            for _, obj in ipairs(enemies:GetChildren()) do
                local nl = string.lower(obj.Name)
                for _, kw in ipairs(bosses) do
                    if string.find(nl, kw) then
                        local hum = obj:FindFirstChildOfClass("Humanoid")
                        local root = obj:FindFirstChild("HumanoidRootPart")
                        if hum and hum.Health > 0 and root then
                            UpsertESP(obj, root, string.format("[BOSS] %s (%dm)", obj.Name, hrp and math.floor((hrp.Position - root.Position).Magnitude) or 0), Color3.fromRGB(255, 85, 85))
                        end
                        break
                    end
                end
            end
        end
    end
    if Config.ESPPlayer then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local root = plr.Character:FindFirstChild("HumanoidRootPart")
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                if root and hum and hum.Health > 0 then
                    UpsertESP(plr, root, string.format("[P] %s (%dm)", plr.Name, hrp and math.floor((hrp.Position - root.Position).Magnitude) or 0), Color3.fromRGB(110, 255, 175))
                end
            end
        end
    end
    if Config.ESPIsland then
        local locs = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
        if locs then
            for _, loc in ipairs(locs:GetChildren()) do
                if loc:IsA("BasePart") then
                    UpsertESP(loc, loc, string.format("[ĐẢO] %s (%dm)", loc.Name, hrp and math.floor((hrp.Position - loc.Position).Magnitude) or 0), Color3.fromRGB(145, 185, 255))
                end
            end
        end
    end
    for k, entry in pairs(ESPCache) do
        if not entry.seen then if entry.bb then pcall(function() entry.bb:Destroy() end) end; ESPCache[k] = nil end
    end
end

-- ==========================================
-- 5. COMBAT V5 (KIỂU HUB BF: NO AIM, NO ROTATE)
-- ==========================================
local function DetectToolKind(tool)
    if not tool then return "none" end
    local n = string.lower(tool.Name)
    if string.find(n, "dragonstorm") or string.find(n, "gun") or string.find(n, "rifle") or string.find(n, "musket") or string.find(n, "pistol") or string.find(n, "bow") or string.find(n, "kabucha") or string.find(n, "bazaar") or tool:FindFirstChild("GunData") then
        return "gun"
    end
    return "melee"
end

local function CollectTargets(range)
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return {} end
    local enemies = workspace:FindFirstChild("Enemies")
    local list = {}
    if enemies then
        for _, mob in ipairs(enemies:GetChildren()) do
            local root = mob:FindFirstChild("HumanoidRootPart")
            local head = mob:FindFirstChild("Head") or root
            local hum = mob:FindFirstChildOfClass("Humanoid")
            if root and hum and hum.Health > 0 then
                local d = (hrp.Position - root.Position).Magnitude
                if d <= range then table.insert(list, { mob, head, d }) end
            end
        end
    end
    table.sort(list, function(a, b) return a[3] < b[3] end)
    local hits = {}
    for i = 1, math.min(#list, 8) do table.insert(hits, { list[i][1], list[i][2] }) end
    return hits
end

local function GetNetRemotes()
    local net = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
    if not net then return nil, nil end
    return net:FindFirstChild("RE/RegisterAttack"), net:FindFirstChild("RE/RegisterHit")
end

local lastDragonPulse = 0
local function PerformAttackV5()
    local char = LocalPlayer.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if not tool then return end

    local kind = DetectToolKind(tool)
    local range = (kind == "gun") and Config.GunRange or Config.MeleeRange
    local targets = CollectTargets(range)
    if #targets == 0 then return end

    local regAttack, regHit = GetNetRemotes()
    if regAttack then pcall(function() regAttack:FireServer(0) end) end
    if regHit then pcall(function() regHit:FireServer(targets[1][2], targets) end) end

    if kind == "melee" then
        pcall(function() tool:Activate() end)
    else
        if string.find(string.lower(tool.Name), "dragonstorm") and Config.DragonstormFix then
            local now = os.clock()
            if now - lastDragonPulse >= 0.06 then
                lastDragonPulse = now
                pcall(function() tool:Activate() end)
                task.delay(0.025, function() pcall(function() tool:Deactivate() end) end)
            end
        elseif Config.GunNoCD then
            pcall(function() tool:Activate(); tool:Deactivate(); tool:Activate() end)
        else
            pcall(function() tool:Activate() end)
        end
    end
end

-- ==========================================
-- 6. CHECK 7 SỰ KIỆN & HOP __ServerBrowser
-- ==========================================
local function CheckNearFullMoon()
    local c = Lighting.ClockTime
    if c < 6 or c >= 17.8 then return false end
    local sky = Lighting:FindFirstChildOfClass("Sky")
    local tex = sky and tostring(sky.MoonTextureId or "") or ""
    return (string.find(tex, "9709149680") or string.find(tex, "9709149431")), string.format("Full Moon %.1fh", c)
end
local function CheckServer4Hours() local u = workspace.DistributedGameTime; return (type(u) == "number" and u >= 14400), string.format("SV %.1fh", (u or 0)/3600) end
local function CheckBigBosses()
    local enemies = workspace:FindFirstChild("Enemies"); if not enemies then return false end
    local bosses = { "rip_indra", "cake prince", "dough king", "tyrant of the skies" }
    for _, obj in ipairs(enemies:GetChildren()) do
        local nl = string.lower(obj.Name)
        for _, kw in ipairs(bosses) do
            if string.find(nl, kw) then
                local hum = obj:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then return true, "Boss: " .. obj.Name end
            end
        end
    end
    return false
end
local function CheckMirageIsland()
    local locs = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
    return ((locs and locs:FindFirstChild("Mirage Island")) or workspace:FindFirstChild("Mirage Island")) ~= nil, "Mirage Island"
end
local function CheckRareHaki()
    local npc = workspace:FindFirstChild("Master of Auras", true) or ReplicatedStorage:FindFirstChild("Master of Auras", true)
    if not npc then return false end
    for _, d in ipairs(npc:GetDescendants()) do
        local n = string.lower(d.Name)
        if string.find(n, "snow white") or string.find(n, "winter sky") or string.find(n, "pure red") then return true, "Haki: " .. d.Name end
    end
    return false
end
local function CheckRareBerry() return ScanRareBerry(false) end
local function CheckHasFruit() local f = ScanSpawnedFruits(); return #f > 0, #f > 0 and ("Trái: " .. f[1].name) or "" end

local function EvaluateServer()
    local checks = {
        {Config.NearFullMoon, CheckNearFullMoon}, {Config.Server4Hours, CheckServer4Hours},
        {Config.BigBosses, CheckBigBosses}, {Config.MirageIsland, CheckMirageIsland},
        {Config.RareHaki, CheckRareHaki}, {Config.RareBerry, CheckRareBerry}, {Config.HasFruit, CheckHasFruit}
    }
    local any = false
    for _, c in ipairs(checks) do
        if c[1] then any = true; local ok, msg = c[2](); if ok then return true, msg end end
    end
    return false, any and "Không có SK" or "Chưa tick SK!"
end

local HopState = { isHopping = false, backoff = 2, maxBackoff = 30, nextAllowedAt = 0, visited = {} }
local function MarkVisited(id) if type(id) == "string" and id ~= "" then HopState.visited[id] = os.clock() end end
local function IsVisited(id) local t = HopState.visited[id]; if not t then return false end; if os.clock() - t > 300 then HopState.visited[id] = nil; return false end; return true end
local function IsValidPublicJobId(id)
    if type(id) ~= "string" or id == "" or id == game.JobId or #id < 16 then return false end
    local l = string.lower(id)
    return not (string.find(l, "vip") or string.find(l, "private") or string.find(l, "reserved"))
end
local function ExtractServerCount(info)
    for _, k in ipairs({ "Playing", "playing", "PlayerCount", "playerCount", "Count", "count", "Players", "players" }) do
        local v = info[k]; if type(v) == "number" and v >= 1 and v <= 12 then return v end
    end
end
local function IsPrivateServerEntry(info)
    if info.VipServerId or info.vipServerId or info.PrivateServerId or info.privateServerId or info.IsVip == true or info.isVip == true or info.Private == true or info.private == true then return true end
    local acc = tostring(info.Access or info.access or info.Type or info.type or ""):lower()
    return string.find(acc, "vip") or string.find(acc, "private")
end
local function FetchPublicServersFromRemote(remotes)
    for _, fn in ipairs({ function() return remotes:InvokeServer("list", 1) end, function() return remotes:InvokeServer("list") end }) do
        local ok, res = pcall(fn)
        if ok and type(res) == "table" then return true, res end
        if not ok and type(res) == "string" and string.find(res, "429") then return false, "429" end
    end
    return false, "fetch_failed"
end
local function GetSortedPublicCandidates(remotes, maxAllowed)
    local ok, raw = FetchPublicServersFromRemote(remotes)
    if not ok then return false, raw end
    local list, minP = {}, math.max(1, tonumber(Config.MinPlayers) or 1)
    for key, info in pairs(raw) do
        if type(info) == "table" and not IsPrivateServerEntry(info) then
            local jobId = info.JobId or info.jobId or info.id or info.ServerId or (type(key) == "string" and key or nil)
            local count = ExtractServerCount(info)
            local maxPlayers = tonumber(info.MaxPlayers or info.maxPlayers) or 12
            local region = tostring(info.Region or info.region or info.Location or info.Name or "Unknown")
            if IsValidPublicJobId(jobId) and not IsVisited(jobId) and count and count >= minP and count < maxPlayers and count <= maxAllowed then
                table.insert(list, { jobId = jobId, count = count, region = region, isNear = (string.find(region, "Singapore") or string.find(region, "Hong Kong") or string.find(region, "Tokyo")) ~= nil })
            end
        end
    end
    table.sort(list, function(a, b) if a.count ~= b.count then return a.count < b.count end; return a.isNear and not b.isNear end)
    return true, list
end

local function ExecuteServerHop(maxPlayersOverride)
    if HopState.isHopping then return end
    if os.clock() < HopState.nextAllowedAt then
        StatusLabel.Text = string.format("Cooldown %ds...", math.ceil(HopState.nextAllowedAt - os.clock())); return
    end
    StopActiveTween(); HopState.isHopping = true; MarkVisited(game.JobId)
    local remotes = ReplicatedStorage:FindFirstChild("__ServerBrowser")
    if not remotes then StatusLabel.Text = "Thiếu __ServerBrowser"; HopState.nextAllowedAt = os.clock() + 5; HopState.isHopping = false; return end
    local maxAllowed = maxPlayersOverride or (Config.ComboLowEvent and 5) or 10
    local ok, res = GetSortedPublicCandidates(remotes, maxAllowed)
    if not ok then
        StatusLabel.Text = (res == "429") and ("429 -> " .. HopState.backoff .. "s") or "Lỗi lấy SV"
        HopState.nextAllowedAt = os.clock() + (res == "429" and HopState.backoff or 3)
        if res == "429" then HopState.backoff = math.min(HopState.maxBackoff, HopState.backoff * 2) end
        HopState.isHopping = false; return
    end
    HopState.backoff = 2
    if #res == 0 then table.clear(HopState.visited); MarkVisited(game.JobId); StatusLabel.Text = "Hết SV, reset..."; HopState.nextAllowedAt = os.clock() + 3; HopState.isHopping = false; return end
    for _ = 1, math.min(3, #res) do
        local chosen = res[math.random(1, math.min(4, #res))]
        MarkVisited(chosen.jobId)
        StatusLabel.Text = string.format("Hop %d/12 (%s)", chosen.count, chosen.region)
        local teleOk = pcall(function() remotes:InvokeServer("teleport", chosen.jobId) end)
        if not teleOk then pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, chosen.jobId) end) end
        task.wait(2.2)
    end
    HopState.nextAllowedAt = os.clock() + 2; HopState.isHopping = false
end

local function HuntEventOnce()
    local matched, reason = EvaluateServer()
    local count = #Players:GetPlayers()
    local lowEnough = (not Config.ComboLowEvent) or (count <= 5)
    if matched and lowEnough then
        StatusLabel.Text = string.format("TRÚNG (%d ng): %s", count, reason)
        pcall(function() local s = Instance.new("Sound", workspace); s.SoundId = "rbxassetid://4590662766"; s.Volume = 2; s:Play() end)
    else
        StatusLabel.Text = (matched and not lowEnough) and string.format("Có SK (%d ng>5) -> Hop", count) or (reason .. " -> Hop")
        ExecuteServerHop(Config.ComboLowEvent and 5 or 10)
    end
end

-- ==========================================
-- 7. TABS & REFRESH UI
-- ==========================================
local activeTab = 1
local function SetTab(idx)
    activeTab = idx
    PageHop.Visible = (idx == 1); PageCombat.Visible = (idx == 2); PageExtra.Visible = (idx == 3)
    TabHopBtn.BackgroundColor3 = (idx == 1) and Color3.fromRGB(55, 115, 225) or Color3.fromRGB(32, 39, 54)
    TabCombatBtn.BackgroundColor3 = (idx == 2) and Color3.fromRGB(210, 85, 55) or Color3.fromRGB(32, 39, 54)
    TabExtraBtn.BackgroundColor3 = (idx == 3) and Color3.fromRGB(45, 155, 175) or Color3.fromRGB(32, 39, 54)
end
TabHopBtn.MouseButton1Click:Connect(function() SetTab(1) end)
TabCombatBtn.MouseButton1Click:Connect(function() SetTab(2) end)
TabExtraBtn.MouseButton1Click:Connect(function() SetTab(3) end)
SetTab(1)

local function RefreshUI()
    ComboHopBtn.BackgroundColor3 = Config.ComboLowEvent and Color3.fromRGB(215, 115, 30) or Color3.fromRGB(68, 56, 78)
    ComboHopBtn.Text = Config.ComboLowEvent and "SV Ít + SK (<=5): ĐANG BẬT" or "SV Ít + SK (<=5): ĐANG TẮT"
    TweenBerryBtn.BackgroundColor3 = Config.AutoTweenBerry and Color3.fromRGB(165, 65, 165) or Color3.fromRGB(45, 40, 58)
    TweenBerryBtn.Text = Config.AutoTweenBerry and "Tween Berry: BẬT" or "Tween Berry: TẮT"
    TweenFruitBtn.BackgroundColor3 = Config.AutoTweenFruit and Color3.fromRGB(220, 130, 30) or Color3.fromRGB(58, 46, 36)
    TweenFruitBtn.Text = Config.AutoTweenFruit and "Tween Trái: BẬT" or "Tween Trái: TẮT"

    AutoAttackBtn.BackgroundColor3 = Config.AutoAttack and Color3.fromRGB(205, 70, 70) or Color3.fromRGB(55, 42, 46)
    AutoAttackBtn.Text = Config.AutoAttack and "Auto Attack (No Aim): ĐANG BẬT" or "Auto Attack (No Aim): ĐANG TẮT"
    ModeNormalBtn.BackgroundColor3 = (Config.AttackMode == "Normal") and Color3.fromRGB(220, 95, 45) or Color3.fromRGB(38, 44, 58)
    ModeFastBtn.BackgroundColor3 = (Config.AttackMode == "Fast") and Color3.fromRGB(220, 95, 45) or Color3.fromRGB(38, 44, 58)
    ModeSuperBtn.BackgroundColor3 = (Config.AttackMode == "SuperFast") and Color3.fromRGB(220, 95, 45) or Color3.fromRGB(38, 44, 58)
    GunNoCDBtn.BackgroundColor3 = Config.GunNoCD and Color3.fromRGB(185, 65, 210) or Color3.fromRGB(48, 38, 62)
    GunNoCDBtn.Text = Config.GunNoCD and "Gun No-CD: ĐANG BẬT" or "Gun No-CD: ĐANG TẮT"
    DragonFixBtn.BackgroundColor3 = Config.DragonstormFix and Color3.fromRGB(230, 130, 35) or Color3.fromRGB(56, 46, 36)
    DragonFixBtn.Text = Config.DragonstormFix and "Dragonstorm Fix: ĐANG BẬT" or "Dragonstorm Fix: ĐANG TẮT"

    BusoBtn.BackgroundColor3 = Config.AutoBuso and Color3.fromRGB(40, 140, 190) or Color3.fromRGB(36, 44, 58)
    BusoBtn.Text = Config.AutoBuso and "Auto Buso: BẬT" or "Auto Buso: TẮT"
    KenBtn.BackgroundColor3 = Config.AutoObservation and Color3.fromRGB(40, 140, 190) or Color3.fromRGB(36, 44, 58)
    KenBtn.Text = Config.AutoObservation and "Auto Ken (CommE): BẬT" or "Auto Ken (CommE): TẮT"
    RaceV4Btn.BackgroundColor3 = Config.AutoRaceV4 and Color3.fromRGB(140, 75, 205) or Color3.fromRGB(44, 38, 60)
    RaceV4Btn.Text = Config.AutoRaceV4 and "Auto Race V4: BẬT" or "Auto Race V4: TẮT"

    RemoveFogBtn.BackgroundColor3 = Config.RemoveFog and Color3.fromRGB(45, 175, 125) or Color3.fromRGB(36, 50, 48)
    RemoveFogBtn.Text = Config.RemoveFog and "Remove Fog: BẬT" or "Remove Fog: TẮT"
    RemoveParticlesBtn.BackgroundColor3 = Config.RemoveParticles and Color3.fromRGB(45, 175, 125) or Color3.fromRGB(36, 50, 48)
    RemoveParticlesBtn.Text = Config.RemoveParticles and "Xóa Tuyết / Particle: BẬT" or "Xóa Tuyết / Particle: TẮT"
    FastTextureBtn.BackgroundColor3 = Config.FastTexture and Color3.fromRGB(45, 175, 125) or Color3.fromRGB(36, 50, 48)
    FastTextureBtn.Text = Config.FastTexture and "Fast Texture (Smooth): BẬT" or "Fast Texture (Smooth): TẮT"

    FlyBoatBtn.BackgroundColor3 = Config.FlyBoat and Color3.fromRGB(40, 155, 220) or Color3.fromRGB(38, 48, 64)
    FlyBoatBtn.Text = Config.FlyBoat and "Thuyền Bay: BẬT" or "Thuyền Bay: TẮT"
    ESPBtn.BackgroundColor3 = Config.ESPEnabled and Color3.fromRGB(30, 160, 180) or Color3.fromRGB(40, 48, 62)
    ESPBtn.Text = Config.ESPEnabled and "ESP SK/Boss: BẬT" or "ESP SK/Boss: TẮT"
    ESPPlayerBtn.BackgroundColor3 = Config.ESPPlayer and Color3.fromRGB(45, 165, 120) or Color3.fromRGB(36, 46, 54)
    ESPPlayerBtn.Text = Config.ESPPlayer and "ESP Player: BẬT" or "ESP Player: TẮT"
    ESPIslandBtn.BackgroundColor3 = Config.ESPIsland and Color3.fromRGB(95, 125, 225) or Color3.fromRGB(38, 42, 60)
    ESPIslandBtn.Text = Config.ESPIsland and "ESP Đảo: BẬT" or "ESP Đảo: TẮT"
    ChestBtn.BackgroundColor3 = Config.AutoCollectChest and Color3.fromRGB(205, 165, 35) or Color3.fromRGB(52, 48, 34)
    ChestBtn.Text = Config.AutoCollectChest and "Auto Chest: BẬT" or "Auto Chest: TẮT"
    StoreFruitBtn.BackgroundColor3 = Config.AutoStoreFruit and Color3.fromRGB(65, 175, 110) or Color3.fromRGB(36, 52, 44)
    StoreFruitBtn.Text = Config.AutoStoreFruit and "Auto Store Fruit: BẬT" or "Auto Store Fruit: TẮT"
    AntiAFKBtn.BackgroundColor3 = Config.AntiAFK and Color3.fromRGB(50, 125, 195) or Color3.fromRGB(38, 46, 58)
    AntiAFKBtn.Text = Config.AntiAFK and "Anti-AFK: BẬT" or "Anti-AFK: TẮT"
end
RefreshUI()

NormalHopBtn.MouseButton1Click:Connect(function() ExecuteServerHop(5) end)
HuntNowBtn.MouseButton1Click:Connect(function() task.spawn(HuntEventOnce) end)
ComboHopBtn.MouseButton1Click:Connect(function() Config.ComboLowEvent = not Config.ComboLowEvent; SaveConfig(); RefreshUI() end)
MinPlayerBtn.MouseButton1Click:Connect(function() Config.MinPlayers = (Config.MinPlayers == 1) and 3 or 1; SaveConfig(); MinPlayerBtn.Text = string.format("Số người tối thiểu: %d+ (Đổi 1/3)", Config.MinPlayers) end)
CopyLowJobBtn.MouseButton1Click:Connect(function()
    local rem = ReplicatedStorage:FindFirstChild("__ServerBrowser")
    if not rem then StatusLabel.Text = "Thiếu __ServerBrowser"; return end
    local ok, c = GetSortedPublicCandidates(rem, 5)
    if ok and #c > 0 then CopyToClipboard(c[1].jobId); StatusLabel.Text = string.format("Copy %d ng", c[1].count) else StatusLabel.Text = "Không có SV" end
end)

TweenBerryBtn.MouseButton1Click:Connect(function()
    Config.AutoTweenBerry = not Config.AutoTweenBerry; SaveConfig(); RefreshUI()
    if Config.AutoTweenBerry then
        local m, msg, t = ScanRareBerry(true); local pos = m and GetWorldPositionFromObj(t)
        if pos then TweenToPosition(pos); StatusLabel.Text = msg else StatusLabel.Text = "Không có Berry" end
    else StopActiveTween() end
end)
TweenFruitBtn.MouseButton1Click:Connect(function()
    Config.AutoTweenFruit = not Config.AutoTweenFruit; SaveConfig(); RefreshUI()
    if Config.AutoTweenFruit then
        local f = ScanSpawnedFruits()
        if #f > 0 then TweenToPosition(f[1].pos); StatusLabel.Text = f[1].name else StatusLabel.Text = "Không có Trái" end
    else StopActiveTween() end
end)

AutoAttackBtn.MouseButton1Click:Connect(function() Config.AutoAttack = not Config.AutoAttack; SaveConfig(); RefreshUI() end)
ModeNormalBtn.MouseButton1Click:Connect(function() Config.AttackMode = "Normal"; Config.AttackSpeed = 5; AttackSpeedBox.Text = "5"; SaveConfig(); RefreshUI() end)
ModeFastBtn.MouseButton1Click:Connect(function() Config.AttackMode = "Fast"; Config.AttackSpeed = 14; AttackSpeedBox.Text = "14"; SaveConfig(); RefreshUI() end)
ModeSuperBtn.MouseButton1Click:Connect(function() Config.AttackMode = "SuperFast"; Config.AttackSpeed = 28; AttackSpeedBox.Text = "28"; SaveConfig(); RefreshUI() end)
GunNoCDBtn.MouseButton1Click:Connect(function() Config.GunNoCD = not Config.GunNoCD; SaveConfig(); RefreshUI() end)
DragonFixBtn.MouseButton1Click:Connect(function() Config.DragonstormFix = not Config.DragonstormFix; SaveConfig(); RefreshUI() end)

BusoBtn.MouseButton1Click:Connect(function() Config.AutoBuso = not Config.AutoBuso; SaveConfig(); RefreshUI() end)
KenBtn.MouseButton1Click:Connect(function() Config.AutoObservation = not Config.AutoObservation; SaveConfig(); RefreshUI() end)
RaceV4Btn.MouseButton1Click:Connect(function() Config.AutoRaceV4 = not Config.AutoRaceV4; SaveConfig(); RefreshUI() end)

RemoveFogBtn.MouseButton1Click:Connect(function() Config.RemoveFog = not Config.RemoveFog; SaveConfig(); RefreshUI(); ApplyRemoveFog(Config.RemoveFog) end)
RemoveParticlesBtn.MouseButton1Click:Connect(function() Config.RemoveParticles = not Config.RemoveParticles; SaveConfig(); RefreshUI(); if Config.RemoveParticles then task.spawn(function() ApplyRemoveParticles(true) end) end end)
FastTextureBtn.MouseButton1Click:Connect(function() Config.FastTexture = not Config.FastTexture; SaveConfig(); RefreshUI(); if Config.FastTexture then task.spawn(function() ApplyFastTexture(true) end) end end)

FlyBoatBtn.MouseButton1Click:Connect(function() Config.FlyBoat = not Config.FlyBoat; SaveConfig(); RefreshUI() end)
ESPBtn.MouseButton1Click:Connect(function() Config.ESPEnabled = not Config.ESPEnabled; SaveConfig(); RefreshUI(); RefreshESP() end)
ESPPlayerBtn.MouseButton1Click:Connect(function() Config.ESPPlayer = not Config.ESPPlayer; SaveConfig(); RefreshUI(); RefreshESP() end)
ESPIslandBtn.MouseButton1Click:Connect(function() Config.ESPIsland = not Config.ESPIsland; SaveConfig(); RefreshUI(); RefreshESP() end)
ChestBtn.MouseButton1Click:Connect(function() Config.AutoCollectChest = not Config.AutoCollectChest; SaveConfig(); RefreshUI() end)
StoreFruitBtn.MouseButton1Click:Connect(function() Config.AutoStoreFruit = not Config.AutoStoreFruit; SaveConfig(); RefreshUI() end)
AntiAFKBtn.MouseButton1Click:Connect(function() Config.AntiAFK = not Config.AntiAFK; SaveConfig(); RefreshUI() end)

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    TabBar.Visible = not minimized
    if minimized then PageHop.Visible = false; PageCombat.Visible = false; PageExtra.Visible = false; StatusLabel.Visible = false
    else SetTab(activeTab); StatusLabel.Visible = true end
    MainFrame.Size = minimized and UDim2.new(0, 308, 0, 32) or UDim2.new(0, 308, 0, 510)
    MinBtn.Text = minimized and "+" or "-"
end)

-- ==========================================
-- 8. VÒNG LẶP V5 LITE
-- ==========================================
LocalPlayer.Idled:Connect(function()
    if Config.AntiAFK then pcall(function() VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame); task.wait(0.2); VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame) end) end
end)

task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if Config.ESPEnabled or Config.ESPPlayer or Config.ESPIsland then pcall(RefreshESP) else ClearESP() end
        task.wait(2.2)
    end
    ClearESP()
end)

task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if Config.AutoAttack then PerformAttackV5(); task.wait(1 / math.clamp(tonumber(Config.AttackSpeed) or 14, 1, 35))
        else task.wait(0.2) end
    end
end)

task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if Config.FlyBoat then
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            local seat = hum and hum.SeatPart
            local boat = seat and seat:FindFirstAncestorOfClass("Model")
            if seat and boat and workspace.CurrentCamera then
                local primary = boat.PrimaryPart or seat
                local look = workspace.CurrentCamera.CFrame.LookVector
                local speed = math.clamp(tonumber(Config.FlyBoatSpeed) or 140, 20, 500)
                primary.AssemblyLinearVelocity = (seat:IsA("VehicleSeat") and seat.Throttle ~= 0) and (look * (speed * seat.Throttle)) or Vector3.new(0, 0.5, 0)
            end
        end
        task.wait(0.06)
    end
end)

local lastKenPulse = 0
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        local char = LocalPlayer.Character
        local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
        local commF = remotesFolder and remotesFolder:FindFirstChild("CommF_")
        local commE = remotesFolder and remotesFolder:FindFirstChild("CommE")

        if Config.AutoBuso and char and not char:FindFirstChild("HasBuso") and commF then
            pcall(function() commF:InvokeServer("Buso") end)
        end

        if Config.AutoObservation and char and (os.clock() - lastKenPulse > 4) then
            local gui = LocalPlayer:FindFirstChild("PlayerGui")
            local kenUi = gui and gui:FindFirstChild("Main") and gui.Main:FindFirstChild("Ken")
            local isOn = (char:GetAttribute("KenActive") == true) or (kenUi and kenUi:IsA("GuiObject") and kenUi.Visible)
            if not isOn and commE then
                lastKenPulse = os.clock()
                local ok = pcall(function() commE:FireServer("Ken", true) end)
                if not ok then pcall(function() commE:FireServer("Ken") end) end
            end
        end

        if Config.AutoRaceV4 and commF then pcall(function() commF:InvokeServer("RACE_V4_SKILL") end) end

        if Config.AutoStoreFruit and commF then
            local bp = LocalPlayer:FindFirstChild("Backpack")
            if bp then
                for _, t in ipairs(bp:GetChildren()) do
                    if t:IsA("Tool") and string.find(string.lower(t.Name), "fruit") then
                        pcall(function() commF:InvokeServer("StoreFruit", t.Name, t) end)
                    end
                end
            end
        end

        if Config.AutoCollectChest and char then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "chest") and (obj.Position - hrp.Position).Magnitude < 120 then
                        pcall(function() firetouchinterest(hrp, obj, 0); firetouchinterest(hrp, obj, 1) end)
                    end
                end
            end
        end

        task.wait(2)
    end
end)
