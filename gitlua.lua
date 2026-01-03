-- [[ FTAP: Pallet Wings Ultimate Hub ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

-- 既存のGUIを削除（再実行用）
if CoreGui:FindFirstChild("PalletWingHub") then
    CoreGui.PalletWingHub:Destroy()
end

-- GUIデザイン
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PalletWingHub"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

local Main = Instance.new("Frame")
Main.Name = "MainFrame"
Main.Size = UDim2.new(0, 320, 0, 200)
Main.Position = UDim2.new(0.5, -160, 0.4, 0)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = Main

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 35)
TopBar.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
TopBar.BorderSizePixel = 0
TopBar.Parent = Main

local TopCorner = UICorner:Clone()
TopCorner.Parent = TopBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.Text = "PALLET WINGS HUB"
Title.TextColor3 = Color3.fromRGB(255, 170, 0)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.BackgroundTransparency = 1
Title.Parent = TopBar

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 280, 0, 50)
ToggleBtn.Position = UDim2.new(0.5, -140, 0.4, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(163, 124, 86)
ToggleBtn.Text = "羽を呼び出す (Enable)"
ToggleBtn.TextColor3 = Color3.new(1, 1, 1)
ToggleBtn.Font = Enum.Font.GothamSemibold
ToggleBtn.TextSize = 16
ToggleBtn.Parent = Main

local btnCorner = UICorner:Clone()
btnCorner.Parent = ToggleBtn

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, 0, 0, 30)
Status.Position = UDim2.new(0, 0, 0.75, 0)
Status.Text = "FTAP Optimized | No Collision"
Status.TextColor3 = Color3.fromRGB(150, 150, 150)
Status.BackgroundTransparency = 1
Status.Font = Enum.Font.Gotham
Status.TextSize = 12
Status.Parent = Main

-- 羽のロジック
local active = false
local motors = {}
local wingModel = nil
local connection = nil

local function toggleWings()
    active = not active
    if active then
        ToggleBtn.Text = "羽をしまう (Disable)"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(120, 60, 60)
        
        local char = player.Character
        if not char then return end
        wingModel = Instance.new("Model", char)
        wingModel.Name = "PalletWings"

        local function createPiece(side, idx, last)
            local sm = (side == "Left" and -1 or 1)
            local b = Instance.new("Part", wingModel)
            b.Size = Vector3.new(0.1, 0.1, 0.1); b.Transparency = 1; b.CanCollide = false
            for i = -1, 1 do
                local p = Instance.new("Part", b)
                p.Size = Vector3.new(2.8, 0.15, 0.4); p.Color = Color3.fromRGB(163, 124, 86); p.Material = Enum.Material.Wood
                p.CanCollide = false; p.Massless = true
                local w = Instance.new("Weld", p); w.Part0 = b; w.Part1 = p; w.C0 = CFrame.new(0, 0, i * 0.75)
            end
            local m = Instance.new("Motor6D", last)
            m.Part0 = last; m.Part1 = b
            m.C0 = (idx == 1) and (CFrame.new(0.6 * sm, 1, 0.5) * CFrame.Angles(0, math.rad(90 * sm), 0)) or CFrame.new(0, 0, 2.3)
            table.insert(motors, {m = m, i = idx, s = sm})
            return b
        end

        local hrp = char:WaitForChild("HumanoidRootPart")
        local l, r = hrp, hrp
        for i = 1, 3 do l = createPiece("Left", i, l); r = createPiece("Right", i, r) end
        
        connection = RunService.RenderStepped:Connect(function()
            local t = tick() * 3.5
            for _, d in ipairs(motors) do
                d.m.C1 = CFrame.Angles(0, math.sin(t - (d.i * 0.4)) * math.rad(35) * d.s, 0)
            end
        end)
    else
        if wingModel then wingModel:Destroy() end
        if connection then connection:Disconnect() end
        motors = {}
        ToggleBtn.Text = "羽を呼び出す (Enable)"
        ToggleBtn.BackgroundColor3 = Color3.fromRGB(163, 124, 86)
    end
end

ToggleBtn.MouseButton1Click:Connect(toggleWings)
print("Pallet Wings Hub Loaded!")