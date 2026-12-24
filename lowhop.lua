repeat task.wait() until game:IsLoaded()

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

-- ==========================================
-- 1. CẤU HÌNH & LƯU TRẠNG THÁI (AUTO EXECUTE)
-- ==========================================
local ConfigFile = "BF_EventHunter_V2.json"
local Config = {
AutoHop      = false,
NearFullMoon = false, -- Chuẩn bị Full Moon (vẫn đang ban ngày)
Server4Hours = false, -- Server hoạt động > 4 tiếng
BigBosses    = false, -- rip_indra, Katakuri, Dough King, Tyrant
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

-- ==========================================
-- 2. GIAO DIỆN GỌN ĐẸP (UI)
-- ==========================================
if CoreGui:FindFirstChild("BFEventHopGUI") then
    CoreGui.BFEventHopGUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui", CoreGui)
ScreenGui.Name = "BFEventHopGUI"

local MainFrame = Instance.new("Frame", ScreenGui)
MainFrame.Size = UDim2.new(0, 280, 0, 345)
MainFrame.Position = UDim2.new(0.5, -140, 0.05, 0)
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
Title.Text = "BF Low Hop & Săn Sự Kiện"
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
NormalHopBtn.Size = UDim2.new(1, -20, 0, 32)
NormalHopBtn.Position = UDim2.new(0, 10, 0, 2)
NormalHopBtn.BackgroundColor3 = Color3.fromRGB(40, 115, 225)
NormalHopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
NormalHopBtn.Font = Enum.Font.GothamBold
NormalHopBtn.TextSize = 12
NormalHopBtn.Text = "Hop SV Ít Người Thường (1 Lần)"
Instance.new("UICorner", NormalHopBtn).CornerRadius = UDim.new(0, 7)

local AutoHopBtn = Instance.new("TextButton", Content)
AutoHopBtn.Size = UDim2.new(1, -20, 0, 32)
AutoHopBtn.Position = UDim2.new(0, 10, 0, 40)
AutoHopBtn.BackgroundColor3 = Config.AutoHop and Color3.fromRGB(35, 175, 95) or Color3.fromRGB(60, 66, 78)
AutoHopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
AutoHopBtn.Font = Enum.Font.GothamBold
AutoHopBtn.TextSize = 12
AutoHopBtn.Text = Config.AutoHop and "Auto Săn Sự Kiện: ĐANG BẬT" or "Auto Săn Sự Kiện: ĐANG TẮT"
Instance.new("UICorner", AutoHopBtn).CornerRadius = UDim.new(0, 7)

local StatusLabel = Instance.new("TextLabel", Content)
StatusLabel.Size = UDim2.new(1, -20, 0, 20)
StatusLabel.Position = UDim2.new(0, 10, 0, 76)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Tick điều kiện muốn săn bên dưới:"
StatusLabel.TextColor3 = Color3.fromRGB(150, 240, 185)
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextSize = 11
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left

local ToggleList = {
{label = "Chuẩn bị Full Moon (Đang sáng)",      key = "NearFullMoon"},
{label = "Server hơn 4 tiếng (>4h)",            key = "Server4Hours"},
{label = "Boss Lớn (Indra/Kata/Dough/Tyrant)",  key = "BigBosses"},
{label = "Đảo Bí Ẩn (Mirage Island)",           key = "MirageIsland"},
{label = "Haki Hiếm (Trắng / Hồng / Đỏ)",       key = "RareHaki"},
{label = "Berry Hiếm (Hồng / Đỏ / Trắng)",      key = "RareBerry"}
}

for i, item in ipairs(ToggleList) do
    local btn = Instance.new("TextButton", Content)
    btn.Size = UDim2.new(1, -20, 0, 28)
    btn.Position = UDim2.new(0, 10, 0, 100 + (i - 1) * 32)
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
-- 3. BỘ KIỂM TRA 6 ĐIỀU KIỆN SỰ KIỆN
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

local function CheckBigBosses()
    local targets = {"rip_indra", "cake prince", "dough king", "tyrant of the skies"}
    for _, folder in ipairs({workspace:FindFirstChild("Enemies"), ReplicatedStorage}) do
        if folder then
            for _, obj in ipairs(folder:GetChildren()) do
                local name = string.lower(obj.Name)
                for _, kw in ipairs(targets) do
                    if string.find(name, kw) then
                        local hum = obj:FindFirstChildOfClass("Humanoid")
                        if not hum or hum.Health > 0 then
                            return true, "Có Boss: " .. obj.Name
                        end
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
    if (locs and locs:FindFirstChild("Mirage Island")) or workspace:FindFirstChild("Mirage Island", true) then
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

local function CheckRareBerry()
    -- Quét các bụi Berry hiếm: Pink Pig (Hồng), Red Cherry (Đỏ), White Cloud (Trắng)
    local rareBerries = {"pink pig", "red cherry", "white cloud"}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("BasePart") or obj:IsA("StringValue") then
            local n = string.lower(obj.Name)
            local val = obj:IsA("StringValue") and string.lower(obj.Value) or ""
            for _, b in ipairs(rareBerries) do
                if string.find(n, b) or string.find(val, b) then
                    return true, "Có Berry Hiếm: " .. (val ~= "" and obj.Value or obj.Name)
                end
            end
        end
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
-- 4. LOGIC HOP SERVER QUA __ServerBrowser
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
-- 5. SỰ KIỆN NÚT BẤM & VÒNG LẶP SĂN TỰ ĐỘNG
-- ==========================================
NormalHopBtn.MouseButton1Click:Connect(function()
    Config.AutoHop = false
    SaveConfig()
    AutoHopBtn.BackgroundColor3 = Color3.fromRGB(60, 66, 78)
    AutoHopBtn.Text = "Auto Săn Sự Kiện: ĐANG TẮT"
    ExecuteServerHop()
end)
AutoHopBtn.MouseButton1Click:Connect(function()
    Config.AutoHop = not Config.AutoHop
    SaveConfig()
    AutoHopBtn.BackgroundColor3 = Config.AutoHop and Color3.fromRGB(35, 175, 95) or Color3.fromRGB(60, 66, 78)
    AutoHopBtn.Text = Config.AutoHop and "Auto Săn Sự Kiện: ĐANG BẬT" or "Auto Săn Sự Kiện: ĐANG TẮT"
    if not Config.AutoHop then
        StatusLabel.Text = "Đã tạm dừng tự động săn."
        StatusLabel.TextColor3 = Color3.fromRGB(185, 190, 200)
    end
end)
local minimized = false
MinBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    Content.Visible = not minimized
    MainFrame.Size = minimized and UDim2.new(0, 280, 0, 34) or UDim2.new(0, 280, 0, 345)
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
                AutoHopBtn.BackgroundColor3 = Color3.fromRGB(60, 66, 78)
                AutoHopBtn.Text = "Auto Săn Sự Kiện: ĐÃ TÌM THẤY!"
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
