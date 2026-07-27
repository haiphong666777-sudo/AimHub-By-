-- LocalScript: Dat trong StarterPlayer -> StarterPlayerScripts
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

--------------------------------------------------------------------------------
-- 1. LOAD RAYFIELD UI LIBRARY & KHIẾN HUB ĐẸP HƠN
--------------------------------------------------------------------------------
local success, Rayfield = pcall(function()
    return loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
end)

if not success or not Rayfield then
    warn("[AimHUB] Khong the tai Rayfield UI. Kiem tra HTTP Requests trong Game Settings!")
    return
end

local Window = Rayfield:CreateWindow({
   Name = "🎯 AimHUB BY danglegend",
   LoadingTitle = "AimHUB Loading...",
   LoadingSubtitle = "by danglegend",
   ConfigurationSaving = { Enabled = false },
   KeySystem = false
})

--------------------------------------------------------------------------------
-- 2. TẠO VÒNG TRÒN TÂM NGẮM (AIM FOV CIRCLE)
--------------------------------------------------------------------------------
local fovRadius = 150

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AimHUB_FOVGui"
screenGui.ResetOnSpawn = false
pcall(function() screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end)

local fovFrame = Instance.new("Frame")
fovFrame.Name = "FOV_Circle"
fovFrame.Size = UDim2.new(0, fovRadius * 2, 0, fovRadius * 2)
fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
fovFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
fovFrame.BackgroundTransparency = 1
fovFrame.Visible = false
fovFrame.Parent = screenGui

Instance.new("UICorner", fovFrame).CornerRadius = UDim.new(1, 0)

local fovStroke = Instance.new("UIStroke")
fovStroke.Color = Color3.fromRGB(0, 230, 153)
fovStroke.Thickness = 1.5
fovStroke.Transparency = 0.2
fovStroke.Parent = fovFrame

local centerDot = Instance.new("Frame")
centerDot.Size = UDim2.new(0, 4, 0, 4)
centerDot.AnchorPoint = Vector2.new(0.5, 0.5)
centerDot.Position = UDim2.new(0.5, 0, 0.5, 0)
centerDot.BackgroundColor3 = Color3.fromRGB(0, 230, 153)
centerDot.BorderSizePixel = 0
centerDot.Parent = fovFrame
Instance.new("UICorner", centerDot).CornerRadius = UDim.new(1, 0)

--------------------------------------------------------------------------------
-- 3. TẠO TABS VÀ CÁC NÚT CHỨC NĂNG (RAYFIELD UI)
--------------------------------------------------------------------------------

-- TAB AIMBOT
local AimTab = Window:CreateTab("Aimbot", 4483362458)

local aimbotEnabled = false
local aimPart = "Head"

AimTab:CreateToggle({
   Name = "Enable Aimbot",
   CurrentValue = false,
   Callback = function(Value)
      aimbotEnabled = Value
      fovFrame.Visible = Value
   end,
})

AimTab:CreateDropdown({
   Name = "Target Bone",
   Options = {"Head", "HumanoidRootPart"},
   CurrentOption = {"Head"},
   Callback = function(Option)
      aimPart = Option[1]
   end,
})

AimTab:CreateSlider({
   Name = "FOV Size",
   Range = {50, 400},
   Increment = 5,
   Suffix = "px",
   CurrentValue = 150,
   Callback = function(Value)
      fovRadius = Value
      fovFrame.Size = UDim2.new(0, fovRadius * 2, 0, fovRadius * 2)
   end,
})

-- TAB VISUALS (HIGHLIGHT)
local VisualsTab = Window:CreateTab("Visuals", 4483362458)

local highlightEnabled = false
local highlightColor = Color3.fromRGB(0, 230, 153)

VisualsTab:CreateToggle({
   Name = "Player Highlight (ESP)",
   CurrentValue = false,
   Callback = function(Value)
      highlightEnabled = Value
   end,
})

VisualsTab:CreateColorPicker({
    Name = "Highlight Color",
    Color = highlightColor,
    Callback = function(Value)
        highlightColor = Value
    end
})

-- TAB MOVEMENT (FLY)
local MovementTab = Window:CreateTab("Movement", 4483362458)

local flyEnabled = false
local flySpeed = 60

MovementTab:CreateToggle({
   Name = "Enable Fly (Noclip)",
   CurrentValue = false,
   Callback = function(Value)
      flyEnabled = Value
   end,
})

MovementTab:CreateSlider({
   Name = "Fly Speed",
   Range = {20, 200},
   Increment = 5,
   Suffix = "Studs",
   CurrentValue = 60,
   Callback = function(Value)
      flySpeed = Value
   end,
})

--------------------------------------------------------------------------------
-- 4. LOGIC TÍNH NĂNG (AIMBOT, HIGHLIGHT, FLY)
--------------------------------------------------------------------------------

-- Loop Highlight
task.spawn(function()
    while true do
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hl = p.Character:FindFirstChild("AimHUB_HL")
                if highlightEnabled then
                    if not hl then
                        hl = Instance.new("Highlight")
                        hl.Name = "AimHUB_HL"
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        hl.Parent = p.Character
                    end
                    hl.FillColor = highlightColor
                elseif not highlightEnabled and hl then
                    hl:Destroy()
                end
            end
        end
        task.wait(0.5)
    end
end)

-- Loop Fly
RunService.RenderStepped:Connect(function(dt)
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")

    if flyEnabled and root and hum then
        hum.PlatformStand = true
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end

        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.E) then dir = dir + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.Q) then dir = dir - Vector3.new(0, 1, 0) end

        root.AssemblyLinearVelocity = Vector3.zero
        if dir.Magnitude > 0 then
            root.CFrame = root.CFrame + (dir.Unit * flySpeed * dt)
        end
    elseif not flyEnabled and hum and hum.PlatformStand then
        hum.PlatformStand = false
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then part.CanCollide = true end
        end
    end
end)

-- Loop Aimbot & Tâm FOV
RunService.RenderStepped:Connect(function()
    if aimbotEnabled then
        local isHoldingRMB = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)

        if isHoldingRMB then
            local mousePos = UserInputService:GetMouseLocation()
            local target, minD = nil, fovRadius

            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild(aimPart) then
                    local part = p.Character[aimPart]
                    local sPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local d = (Vector2.new(sPos.X, sPos.Y) - mousePos).Magnitude
                        if d < minD then minD = d; target = part end
                    end
                end
            end

            if target then
                fovStroke.Color = Color3.fromRGB(0, 230, 153) -- Xanh lá khi khóa target
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
            else
                fovStroke.Color = Color3.fromRGB(255, 70, 70) -- Đỏ khi giữ chuột nhưng không có target
            end
        else
            fovStroke.Color = Color3.fromRGB(0, 230, 153) -- Mặc định
        end
    end
end)

Rayfield:Notify({
   Title = "AimHUB BY danglegend",
   Content = "Menu loaded successfully!",
   Duration = 4,
   Image = 4483362458,
})
