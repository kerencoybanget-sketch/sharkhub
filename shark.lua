-- SHARK HUB | Arsenal
-- loadstring(game:HttpGet("https://raw.githubusercontent.com/kerencoybanget-sketch/sharkhub/main/shark.lua"))()

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local Camera     = workspace.CurrentCamera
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
    aimbot     = false,
    silentAim  = false,
    esp        = false,
    bhop       = false,
    norecoil   = false,
    fov        = 150,
}

-- nearest enemy head
local function getTarget()
    local best, bd = nil, math.huge
    local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local h = p.Character:FindFirstChild("Head")
            local hm = p.Character:FindFirstChildOfClass("Humanoid")
            if h and hm and hm.Health > 0 then
                local pos, vis = Camera:WorldToViewportPoint(h.Position)
                if vis then
                    local d = Vector2.new(pos.X, pos.Y) - center
                    if d.Magnitude < cfg.fov and d.Magnitude < bd then
                        bd = d.Magnitude; best = p
                    end
                end
            end
        end
    end
    return best
end

-- ESP boxes
local espBoxes = {}
local function updateESP()
    -- clear old
    for p, box in pairs(espBoxes) do
        if not Players:FindFirstChild(p.Name) then
            box:Destroy(); espBoxes[p] = nil
        end
    end
    if not cfg.esp then
        for _, box in pairs(espBoxes) do box.Visible = false end
        return
    end
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local root = p.Character:FindFirstChild("HumanoidRootPart")
            local head = p.Character:FindFirstChild("Head")
            local hm   = p.Character:FindFirstChildOfClass("Humanoid")
            if root and head and hm and hm.Health > 0 then
                if not espBoxes[p] then
                    local box = Drawing.new("Square")
                    box.Color = Color3.fromRGB(255,50,50)
                    box.Thickness = 1
                    box.Filled = false
                    espBoxes[p] = box
                end
                local top, tv = Camera:WorldToViewportPoint(head.Position + Vector3.new(0,0.7,0))
                local bot, bv = Camera:WorldToViewportPoint(root.Position - Vector3.new(0,2.5,0))
                if tv and bv and top.Z > 0 then
                    local h2 = math.abs(top.Y - bot.Y)
                    local w2 = h2 * 0.5
                    espBoxes[p].Size = Vector2.new(w2, h2)
                    espBoxes[p].Position = Vector2.new(top.X - w2/2, top.Y)
                    espBoxes[p].Visible = true
                else
                    espBoxes[p].Visible = false
                end
            end
        end
    end
end

-- FOV circle
local fovCircle = Drawing.new("Circle")
fovCircle.Radius = cfg.fov
fovCircle.Color = Color3.fromRGB(255,255,255)
fovCircle.Thickness = 1
fovCircle.Filled = false
fovCircle.Visible = false
fovCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)

-- GUI
local sg = Instance.new("ScreenGui")
sg.Name = "SharkHub"
sg.ResetOnSpawn = false
sg.DisplayOrder = 999
sg.IgnoreGuiInset = true
sg.Parent = lp.PlayerGui

local win = Instance.new("Frame")
win.Size = UDim2.new(0,210,0,50)
win.Position = UDim2.new(0,50,0,50)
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
Instance.new("UICorner").Parent = tb
local tbf = Instance.new("Frame")
tbf.Size=UDim2.new(1,0,0.5,0); tbf.Position=UDim2.new(0,0,0.5,0)
tbf.BackgroundColor3=Color3.fromRGB(45,30,110); tbf.BorderSizePixel=0; tbf.Parent=tb
local titLbl = Instance.new("TextLabel")
titLbl.Size=UDim2.new(1,0,1,0)
titLbl.BackgroundTransparency=1
titLbl.Text="🦈 SHARK HUB | Arsenal"
titLbl.TextColor3=Color3.fromRGB(220,210,255)
titLbl.TextSize=12
titLbl.Font=Enum.Font.GothamBold
titLbl.TextXAlignment=Enum.TextXAlignment.Center
titLbl.Parent=tb

local rowY = 36

local function addSep(text)
    local l=Instance.new("TextLabel")
    l.Size=UDim2.new(1,-12,0,16)
    l.Position=UDim2.new(0,6,0,rowY)
    l.BackgroundTransparency=1
    l.Text=text
    l.TextColor3=Color3.fromRGB(65,55,120)
    l.TextSize=10
    l.Font=Enum.Font.GothamBold
    l.TextXAlignment=Enum.TextXAlignment.Left
    l.Parent=win
    rowY=rowY+18
end

local function addRow(label, key, onCb, offCb)
    local row=Instance.new("Frame")
    row.Size=UDim2.new(1,-12,0,34)
    row.Position=UDim2.new(0,6,0,rowY)
    row.BackgroundColor3=Color3.fromRGB(18,18,30)
    row.BorderSizePixel=0
    row.Parent=win
    local rc=Instance.new("UICorner"); rc.CornerRadius=UDim.new(0,5); rc.Parent=row
    local dot=Instance.new("Frame")
    dot.Size=UDim2.new(0,8,0,8)
    dot.Position=UDim2.new(0,8,0.5,-4)
    dot.BackgroundColor3=Color3.fromRGB(180,50,50)
    dot.BorderSizePixel=0; dot.Parent=row
    local dc=Instance.new("UICorner"); dc.CornerRadius=UDim.new(1,0); dc.Parent=dot
    local lbl=Instance.new("TextLabel")
    lbl.Size=UDim2.new(1,-70,1,0)
    lbl.Position=UDim2.new(0,22,0,0)
    lbl.BackgroundTransparency=1
    lbl.Text=label
    lbl.TextColor3=Color3.fromRGB(145,135,200)
    lbl.TextSize=11
    lbl.Font=Enum.Font.GothamBold
    lbl.TextXAlignment=Enum.TextXAlignment.Left
    lbl.Parent=row
    local stat=Instance.new("TextLabel")
    stat.Size=UDim2.new(0,34,1,0)
    stat.Position=UDim2.new(1,-38,0,0)
    stat.BackgroundTransparency=1
    stat.Text="OFF"
    stat.TextColor3=Color3.fromRGB(180,50,50)
    stat.TextSize=11
    stat.Font=Enum.Font.GothamBold
    stat.TextXAlignment=Enum.TextXAlignment.Right
    stat.Parent=row
    local btn=Instance.new("TextButton")
    btn.Size=UDim2.new(1,0,1,0)
    btn.BackgroundTransparency=1
    btn.Text=""; btn.Parent=row
    local on=false
    btn.MouseButton1Click:Connect(function()
        on=not on; cfg[key]=on
        dot.BackgroundColor3=on and Color3.fromRGB(50,220,100) or Color3.fromRGB(180,50,50)
        stat.Text=on and "ON" or "OFF"
        stat.TextColor3=on and Color3.fromRGB(50,220,100) or Color3.fromRGB(180,50,50)
        row.BackgroundColor3=on and Color3.fromRGB(14,26,14) or Color3.fromRGB(18,18,30)
        if on and onCb then task.spawn(onCb) end
        if not on and offCb then offCb() end
    end)
    rowY=rowY+38
end

addSep("── AIM ──")
addRow("Aimbot  [ RMB ]", "aimbot", nil, nil)
addRow("Silent Aim", "silentAim", nil, nil)
addRow("No Recoil", "norecoil", nil, nil)

addSep("── VISUAL ──")
addRow("ESP Boxes", "esp",
    function() fovCircle.Visible = true end,
    function() fovCircle.Visible = false end
)

addSep("── MOVEMENT ──")
addRow("Bhop", "bhop", nil, nil)

win.Size=UDim2.new(0,210,0,rowY+6)

-- AIMBOT
UIS.InputBegan:Connect(function(inp, gpe)
    if gpe or inp.UserInputType ~= Enum.UserInputType.MouseButton2 then return end
    if not cfg.aimbot then return end
    local t = getTarget()
    if t and t.Character then
        local head = t.Character:FindFirstChild("Head")
        if head then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, head.Position)
        end
    end
end)

-- SILENT AIM
local oldIndex
if cfg.silentAim then
    -- hooked on toggle, see RunService loop
end

-- MAIN LOOP
local tick2 = 0
RunService.Heartbeat:Connect(function(dt)
    tick2 = tick2 + dt

    -- bhop
    if cfg.bhop and hum and hrp then
        if hum.FloorMaterial ~= Enum.Material.Air then
            hum.Jump = true
        end
    end

    -- no recoil
    if cfg.norecoil and char then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then
            local handle = tool:FindFirstChild("Handle")
            if handle then
                -- nullify rotation delta via camera lock
                local cf = Camera.CFrame
                Camera.CFrame = CFrame.new(cf.Position, cf.Position + cf.LookVector)
            end
        end
    end

    -- ESP update tiap 0.05s
    if tick2 >= 0.05 then
        tick2 = 0
        updateESP()
        fovCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
        fovCircle.Radius = cfg.fov
    end
end)

-- SILENT AIM hook
local mt = getrawmetatable(game)
local old__index = mt.__index
local oldNewindex = mt.__newindex
setreadonly(mt, false)
mt.__newindex = function(t, k, v)
    if cfg.silentAim and k == "CFrame" and t:IsA("BasePart") then
        local tgt = getTarget()
        if tgt and tgt.Character then
            local head = tgt.Character:FindFirstChild("Head")
            if head then
                return oldNewindex(t, k, CFrame.new(v.Position, head.Position))
            end
        end
    end
    return oldNewindex(t, k, v)
end
setreadonly(mt, true)
