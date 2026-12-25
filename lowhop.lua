repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

-- ==========================================
-- 1. CẤU HÌNH & LƯU TRẠNG THÁI (AUTO EXECUTE)
-- ==========================================
local ConfigFile = "BF_EventHunter_V2.json"
local Config = {
    AutoHop         = false, -- Chế độ Auto Săn Sự Kiện (thường, max 10 người)
    ComboLowEvent   = false, -- Chế độ BÁ: Vừa ít người (<= 5) vừa có sự kiện
    AutoTweenBerry  = false, -- Tự động Tween tới Berry hiếm khi tìm thấy
    AutoTweenFruit  = false, -- Tự động Tween tới Trái ác quỷ (Fruit) khi tìm thấy
    ESPEnabled      = false, -- Bật/Tắt ESP (Fruit / Berry / Boss)
    TweenSpeed      = 280,   -- Tốc độ Tween (stud/s)
    NearFullMoon    = false, -- Chuẩn bị Full Moon (vẫn đang ban ngày)
    Server4Hours    = false, -- Server hoạt động > 4 tiếng (14400s - đã xác nhận)
    BigBosses       = false, -- rip_indra, Katakuri, Dough King, Tyrant
    MirageIsland    = false, -- Đảo Bí Ẩn (Mirage Island)
    RareHaki        = false, -- Haki Hiếm (Trắng / Hồng / Đỏ)
    RareBerry       = false, -- Berry Hiếm (Hồng / Đỏ / Trắng)
    HasFruit        = false, -- Server có Trái ác quỷ spawn trên map
    MinPlayers      = 1      -- Cho phép SV công khai từ 1 người trở lên (bấm nút để đổi 1/3)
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

local function SaveConfig()
    if writefile then
        pcall(function() writefile(ConfigFile, HttpService:JSONEncode(Config)) end)
    end
end

-- ==========================================
-- 2. GIAO DIỆN GỌN ĐẸP (UI V2.3)
-- ==========================================
if CoreGui:FindFirstChild("BFEventHopGUI") then
    CoreGui.BFEventHopGUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui", CoreGui)
ScreenGui.Name = "BFEventHopGUI"

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 300, 0, 558)
MainFrame.Position = UDim2.new(0.5, -150, 0.04, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local Stroke = Instance.new("UIStroke", MainFrame)
Stroke.Color = Color3.fromRGB(45, 55, 75)
Stroke.Thickness = 1

local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, -40, 0, 34)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "BF Low Hop & Săn Sự Kiện V2.3"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left

local MinBtn = Instance.new("TextButton", MainFrame)
MinBtn.Size = UDim2.new(0, 24, 0, 24)
MinBtn.Position = UDim2.new(1, -30, 0, 5)
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 52, 65)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local Content = Instance.new("Frame", MainFrame)
Content.Size = UDim2.new(1, 0, 1, -36)
Content.Position = UDim2.new(0, 0, 0, 36)
Content.BackgroundTransparency = 1

local NormalHopBtn = Instance.new("TextButton", Content)
NormalHopBtn.Size = UDim2.new(1, -20, 0, 30)
NormalHopBtn.Position = UDim2.new(0, 10, 0, 2)
NormalHopBtn.BackgroundColor3 = Color3.fromRGB(40, 115, 225)
NormalHopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
NormalHopBtn.Font = Enum.Font.GothamBold
NormalHopBtn.TextSize = 12
NormalHopBtn.Text = "Hop SV Ít Người Thường (1 Lần)"
Instance.new("UICorner", NormalHopBtn).CornerRadius = UDim.new(0, 7)

local ComboHopBtn = Instance.new("TextButton", Content)
ComboHopBtn.Size = UDim2.new(1, -20, 0, 30)
ComboHopBtn.Position = UDim2.new(0, 10, 0, 38)
ComboHopBtn.BackgroundColor3 = Config.ComboLowEvent and Color3.fromRGB(215, 115, 30) or Color3.fromRGB(68, 56, 78)
ComboHopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ComboHopBtn.Font = Enum.Font.GothamBold
ComboHopBtn.TextSize = 12
ComboHopBtn.Text = Config.ComboLowEvent and "SV Ít + Sự Kiện (<=5): ĐANG BẬT" or "SV Ít + Sự Kiện (<=5): ĐANG TẮT"
Instance.new("UICorner", ComboHopBtn).CornerRadius = UDim.new(0, 7)

local AutoHopBtn = Instance.new("TextButton", Content)
AutoHopBtn.Size = UDim2.new(1, -20, 0, 30)
AutoHopBtn.Position = UDim2.new(0, 10, 0, 74)
AutoHopBtn.BackgroundColor3 = Config.AutoHop and Color3.fromRGB(35, 175, 95) or Color3.fromRGB(60, 66, 78)
AutoHopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
AutoHopBtn.Font = Enum.Font.GothamBold
AutoHopBtn.TextSize = 12
AutoHopBtn.Text = Config.AutoHop and "Auto Săn Sự Kiện: ĐANG BẬT" or "Auto Săn Sự Kiện: ĐANG TẮT"
Instance.new("UICorner", AutoHopBtn).CornerRadius = UDim.new(0, 7)

local MinPlayerBtn = Instance.new("TextButton", Content)
MinPlayerBtn.Size = UDim2.new(1, -20, 0, 26)
MinPlayerBtn.Position = UDim2.new(0, 10, 0, 110)
MinPlayerBtn.BackgroundColor3 = Color3.fromRGB(50, 58, 76)
MinPlayerBtn.TextColor3 = Color3.fromRGB(220, 235, 255)
MinPlayerBtn.Font = Enum.Font.GothamSemibold
MinPlayerBtn.TextSize = 11
MinPlayerBtn.Text = string.format("Số người tối thiểu: %d+ (Bấm để đổi 1/3)", Config.MinPlayers)
Instance.new("UICorner", MinPlayerBtn).CornerRadius = UDim.new(0, 6)

MinPlayerBtn.MouseButton1Click:Connect(function()
    Config.MinPlayers = (Config.MinPlayers == 1) and 3 or 1
    SaveConfig()
    MinPlayerBtn.Text = string.format("Số người tối thiểu: %d+ (Bấm để đổi 1/3)", Config.MinPlayers)
end)

-- Ô nhập chỉnh tốc độ Tween (mặc định 280 stud/s)
local SpeedRow = Instance.new("Frame", Content)
SpeedRow.Size = UDim2.new(1, -20, 0, 26)
SpeedRow.Position = UDim2.new(0, 10, 0, 142)
SpeedRow.BackgroundColor3 = Color3.fromRGB(28, 34, 46)
Instance.new("UICorner", SpeedRow).CornerRadius = UDim.new(0, 6)

local SpeedLabel = Instance.new("TextLabel", SpeedRow)
SpeedLabel.Size = UDim2.new(0, 150, 1, 0)
SpeedLabel.Position = UDim2.new(0, 8, 0, 0)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Text = "Tốc độ Tween (stud/s):"
SpeedLabel.TextColor3 = Color3.fromRGB(210, 225, 245)
SpeedLabel.Font = Enum.Font.GothamSemibold
SpeedLabel.TextSize = 11
SpeedLabel.TextXAlignment = Enum.TextXAlignment.Left

local SpeedBox = Instance.new("TextBox", SpeedRow)
SpeedBox.Size = UDim2.new(0, 68, 0, 20)
SpeedBox.Position = UDim2.new(1, -74, 0.5, -10)
SpeedBox.BackgroundColor3 = Color3.fromRGB(45, 55, 75)
SpeedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedBox.Font = Enum.Font.GothamBold
SpeedBox.TextSize = 11
SpeedBox.Text = tostring(Config.TweenSpeed)
SpeedBox.ClearTextOnFocus = false
Instance.new("UICorner", SpeedBox).CornerRadius = UDim.new(0, 4)

-- Hàng nút Tween Berry & Tween Fruit
local TweenBerryBtn = Instance.new("TextButton", Content)
TweenBerryBtn.Size = UDim2.new(0.5, -13, 0, 28)
TweenBerryBtn.Position = UDim2.new(0, 10, 0, 174)
TweenBerryBtn.BackgroundColor3 = Config.AutoTweenBerry and Color3.fromRGB(165, 65, 165) or Color3.fromRGB(45, 40, 58)
TweenBerryBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TweenBerryBtn.Font = Enum.Font.GothamBold
TweenBerryBtn.TextSize = 11
TweenBerryBtn.Text = Config.AutoTweenBerry and "Tween Berry: BẬT" or "Tween Berry: TẮT"
Instance.new("UICorner", TweenBerryBtn).CornerRadius = UDim.new(0, 6)

local TweenFruitBtn = Instance.new("TextButton", Content)
TweenFruitBtn.Size = UDim2.new(0.5, -13, 0, 28)
TweenFruitBtn.Position = UDim2.new(0.5, 3, 0, 174)
TweenFruitBtn.BackgroundColor3 = Config.AutoTweenFruit and Color3.fromRGB(220, 130, 30) or Color3.fromRGB(58, 46, 36)
TweenFruitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TweenFruitBtn.Font = Enum.Font.GothamBold
TweenFruitBtn.TextSize = 11
TweenFruitBtn.Text = Config.AutoTweenFruit and "Tween Trái: BẬT" or "Tween Trái: TẮT"
Instance.new("UICorner", TweenFruitBtn).CornerRadius = UDim.new(0, 6)

-- Nút ESP
local ESPBtn = Instance.new("TextButton", Content)
ESPBtn.Size = UDim2.new(1, -20, 0, 26)
ESPBtn.Position = UDim2.new(0, 10, 0, 208)
ESPBtn.BackgroundColor3 = Config.ESPEnabled and Color3.fromRGB(30, 160, 180) or Color3.fromRGB(40, 48, 62)
ESPBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ESPBtn.Font = Enum.Font.GothamBold
ESPBtn.TextSize = 11
ESPBtn.Text = Config.ESPEnabled and "ESP (Trái / Berry / Boss): ĐANG BẬT" or "ESP (Trái / Berry / Boss): ĐANG TẮT"
Instance.new("UICorner", ESPBtn).CornerRadius = UDim.new(0, 6)

local StatusLabel = Instance.new("TextLabel", Content)
StatusLabel.Size = UDim2.new(1, -20, 0, 20)
StatusLabel.Position = UDim2.new(0, 10, 0, 240)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Tick điều kiện muốn săn bên dưới:"
StatusLabel.TextColor3 = Color3.fromRGB(150, 240, 185)
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextSize = 11
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.TextTruncate = Enum.TextTruncate.AtEnd

local ToggleList = {
    {label = "Chuẩn bị Full Moon (Đang sáng)",      key = "NearFullMoon"},
    {label = "Server hơn 4 tiếng (>4h)",            key = "Server4Hours"},
    {label = "Boss Lớn (Indra/Kata/Dough/Tyrant)",  key = "BigBosses"},
    {label = "Đảo Bí Ẩn (Mirage Island)",           key = "MirageIsland"},
    {label = "Haki Hiếm (Trắng / Hồng / Đỏ)",       key = "RareHaki"},
    {label = "Berry Hiếm (Hồng / Đỏ / Trắng)",      key = "RareBerry"},
    {label = "Server có Trái Ác Quỷ (Fruit)",       key = "HasFruit"}
}

for i, item in ipairs(ToggleList) do
    local btn = Instance.new("TextButton", Content)
    btn.Size = UDim2.new(1, -20, 0, 28)
    btn.Position = UDim2.new(0, 10, 0, 264 + (i - 1) * 32)
    btn.BackgroundColor3 = Config[item.key] and Color3.fromRGB(40, 140, 100) or Color3.fromRGB(30, 35, 45)
    btn.TextColor3 = Config[item.key] and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(185, 190, 200)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 11
    btn.Text = (Config[item.key] and "[✓] " or "[  ] ") .. item.label
    btn.TextXAlignment = Enum.TextXAlignment.Left
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local pad = Instance.new("UIPadding", btn)
    pad.PaddingLeft = UDim.new(0, 10)

    btn.MouseButton1Click:Connect(function()
        Config[item.key] = not Config[item.key]
        SaveConfig()
        btn.BackgroundColor3 = Config[item.key] and Color3.fromRGB(40, 140, 100) or Color3.fromRGB(30, 35, 45)
        btn.TextColor3 = Config[item.key] and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(185, 190, 200)
        btn.Text = (Config[item.key] and "[✓] " or "[  ] ") .. item.label
    end)
end

-- ==========================================
-- 3. HỆ THỐNG TWEEN (BERRY & TRÁI ÁC QUỶ) + ESP
-- ==========================================
local ActiveTween = nil
local lastBerryScan = 0
local cachedBerryMatched = false
local cachedBerryMsg = ""
local cachedBerryTarget = nil

local function GetWorldPositionFromObj(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then
        return obj.Position
    elseif obj:IsA("Model") then
        local part = obj.PrimaryPart or obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart", true)
        return part and part.Position or nil
    elseif obj:IsA("Tool") then
        local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart", true)
        return handle and handle.Position or nil
    elseif obj:IsA("StringValue") and obj.Parent then
        return GetWorldPositionFromObj(obj.Parent)
    end
    return nil
end

local function StopActiveTween()
    if ActiveTween then
        pcall(function() ActiveTween:Cancel() end)
        ActiveTween = nil
    end
end

local function TweenToPosition(targetPos)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return false, "Không thấy HumanoidRootPart" end

    StopActiveTween()
    local speed = math.clamp(tonumber(Config.TweenSpeed) or 280, 50, 1000)
    local dest = targetPos + Vector3.new(0, 4, 0)
    local dist = (hrp.Position - dest).Magnitude
    local duration = math.clamp(dist / speed, 0.25, 180)

    local info = TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
    ActiveTween = TweenService:Create(hrp, info, { CFrame = CFrame.new(dest) })
    ActiveTween:Play()
    return true, string.format("Tween %.0fm @ %d stud/s", dist, speed)
end

local function ScanRareBerry(force)
    local now = os.clock()
    if not force and (now - lastBerryScan < 6) then
        return cachedBerryMatched, cachedBerryMsg, cachedBerryTarget
    end
    lastBerryScan = now

    local rareBerries = { "pink pig", "red cherry", "white cloud" }
    local roots = {
        workspace:FindFirstChild("Map"),
        workspace:FindFirstChild("_WorldOrigin")
    }

    for _, root in ipairs(roots) do
        if root then
            for _, obj in ipairs(root:GetDescendants()) do
                if obj:IsA("StringValue") then
                    local val = string.lower(obj.Value)
                    for _, b in ipairs(rareBerries) do
                        if string.find(val, b) then
                            cachedBerryMatched = true
                            cachedBerryMsg = "Có Berry Hiếm: " .. obj.Value
                            cachedBerryTarget = obj
                            return true, cachedBerryMsg, cachedBerryTarget
                        end
                    end
                end
            end
        end
    end

    cachedBerryMatched = false
    cachedBerryMsg = ""
    cachedBerryTarget = nil
    return false, "", nil
end

local function ScanSpawnedFruits()
    local fruits = {}
    for _, obj in ipairs(workspace:GetChildren()) do
        if (obj:IsA("Tool") or obj:IsA("Model")) and string.find(string.lower(obj.Name), "fruit") then
            local pos = GetWorldPositionFromObj(obj)
            if pos then
                table.insert(fruits, { obj = obj, name = obj.Name, pos = pos })
            end
        end
    end
    return fruits
end

-- Quản lý ESP (BillboardGui)
local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "BFEventHunter_ESP"
ESPFolder.Parent = CoreGui

local function ClearESP()
    for _, child in ipairs(ESPFolder:GetChildren()) do
        child:Destroy()
    end
end

local function AddESPLabel(adornee, text, color)
    if not adornee then return end
    local bb = Instance.new("BillboardGui")
    bb.Size = UDim2.new(0, 140, 0, 26)
    bb.StudsOffset = Vector3.new(0, 3.5, 0)
    bb.AlwaysOnTop = true
    bb.Adornee = adornee
    bb.Parent = ESPFolder

    local lbl = Instance.new("TextLabel", bb)
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = color
    lbl.TextStrokeTransparency = 0.2
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
end

local function RefreshESP()
    ClearESP()
    if not Config.ESPEnabled then return end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    -- ESP Trái Ác Quỷ
    for _, f in ipairs(ScanSpawnedFruits()) do
        local dist = hrp and math.floor((hrp.Position - f.pos).Magnitude) or 0
        local adornee = f.obj:FindFirstChild("Handle") or f.obj:FindFirstChildWhichIsA("BasePart", true)
        AddESPLabel(adornee, string.format("[TRÁI] %s (%dm)", f.name, dist), Color3.fromRGB(255, 200, 70))
    end

    -- ESP Berry Hiếm
    local bOk, bMsg, bTarget = ScanRareBerry(false)
    if bOk and bTarget then
        local bPos = GetWorldPositionFromObj(bTarget)
        local adornee = (bTarget:IsA("StringValue") and bTarget.Parent and (bTarget.Parent:IsA("BasePart") and bTarget.Parent or bTarget.Parent:FindFirstChildWhichIsA("BasePart", true))) or nil
        if adornee and bPos then
            local dist = hrp and math.floor((hrp.Position - bPos).Magnitude) or 0
            AddESPLabel(adornee, string.format("[BERRY] %s (%dm)", bTarget.Value, dist), Color3.fromRGB(255, 110, 230))
        end
    end

    -- ESP Boss Lớn
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        local targets = { "rip_indra", "cake prince", "dough king", "tyrant of the skies" }
        for _, obj in ipairs(enemies:GetChildren()) do
            local name = string.lower(obj.Name)
            for _, kw in ipairs(targets) do
                if string.find(name, kw) then
                    local hum = obj:FindFirstChildOfClass("Humanoid")
                    local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart", true)
                    if hum and hum.Health > 0 and root then
                        local dist = hrp and math.floor((hrp.Position - root.Position).Magnitude) or 0
                        AddESPLabel(root, string.format("[BOSS] %s (%dm)", obj.Name, dist), Color3.fromRGB(255, 85, 85))
                    end
                    break
                end
            end
        end
    end
end

-- ==========================================
-- 4. BỘ KIỂM TRA 7 ĐIỀU KIỆN SỰ KIỆN
-- ==========================================
local function CheckNearFullMoon()
    local clock = Lighting.ClockTime
    if clock < 6 or clock >= 17.8 then return false end
    local sky = Lighting:FindFirstChildOfClass("Sky")
    local tex = sky and tostring(sky.MoonTextureId or "") or ""
    if string.find(tex, "9709149680") or string.find(tex, "9709149431") then
        return true, string.format("Chuẩn bị Full Moon (%.1fh)", clock)
    end
    return false
end

local function CheckServer4Hours()
    local uptime = workspace.DistributedGameTime
    if type(uptime) == "number" and uptime >= 14400 then
        return true, string.format("Server đã mở %.1f tiếng", uptime / 3600)
    end
    return false
end

local function CheckBigBosses()
    local targets = { "rip_indra", "cake prince", "dough king", "tyrant of the skies" }
    local enemies = workspace:FindFirstChild("Enemies")
    if enemies then
        for _, obj in ipairs(enemies:GetChildren()) do
            local name = string.lower(obj.Name)
            for _, kw in ipairs(targets) do
                if string.find(name, kw) then
                    local hum = obj:FindFirstChildOfClass("Humanoid")
                    if hum and hum.Health > 0 then
                        return true, "Có Boss: " .. obj.Name
                    end
                end
            end
        end
    end
    return false
end

local function CheckMirageIsland()
    local origin = workspace:FindFirstChild("_WorldOrigin")
    local locs = origin and origin:FindFirstChild("Locations")
    if locs and locs:FindFirstChild("Mirage Island") then
        return true, "Có Đảo Bí Ẩn (Mirage Island)"
    end
    if workspace:FindFirstChild("Mirage Island") then
        return true, "Có Đảo Bí Ẩn (Mirage Island)"
    end
    return false
end

local function CheckRareHaki()
    local npc = workspace:FindFirstChild("Master of Auras", true) or ReplicatedStorage:FindFirstChild("Master of Auras", true)
    if not npc then return false end

    for _, desc in ipairs(npc:GetDescendants()) do
        local n = string.lower(desc.Name)
        if string.find(n, "snow white") or string.find(n, "winter sky") or string.find(n, "pure red") then
            return true, "Có Haki Hiếm: " .. desc.Name
        end
    end
    return false
end

local function CheckRareBerry()
    local matched, msg = ScanRareBerry(false)
    return matched, msg
end

local function CheckHasFruit()
    local fruits = ScanSpawnedFruits()
    if #fruits > 0 then
        return true, "Có Trái: " .. fruits[1].name
    end
    return false
end

local function EvaluateServer()
    local checks = {
        {enabled = Config.NearFullMoon, fn = CheckNearFullMoon},
        {enabled = Config.Server4Hours, fn = CheckServer4Hours},
        {enabled = Config.BigBosses,    fn = CheckBigBosses},
        {enabled = Config.MirageIsland, fn = CheckMirageIsland},
        {enabled = Config.RareHaki,     fn = CheckRareHaki},
        {enabled = Config.RareBerry,    fn = CheckRareBerry},
        {enabled = Config.HasFruit,     fn = CheckHasFruit}
    }

    local hasAny = false
    for _, c in ipairs(checks) do
        if c.enabled then
            hasAny = true
            local matched, msg = c.fn()
            if matched then return true, msg end
        end
    end
    return false, hasAny and "Không có mục tiêu" or "Chưa tick điều kiện nào!"
end

-- ==========================================
-- 5. LOGIC HOP SERVER QUA __ServerBrowser (BACKOFF 429 + LỌC VIP)
-- ==========================================
local HopState = {
    isHopping = false,
    backoff = 2,
    maxBackoff = 30,
    nextAllowedAt = 0,
    visited = {}
}

local function MarkVisited(jobId)
    if type(jobId) == "string" and jobId ~= "" then
        HopState.visited[jobId] = os.clock()
    end
end

local function IsVisited(jobId)
    local t = HopState.visited[jobId]
    if not t then return false end
    if os.clock() - t > 300 then
        HopState.visited[jobId] = nil
        return false
    end
    return true
end

local function IsValidPublicJobId(jobId)
    if type(jobId) ~= "string" then return false end
    if jobId == "" or jobId == game.JobId then return false end
    local low = string.lower(jobId)
    if string.find(low, "vip") or string.find(low, "private") or string.find(low, "reserved") then
        return false
    end
    return #jobId >= 16
end

local function ExtractServerCount(info)
    local preferredKeys = { "Playing", "playing", "PlayerCount", "playerCount", "Count", "count", "Players", "players" }
    for _, k in ipairs(preferredKeys) do
        local v = info[k]
        if type(v) == "number" and v >= 1 and v <= 12 then
            return v
        end
    end
    return nil
end

local function IsPrivateServerEntry(info)
    if info.VipServerId or info.vipServerId or info.PrivateServerId or info.privateServerId then
        return true
    end
    if info.IsVip == true or info.isVip == true or info.Private == true or info.private == true then
        return true
    end
    local access = tostring(info.Access or info.access or info.Type or info.type or ""):lower()
    if string.find(access, "vip") or string.find(access, "private") then
        return true
    end
    return false
end

local function FetchPublicServersFromRemote(remotes)
    local calls = {
        function() return remotes:InvokeServer("list", 1) end,
        function() return remotes:InvokeServer("list") end
    }
    for _, fn in ipairs(calls) do
        local ok, res = pcall(fn)
        if ok and type(res) == "table" then
            return true, res
        end
        if not ok and type(res) == "string" and string.find(res, "429") then
            return false, "429"
        end
    end
    return false, "fetch_failed"
end

local function ExecuteServerHop(maxPlayersOverride)
    if HopState.isHopping then return end
    local now = os.clock()
    if now < HopState.nextAllowedAt then
        local waitLeft = math.ceil(HopState.nextAllowedAt - now)
        StatusLabel.Text = string.format("Rate-limit/Cooldown: chờ %ds...", waitLeft)
        return
    end

    StopActiveTween()
    HopState.isHopping = true
    MarkVisited(game.JobId)

    local remotes = ReplicatedStorage:FindFirstChild("__ServerBrowser")
    if not remotes then
        StatusLabel.Text = "Lỗi: Không thấy __ServerBrowser!"
        HopState.nextAllowedAt = os.clock() + 5
        HopState.isHopping = false
        return
    end

    StatusLabel.Text = "Đang lấy danh sách SV công khai..."
    StatusLabel.TextColor3 = Color3.fromRGB(255, 220, 110)

    local ok, rawListOrErr = FetchPublicServersFromRemote(remotes)
    if not ok then
        if rawListOrErr == "429" then
            StatusLabel.Text = string.format("Dính 429! Backoff %ds...", HopState.backoff)
            HopState.nextAllowedAt = os.clock() + HopState.backoff
            HopState.backoff = math.min(HopState.maxBackoff, HopState.backoff * 2)
        else
            StatusLabel.Text = "Lỗi lấy danh sách SV, thử lại sau 3s..."
            HopState.nextAllowedAt = os.clock() + 3
        end
        HopState.isHopping = false
        return
    end

    HopState.backoff = 2

    local candidates = {}
    local minPlayers = math.max(1, tonumber(Config.MinPlayers) or 1)
    local maxAllowed = maxPlayersOverride or (Config.ComboLowEvent and 5) or (Config.AutoHop and 10 or 5)

    for key, info in pairs(rawListOrErr) do
        if type(info) == "table" and not IsPrivateServerEntry(info) then
            local jobId = info.JobId or info.jobId or info.id or info.ServerId
                or (type(key) == "string" and key or nil)
            local count = ExtractServerCount(info)
            local maxPlayers = tonumber(info.MaxPlayers or info.maxPlayers) or 12
            local region = tostring(info.Region or info.region or info.Location or info.Name or "Unknown")

            if IsValidPublicJobId(jobId)
                and not IsVisited(jobId)
                and count
                and count >= minPlayers
                and count < maxPlayers
                and count <= maxAllowed then
                table.insert(candidates, {
                    jobId = jobId,
                    count = count,
                    region = region,
                    isNear = (string.find(region, "Singapore") or string.find(region, "Hong Kong") or string.find(region, "Tokyo")) ~= nil
                })
            end
        end
    end

    table.sort(candidates, function(a, b)
        if a.count ~= b.count then return a.count < b.count end
        if a.isNear ~= b.isNear then return a.isNear end
        return false
    end)

    if #candidates == 0 then
        table.clear(HopState.visited)
        MarkVisited(game.JobId)
        StatusLabel.Text = string.format("Hết SV <=%d người, reset & chờ 3s...", maxAllowed)
        HopState.nextAllowedAt = os.clock() + 3
        HopState.isHopping = false
        return
    end

    local poolSize = math.min(4, #candidates)
    for _ = 1, math.min(3, poolSize) do
        local chosen = candidates[math.random(1, poolSize)]
        MarkVisited(chosen.jobId)
        StatusLabel.Text = string.format("Vào SV: %d/12 (%s)...", chosen.count, chosen.region)

        local teleOk, teleErr = pcall(function()
            remotes:InvokeServer("teleport", chosen.jobId)
        end)

        if not teleOk then
            pcall(function()
                TeleportService:TeleportToPlaceInstance(game.PlaceId, chosen.jobId)
            end)
            if type(teleErr) == "string" and string.find(teleErr, "429") then
                HopState.nextAllowedAt = os.clock() + HopState.backoff
                HopState.backoff = math.min(HopState.maxBackoff, HopState.backoff * 2)
                break
            end
        end

        task.wait(2.5)
    end

    HopState.nextAllowedAt = os.clock() + 2
    HopState.isHopping = false
end

-- ==========================================
-- 6. SỰ KIỆN NÚT BẤM & VÒNG LẶP SĂN TỰ ĐỘNG / ESP
-- ==========================================
local function RefreshModeButtons()
    ComboHopBtn.BackgroundColor3 = Config.ComboLowEvent and Color3.fromRGB(215, 115, 30) or Color3.fromRGB(68, 56, 78)
    ComboHopBtn.Text = Config.ComboLowEvent and "SV Ít + Sự Kiện (<=5): ĐANG BẬT" or "SV Ít + Sự Kiện (<=5): ĐANG TẮT"

    AutoHopBtn.BackgroundColor3 = Config.AutoHop and Color3.fromRGB(35, 175, 95) or Color3.fromRGB(60, 66, 78)
    AutoHopBtn.Text = Config.AutoHop and "Auto Săn Sự Kiện: ĐANG BẬT" or "Auto Săn Sự Kiện: ĐANG TẮT"

    TweenBerryBtn.BackgroundColor3 = Config.AutoTweenBerry and Color3.fromRGB(165, 65, 165) or Color3.fromRGB(45, 40, 58)
    TweenBerryBtn.Text = Config.AutoTweenBerry and "Tween Berry: BẬT" or "Tween Berry: TẮT"

    TweenFruitBtn.BackgroundColor3 = Config.AutoTweenFruit and Color3.fromRGB(220, 130, 30) or Color3.fromRGB(58, 46, 36)
    TweenFruitBtn.Text = Config.AutoTweenFruit and "Tween Trái: BẬT" or "Tween Trái: TẮT"

    ESPBtn.BackgroundColor3 = Config.ESPEnabled and Color3.fromRGB(30, 160, 180) or Color3.fromRGB(40, 48, 62)
    ESPBtn.Text = Config.ESPEnabled and "ESP (Trái / Berry / Boss): ĐANG BẬT" or "ESP (Trái / Berry / Boss): ĐANG TẮT"
end

SpeedBox.FocusLost:Connect(function()
    local val = tonumber(SpeedBox.Text)
    if val then
        Config.TweenSpeed = math.clamp(math.floor(val), 50, 1000)
        SaveConfig()
        StatusLabel.Text = string.format("Đã chỉnh tốc độ Tween: %d stud/s", Config.TweenSpeed)
        StatusLabel.TextColor3 = Color3.fromRGB(150, 240, 185)
    end
    SpeedBox.Text = tostring(Config.TweenSpeed)
end)

NormalHopBtn.MouseButton1Click:Connect(function()
    Config.AutoHop = false
    Config.ComboLowEvent = false
    SaveConfig()
    RefreshModeButtons()
    ExecuteServerHop(5)
end)

ComboHopBtn.MouseButton1Click:Connect(function()
    Config.ComboLowEvent = not Config.ComboLowEvent
    if Config.ComboLowEvent then
        Config.AutoHop = false
    end
    SaveConfig()
    RefreshModeButtons()
    if not Config.ComboLowEvent then
        StatusLabel.Text = "Đã tắt chế độ SV Ít + Sự Kiện."
        StatusLabel.TextColor3 = Color3.fromRGB(185, 190, 200)
    end
end)

AutoHopBtn.MouseButton1Click:Connect(function()
    Config.AutoHop = not Config.AutoHop
    if Config.AutoHop then
        Config.ComboLowEvent = false
    end
    SaveConfig()
    RefreshModeButtons()
    if not Config.AutoHop then
        StatusLabel.Text = "Đã tạm dừng tự động săn."
        StatusLabel.TextColor3 = Color3.fromRGB(185, 190, 200)
    end
end)

TweenBerryBtn.MouseButton1Click:Connect(function()
    Config.AutoTweenBerry = not Config.AutoTweenBerry
    SaveConfig()
    RefreshModeButtons()

    if Config.AutoTweenBerry then
        local matched, msg, targetObj = ScanRareBerry(true)
        if matched and targetObj then
            local pos = GetWorldPositionFromObj(targetObj)
            if pos then
                local _, tMsg = TweenToPosition(pos)
                StatusLabel.Text = msg .. " | " .. tMsg
                StatusLabel.TextColor3 = Color3.fromRGB(235, 150, 255)
            else
                StatusLabel.Text = msg .. " (không lấy được tọa độ)"
                StatusLabel.TextColor3 = Color3.fromRGB(255, 190, 100)
            end
        else
            StatusLabel.Text = "Chưa thấy Berry hiếm ở SV này."
            StatusLabel.TextColor3 = Color3.fromRGB(255, 190, 100)
        end
    else
        StopActiveTween()
        StatusLabel.Text = "Đã dừng Tween tới Berry."
        StatusLabel.TextColor3 = Color3.fromRGB(185, 190, 200)
    end
end)

TweenFruitBtn.MouseButton1Click:Connect(function()
    Config.AutoTweenFruit = not Config.AutoTweenFruit
    SaveConfig()
    RefreshModeButtons()

    if Config.AutoTweenFruit then
        local fruits = ScanSpawnedFruits()
        if #fruits > 0 then
            local _, tMsg = TweenToPosition(fruits[1].pos)
            StatusLabel.Text = "Trái: " .. fruits[1].name .. " | " .. tMsg
            StatusLabel.TextColor3 = Color3.fromRGB(255, 210, 110)
        else
            StatusLabel.Text = "Chưa thấy Trái ác quỷ nào trên map."
            StatusLabel.TextColor3 = Color3.fromRGB(255, 190, 100)
        end
    else
        StopActiveTween()
        StatusLabel.Text = "Đã dừng Tween tới Trái."
        StatusLabel.TextColor3 = Color3.fromRGB(185, 190, 200)
    end
end)

ESPBtn.MouseButton1Click:Connect(function()
    Config.ESPEnabled = not Config.ESPEnabled
    SaveConfig()
    RefreshModeButtons()
    RefreshESP()
    StatusLabel.Text = Config.ESPEnabled and "Đã bật ESP (Trái / Berry / Boss)." or "Đã tắt ESP."
    StatusLabel.TextColor3 = Color3.fromRGB(120, 225, 245)
end)

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    Content.Visible = not minimized
    MainFrame.Size = minimized and UDim2.new(0, 300, 0, 34) or UDim2.new(0, 300, 0, 558)
    MinBtn.Text = minimized and "+" or "-"
end)

-- Vòng lặp cập nhật ESP (mỗi 2.5s)
task.spawn(function()
    while ScreenGui and ScreenGui.Parent do
        if Config.ESPEnabled then
            pcall(RefreshESP)
        end
        task.wait(2.5)
    end
    ClearESP()
end)

-- Vòng lặp săn sự kiện tự động
task.spawn(function()
    task.wait(2.5)
    while ScreenGui and ScreenGui.Parent do
        if Config.ComboLowEvent or Config.AutoHop then
            local isCombo = Config.ComboLowEvent
            local matched, reason = EvaluateServer()
            local playerCount = #Players:GetPlayers()
            local lowEnough = (not isCombo) or (playerCount <= 5)

            if matched and lowEnough then
                Config.AutoHop = false
                Config.ComboLowEvent = false
                SaveConfig()
                RefreshModeButtons()
                AutoHopBtn.Text = "ĐÃ TÌM THẤY MỤC TIÊU!"
                StatusLabel.Text = string.format("TRÚNG (%d ng): %s", playerCount, reason)
                StatusLabel.TextColor3 = Color3.fromRGB(100, 255, 140)

                local lowerReason = string.lower(reason)
                if Config.AutoTweenBerry and string.find(lowerReason, "berry") then
                    local _, _, targetObj = ScanRareBerry(true)
                    local pos = GetWorldPositionFromObj(targetObj)
                    if pos then TweenToPosition(pos) end
                elseif Config.AutoTweenFruit and string.find(lowerReason, "trái") then
                    local fruits = ScanSpawnedFruits()
                    if #fruits > 0 then TweenToPosition(fruits[1].pos) end
                end

                pcall(function()
                    local s = Instance.new("Sound", workspace)
                    s.SoundId = "rbxassetid://4590662766"
                    s.Volume = 2
                    s:Play()
                end)
                break
            else
                if matched and not lowEnough then
                    StatusLabel.Text = string.format("Có sự kiện nhưng %d ng (>5) -> Hop...", playerCount)
                else
                    StatusLabel.Text = reason .. (isCombo and " [SV<=5] -> Hop..." or " -> Đang Hop...")
                end
                StatusLabel.TextColor3 = Color3.fromRGB(255, 180, 100)
                ExecuteServerHop(isCombo and 5 or 10)
            end
        end
        task.wait(1.5)
    end
end)
