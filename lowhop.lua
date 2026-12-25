repeat task.wait() until game:IsLoaded()

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local TweenService      = game:GetService("TweenService")
local HttpService       = game:GetService("HttpService")
local RunService        = game:GetService("RunService")
local Lighting          = game:GetService("Lighting")
local Players           = game:GetService("Players")
local CoreGui           = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local RepoRawUrl  = "https://raw.githubusercontent.com/Orange225673/sssf/refs/heads/main/lowhop.lua"

-- ==========================================
-- 1. CẤU HÌNH & TỰ ĐỘNG NẠP LẠI KHI ĐỔI SV
-- ==========================================
local ConfigFile = "BF_EventHunter_V3.json"
local Config = {
AutoHop      = false,
NearFullMoon = false, -- Chuẩn bị Full Moon (vẫn đang ban ngày)
Server4Hours = false, -- Server hoạt động > 4 tiếng
BossIndra    = false, -- rip_indra
BossDough    = false, -- Dough King
BossKata     = false, -- Katakuri (Cake Prince)
BossTyrant   = false, -- Tyrant of the Skies
MirageIsland = false, -- Đảo Bí Ẩn (Mirage Island)
RareHaki     = false, -- Haki Hiếm (Trắng / Hồng / Đỏ)
RareBerry    = false  -- Berry Hiếm (Hồng / Đỏ / Trắng)
}

if isfile and readfile and isfile(ConfigFile) then
    local ok, saved = pcall(function() return HttpService:JSONDecode(readfile(ConfigFile)) end)
    if ok and type(saved) == "table" then
        for k, v in pairs(saved) do
            if Config[k] ~= nil then Config[k] = v end
        end
    end
end

local function SaveConfig()
    if writefile then
        pcall(function() writefile(ConfigFile, HttpService:JSONEncode(Config)) end)
    end
end

-- Tự động giữ script sau khi đổi server (không bị mất nút Tween/UI)
local function QueueScriptOnTeleport()
    local queueFn = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
    if queueFn then
        pcall(function()
            queueFn('loadstring(game:HttpGet("' .. RepoRawUrl .. '"))()')
        end)
    end
end

-- ==========================================
-- 2. HỆ THỐNG TWEEN AN TOÀN (CHỐNG RƠI BIỂN)
-- ==========================================
local activeTween = nil
local noclipConn  = nil
local bodyVel     = nil

local function StopTween()
    if activeTween then
        activeTween:Cancel()
        activeTween = nil
    end
    if noclipConn then
        noclipConn:Disconnect()
        noclipConn = nil
    end
    if bodyVel and bodyVel.Parent then
        bodyVel:Destroy()
        bodyVel = nil
    end
end

local function TweenToCFrame(targetCF, onDone)
    StopTween()
    local char = LocalPlayer.Character
    local hrp  = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    -- Giữ nhân vật lơ lửng & xuyên vật cản để không rơi xuống biển khi bay
    bodyVel = Instance.new("BodyVelocity")
    bodyVel.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bodyVel.Velocity = Vector3.zero
    bodyVel.Parent   = hrp

    noclipConn = RunService.Stepped:Connect(function()
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = false end
            end
        end
    end)

    local dist = (hrp.Position - targetCF.Position).Magnitude
    local duration = math.max(0.5, dist / 300) -- Tốc độ chuẩn 300 studs/s tránh giật ngược
    activeTween = TweenService:Create(hrp, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame = targetCF})
    activeTween.Completed:Connect(function()
        StopTween()
        if onDone then onDone() end
    end)
    activeTween:Play()
end

-- ==========================================
-- 3. GIAO DIỆN GỌN ĐẸP (UI)
-- ==========================================
if CoreGui:FindFirstChild("BFEventHopGUI") then
    CoreGui.BFEventHopGUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui", CoreGui)
ScreenGui.Name = "BFEventHopGUI"

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 290, 0, 475)
MainFrame.Position = UDim2.new(0.5, -145, 0.04, 0)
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
Title.Text = "BF Low Hop, Săn Sự Kiện & Tween"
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

-- Nút 1: Hop thường (không săn sự kiện)
local NormalHopBtn = Instance.new("TextButton", Content)
NormalHopBtn.Size = UDim2.new(1, -20, 0, 30)
NormalHopBtn.Position = UDim2.new(0, 10, 0, 2)
NormalHopBtn.BackgroundColor3 = Color3.fromRGB(40, 115, 225)
NormalHopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
NormalHopBtn.Font = Enum.Font.GothamBold
NormalHopBtn.TextSize = 12
NormalHopBtn.Text = "Hop SV Ít Người Thường (1 Lần)"
Instance.new("UICorner", NormalHopBtn).CornerRadius = UDim.new(0, 7)

-- Nút 2: Bật/Tắt Auto Săn theo các ô đã tick
local AutoHopBtn = Instance.new("TextButton", Content)
AutoHopBtn.Size = UDim2.new(1, -20, 0, 30)
AutoHopBtn.Position = UDim2.new(0, 10, 0, 36)
AutoHopBtn.BackgroundColor3 = Config.AutoHop and Color3.fromRGB(35, 175, 95) or Color3.fromRGB(60, 66, 80)
AutoHopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
AutoHopBtn.Font = Enum.Font.GothamBold
AutoHopBtn.TextSize = 12
AutoHopBtn.Text = Config.AutoHop and "Auto Săn Sự Kiện: ĐANG BẬT" or "Bắt Đầu Săn Sự Kiện (Auto Hop)"
Instance.new("UICorner", AutoHopBtn).CornerRadius = UDim.new(0, 7)

-- Hàng 2 nút Tween nhanh: Tween Berry | Tween Mirage
local TweenBerryBtn = Instance.new("TextButton", Content)
TweenBerryBtn.Size = UDim2.new(0.5, -13, 0, 30)
TweenBerryBtn.Position = UDim2.new(0, 10, 0, 70)
TweenBerryBtn.BackgroundColor3 = Color3.fromRGB(165, 65, 145)
TweenBerryBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TweenBerryBtn.Font = Enum.Font.GothamBold
TweenBerryBtn.TextSize = 11
TweenBerryBtn.Text = "Tween Tới Berry"
Instance.new("UICorner", TweenBerryBtn).CornerRadius = UDim.new(0, 7)

local TweenMirageBtn = Instance.new("TextButton", Content)
TweenMirageBtn.Size = UDim2.new(0.5, -13, 0, 30)
TweenMirageBtn.Position = UDim2.new(0.5, 3, 0, 70)
TweenMirageBtn.BackgroundColor3 = Color3.fromRGB(25, 145, 165)
TweenMirageBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TweenMirageBtn.Font = Enum.Font.GothamBold
TweenMirageBtn.TextSize = 11
TweenMirageBtn.Text = "Tween Tới Mirage"
Instance.new("UICorner", TweenMirageBtn).CornerRadius = UDim2.new(0, 7)

local StatusLabel = Instance.new("TextLabel", Content)
StatusLabel.Size = UDim2.new(1, -20, 0, 20)
StatusLabel.Position = UDim2.new(0, 10, 0, 104)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Tick điều kiện rồi bấm 'Bắt Đầu Săn Sự Kiện':"
StatusLabel.TextColor3 = Color3.fromRGB(150, 240, 185)
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextSize = 11
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left

local ToggleList = {
{label = "Chuẩn bị Full Moon (Đang sáng)",     key = "NearFullMoon"},
{label = "Server hơn 4 tiếng (>4h)",           key = "Server4Hours"},
{label = "Boss: rip_indra",                    key = "BossIndra"},
{label = "Boss: Dough King",                   key = "BossDough"},
{label = "Boss: Katakuri (Cake Prince)",       key = "BossKata"},
{label = "Boss: Tyrant of the Skies",          key = "BossTyrant"},
{label = "Đảo Bí Ẩn (Mirage Island)",          key = "MirageIsland"},
{label = "Haki Hiếm (Trắng / Hồng / Đỏ)",      key = "RareHaki"},
{label = "Berry Hiếm (Hồng / Đỏ / Trắng)",     key = "RareBerry"}
}

for i, item in ipairs(ToggleList) do
    local btn = Instance.new("TextButton", Content)
    btn.Size = UDim2.new(1, -20, 0, 26)
    btn.Position = UDim2.new(0, 10, 0, 128 + (i - 1) * 30)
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
-- 4. BỘ KIỂM TRA SỰ KIỆN & TÌM TỌA ĐỘ TWEEN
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
    if workspace.DistributedGameTime >= 14400 then
        return true, string.format("Server đã mở %.1f tiếng", workspace.DistributedGameTime / 3600)
    end
    return false
end
local function HasSpecificBoss(keyword)
    for _, folder in ipairs({workspace:FindFirstChild("Enemies"), ReplicatedStorage}) do
        if folder then
            for _, obj in ipairs(folder:GetChildren()) do
                if string.find(string.lower(obj.Name), keyword) then
                    local hum = obj:FindFirstChildOfClass("Humanoid")
                    if not hum or hum.Health > 0 then
                        return true, "Có Boss: " .. obj.Name
                    end
                end
            end
        end
    end
    return false
end
local function FindMiragePart()
    local origin = workspace:FindFirstChild("_WorldOrigin")
    local locs   = origin and origin:FindFirstChild("Locations")
    local locObj = locs and locs:FindFirstChild("Mirage Island")
    if locObj and locObj:IsA("BasePart") then return locObj end
    local map = workspace:FindFirstChild("Map")
    local mystic = map and (map:FindFirstChild("MysticIsland") or map:FindFirstChild("Mirage Island"))
    if mystic then
        return mystic.PrimaryPart or mystic:FindFirstChildWhichIsA("BasePart", true)
    end
    return nil
end
local function CheckMirageIsland()
    if FindMiragePart() then
        return true, "Có Đảo Bí Ẩn (Mirage Island)"
    end
    return false
end
local function CheckRareHaki()
    local npc = workspace:FindFirstChild("Master of Auras", true) or ReplicatedStorage:FindFirstChild("Master of Auras", true)
    if npc then
        for _, desc in ipairs(npc:GetDescendants()) do
            local n = string.lower(desc.Name)
            if string.find(n, "snow white") or string.find(n, "winter sky") or string.find(n, "pure red") then
                return true, "Có Haki Hiếm: " .. desc.Name
            end
        end
        return true, "Có NPC Master of Auras (Check Trắng/Hồng/Đỏ)"
    end
    return false
end
-- Tìm Berry (ưu tiên Hồng Pink Pig, Đỏ Red Cherry, Trắng White Cloud)
local function FindBestBerry()
    local rareKeywords = {"pink pig", "red cherry", "white cloud"}
    local bestRarePart, bestRareName = nil, nil
    local anyBerryPart, anyBerryName = nil, nil
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local myPos = hrp and hrp.Position or Vector3.zero
    local minRareDist, minAnyDist = math.huge, math.huge
    local function InspectObj(obj)
        local part = obj:IsA("BasePart") and obj or (obj:IsA("Model") and (obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)))
        if not part then return end
        local infoStr = string.lower(obj.Name)
        for k, v in pairs(obj:GetAttributes()) do
            infoStr = infoStr .. " " .. string.lower(tostring(k)) .. " " .. string.lower(tostring(v))
        end
        for _, child in ipairs(obj:GetDescendants()) do
            if child:IsA("StringValue") then
                infoStr = infoStr .. " " .. string.lower(child.Value)
            end
        end
        local dist = (part.Position - myPos).Magnitude
        for _, kw in ipairs(rareKeywords) do
            if string.find(infoStr, kw) then
                if dist < minRareDist then
                    minRareDist = dist
                    bestRarePart = part
                    bestRareName = kw
                end
                return
            end
        end
        if string.find(infoStr, "berry") and dist < minAnyDist then
            minAnyDist = dist
            anyBerryPart = part
            anyBerryName = obj.Name
        end
    end
    for _, bush in ipairs(CollectionService:GetTagged("BerryBush")) do
        InspectObj(bush)
    end
    if not bestRarePart then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") or obj:IsA("BasePart") then
                local n = string.lower(obj.Name)
                if string.find(n, "pink pig") or string.find(n, "red cherry") or string.find(n, "white cloud") then
                    InspectObj(obj)
                end
            end
        end
    end
    if bestRarePart then return bestRarePart, bestRareName, true end
    return anyBerryPart, anyBerryName, false
end
local function CheckRareBerry()
    local part, name, isRare = FindBestBerry()
    if part and isRare then
        return true, "Có Berry Hiếm: " .. tostring(name)
    end
    return false
end
local function EvaluateServer()
    local checks = {
    {enabled = Config.NearFullMoon, fn = CheckNearFullMoon},
    {enabled = Config.Server4Hours, fn = CheckServer4Hours},
    {enabled = Config.BossIndra,    fn = function() return HasSpecificBoss("rip_indra") end},
    {enabled = Config.BossDough,    fn = function() return HasSpecificBoss("dough king") end},
    {enabled = Config.BossKata,     fn = function() return HasSpecificBoss("cake prince") end},
    {enabled = Config.BossTyrant,   fn = function() return HasSpecificBoss("tyrant of the skies") end},
    {enabled = Config.MirageIsland, fn = CheckMirageIsland},
    {enabled = Config.RareHaki,     fn = CheckRareHaki},
    {enabled = Config.RareBerry,    fn = CheckRareBerry}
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
-- 5. LOGIC HOP SERVER QUA __ServerBrowser
-- ==========================================
local isHopping = false
local function ExecuteServerHop()
    if isHopping then return end
    isHopping = true
    local remotes = ReplicatedStorage:FindFirstChild("__ServerBrowser")
    if not remotes then
        StatusLabel.Text = "Lỗi: Không thấy __ServerBrowser!"
        isHopping = false
        return
    end
    StatusLabel.Text = "Đang lấy danh sách SV công khai..."
    StatusLabel.TextColor3 = Color3.fromRGB(255, 220, 110)
    local ok, rawList = pcall(function() return remotes:InvokeServer("list") end)
    if ok and type(rawList) == "table" then
        local candidates = {}
        local maxAllowed = Config.AutoHop and 10 or 5
        for key, info in pairs(rawList) do
            if type(info) == "table" then
                local jobId = info.JobId or info.id or info.ServerId or (type(key) == "string" and #key > 15 and key)
                local count = nil
                for k, v in pairs(info) do
                    if type(v) == "number" and v >= 1 and v <= 12 then
                        local kl = string.lower(tostring(k))
                        if string.find(kl, "count") or string.find(kl, "play") or string.find(kl, "user") or string.find(kl, "num") then
                            count = v
                            break
                        end
                    end
                end
                local region = tostring(info.Region or info.region or info.Location or info.Name or "")
                if jobId and jobId ~= game.JobId and count and count <= maxAllowed then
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
        if #candidates > 0 then
            local chosen = candidates[math.random(1, math.min(4, #candidates))]
            StatusLabel.Text = string.format("Vào SV: %d/12 người (%s)...", chosen.count, chosen.region)
            QueueScriptOnTeleport()
            remotes:InvokeServer("teleport", chosen.jobId)
            task.wait(4)
        else
            StatusLabel.Text = "Chưa có phòng phù hợp, thử lại sau 2s..."
            task.wait(2)
        end
    else
        StatusLabel.Text = "Lỗi danh sách game, thử lại sau 2s..."
        task.wait(2)
    end
    isHopping = false
end
-- ==========================================
-- 6. SỰ KIỆN NÚT BẤM & VÒNG LẶP SĂN TỰ ĐỘNG
-- ==========================================
NormalHopBtn.MouseButton1Click:Connect(function()
    StopTween()
    Config.AutoHop = false
    SaveConfig()
    AutoHopBtn.BackgroundColor3 = Color3.fromRGB(60, 66, 80)
    AutoHopBtn.Text = "Bắt Đầu Săn Sự Kiện (Auto Hop)"
    ExecuteServerHop()
end)
AutoHopBtn.MouseButton1Click:Connect(function()
    StopTween()
    Config.AutoHop = not Config.AutoHop
    SaveConfig()
    AutoHopBtn.BackgroundColor3 = Config.AutoHop and Color3.fromRGB(35, 175, 95) or Color3.fromRGB(60, 66, 80)
    AutoHopBtn.Text = Config.AutoHop and "Auto Săn Sự Kiện: ĐANG BẬT" or "Bắt Đầu Săn Sự Kiện (Auto Hop)"
    if not Config.AutoHop then
        StatusLabel.Text = "Đã tạm dừng tự động săn."
        StatusLabel.TextColor3 = Color3.fromRGB(185, 190, 200)
    end
end)
-- Nút Tween Tới Berry (bấm lần nữa để dừng bay)
local isTweeningBerry = false
TweenBerryBtn.MouseButton1Click:Connect(function()
    if isTweeningBerry then
        StopTween()
        isTweeningBerry = false
        TweenBerryBtn.Text = "Tween Tới Berry"
        StatusLabel.Text = "Đã dừng bay tới Berry."
        return
    end
    local part, name, isRare = FindBestBerry()
    if part then
        isTweeningBerry = true
        TweenBerryBtn.Text = "Dừng Tween Berry"
        StatusLabel.Text = (isRare and "Đang bay tới Berry Hiếm: " or "Đang bay tới Berry: ") .. tostring(name)
        StatusLabel.TextColor3 = Color3.fromRGB(255, 170, 240)
        TweenToCFrame(part.CFrame + Vector3.new(0, 3, 0), function()
            isTweeningBerry = false
            TweenBerryBtn.Text = "Tween Tới Berry"
            StatusLabel.Text = "Đã tới vị trí Berry!"
        end)
    else
        StatusLabel.Text = "Không tìm thấy bụi Berry nào gần đây!"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 130, 110)
    end
end)
-- Nút Tween Tới Mirage Island (bấm lần nữa để dừng bay)
local isTweeningMirage = false
TweenMirageBtn.MouseButton1Click:Connect(function()
    if isTweeningMirage then
        StopTween()
        isTweeningMirage = false
        TweenMirageBtn.Text = "Tween Tới Mirage"
        StatusLabel.Text = "Đã dừng bay tới Mirage."
        return
    end
    local miragePart = FindMiragePart()
    if miragePart then
        isTweeningMirage = true
        TweenMirageBtn.Text = "Dừng Tween Mirage"
        StatusLabel.Text = "Đang bay tới Đảo Bí Ẩn..."
        StatusLabel.TextColor3 = Color3.fromRGB(120, 235, 255)
        TweenToCFrame(miragePart.CFrame + Vector3.new(0, 120, 0), function()
            isTweeningMirage = false
            TweenMirageBtn.Text = "Tween Tới Mirage"
            StatusLabel.Text = "Đã tới Đảo Bí Ẩn!"
        end)
    else
        StatusLabel.Text = "Server này hiện chưa có Mirage Island!"
        StatusLabel.TextColor3 = Color3.fromRGB(255, 130, 110)
    end
end)
local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    Content.Visible = not minimized
    MainFrame.Size = minimized and UDim2.new(0, 290, 0, 34) or UDim2.new(0, 290, 0, 475)
    MinBtn.Text = minimized and "+" or "-"
end)
task.spawn(function()
    task.wait(2.5)
    while ScreenGui and ScreenGui.Parent do
        if Config.AutoHop then
            local matched, reason = EvaluateServer()
            if matched then
                Config.AutoHop = false
                SaveConfig()
                AutoHopBtn.BackgroundColor3 = Color3.fromRGB(60, 66, 80)
                AutoHopBtn.Text = "ĐÃ TÌM THẤY MỤC TIÊU!"
                StatusLabel.Text = "TRÚNG: " .. reason
                StatusLabel.TextColor3 = Color3.fromRGB(100, 255, 140)
                pcall(function()
                    local s = Instance.new("Sound", workspace)
                    s.SoundId = "rbxassetid://4590662766"
                    s.Volume = 2
                    s:Play()
                end)
                break
            else
                StatusLabel.Text = reason .. " -> Đang Hop..."
                StatusLabel.TextColor3 = Color3.fromRGB(255, 180, 100)
                ExecuteServerHop()
            end
        end
        task.wait(1.5)
    end
end)
