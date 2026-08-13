-- Ragdoll Engine Troll Script (с кнопкой)
-- Touch Fling + сильный физический отлёт
-- by Bin

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local function getCharacter(plr)
    return plr.Character or plr.CharacterAdded:Wait()
end

-- Жёсткий физический флинг (не визуал)
local function hardFling(target)
    local char = getCharacter(target)
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    -- сбрасываем состояние, чтобы точно полетело
    hum.PlatformStand = true
    hum:ChangeState(Enum.HumanoidStateType.Physics)

    local bodyVel = Instance.new("BodyVelocity")
    bodyVel.MaxForce = Vector3.new(1e10, 1e10, 1e10)
    bodyVel.P = 1e5
    bodyVel.Velocity = Vector3.new(
        math.random(-280, 280),
        math.random(180, 320),
        math.random(-280, 280)
    )
    bodyVel.Parent = hrp

    local bodyAng = Instance.new("BodyAngularVelocity")
    bodyAng.MaxTorque = Vector3.new(1e10, 1e10, 1e10)
    bodyAng.P = 1e5
    bodyAng.AngularVelocity = Vector3.new(
        math.random(-90, 90),
        math.random(-90, 90),
        math.random(-90, 90)
    )
    bodyAng.Parent = hrp

    -- держим дольше, чтобы точно улетело далеко
    task.delay(0.55, function()
        if bodyVel then bodyVel:Destroy() end
        if bodyAng then bodyAng:Destroy() end
        if hum then
            hum.PlatformStand = false
        end
    end)
end

-- Touch fling (при касании)
local function setupTouchFling()
    local char = getCharacter(LocalPlayer)
    local hrp = char:WaitForChild("HumanoidRootPart")

    hrp.Touched:Connect(function(hit)
        local otherChar = hit:FindFirstAncestorOfClass("Model")
        if not otherChar then return end
        local otherPlr = Players:GetPlayerFromCharacter(otherChar)
        if otherPlr and otherPlr ~= LocalPlayer then
            hardFling(otherPlr)
        end
    end)
end

-- Массовый жёсткий флинг
local function massHardFling(radius)
    radius = radius or 35
    local myHRP = getCharacter(LocalPlayer):FindFirstChild("HumanoidRootPart")
    if not myHRP then return end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local dist = (char.HumanoidRootPart.Position - myHRP.Position).Magnitude
                if dist <= radius then
                    hardFling(plr)
                end
            end
        end
    end
end

-- ========== GUI кнопка ==========
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BinTrollGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local Button = Instance.new("TextButton")
Button.Name = "FlingButton"
Button.Size = UDim2.new(0, 160, 0, 45)
Button.Position = UDim2.new(0.5, -80, 0.85, 0)
Button.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
Button.TextColor3 = Color3.fromRGB(255, 255, 255)
Button.Font = Enum.Font.GothamBold
Button.TextSize = 16
Button.Text = "ОТЪЕБАТЬ ВСЕХ"
Button.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = Button

Button.MouseButton1Click:Connect(function()
    massHardFling(40)
end)

-- Автозапуск touch-fling
setupTouchFling()
