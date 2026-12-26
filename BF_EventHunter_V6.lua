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
-- 1. CẤU HÌNH & LƯU TRẠNG THÁI (V6 FULL)
-- ==========================================
local ConfigFile = "BF_EventHunter_V6.json"
local Config = {
    -- Hop & Event V6
    AutoHuntEvent   = false,
    AllHopMode      = false,
    HopDelay        = 12,        -- Delay dùng chung cho mọi hop (giây)
    ComboLowEvent   = false,
    MinPlayers      = 1,
    RegionFilter    = "ALL",     -- "ALL" | "SG" | "US" (ưu tiên SG/US, không check ping)

    -- Tween & ESP
    AutoTweenBerry  = false,
    AutoTweenFruit  = false,
    TweenSpeed      = 280,
    ESPEnabled      = false,
    ESPPlayer       = false,
    ESPIsland       = false,

    -- Combat V6 (ưu tiên sửa sau, giữ cấu trúc sạch & probe/fallback)
    AutoAttack      = false,
    AttackMode      = "Fast",
    AttackSpeed     = 14,
    MeleeRange      = 95,
    GunRange        = 240,
    GunNoCD         = false,
    DragonstormFix  = true,
    AttackDebugLog  = false,

    -- Haki & Utility
    AutoBuso        = false,
    AutoObservation = false,
    AutoRaceV4      = false,
    AntiAFK         = true,

    -- FPS Boost Noel
    RemoveFog       = false,
    RemoveParticles = false,
    FastTexture     = false
}

if isfile and readfile and isfile(ConfigFile) then
    local ok, saved = pcall(function() return HttpService:JSONDecode(readfile(ConfigFile)) end)
    if ok and type(saved) == "table" then
        for k, v in pairs(saved) do
            if Config[k] ~= nil then Config[k] = v end
        end
    end
end

Config.HopDelay = math.clamp(tonumber(Config.HopDelay) or 12, 3, 180)
Config.TweenSpeed = math.clamp(tonumber(Config.TweenSpeed) or 280, 50, 1000)
Config.AttackSpeed = math.clamp(tonumber(Config.AttackSpeed) or 14, 1, 35)
Config.MeleeRange = math.clamp(tonumber(Config.MeleeRange) or 95, 30, 180)
Config.GunRange = math.clamp(tonumber(Config.GunRange) or 240, 60, 450)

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
-- 2. GUI V6 GỌN SẠCH + COUNTDOWN MINI GUI
-- ==========================================
if CoreGui:FindFirstChild("BFEventHopGUI") then
    CoreGui.BFEventHopGUI:Destroy()
end
if CoreGui:FindFirstChild("BFHopCountdownGUI") then
    CoreGui.BFHopCountdownGUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui", CoreGui)
ScreenGui.Name = "BFEventHopGUI"
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 316, 0, 515)
MainFrame.Position = UDim2.new(0.5, -158, 0.04, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, -38, 0, 32)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "BF Event Hunter V6 [FULL]"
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
local TabCombatBtn = MakeTabBtn("Combat V6", 1/3, 2)
local TabExtraBtn = MakeTabBtn("FPS / ESP", 2/3, 4)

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
StatusLabel.Text = "V6 sẵn sàng"
StatusLabel.TextColor3 = Color3.fromRGB(150, 240, 185)
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextSize = 11
StatusLabel.TextTruncate = Enum.TextTruncate.AtEnd

-- GUI nhỏ đếm ngược chuẩn bị Hop
local CdGui = Instance.new("ScreenGui", CoreGui)
CdGui.Name = "BFHopCountdownGUI"
CdGui.ResetOnSpawn = false

local CdFrame = Instance.new("Frame", CdGui)
CdFrame.Size = UDim2.new(0, 232, 0, 66)
CdFrame.Position = UDim2.new(0.5, -116, 0.80, 0)
CdFrame.BackgroundColor3 = Color3.fromRGB(18, 23, 33)
CdFrame.BorderSizePixel = 0
CdFrame.Active = true
CdFrame.Draggable = true

local CdLabel = Instance.new("TextLabel", CdFrame)
CdLabel.Size = UDim2.new(1, -10, 0, 28)
CdLabel.Position = UDim2.new(0, 5, 0, 4)
CdLabel.BackgroundTransparency = 1
CdLabel.Text = "Hop Timer: Chờ"
CdLabel.TextColor3 = Color3.fromRGB(170, 235, 255)
CdLabel.Font = Enum.Font.GothamBold
CdLabel.TextSize = 11
CdLabel.TextTruncate = Enum.TextTruncate.AtEnd

local CdPauseBtn = Instance.new("TextButton", CdFrame)
CdPauseBtn.Size = UDim2.new(0.5, -7, 0, 24)
CdPauseBtn.Position = UDim2.new(0, 5, 0, 36)
CdPauseBtn.BackgroundColor3 = Color3.fromRGB(205, 130, 35)
CdPauseBtn.BorderSizePixel = 0
CdPauseBtn.Text = "Dừng"
CdPauseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CdPauseBtn.Font = Enum.Font.GothamBold
CdPauseBtn.TextSize = 11

local CdCancelBtn = Instance.new("TextButton", CdFrame)
CdCancelBtn.Size = UDim2.new(0.5, -7, 0, 24)
CdCancelBtn.Position = UDim2.new(0.5, 2, 0, 36)
CdCancelBtn.BackgroundColor3 = Color3.fromRGB(185, 55, 65)
CdCancelBtn.BorderSizePixel = 0
CdCancelBtn.Text = "Hủy Hop"
CdCancelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CdCancelBtn.Font = Enum.Font.GothamBold
CdCancelBtn.TextSize = 11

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
-- PAGE 1: HOP & EVENT (V6 - ALL HOP, DELAY CHUNG, REGION SG/US)
-- ==========================================
local hBtn, hSec, hRow, hInput = BuildHelpers(PageHop)

local AutoHuntToggleBtn = hBtn("", Color3.fromRGB(42, 54, 72), 30)
local HuntNowBtn = hBtn("Săn Sự Kiện Ngay (Bấm 1 Lần)", Color3.fromRGB(35, 175, 95), 30)
local AllHopToggleBtn = hBtn("", Color3.fromRGB(52, 46, 72), 29)
local NormalHopBtn = hBtn("Hop SV Ít Người (Dùng Delay Chung)", Color3.fromRGB(40, 115, 225), 28)

local HopDelayBox = hInput("Delay Hop chung (3-180s):", Config.HopDelay, 3, 180, function(v)
    Config.HopDelay = v
    SaveConfig()
end)

local regRow = hRow(26)
local function mkReg(txt, xs, xo)
    local b = Instance.new("TextButton", regRow)
    b.Size = UDim2.new(1/3, -2, 1, 0)
    b.Position = UDim2.new(xs, xo, 0, 0)
    b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Text = txt
    return b
end
local RegAllBtn = mkReg("Region: ALL", 0, 0)
local RegSgBtn  = mkReg("Ưu tiên SG", 1/3, 2)
local RegUsBtn  = mkReg("Ưu tiên US", 2/3, 3)

local ComboHopBtn = hBtn("", Color3.fromRGB(68, 56, 78), 26)
local MinPlayerBtn = hBtn("", Color3.fromRGB(50, 58, 76), 25)
local CopyLowJobBtn = hBtn("Copy JobId SV Ít Người Nhất", Color3.fromRGB(70, 95, 165), 25)

hInput("Tốc độ Tween (stud/s):", Config.TweenSpeed, 50, 1000, function(v) Config.TweenSpeed = v; SaveConfig() end)

local tRow = hRow(27)
local TweenBerryBtn = Instance.new("TextButton", tRow)
TweenBerryBtn.Size = UDim2.new(0.5, -2, 1, 0); TweenBerryBtn.BorderSizePixel = 0
TweenBerryBtn.TextColor3 = Color3.fromRGB(255, 255, 255); TweenBerryBtn.Font = Enum.Font.GothamBold; TweenBerryBtn.TextSize = 11
local TweenFruitBtn = Instance.new("TextButton", tRow)
TweenFruitBtn.Size = UDim2.new(0.5, -2, 1, 0); TweenFruitBtn.Position = UDim2.new(0.5, 2, 0, 0); TweenFruitBtn.BorderSizePixel = 0
TweenFruitBtn.TextColor3 = Color3.fromRGB(255, 255, 255); TweenFruitBtn.Font = Enum.Font.GothamBold; TweenFruitBtn.TextSize = 11

-- ==========================================
-- PAGE 2: COMBAT V6 (ƯU TIÊN SỬA SAU)
-- ==========================================
local cBtn, cSec, cRow, cInput = BuildHelpers(PageCombat)
cSec("--- AUTO ATTACK V6 (CƠ CHẾ CỘNG ĐỒNG / FALLBACK) ---", Color3.fromRGB(255, 195, 120))
local AutoAttackBtn = cBtn("", Color3.fromRGB(55, 42, 46), 29)

local mRow = cRow(26)
local function mkMode(txt, xs, xo)
    local b = Instance.new("TextButton", mRow)
    b.Size = UDim2.new(1/3, -2, 1, 0); b.Position = UDim2.new(xs, xo, 0, 0); b.BorderSizePixel = 0
    b.Font = Enum.Font.GothamBold; b.TextSize = 10; b.Text = txt; b.TextColor3 = Color3.fromRGB(255, 255, 255)
    return b
end
local ModeNormalBtn = mkMode("Normal", 0, 0)
local ModeFastBtn = mkMode("Fast", 1/3, 2)
local ModeSuperBtn = mkMode("Super Fast", 2/3, 3)

local AttackSpeedBox = cInput("Tốc độ đánh (1-35 hits/s):", Config.AttackSpeed, 1, 35, function(v) Config.AttackSpeed = v; SaveConfig() end)
local MeleeRangeBox = cInput("Tầm Melee (30-180 stud):", Config.MeleeRange, 30, 180, function(v) Config.MeleeRange = v; SaveConfig() end)
local GunRangeBox = cInput("Tầm Súng (60-450 stud):", Config.GunRange, 60, 450, function(v) Config.GunRange = v; SaveConfig() end)

local GunNoCDBtn = cBtn("", Color3.fromRGB(48, 38, 62), 27)
local DragonFixBtn = cBtn("", Color3.fromRGB(56, 46, 36), 27)
local AttackDebugBtn = cBtn("", Color3.fromRGB(42, 48, 64), 26)

cSec("--- HAKI / RACE V4 ---", Color3.fromRGB(160, 225, 255))
local BusoBtn = cBtn("", Color3.fromRGB(36, 44, 58), 26)
local KenBtn = cBtn("", Color3.fromRGB(36, 44, 58), 26)
local RaceV4Btn = cBtn("", Color3.fromRGB(44, 38, 60), 26)

-- ==========================================
-- PAGE 3: FPS BOOST NOEL & ESP
-- ==========================================
local eBtn, eSec = BuildHelpers(PageExtra)
eSec("--- GIẢM LAG NOEL (MẠNH) ---", Color3.fromRGB(140, 255, 190))
local RemoveFogBtn = eBtn("", Color3.fromRGB(36, 50, 48), 26)
local RemoveParticlesBtn = eBtn("", Color3.fromRGB(36, 50, 48), 26)
local FastTextureBtn = eBtn("", Color3.fromRGB(36, 50, 48), 26)

eSec("--- ESP (CACHE LITE) ---", Color3.fromRGB(120, 235, 245))
local ESPBtn = eBtn("", Color3.fromRGB(40, 48, 62), 26)
local ESPPlayerBtn = eBtn("", Color3.fromRGB(36, 46, 54), 26)
local ESPIslandBtn = eBtn("", Color3.fromRGB(38, 42, 60), 26)

eSec("--- HỆ THỐNG ---", Color3.fromRGB(240, 210, 130))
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
-- 5. COMBAT V6 (CƠ CHẾ CỘNG ĐỒNG / FALLBACK - ƯU TIÊN SỬA SAU)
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
local hitFormatIdx = 1
local function PerformAttackV6()
    local char = LocalPlayer.Character
    local tool = char and char:FindFirstChildOfClass("Tool")
    if not tool then return end

    local kind = DetectToolKind(tool)
    local range = (kind == "gun") and Config.GunRange or Config.MeleeRange
    local targets = CollectTargets(range)
    if #targets == 0 then return end

    local regAttack, regHit = GetNetRemotes()
    if Config.AttackDebugLog then
        print(string.format("[V6 Attack] tool=%s kind=%s targets=%d regAtk=%s regHit=%s", tool.Name, kind, #targets, tostring(regAttack ~= nil), tostring(regHit ~= nil)))
    end

    if regAttack then pcall(function() regAttack:FireServer(0) end) end
    if regHit then
        local primaryHead = targets[1][2]
        local parts = {}
        for i = 1, #targets do table.insert(parts, targets[i][2]) end
        local ok
        if hitFormatIdx == 1 then
            ok = pcall(function() regHit:FireServer(primaryHead, parts) end)
        elseif hitFormatIdx == 2 then
            ok = pcall(function() regHit:FireServer(primaryHead, targets) end)
        else
            ok = pcall(function() regHit:FireServer(parts, {}) end)
        end
        if not ok then hitFormatIdx = (hitFormatIdx % 3) + 1 end
    end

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
-- 6. ALL HOP & HOP TIMER (DELAY CHUNG, REGION SG/US)
-- ==========================================
local function CheckAnyEvent()
    local c = Lighting.ClockTime
    if c >= 6 and c < 17.8 then
        local sky = Lighting:FindFirstChildOfClass("Sky")
        local tex = sky and tostring(sky.MoonTextureId or "") or ""
        if string.find(tex, "9709149680") or string.find(tex, "9709149431") then
            return true, string.format("Full Moon %.1fh", c)
        end
    end
    if (workspace.DistributedGameTime or 0) >= 14400 then
        return true, string.format("SV %.1fh", workspace.DistributedGameTime / 3600)
    end
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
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
    end
    local locs = workspace:FindFirstChild("_WorldOrigin") and workspace._WorldOrigin:FindFirstChild("Locations")
    if (locs and locs:FindFirstChild("Mirage Island")) or workspace:FindFirstChild("Mirage Island") then
        return true, "Mirage Island"
    end
    local berryOk, berryMsg = ScanRareBerry(false)
    if berryOk then return true, berryMsg end
    local fruits = ScanSpawnedFruits()
    if #fruits > 0 then return true, "Trái: " .. fruits[1].name end
    return false, "Chưa thấy SK"
end

local HopState = {
    isHopping = false,
    backoff = 2,
    maxBackoff = 30,
    visited = {},

    -- Countdown controller (dùng chung cho mọi hop)
    timerActive = false,
    timerPaused = false,
    remaining = 0,
    pendingMaxPlayers = 10,
    pendingMode = "normal" -- "normal" | "hunt" | "allhop"
}

local function MarkVisited(id) if type(id) == "string" and id ~= "" then HopState.visited[id] = os.clock() end end
local function IsVisited(id)
    local t = HopState.visited[id]
    if not t then return false end
    if os.clock() - t > 300 then HopState.visited[id] = nil; return false end
    return true
end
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
local function MatchesRegionPreference(region)
    local r = string.lower(tostring(region or ""))
    if Config.RegionFilter == "SG" then
        return string.find(r, "singapore") ~= nil
    elseif Config.RegionFilter == "US" then
        return (string.find(r, "us") ~= nil or string.find(r, "united states") ~= nil or string.find(r, "miami") ~= nil or string.find(r, "dallas") ~= nil or string.find(r, "los angeles") ~= nil or string.find(r, "virginia") ~= nil)
    end
    return true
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
                local matchedReg = MatchesRegionPreference(region)
                if Config.RegionFilter == "ALL" or matchedReg then
                    table.insert(list, { jobId = jobId, count = count, region = region, priority = matchedReg and 1 or 2 })
                end
            end
        end
    end
    table.sort(list, function(a, b)
        if a.priority ~= b.priority then return a.priority < b.priority end
        return a.count < b.count
    end)
    return true, list
end

local function UpdateCountdownGUI()
    if not HopState.timerActive then
        CdLabel.Text = "Hop Timer: Đã hủy / Chờ"
        CdPauseBtn.Text = "Dừng"
        return
    end
    if HopState.timerPaused then
        CdLabel.Text = string.format("TẠM DỪNG (%ds)", math.max(0, math.ceil(HopState.remaining)))
        CdPauseBtn.Text = "Tiếp tục"
    else
        CdLabel.Text = string.format("Hop sau: %ds [%s]", math.max(0, math.ceil(HopState.remaining)), Config.RegionFilter)
        CdPauseBtn.Text = "Dừng"
    end
end

local function CancelHopCountdown(msg)
    HopState.timerActive = false
    HopState.timerPaused = false
    HopState.remaining = 0
    UpdateCountdownGUI()
    if msg then StatusLabel.Text = msg end
end

local function ExecuteServerHopNow(maxPlayersOverride)
    if HopState.isHopping then return end
    StopActiveTween()
    HopState.isHopping = true
    MarkVisited(game.JobId)

    local remotes = ReplicatedStorage:FindFirstChild("__ServerBrowser")
    if not remotes then
        StatusLabel.Text = "Thiếu __ServerBrowser"
        HopState.isHopping = false
        return
    end

    local maxAllowed = maxPlayersOverride or (Config.ComboLowEvent and 5) or 10
    local ok, res = GetSortedPublicCandidates(remotes, maxAllowed)
    if not ok then
        StatusLabel.Text = (res == "429") and ("429 -> backoff " .. HopState.backoff .. "s") or "Lỗi lấy SV"
        if res == "429" then HopState.backoff = math.min(HopState.maxBackoff, HopState.backoff * 2) end
        HopState.isHopping = false
        return
    end
    HopState.backoff = 2

    if #res == 0 then
        table.clear(HopState.visited)
        MarkVisited(game.JobId)
        StatusLabel.Text = "Hết SV hợp lệ, reset cache"
        HopState.isHopping = false
        return
    end

    for _ = 1, math.min(3, #res) do
        local chosen = res[math.random(1, math.min(4, #res))]
        MarkVisited(chosen.jobId)
        StatusLabel.Text = string.format("Hop %d/12 (%s)", chosen.count, chosen.region)
        local teleOk = pcall(function() remotes:InvokeServer("teleport", chosen.jobId) end)
        if not teleOk then pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, chosen.jobId) end) end
        task.wait(2.2)
    end
    HopState.isHopping = false
end

local function ScheduleHopCountdown(mode, maxPlayersOverride)
    HopState.pendingMode = mode or "normal"
    HopState.pendingMaxPlayers = maxPlayersOverride or (Config.ComboLowEvent and 5 or 10)
    HopState.remaining = math.clamp(tonumber(Config.HopDelay) or 12, 3, 180)
    HopState.timerActive = true
    HopState.timerPaused = false
    UpdateCountdownGUI()
    StatusLabel.Text = string.format("Đếm ngược %ds để Hop...", HopState.remaining)
end

local function HuntEventOnce()
    if Config.AllHopMode then
        ScheduleHopCountdown("allhop", Config.ComboLowEvent and 5 or 10)
        return
    end
    local matched, reason = CheckAnyEvent()
    local count = #Players:GetPlayers()
    local lowEnough = (not Config.ComboLowEvent) or (count <= 5)
    if matched and lowEnough then
        CancelHopCountdown()
        StatusLabel.Text = string.format("TRÚNG (%d ng): %s", count, reason)
        pcall(function() local s = Instance.new("Sound", workspace); s.SoundId = "rbxassetid://4590662766"; s.Volume = 2; s:Play() end)
    else
        StatusLabel.Text = (matched and not lowEnough) and string.format("Có SK (%d ng>5) -> Hop", count) or (reason .. " -> Hop")
        ScheduleHopCountdown("hunt", Config.ComboLowEvent and 5 or 10)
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
    AutoHuntToggleBtn.BackgroundColor3 = Config.AutoHuntEvent and Color3.fromRGB(35, 175, 110) or Color3.fromRGB(42, 54, 72)
    AutoHuntToggleBtn.Text = Config.AutoHuntEvent and "Săn SK Tự Động: ĐANG BẬT" or "Săn SK Tự Động: ĐANG TẮT"

    AllHopToggleBtn.BackgroundColor3 = Config.AllHopMode and Color3.fromRGB(175, 75, 205) or Color3.fromRGB(52, 46, 72)
    AllHopToggleBtn.Text = Config.AllHopMode and "All Hop (Bỏ điều kiện SK): ĐANG BẬT" or "All Hop (Bỏ điều kiện SK): ĐANG TẮT"

    RegAllBtn.BackgroundColor3 = (Config.RegionFilter == "ALL") and Color3.fromRGB(55, 115, 225) or Color3.fromRGB(36, 44, 58)
    RegSgBtn.BackgroundColor3  = (Config.RegionFilter == "SG")  and Color3.fromRGB(35, 165, 120) or Color3.fromRGB(36, 44, 58)
    RegUsBtn.BackgroundColor3  = (Config.RegionFilter == "US")  and Color3.fromRGB(215, 125, 45) or Color3.fromRGB(36, 44, 58)

    ComboHopBtn.BackgroundColor3 = Config.ComboLowEvent and Color3.fromRGB(215, 115, 30) or Color3.fromRGB(68, 56, 78)
    ComboHopBtn.Text = Config.ComboLowEvent and "SV Ít + SK (<=5): ĐANG BẬT" or "SV Ít + SK (<=5): ĐANG TẮT"
    MinPlayerBtn.Text = string.format("Số người tối thiểu: %d+ (Đổi 1/3)", Config.MinPlayers)

    TweenBerryBtn.BackgroundColor3 = Config.AutoTweenBerry and Color3.fromRGB(165, 65, 165) or Color3.fromRGB(45, 40, 58)
    TweenBerryBtn.Text = Config.AutoTweenBerry and "Tween Berry: BẬT" or "Tween Berry: TẮT"
    TweenFruitBtn.BackgroundColor3 = Config.AutoTweenFruit and Color3.fromRGB(220, 130, 30) or Color3.fromRGB(58, 46, 36)
    TweenFruitBtn.Text = Config.AutoTweenFruit and "Tween Trái: BẬT" or "Tween Trái: TẮT"

    AutoAttackBtn.BackgroundColor3 = Config.AutoAttack and Color3.fromRGB(205, 70, 70) or Color3.fromRGB(55, 42, 46)
    AutoAttackBtn.Text = Config.AutoAttack and "Auto Attack V6: ĐANG BẬT" or "Auto Attack V6: ĐANG TẮT"
    ModeNormalBtn.BackgroundColor3 = (Config.AttackMode == "Normal") and Color3.fromRGB(220, 95, 45) or Color3.fromRGB(38, 44, 58)
    ModeFastBtn.BackgroundColor3 = (Config.AttackMode == "Fast") and Color3.fromRGB(220, 95, 45) or Color3.fromRGB(38, 44, 58)
    ModeSuperBtn.BackgroundColor3 = (Config.AttackMode == "SuperFast") and Color3.fromRGB(220, 95, 45) or Color3.fromRGB(38, 44, 58)
    GunNoCDBtn.BackgroundColor3 = Config.GunNoCD and Color3.fromRGB(185, 65, 210) or Color3.fromRGB(48, 38, 62)
    GunNoCDBtn.Text = Config.GunNoCD and "Gun No-CD: ĐANG BẬT" or "Gun No-CD: ĐANG TẮT"
    DragonFixBtn.BackgroundColor3 = Config.DragonstormFix and Color3.fromRGB(230, 130, 35) or Color3.fromRGB(56, 46, 36)
    DragonFixBtn.Text = Config.DragonstormFix and "Dragonstorm Fix: ĐANG BẬT" or "Dragonstorm Fix: ĐANG TẮT"
    AttackDebugBtn.BackgroundColor3 = Config.AttackDebugLog and Color3.fromRGB(60, 130, 210) or Color3.fromRGB(42, 48, 64)
    AttackDebugBtn.Text = Config.AttackDebugLog and "Attack Debug Log: BẬT" or "Attack Debug Log: TẮT"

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

    ESPBtn.BackgroundColor3 = Config.ESPEnabled and Color3.fromRGB(30, 160, 180) or Color3.fromRGB(40, 48, 62)
    ESPBtn.Text = Config.ESPEnabled and "ESP SK/Boss: BẬT" or "ESP SK/Boss: TẮT"
    ESPPlayerBtn.BackgroundColor3 = Config.ESPPlayer and Color3.fromRGB(45, 165, 120) or Color3.fromRGB(36, 46, 54)
    ESPPlayerBtn.Text = Config.ESPPlayer and "ESP Player: BẬT" or "ESP Player: TẮT"
    ESPIslandBtn.BackgroundColor3 = Config.ESPIsland and Color3.fromRGB(95, 125, 225) or Color3.fromRGB(38, 42, 60)
    ESPIslandBtn.Text = Config.ESPIsland and "ESP Đảo: BẬT" or "ESP Đảo: TẮT"
    AntiAFKBtn.BackgroundColor3 = Config.AntiAFK and Color3.fromRGB(50, 125, 195) or Color3.fromRGB(38, 46, 58)
    AntiAFKBtn.Text = Config.AntiAFK and "Anti-AFK: BẬT" or "Anti-AFK: TẮT"
end
RefreshUI()
UpdateCountdownGUI()

-- Events Hop & Countdown
AutoHuntToggleBtn.MouseButton1Click:Connect(function()
    Config.AutoHuntEvent = not Config.AutoHuntEvent
    SaveConfig()
    RefreshUI()
    if Config.AutoHuntEvent then
        ScheduleHopCountdown("hunt", Config.ComboLowEvent and 5 or 10)
    else
        CancelHopCountdown("Đã tắt Săn SK Tự Động")
    end
end)

AllHopToggleBtn.MouseButton1Click:Connect(function()
    Config.AllHopMode = not Config.AllHopMode
    SaveConfig()
    RefreshUI()
    if Config.AllHopMode then
        ScheduleHopCountdown("allhop", Config.ComboLowEvent and 5 or 10)
    else
        CancelHopCountdown("Đã tắt All Hop")
    end
end)

HuntNowBtn.MouseButton1Click:Connect(function() task.spawn(HuntEventOnce) end)
NormalHopBtn.MouseButton1Click:Connect(function() ScheduleHopCountdown("normal", 5) end)

RegAllBtn.MouseButton1Click:Connect(function() Config.RegionFilter = "ALL"; SaveConfig(); RefreshUI(); UpdateCountdownGUI() end)
RegSgBtn.MouseButton1Click:Connect(function()  Config.RegionFilter = "SG";  SaveConfig(); RefreshUI(); UpdateCountdownGUI() end)
RegUsBtn.MouseButton1Click:Connect(function()  Config.RegionFilter = "US";  SaveConfig(); RefreshUI(); UpdateCountdownGUI() end)

ComboHopBtn.MouseButton1Click:Connect(function() Config.ComboLowEvent = not Config.ComboLowEvent; SaveConfig(); RefreshUI() end)
MinPlayerBtn.MouseButton1Click:Connect(function() Config.MinPlayers = (Config.MinPlayers == 1) and 3 or 1; SaveConfig(); RefreshUI() end)
CopyLowJobBtn.MouseButton1Click:Connect(function()
    local rem = ReplicatedStorage:FindFirstChild("__ServerBrowser")
    if not rem then StatusLabel.Text = "Thiếu __ServerBrowser"; return end
    local ok, c = GetSortedPublicCandidates(rem, 5)
    if ok and #c > 0 then CopyToClipboard(c[1].jobId); StatusLabel.Text = string.format("Copy %d ng (%s)", c[1].count, c[1].region) else StatusLabel.Text = "Không có SV" end
end)

CdPauseBtn.MouseButton1Click:Connect(function()
    if not HopState.timerActive then
        ScheduleHopCountdown(Config.AllHopMode and "allhop" or "normal", Config.ComboLowEvent and 5 or 10)
        return
    end
    HopState.timerPaused = not HopState.timerPaused
    UpdateCountdownGUI()
end)

CdCancelBtn.MouseButton1Click:Connect(function()
    CancelHopCountdown("Đã hủy Hop")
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
AttackDebugBtn.MouseButton1Click:Connect(function() Config.AttackDebugLog = not Config.AttackDebugLog; SaveConfig(); RefreshUI() end)

BusoBtn.MouseButton1Click:Connect(function() Config.AutoBuso = not Config.AutoBuso; SaveConfig(); RefreshUI() end)
KenBtn.MouseButton1Click:Connect(function() Config.AutoObservation = not Config.AutoObservation; SaveConfig(); RefreshUI() end)
RaceV4Btn.MouseButton1Click:Connect(function() Config.AutoRaceV4 = not Config.AutoRaceV4; SaveConfig(); RefreshUI() end)

RemoveFogBtn.MouseButton1Click:Connect(function() Config.RemoveFog = not Config.RemoveFog; SaveConfig(); RefreshUI(); ApplyRemoveFog(Config.RemoveFog) end)
RemoveParticlesBtn.MouseButton1Click:Connect(function() Config.RemoveParticles = not Config.RemoveParticles; SaveConfig(); RefreshUI(); if Config.RemoveParticles then task.spawn(function() ApplyRemoveParticles(true) end) end end)
FastTextureBtn.MouseButton1Click:Connect(function() Config.FastTexture = not Config.FastTexture; SaveConfig(); RefreshUI(); if Config.FastTexture then task.spawn(function() ApplyFastTexture(true) end) end end)

ESPBtn.MouseButton1Click:Connect(function() Config.ESPEnabled = not Config.ESPEnabled; SaveConfig(); RefreshUI(); RefreshESP() end)
ESPPlayerBtn.MouseButton1Click:Connect(function() Config.ESPPlayer = not Config.ESPPlayer; SaveConfig(); RefreshUI(); RefreshESP() end)
ESPIslandBtn.MouseButton1Click:Connect(function() Config.ESPIsland = not Config.ESPIsland; SaveConfig(); RefreshUI(); RefreshESP() end)
AntiAFKBtn.MouseButton1Click:Connect(function() Config.AntiAFK = not Config.AntiAFK; SaveConfig(); RefreshUI() end)

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    TabBar.Visible = not minimized
    if minimized then PageHop.Visible = false; PageCombat.Visible = false; PageExtra.Visible = false; StatusLabel.Visible = false
    else SetTab(activeTab); StatusLabel.Visible = true end
    MainFrame.Size = minimized and UDim2.new(0, 316, 0, 32) or UDim2.new(0, 316, 0, 515)
    MinBtn.Text = minimized and "+" or "-"
end)

-- ==========================================
-- 8. VÒNG LẶP V6
-- ==========================================
LocalPlayer.Idled:Connect(function()
    if Config.AntiAFK then pcall(function() VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame); task.wait(0.2); VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame) end) end
end)

-- Countdown & Auto Hunt / All Hop loop
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if HopState.timerActive then
            if not HopState.timerPaused then
                HopState.remaining -= 1
                UpdateCountdownGUI()
                if HopState.remaining <= 0 then
                    HopState.timerActive = false
                    UpdateCountdownGUI()
                    if HopState.pendingMode == "hunt" and not Config.AllHopMode then
                        local matched, reason = CheckAnyEvent()
                        local count = #Players:GetPlayers()
                        local lowEnough = (not Config.ComboLowEvent) or (count <= 5)
                        if matched and lowEnough then
                            StatusLabel.Text = string.format("TRÚNG (%d ng): %s", count, reason)
                            pcall(function() local s = Instance.new("Sound", workspace); s.SoundId = "rbxassetid://4590662766"; s.Volume = 2; s:Play() end)
                        else
                            task.spawn(ExecuteServerHopNow, HopState.pendingMaxPlayers)
                            if Config.AutoHuntEvent then
                                ScheduleHopCountdown("hunt", HopState.pendingMaxPlayers)
                            end
                        end
                    else
                        task.spawn(ExecuteServerHopNow, HopState.pendingMaxPlayers)
                        if Config.AllHopMode then
                            ScheduleHopCountdown("allhop", HopState.pendingMaxPlayers)
                        end
                    end
                end
            else
                UpdateCountdownGUI()
            end
        elseif Config.AutoHuntEvent or Config.AllHopMode then
            ScheduleHopCountdown(Config.AllHopMode and "allhop" or "hunt", Config.ComboLowEvent and 5 or 10)
        end
        task.wait(1)
    end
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
        if Config.AutoAttack then PerformAttackV6(); task.wait(1 / math.clamp(tonumber(Config.AttackSpeed) or 14, 1, 35))
        else task.wait(0.2) end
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
        task.wait(2)
    end
end)
