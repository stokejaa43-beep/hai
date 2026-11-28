--[[
    Loader - EyzaLarp
    File inilah yang dibagikan ke user, BUKAN script aslinya.
    Ganti ENDPOINT di bawah dengan URL Vercel kamu sendiri.
]]

local ENDPOINT = "https://larping-umber.vercel.app/api/get-script"

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- id unik perangkat (proxy HWID); pakai gethwid() kalau executor-nya sediakan
local function getHWID()
    local ok, id = pcall(function()
        if gethwid then return gethwid() end
        if game:GetService("RbxAnalyticsService") then
            return game:GetService("RbxAnalyticsService"):GetClientId()
        end
        return nil
    end)
    return ok and id or "unknown"
end

-- ===== UI kecil buat input key =====
local function promptKey(callback)
    local gui = Instance.new("ScreenGui")
    gui.Name = "KeySystemUI"
    gui.ResetOnSpawn = false
    gui.Parent = PlayerGui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 320, 0, 150)
    frame.Position = UDim2.new(0.5, -160, 0.5, -75)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    frame.Parent = gui

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.BackgroundTransparency = 1
    title.Text = "Masukkan Key"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 18
    title.Parent = frame

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0.9, 0, 0, 36)
    box.Position = UDim2.new(0.05, 0, 0, 40)
    box.PlaceholderText = "Tempel key di sini..."
    box.Text = ""
    box.ClearTextOnFocus = false
    box.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    box.TextColor3 = Color3.new(1, 1, 1)
    box.Parent = frame

    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, 0, 0, 20)
    status.Position = UDim2.new(0, 0, 0, 82)
    status.BackgroundTransparency = 1
    status.Text = ""
    status.TextColor3 = Color3.fromRGB(255, 120, 120)
    status.TextSize = 14
    status.Parent = frame

    local submit = Instance.new("TextButton")
    submit.Size = UDim2.new(0.9, 0, 0, 34)
    submit.Position = UDim2.new(0.05, 0, 0, 108)
    submit.Text = "Submit"
    submit.BackgroundColor3 = Color3.fromRGB(70, 130, 230)
    submit.TextColor3 = Color3.new(1, 1, 1)
    submit.Font = Enum.Font.GothamBold
    submit.Parent = frame

    submit.MouseButton1Click:Connect(function()
        status.Text = "Mengecek key..."
        callback(box.Text, gui, status)
    end)
end

-- ===== Ambil & jalankan script dari server =====
local function fetchAndRun(key, gui, status)
    local hwid = getHWID()
    local url = ENDPOINT .. "?key=" .. key .. "&hwid=" .. hwid

    local ok, body = pcall(function() return game:HttpGet(url) end)

    if not ok then
        status.Text = "Gagal konek ke server."
        return
    end

    if body:sub(1, 2) == "--" then
        -- server balas komentar = error (invalid/expired/revoked/dll)
        status.Text = body:gsub("^%-%-%s*", "")
        return
    end

    local fn, err = loadstring(body)
    if not fn then
        status.Text = "Script korup: " .. tostring(err)
        return
    end

    gui:Destroy()
    fn() -- jalankan script asli (EyzaLarp)
end

promptKey(fetchAndRun)
