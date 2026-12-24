local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

if CoreGui:FindFirstChild("CleanBrowserHop") then
    CoreGui.CleanBrowserHop:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CleanBrowserHop"
ScreenGui.Parent = CoreGui

local Btn = Instance.new("TextButton")
Btn.Size = UDim2.new(0, 265, 0, 38)
Btn.Position = UDim2.new(0.5, -132, 0.04, 0)
Btn.BackgroundColor3 = Color3.fromRGB(22, 26, 35)
Btn.TextColor3 = Color3.fromRGB(100, 255, 170)
Btn.Font = Enum.Font.GothamBold
Btn.TextSize = 13
Btn.Text = "Hop SV Ít Người Thật (Chuẩn)"
Btn.Active = true
Btn.Draggable = true
Btn.Parent = ScreenGui
Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 8)

local isHopping = false

local function HopRealLowServer()
    if isHopping then return end
    isHopping = true

    local remotes = ReplicatedStorage:FindFirstChild("__ServerBrowser")
    if not remotes then
        Btn.Text = "Không tìm thấy __ServerBrowser!"
        isHopping = false
        return
    end

    Btn.Text = "Đang lấy danh sách từ ServerBrowser..."
    Btn.TextColor3 = Color3.fromRGB(255, 220, 110)

    local ok, rawList = pcall(function()
        return remotes:InvokeServer("list")
    end)

    if not (ok and type(rawList) == "table") then
        Btn.Text = "Lỗi gọi danh sách game!"
        isHopping = false
        return
    end

    -- Thu thập tất cả server hợp lệ từ bảng trả về của game
    local candidates = {}
    for key, info in pairs(rawList) do
        if type(info) == "table" then
            -- In 1 mẫu ra F9 để đối chiếu nếu cần
            if #candidates == 0 then
                for k, v in pairs(info) do warn("[ListItem]", k, "=", v) end
            end

            local jobId = info.JobId or info.id or info.ServerId or (type(key) == "string" and #key > 15 and key)
            -- Tìm số người chơi trong mọi trường có thể có của bảng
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

            if jobId and jobId ~= game.JobId and count and count <= 5 then
                table.insert(candidates, {
                    jobId = jobId,
                    count = count,
                    region = region,
                    isNear = (string.find(region, "Singapore") or string.find(region, "Hong Kong") or string.find(region, "Tokyo")) ~= nil
                })
            end
        end
    end

    -- Sắp xếp ưu tiên phòng ít người nhất và nằm ở Singapore/HK/Tokyo
    table.sort(candidates, function(a, b)
        if a.count ~= b.count then
            return a.count < b.count
        end
        if a.isNear ~= b.isNear then
            return a.isNear
        end
        return false
    end)

    if #candidates > 0 then
        -- Chọn ngẫu nhiên trong top 3 phòng ít người nhất để tránh đụng hàng với người khác cũng đang bấm hop
        local pickIndex = math.random(1, math.min(3, #candidates))
        local chosen = candidates[pickIndex]

        Btn.Text = string.format("Vào SV: %d/12 người (%s)...", chosen.count, chosen.region)
        Btn.TextColor3 = Color3.fromRGB(100, 255, 170)
        remotes:InvokeServer("teleport", chosen.jobId)
        task.wait(3)
    else
        Btn.Text = "Không thấy SV <=5p trong list! Bấm F9 xem log"
        Btn.TextColor3 = Color3.fromRGB(255, 140, 100)
        task.wait(2.5)
    end

    isHopping = false
    Btn.Text = "Hop SV Ít Người Thật (Chuẩn)"
    Btn.TextColor3 = Color3.fromRGB(100, 255, 170)
end

Btn.MouseButton1Click:Connect(HopRealLowServer)

