-- LocalScript: Đặt trong StarterPlayer -> StarterPlayerScripts (Hoặc chạy qua Executor)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Kiểm tra thiết bị Mobile
local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local isAimingMobile = false

--------------------------------------------------------------------------------
-- 1. LOAD RAYFIELD UI LIBRARY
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
-- 2. TẠO GIAO DIỆN HỖ TRỢ MOBILE & FOV CIRCLE
--------------------------------------------------------------------------------
local fovRadius = 150

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AimHUB_CoreGui"
screenGui.ResetOnSpawn = false
pcall(function() screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end)

-- Vòng tròn FOV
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

-- Nút AIM dành riêng cho Mobile
local mobileAimBtn = Instance.new("TextButton")
mobileAimBtn.Name = "MobileAimButton"
mobileAimBtn.Size = UDim2.new(0, 70, 0, 70)
mobileAimBtn.Position = UDim2.new(0.8, 0, 0.4, 0)
mobileAimBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
mobileAimBtn.BackgroundTransparency = 0.3
mobileAimBtn.Text = "AIM"
mobileAimBtn.TextColor3 = Color3.fromRGB(0, 230, 153)
mobileAimBtn.TextSize = 16
mobileAimBtn.Font = Enum.Font.SourceSansBold
mobileAimBtn.Active = true
mobileAimBtn.Draggable = true
mobileAimBtn.Visible = false
mobileAimBtn.Parent = screenGui

Instance.new("UICorner", mobileAimBtn).CornerRadius = UDim.new(1, 0)
local btnStroke = Instance.new("UIStroke")
btnStroke.Color = Color3.fromRGB(0, 230, 153)
btnStroke.Thickness = 1.5
btnStroke.Parent = mobileAimBtn

-- Sự kiện nhấn/nhả nút AIM trên Mobile
mobileAimBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        isAimingMobile = true
    end
end)

mobileAimBtn.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        isAimingMobile = false
    end
end)

--------------------------------------------------------------------------------
-- 3. CÁC TAB CHỨC NĂNG (RAYFIELD UI)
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
      if isMobile then
          mobileAimBtn.Visible = Value
      end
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
-- 4. LOGIC XỬ LÝ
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

-- Loop Fly (Hỗ trợ cả bàn phím PC và cần gạt Mobile)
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
        
        if isMobile then
            -- Dùng hướng di chuyển của Joystick trên Mobile
            if hum.MoveDirection.Magnitude > 0 then
                dir = hum.MoveDirection
            end
        else
            -- Dùng phím bấm trên PC
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - Camera.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + Camera.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.E) then dir = dir + Vector3.new(0, 1, 0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.Q) then dir = dir - Vector3.new(0, 1, 0) end
        end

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
        local isAiming = false
        local targetPositionScreen = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

        if isMobile then
            isAiming = isAimingMobile
        else
            isAiming = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
            targetPositionScreen = UserInputService:GetMouseLocation()
        end

        if isAiming then
            local target, minD = nil, fovRadius

            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild(aimPart) then
                    local part = p.Character[aimPart]
                    local sPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                    if onScreen then
                        local d = (Vector2.new(sPos.X, sPos.Y) - targetPositionScreen).Magnitude
                        if d < minD then minD = d; target = part end
                    end
                end
            end

            if target then
                fovStroke.Color = Color3.fromRGB(0, 230, 153)
                Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
            else
                fovStroke.Color = Color3.fromRGB(255, 70, 70)
            end
        else
            fovStroke.Color = Color3.fromRGB(0, 230, 153)
        end
    end
end)

Rayfield:Notify({
   Title = "AimHUB BY danglegend",
   Content = isMobile and "Cross-Platform Loaded (Mobile Detected)" or "Cross-Platform Loaded (PC Detected)",
   Duration = 4,
   Image = 4483362458,
})
