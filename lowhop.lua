repeat task.wait() until game:IsLoaded()

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

-- Lưu cấu hình bật/tắt các điều kiện săn ra file để giữ nguyên trạng thái sau khi Hop
local ConfigFile = "BF_EventHunter_Config.json"
local Config = {
    AutoHop = false,
    NearFullMoon = false, -- Chuẩn bị Full Moon (vẫn đang ban ngày)
    Server4Hours = false, -- Server hoạt động > 4 tiếng (14,400 giây)
    BigBosses    = false, -- rip_indra, Katakuri (Cake Prince), Dough King, Tyrant of the Skies
    MirageIsland = false, -- Đảo Bí Ẩn (Mirage Island)
    RareHaki     = false  -- NPC Master of Auras (Trắng Snow White / Hồng Winter Sky / Đỏ Pure Red)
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

-- Xóa UI cũ nếu chạy lại
if CoreGui:FindFirstChild("BFEventHopGUI") then
    CoreGui.BFEventHopGUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BFEventHopGUI"
ScreenGui.Parent = CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 275, 0, 315)
MainFrame.Position = UDim2.new(0.5, -137, 0.05, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 24, 32)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 0, 34)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "BF Low Hop & Săn Sự Kiện"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = MainFrame

-- Nút thu nhỏ bảng (-)
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 26)
MinBtn.Position = UDim2.new(1, -32, 0, 4)
MinBtn.BackgroundColor3 = Color3.fromRGB(50, 55, 68)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 15
MinBtn.Parent = MainFrame
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)

local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, 0, 1, -36)
ContentFrame.Position = UDim2.new(0, 0, 0, 36)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

-- 1. Nút Hop SV Ít Người thường (1 lần bấm)
local NormalHopBtn = Instance.new("TextButton")
NormalHopBtn.Size = UDim2.new(1, -20, 0, 34)
NormalHopBtn.Position = UDim2.new(0, 10, 0, 2)
NormalHopBtn.BackgroundColor3 = Color3.fromRGB(40, 115, 220)
NormalHopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
NormalHopBtn.Font = Enum.Font.GothamBold
NormalHopBtn.TextSize = 12
NormalHopBtn.Text = "Hop SV Ít Người Thường (1 Lần)"
NormalHopBtn.Parent = ContentFrame
Instance.new("UICorner", NormalHopBtn).CornerRadius = UDim.new(0, 8)

-- 2. Nút Bật/Tắt Tự Động Hop Săn Sự Kiện
local AutoHopBtn = Instance.new("TextButton")
AutoHopBtn.Size = UDim2.new(1, -20, 0, 34)
AutoHopBtn.Position = UDim2.new(0, 10, 0, 42)
AutoHopBtn.BackgroundColor3 = Config.AutoHop and Color3.fromRGB(35, 175, 95) or Color3.fromRGB(65, 70, 82)
AutoHopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
AutoHopBtn.Font = Enum.Font.GothamBold
AutoHopBtn.TextSize = 12
AutoHopBtn.Text = Config.AutoHop and "Auto Săn Sự Kiện: ĐANG BẬT" or "Auto Săn Sự Kiện: ĐANG TẮT"
AutoHopBtn.Parent = ContentFrame
Instance.new("UICorner", AutoHopBtn).CornerRadius = UDim.new(0, 8)

-- Dòng trạng thái
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -20, 0, 22)
StatusLabel.Position = UDim2.new(0, 10, 0, 80)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Chọn điều kiện bên dưới để săn:"
StatusLabel.TextColor3 = Color3.fromRGB(160, 240, 190)
StatusLabel.Font = Enum.Font.GothamSemibold
StatusLabel.TextSize = 11
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = ContentFrame

-- Hàm tạo nút bật/tắt cho từng điều kiện
local function CreateToggle(text, key, yPos)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 28)
    btn.Position = UDim2.new(0, 10, 0, yPos)
    btn.BackgroundColor3 = Config[key] and Color3.fromRGB(45, 145, 105) or Color3.fromRGB(34, 38, 48)
    btn.TextColor3 = Config[key] and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 195, 205)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 11
    btn.Text = (Config[key] and "[✓] " or "[  ] ") .. text
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = ContentFrame
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 10)
    pad.Parent = btn

    btn.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        SaveConfig()
        btn.BackgroundColor3 = Config[key] and Color3.fromRGB(45, 145, 105) or Color3.fromRGB(34, 38, 48)
        btn.TextColor3 = Config[key] and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(190, 195, 205)
        btn.Text = (Config[key] and "[✓] " or "[  ] ") .. text
    end)
end

CreateToggle("Chuẩn bị Full Moon (Đang sáng)", "NearFullMoon", 106)
CreateToggle("Server hơn 4 tiếng (>4h)", "Server4Hours", 138)
CreateToggle("Boss Lớn (Indra/Kata/Dough/Tyrant)", "BigBosses", 170)
CreateToggle("Đảo Bí Ẩn (Mirage Island)", "MirageIsland", 202)
CreateToggle("Haki Hiếm (Trắng / Hồng / Đỏ)", "RareHaki", 234)

-- ==========================================
-- HỆ THỐNG KIỂM TRA 5 ĐIỀU KIỆN TRONG SERVER
-- ==========================================

-- 1. Chuẩn bị Full Moon (Vẫn đang ban ngày: ClockTime từ 6h đến 17h45 và pha trăng chuẩn bị tròn)
local function CheckNearFullMoon()
    local clock = Lighting.ClockTime
    local isDayTime = (clock >= 6 and clock < 17.8)
    if not isDayTime then return false end

    local sky = Lighting:FindFirstChildOfClass("Sky")
    if sky and sky.MoonTextureId then
        local tex = tostring(sky.MoonTextureId)
        -- Asset ID của pha trăng gần tròn (3/4 trước Full Moon) và Full Moon trong Blox Fruits
        if string.find(tex, "9709149680") or string.find(tex, "9709149431") then
            return true, string.format("Chuẩn bị Full Moon (%.1fh)", clock)
        end
    end
    return false
end

-- 2. Server hoạt động hơn 4 tiếng (>= 14400 giây)
local function CheckServer4Hours()
    local uptime = workspace.DistributedGameTime
    if uptime >= 14400 then
        local hrs = uptime / 3600
        return true, string.format("Server đã mở %.1f tiếng", hrs)
    end
    return false
end

-- 3. Boss Lớn: rip_indra, Katakuri (Cake Prince), Dough King, Tyrant of the Skies
local BossKeywords = {"rip_indra", "cake prince", "dough king", "tyrant of the skies"}

local function CheckBigBosses()
    local folders = {workspace:FindFirstChild("Enemies"), ReplicatedStorage}
    for _, folder in ipairs(folders) do
        if folder then
            for _, obj in ipairs(folder:GetChildren()) do
                local lowerName = string.lower(obj.Name)
                for _, kw in ipairs(BossKeywords) do
                    if string.find(lowerName, kw) then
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

-- 4. Đảo Bí Ẩn (Mirage Island)
local function CheckMirageIsland()
    local worldOrigin = workspace:FindFirstChild("_WorldOrigin")
    local locations = worldOrigin and worldOrigin:FindFirstChild("Locations")
    if locations and locations:FindFirstChild("Mirage Island") then
        return true, "Có Đảo Bí Ẩn (Mirage Island)"
    end
    if workspace:FindFirstChild("Mirage Island", true) then
        return true, "Có Đảo Bí Ẩn (Mirage Island)"
    end
    return false
end

-- 5. NPC Haki Hiếm (Master of Auras bán Snow White, Winter Sky, Pure Red)
local function CheckRareHaki()
    local npc = workspace:FindFirstChild("Master of Auras", true) or ReplicatedStorage:FindFirstChild("Master of Auras", true)
    if npc then
        -- Kiểm tra màu áo/vật thể hoặc tên màu Haki hiếm nếu hiển thị trên NPC
        local rareColors = {"snow white", "winter sky", "pure red"}
        for _, desc in ipairs(npc:GetDescendants()) do
            local n = string.lower(desc.Name)
            for _, c in ipairs(rareColors) do
                if string.find(n, c) then
                    return true, "Có Haki Hiếm: " .. desc.Name
                end
            end
        end
        -- Nếu NPC đang có mặt nhưng chưa đọc được màu trực tiếp từ xa, vẫn báo dừng để bạn kiểm tra
        return true, "Có NPC Master of Auras (Check màu Trắng/Hồng/Đỏ)"
    end
    return false
end

-- Kiểm tra tổng hợp các điều kiện đang được bật
local function EvaluateCurrentServer()
    local anyChecked = Config.NearFullMoon or Config.Server4Hours or Config.BigBosses or Config.MirageIsland or Config.RareHaki
    if not anyChecked then return false, "Chưa tick điều kiện nào!" end

    if Config.NearFullMoon then
        local ok, msg = CheckNearFullMoon()
        if ok then return true, msg end
    end
    if Config.Server4Hours then
        local ok, msg = CheckServer4Hours()
        if ok then return true, msg end
    end
    if Config.BigBosses then
        local ok, msg = CheckBigBosses()
    if ok then return true, msg end
end
if Config.MirageIsland then
local ok, msg = CheckMirageIsland()
if ok then return true, msg end
end
if Config.RareHaki then
local ok, msg = CheckRareHaki()
if ok then return true, msg end
end
return false, "Server hiện tại không có mục tiêu"
end
-- ==========================================
-- HÀM DỊCH CHUYỂN QUA __ServerBrowser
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
local ok, rawList = pcall(function()
return remotes:InvokeServer("list")
end)
if ok and type(rawList) == "table" then
local candidates = {}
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
-- Cho phép tới 10 người khi săn sự kiện để không bỏ lỡ phòng có Boss/Full Moon
local maxAllowed = Config.AutoHop and 10 or 5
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
local pickIndex = math.random(1, math.min(4, #candidates))
local chosen = candidates[pickIndex]
StatusLabel.Text = string.format("Đang nhảy sang SV (%d/12p | %s)...", chosen.count, chosen.region)
remotes:InvokeServer("teleport", chosen.jobId)
task.wait(4)
else
StatusLabel.Text = "Chưa có phòng trống trong list, thử lại sau 2s..."
task.wait(2)
end
else
StatusLabel.Text = "Lỗi gọi danh sách, thử lại sau 2s..."
task.wait(2)
end
isHopping = false
end
-- Sự kiện các nút bấm
NormalHopBtn.MouseButton1Click:Connect(function()
Config.AutoHop = false
SaveConfig()
AutoHopBtn.BackgroundColor3 = Color3.fromRGB(65, 70, 82)
AutoHopBtn.Text = "Auto Săn Sự Kiện: ĐANG TẮT"
ExecuteServerHop()
end)
AutoHopBtn.MouseButton1Click:Connect(function()
Config.AutoHop = not Config.AutoHop
SaveConfig()
if Config.AutoHop then
AutoHopBtn.BackgroundColor3 = Color3.fromRGB(35, 175, 95)
AutoHopBtn.Text = "Auto Săn Sự Kiện: ĐANG BẬT"
else
AutoHopBtn.BackgroundColor3 = Color3.fromRGB(65, 70, 82)
AutoHopBtn.Text = "Auto Săn Sự Kiện: ĐANG TẮT"
StatusLabel.Text = "Đã tắt tự động hop."
end
end)
local minimized = false
MinBtn.MouseButton1Click:Connect(function()
minimized = not minimized
ContentFrame.Visible = not minimized
MainFrame.Size = minimized and UDim2.new(0, 275, 0, 34) or UDim2.new(0, 275, 0, 315)
MinBtn.Text = minimized and "+" or "-"
end)
-- Vòng lặp tự động kiểm tra ngay khi vừa vào server (phục vụ Auto Execute)
task.spawn(function()
task.wait(2.5) -- Đợi map và Lighting tải ổn định
while ScreenGui and ScreenGui.Parent do
if Config.AutoHop then
local matched, reason = EvaluateCurrentServer()
if matched then
-- Tự động tắt AutoHop để giữ bạn ở lại server trúng sự kiện
Config.AutoHop = false
SaveConfig()
AutoHopBtn.BackgroundColor3 = Color3.fromRGB(65, 70, 82)
AutoHopBtn.Text = "Auto Săn Sự Kiện: ĐÃ TÌM THẤY!"
StatusLabel.Text = "TRÚNG: " .. reason
StatusLabel.TextColor3 = Color3.fromRGB(100, 255, 140)
-- Phát tiếng chuông báo hiệu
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
