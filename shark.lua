-- SHARK HUB | Realistic Ragdoll MMA
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/kerencoybanget-sketch/sharkhub/main/shark.lua"))()

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local Debris     = game:GetService("Debris")
local lp         = Players.LocalPlayer

local old = lp.PlayerGui:FindFirstChild("SharkHub")
if old then old:Destroy() end

local char = lp.Character or lp.CharacterAdded:Wait()
local hum  = char:WaitForChild("Humanoid")
local hrp  = char:WaitForChild("HumanoidRootPart")

lp.CharacterAdded:Connect(function(c)
    char = c
    hum  = c:WaitForChild("Humanoid")
    hrp  = c:WaitForChild("HumanoidRootPart")
end)

local cfg = {
    speed=false, bhop=false,
    autoPunch=false, fling=false,
    autoParry=false, antiRagdoll=false,
}

local function nearest()
    local best, bd = nil, math.huge
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local h = p.Character:FindFirstChildOfClass("Humanoid")
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            if h and r and h.Health > 0 then
                local d = (hrp.Position - r.Position).Magnitude
                if d < bd then bd=d; best=p end
            end
        end
    end
    return best
end

local sg = Instance.new("ScreenGui")
sg.Name = "SharkHub"
sg.ResetOnSpawn = false
sg.DisplayOrder = 999
sg.IgnoreGuiInset = true
sg.Parent = lp.PlayerGui

local win = Instance.new("Frame")
win.Size = UDim2.new(0, 210, 0, 50)
win.Position = UDim2.new(0, 50, 0, 50)
win.BackgroundColor3 = Color3.fromRGB(12,12,20)
win.BorderSizePixel = 0
win.Active = true
win.Draggable = true
win.Parent = sg
Instance.new("UICorner").Parent = win

local tb = Instance.new("Frame")
tb.Size = UDim2.new(1,0,0,32)
tb.BackgroundColor3 = Color3.fromRGB(45,30,110)
tb.BorderSizePixel = 0
tb.Parent = win
local tbc = Instance.new("UICorner"); tbc.Parent = tb
local tbf = Instance.new("Frame")
tbf.Size=UDim2.new(1,0,0.5,0); tbf.Position=UDim2.new(0,0,0.5,0)
tbf.BackgroundColor3=Color3.fromRGB(45,30,110); tbf.BorderSizePixel=0; tbf.Parent=tb

local titLbl = Instance.new("TextLabel")
titLbl.Size = UDim2.new(1,0,1,0)
titLbl.BackgroundTransparency = 1
titLbl.Text = "🦈 SHARK HUB"
titLbl.TextColor3 = Color3.fromRGB(220,210,255)
titLbl.TextSize = 13
titLbl.Font = Enum.Font.GothamBold
titLbl.TextXAlignment = Enum.TextXAlignment.Center
titLbl.Parent = tb

local rowY = 36

local function addSep(text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1,-12,0,16)
    l.Position = UDim2.new(0,6,0,rowY)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = Color3.fromRGB(65,55,120)
    l.TextSize = 10
    l.Font = Enum.Font.GothamBold
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = win
    rowY = rowY + 18
end

local function addRow(label, key, onCb, offCb)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1,-12,0,34)
    row.Position = UDim2.new(0,6,0,rowY)
    row.BackgroundColor3 = Color3.fromRGB(18,18,30)
    row.BorderSizePixel = 0
    row.Parent = win
    local rc = Instance.new("UICorner"); rc.CornerRadius=UDim.new(0,5); rc.Parent=row

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0,8,0,8)
    dot.Position = UDim2.new(0,8,0.5,-4)
    dot.BackgroundColor3 = Color3.fromRGB(180,50,50)
    dot.BorderSizePixel = 0
    dot.Parent = row
    local dc=Instance.new("UICorner"); dc.CornerRadius=UDim.new(1,0); dc.Parent=dot

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1,-70,1,0)
    lbl.Position = UDim2.new(0,22,0,0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.TextColor3 = Color3.fromRGB(145,135,200)
    lbl.TextSize = 11
    lbl.Font = Enum.Font.GothamBold
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local stat = Instance.new("TextLabel")
    stat.Size = UDim2.new(0,34,1,0)
    stat.Position = UDim2.new(1,-38,0,0)
    stat.BackgroundTransparency = 1
    stat.Text = "OFF"
    stat.TextColor3 = Color3.fromRGB(180,50,50)
    stat.TextSize = 11
    stat.Font = Enum.Font.GothamBold
    stat.TextXAlignment = Enum.TextXAlignment.Right
    stat.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1,0,1,0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = row

    local on = false
    btn.MouseButton1Click:Connect(function()
        on = not on
        cfg[key] = on
        dot.BackgroundColor3 = on and Color3.fromRGB(50,220,100) or Color3.fromRGB(180,50,50)
        stat.Text = on and "ON" or "OFF"
        stat.TextColor3 = on and Color3.fromRGB(50,220,100) or Color3.fromRGB(180,50,50)
        lbl.TextColor3 = on and Color3.fromRGB(220,215,255) or Color3.fromRGB(145,135,200)
        row.BackgroundColor3 = on and Color3.fromRGB(14,26,14) or Color3.fromRGB(18,18,30)
        if on and onCb then task.spawn(onCb) end
        if not on and offCb then offCb() end
    end)

    rowY = rowY + 38
end

addSep("── COMBAT ──")
addRow("Auto Punch", "autoPunch", function()
    while cfg.autoPunch do
        local e = nearest()
        if e and e.Character and hrp then
            local er = e.Character:FindFirstChild("HumanoidRootPart")
            if er then
                if (hrp.Position - er.Position).Magnitude > 6 then
                    hrp.CFrame = er.CFrame * CFrame.new(0,0,4)
                end
                local att = hrp:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", hrp)
                local lv = Instance.new("LinearVelocity")
                lv.VectorVelocity = (er.Position - hrp.Position).Unit * 80
                lv.MaxForce = 8000
                lv.Attachment0 = att
                lv.Parent = hrp
                Debris:AddItem(lv, 0.12)
            end
        end
        task.wait(0.4)
    end
end)

addRow("Fling [ E ]", "fling")

addRow("Auto Parry", "autoParry", function()
    while cfg.autoParry do
        if hum then
            hum:ChangeState(Enum.HumanoidStateType.Physics)
            task.wait(0.08)
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end
        task.wait(0.5)
    end
end)

addSep("── MOVEMENT ──")
addRow("Speed (60)", "speed", nil, function()
    task.wait(0.05)
    if char then
        local h = char:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = 16 end
    end
end)
addRow("Bhop", "bhop")

addSep("── DEFENSE ──")
addRow("Anti Ragdoll", "antiRagdoll")

win.Size = UDim2.new(0, 210, 0, rowY+6)

local hbTick = 0
RunService.Heartbeat:Connect(function(dt)
    hbTick = hbTick + dt
    if hbTick < 0.1 then return end
    hbTick = 0
    if not char or not hrp or not hum then return end
    if cfg.speed then hum.WalkSpeed = 60 end
    if cfg.antiRagdoll then
        for _, m in pairs(char:GetDescendants()) do
            if m:IsA("Motor6D") then m.Enabled = true end
        end
        if hum:GetState() ~= Enum.HumanoidStateType.Running then
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end
    end
end)

UIS.JumpRequest:Connect(function()
    if cfg.bhop and hum then hum.Jump = true end
end)

UIS.InputBegan:Connect(function(inp, gpe)
    if gpe then return end
    if inp.KeyCode == Enum.KeyCode.E and cfg.fling then
        local e = nearest()
        if e and e.Character then
            local er = e.Character:FindFirstChild("HumanoidRootPart")
            if er then
                local att = er:FindFirstChildOfClass("Attachment") or Instance.new("Attachment", er)
                local lv = Instance.new("LinearVelocity")
                lv.VectorVelocity = Vector3.new(math.random(-1,1)*280, 200, math.random(-1,1)*280)
                lv.MaxForce = 9000
                lv.Attachment0 = att
                lv.Parent = er
                Debris:AddItem(lv, 0.2)
                for _, m in pairs(e.Character:GetDescendants()) do
                    if m:IsA("Motor6D") then m.Enabled = false end
                end
            end
        end
    end
end)
