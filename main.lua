local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

local reachEnabled = false
local cachedBall = nil

local function findClosestBall()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local myPos = hrp.Position
    local closest, minDist = nil, 300
    for _, obj in workspace:GetDescendants() do
        if obj:IsA("BasePart") then
            local n = obj.Name:lower()
            if n == "footballmain" or n == "pigskin" or n:find("football") then
                local dist = (obj.Position - myPos).Magnitude
                if dist < minDist then
                    minDist = dist
                    closest = obj
                end
            end
        end
    end
    return closest
end

local function detach(ball, char)
    if not ball then return end
    for _, d in ipairs(ball:GetDescendants()) do
        if d:IsA("WeldConstraint") or d:IsA("Weld") or d:IsA("Motor6D")
            or d:IsA("Attachment") or d:IsA("JointInstance") then
            pcall(function() d:Destroy() end)
        end
    end
    local p = ball.Parent
    while p and p ~= workspace do
        if p == char then
            pcall(function() ball.Parent = workspace end)
            break
        end
        p = p.Parent
    end
end

local function placeBall()
    local ball = cachedBall or findClosestBall()
    if not ball then return end
    cachedBall = ball

    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    detach(ball, char)

    pcall(function() ball:SetNetworkOwner(player) end)

    pcall(function()
        ball.Anchored = false
        ball.CanCollide = false
        ball.AssemblyLinearVelocity = Vector3.zero
        ball.AssemblyAngularVelocity = Vector3.zero
        ball.CFrame = hrp.CFrame * CFrame.new(0, 2.5, -4)
        ball.Anchored = true
    end)
end

local Gui = Instance.new("ScreenGui", player.PlayerGui)
Gui.Name = "HalloweenReachGui"
Gui.ResetOnSpawn = false
local Frame = Instance.new("Frame", Gui)
Frame.Size = UDim2.new(0, 260, 0, 160)
Frame.Position = UDim2.new(0.5, -130, 0.35, -80)
Frame.BackgroundColor3 = Color3.fromRGB(18, 10, 25)
Frame.Active = true
Frame.Draggable = true
Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 12)
local Stroke = Instance.new("UIStroke", Frame)
Stroke.Color = Color3.fromRGB(255, 120, 0)
Stroke.Thickness = 2
local Title = Instance.new("TextLabel", Frame)
Title.Size = UDim2.new(1, 0, 0, 44)
Title.BackgroundTransparency = 1
Title.Text = "🎃 zern BALL TP 🎃"
Title.TextColor3 = Color3.fromRGB(255, 140, 0)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
local ToggleBtn = Instance.new("TextButton", Frame)
ToggleBtn.Size = UDim2.new(0.88, 0, 0, 38)
ToggleBtn.Position = UDim2.new(0.06, 0, 0.26, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(80, 20, 20)
ToggleBtn.Text = "TP: OFF"
ToggleBtn.TextColor3 = Color3.new(1, 1, 1)
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.TextSize = 14
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 8)
local Footer = Instance.new("TextLabel", Frame)
Footer.Size = UDim2.new(1, 0, 0, 20)
Footer.Position = UDim2.new(0, 0, 0.80, 0)
Footer.BackgroundTransparency = 1
Footer.Text = "Happy Halloween 👻"
Footer.TextColor3 = Color3.fromRGB(180, 120, 220)
Footer.Font = Enum.Font.Gotham
Footer.TextSize = 11

ToggleBtn.MouseButton1Click:Connect(function()
    reachEnabled = not reachEnabled
    ToggleBtn.Text = reachEnabled and "TP: ON" or "TP: OFF"
    ToggleBtn.BackgroundColor3 = reachEnabled and Color3.fromRGB(40, 160, 40) or Color3.fromRGB(80, 20, 20)

    if reachEnabled then
        placeBall()
    elseif cachedBall then
        pcall(function()
            cachedBall.Anchored = false
            cachedBall.CanCollide = true
            cachedBall.AssemblyLinearVelocity = Vector3.zero
            cachedBall.AssemblyAngularVelocity = Vector3.zero
        end)
    end
end)

UIS.InputBegan:Connect(function(input, gpe)
    if not gpe and input.KeyCode == Enum.KeyCode.LeftShift then
        Frame.Visible = not Frame.Visible
    end
end)
