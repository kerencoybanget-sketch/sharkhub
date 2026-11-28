-- SHARK HUB | Arsenal v2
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
    char=c; hum=c:WaitForChild("Humanoid"); hrp=c:WaitForChild("HumanoidRootPart")
end)

local cfg = {
    aimbot=false, silentAim=false, norecoil=false,
    espBox=false, espTracer=false, espName=false, espDist=false,
    bhop=false, speed=false, godmode=false,
    hitpart="Head",
}
local hitparts = {"Head","Torso","HumanoidRootPart"}
local hitpartIdx = 1

local function getTarget()
    local best, bd = nil, math.huge
    local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local part = p.Character:FindFirstChild(cfg.hitpart) or p.Character:FindFirstChild("HumanoidRootPart")
            local hm   = p.Character:FindFirstChildOfClass("Humanoid")
            if part and hm and hm.Health > 0 then
                local pos, vis = Camera:WorldToViewportPoint(part.Position)
                if vis and pos.Z > 0 then
                    local d = (Vector2.new(pos.X,pos.Y)-center).Magnitude
                    if d < bd then bd=d; best=p end
                end
            end
        end
    end
    return best
end

-- drawings
local espData = {}
local function clearESP()
    for _, d in pairs(espData) do
        if d.box   then d.box:Remove()   end
        if d.tracer then d.tracer:Remove() end
        if d.name  then d.name:Remove()  end
        if d.dist  then d.dist:Remove()  end
    end
    espData = {}
end

local function updateESP()
    for p, d in pairs(espData) do
        if not Players:FindFirstChild(p.Name) or not p.Character then
            if d.box    then d.box:Remove()    end
            if d.tracer then d.tracer:Remove() end
            if d.name   then d.name:Remove()   end
            if d.dist   then d.dist:Remove()   end
            espData[p] = nil
        end
    end
    local anyESP = cfg.espBox or cfg.espTracer or cfg.espName or cfg.espDist
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local root = p.Character:FindFirstChild("HumanoidRootPart")
            local head = p.Character:FindFirstChild("Head")
            local hm   = p.Character:FindFirstChildOfClass("Humanoid")
            if root and head and hm and hm.Health > 0 then
                if not espData[p] then
                    espData[p] = {
                        box    = Drawing.new("Square"),
                        tracer = Drawing.new("Line"),
                        name   = Drawing.new("Text"),
                        dist   = Drawing.new("Text"),
                    }
                    espData[p].box.Color      = Color3.fromRGB(220,60,60)
                    espData[p].box.Thickness  = 1
                    espData[p].box.Filled     = false
                    espData[p].tracer.Color   = Color3.fromRGB(220,60,60)
                    espData[p].tracer.Thickness = 1
                    espData[p].name.Color     = Color3.fromRGB(255,255,255)
                    espData[p].name.Size      = 13
                    espData[p].name.Center    = true
                    espData[p].name.Outline   = true
                    espData[p].dist.Color     = Color3.fromRGB(200,200,200)
                    espData[p].dist.Size      = 11
                    espData[p].dist.Center    = true
                    espData[p].dist.Outline   = true
                end
                local d = espData[p]
                local topPos, tv = Camera:WorldToViewportPoint(head.Position + Vector3.new(0,0.7,0))
                local botPos, _  = Camera:WorldToViewportPoint(root.Position - Vector3.new(0,2.5,0))
                local visible = tv and topPos.Z > 0
                local bh = math.abs(topPos.Y - botPos.Y)
                local bw = bh * 0.5
                local cx = topPos.X
                local dist = (hrp.Position - root.Position).Magnitude

                d.box.Visible    = visible and cfg.espBox
                d.tracer.Visible = visible and cfg.espTracer
                d.name.Visible   = visible and cfg.espName
                d.dist.Visible   = visible and cfg.espDist

                if visible then
                    d.box.Size     = Vector2.new(bw, bh)
                    d.box.Position = Vector2.new(cx - bw/2, topPos.Y)
                    d.tracer.From  = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
                    d.tracer.To    = Vector2.new(cx, botPos.Y)
                    d.name.Text    = p.DisplayName
                    d.name.Position= Vector2.new(cx, topPos.Y - 15)
                    d.dist.Text    = math.floor(dist).."m"
                    d.dist.Position= Vector2.new(cx, botPos.Y + 2)
                end
            end
        end
    end
end

-- GUI
local sg = Instance.new("ScreenGui")
sg.Name="SharkHub"; sg.ResetOnSpawn=false
sg.DisplayOrder=999; sg.IgnoreGuiInset=true
sg.Parent=lp.PlayerGui

local win = Instance.new("Frame")
win.Size=UDim2.new(0,280,0,420)
win.Position=UDim2.new(0,50,0,50)
win.BackgroundColor3=Color3.fromRGB(28,28,32)
win.BorderSizePixel=0
win.Active=true; win.Draggable=true
win.Parent=sg
local wc=Instance.new("UICorner"); wc.CornerRadius=UDim.new(0,6); wc.Parent=win

-- topbar
local topbar=Instance.new("Frame")
topbar.Size=UDim2.new(1,0,0,36)
topbar.BackgroundColor3=Color3.fromRGB(20,20,24)
topbar.BorderSizePixel=0; topbar.Parent=win
local tc=Instance.new("UICorner"); tc.CornerRadius=UDim.new(0,6); tc.Parent=topbar
local tbfix=Instance.new("Frame")
tbfix.Size=UDim2.new(1,0,0.5,0); tbfix.Position=UDim2.new(0,0,0.5,0)
tbfix.BackgroundColor3=Color3.fromRGB(20,20,24); tbfix.BorderSizePixel=0; tbfix.Parent=topbar
local logo=Instance.new("TextLabel")
logo.Size=UDim2.new(1,0,1,0); logo.BackgroundTransparency=1
logo.Text="🦈  SHARK HUB  |  Arsenal"
logo.TextColor3=Color3.fromRGB(220,210,255)
logo.TextSize=13; logo.Font=Enum.Font.GothamBold
logo.Parent=topbar

-- close btn
local closeBtn=Instance.new("TextButton")
closeBtn.Size=UDim2.new(0,24,0,24)
closeBtn.Position=UDim2.new(1,-28,0,6)
closeBtn.BackgroundColor3=Color3.fromRGB(180,50,50)
closeBtn.Text="×"; closeBtn.TextColor3=Color3.new(1,1,1)
closeBtn.TextSize=16; closeBtn.Font=Enum.Font.GothamBold
closeBtn.BorderSizePixel=0; closeBtn.Parent=topbar
local cc=Instance.new("UICorner"); cc.CornerRadius=UDim.new(0,4); cc.Parent=closeBtn
closeBtn.MouseButton1Click:Connect(function() win.Visible=false end)

-- sidebar tabs
local tabs = {"Combat","Visuals","Movement","Misc"}
local tabBtns = {}
local tabContent = {}
local activeTab = "Combat"

local sidebar=Instance.new("Frame")
sidebar.Size=UDim2.new(0,80,1,-36)
sidebar.Position=UDim2.new(0,0,0,36)
sidebar.BackgroundColor3=Color3.fromRGB(20,20,24)
sidebar.BorderSizePixel=0; sidebar.Parent=win
local sl=Instance.new("UICorner"); sl.CornerRadius=UDim.new(0,6); sl.Parent=sidebar
local sfix=Instance.new("Frame")
sfix.Size=UDim2.new(0.5,0,1,0); sfix.Position=UDim2.new(0.5,0,0,0)
sfix.BackgroundColor3=Color3.fromRGB(20,20,24); sfix.BorderSizePixel=0; sfix.Parent=sidebar

local content=Instance.new("Frame")
content.Size=UDim2.new(1,-88,1,-44)
content.Position=UDim2.new(0,84,0,40)
content.BackgroundTransparency=1
content.Parent=win

local function setTab(name)
    activeTab=name
    for _, t in pairs(tabs) do
        local btn=tabBtns[t]
        if t==name then
            btn.BackgroundColor3=Color3.fromRGB(45,30,110)
            btn.TextColor3=Color3.fromRGB(220,210,255)
        else
            btn.BackgroundColor3=Color3.fromRGB(20,20,24)
            btn.TextColor3=Color3.fromRGB(100,100,120)
        end
        if tabContent[t] then tabContent[t].Visible=(t==name) end
    end
end

for i, name in ipairs(tabs) do
    local btn=Instance.new("TextButton")
    btn.Size=UDim2.new(1,-4,0,36)
    btn.Position=UDim2.new(0,2,0,(i-1)*40+8)
    btn.BackgroundColor3=Color3.fromRGB(20,20,24)
    btn.Text=name
    btn.TextColor3=Color3.fromRGB(100,100,120)
    btn.TextSize=11; btn.Font=Enum.Font.GothamBold
    btn.BorderSizePixel=0; btn.Parent=sidebar
    local bc=Instance.new("UICorner"); bc.CornerRadius=UDim.new(0,4); bc.Parent=btn
    tabBtns[name]=btn

    local page=Instance.new("ScrollingFrame")
    page.Size=UDim2.new(1,0,1,0)
    page.BackgroundTransparency=1
    page.BorderSizePixel=0
    page.ScrollBarThickness=3
    page.ScrollBarImageColor3=Color3.fromRGB(80,60,160)
    page.Visible=false; page.Parent=content
    tabContent[name]=page
    local ul=Instance.new("UIListLayout")
    ul.SortOrder=Enum.SortOrder.LayoutOrder
    ul.Padding=UDim.new(0,4); ul.Parent=page

    btn.MouseButton1Click:Connect(function() setTab(name) end)
end

-- row builder
local function makeToggle(parent, label, key, onCb, offCb)
    local row=Instance.new("Frame")
    row.Size=UDim2.new(1,0,0,36)
    row.BackgroundColor3=Color3.fromRGB(34,34,40)
    row.BorderSizePixel=0; row.LayoutOrder=#parent:GetChildren()
    row.Parent=parent
    local rc=Instance.new("UICorner"); rc.CornerRadius=UDim.new(0,5); rc.Parent=row

    local lbl=Instance.new("TextLabel")
    lbl.Size=UDim2.new(1,-54,1,0)
    lbl.Position=UDim2.new(0,10,0,0)
    lbl.BackgroundTransparency=1
    lbl.Text=label
    lbl.TextColor3=Color3.fromRGB(180,175,210)
    lbl.TextSize=11; lbl.Font=Enum.Font.GothamBold
    lbl.TextXAlignment=Enum.TextXAlignment.Left
    lbl.Parent=row

    -- checkbox
    local cb=Instance.new("Frame")
    cb.Size=UDim2.new(0,20,0,20)
    cb.Position=UDim2.new(1,-30,0.5,-10)
    cb.BackgroundColor3=Color3.fromRGB(50,50,60)
    cb.BorderSizePixel=0; cb.Parent=row
    local cbc=Instance.new("UICorner"); cbc.CornerRadius=UDim.new(0,3); cbc.Parent=cb
    local tick=Instance.new("TextLabel")
    tick.Size=UDim2.new(1,0,1,0)
    tick.BackgroundTransparency=1
    tick.Text=""; tick.TextColor3=Color3.fromRGB(100,220,100)
    tick.TextSize=14; tick.Font=Enum.Font.GothamBold
    tick.Parent=cb

    local btn=Instance.new("TextButton")
    btn.Size=UDim2.new(1,0,1,0)
    btn.BackgroundTransparency=1; btn.Text=""; btn.Parent=row

    local on=false
    btn.MouseButton1Click:Connect(function()
        on=not on; cfg[key]=on
        cb.BackgroundColor3=on and Color3.fromRGB(80,60,160) or Color3.fromRGB(50,50,60)
        tick.Text=on and "✓" or ""
        row.BackgroundColor3=on and Color3.fromRGB(38,30,55) or Color3.fromRGB(34,34,40)
        if on and onCb then task.spawn(onCb) end
        if not on and offCb then offCb() end
    end)
    return row
end

local function makeSep(parent, text)
    local l=Instance.new("TextLabel")
    l.Size=UDim2.new(1,0,0,22)
    l.BackgroundTransparency=1
    l.Text=text
    l.TextColor3=Color3.fromRGB(80,70,130)
    l.TextSize=10; l.Font=Enum.Font.GothamBold
    l.TextXAlignment=Enum.TextXAlignment.Left
    l.LayoutOrder=#parent:GetChildren()
    l.Parent=parent
end

local function makeSelector(parent, label, options, onSelect)
    local row=Instance.new("Frame")
    row.Size=UDim2.new(1,0,0,36)
    row.BackgroundColor3=Color3.fromRGB(34,34,40)
    row.BorderSizePixel=0; row.LayoutOrder=#parent:GetChildren()
    row.Parent=parent
    local rc=Instance.new("UICorner"); rc.CornerRadius=UDim.new(0,5); rc.Parent=row

    local lbl=Instance.new("TextLabel")
    lbl.Size=UDim2.new(0.5,0,1,0)
    lbl.Position=UDim2.new(0,10,0,0)
    lbl.BackgroundTransparency=1
    lbl.Text=label
    lbl.TextColor3=Color3.fromRGB(180,175,210)
    lbl.TextSize=11; lbl.Font=Enum.Font.GothamBold
    lbl.TextXAlignment=Enum.TextXAlignment.Left
    lbl.Parent=row

    local idx=1
    local val=Instance.new("TextButton")
    val.Size=UDim2.new(0.45,0,0,24)
    val.Position=UDim2.new(0.52,0,0.5,-12)
    val.BackgroundColor3=Color3.fromRGB(50,40,80)
    val.Text=options[1]
    val.TextColor3=Color3.fromRGB(200,190,255)
    val.TextSize=10; val.Font=Enum.Font.GothamBold
    val.BorderSizePixel=0; val.Parent=row
    local vc=Instance.new("UICorner"); vc.CornerRadius=UDim.new(0,4); vc.Parent=val

    val.MouseButton1Click:Connect(function()
        idx=idx%#options+1
        val.Text=options[idx]
        if onSelect then onSelect(options[idx]) end
    end)
end

-- COMBAT TAB
local cPage=tabContent["Combat"]
makeSep(cPage, "  AIM")
makeToggle(cPage,"Aimbot  [ RMB ]","aimbot")
makeToggle(cPage,"Silent Aim","silentAim")
makeToggle(cPage,"No Recoil","norecoil")
makeSep(cPage, "  HIT PART")
makeSelector(cPage,"Hit Part",hitparts,function(v) cfg.hitpart=v end)

-- VISUALS TAB
local vPage=tabContent["Visuals"]
makeSep(vPage, "  ESP")
makeToggle(vPage,"Box ESP","espBox")
makeToggle(vPage,"Tracer ESP","espTracer")
makeToggle(vPage,"Names ESP","espName")
makeToggle(vPage,"Distance ESP","espDist")

-- MOVEMENT TAB
local mPage=tabContent["Movement"]
makeSep(mPage, "  MOVEMENT")
makeToggle(mPage,"Bhop","bhop")
makeToggle(mPage,"Speed Hack","speed",nil,function()
    if char then local h=char:FindFirstChildOfClass("Humanoid"); if h then h.WalkSpeed=16 end end
end)

-- MISC TAB
local miscPage=tabContent["Misc"]
makeSep(miscPage,"  PLAYER")
makeToggle(miscPage,"God Mode","godmode",function()
    if hum then hum.HealthChanged:Connect(function()
        if cfg.godmode then hum.Health=hum.MaxHealth end
    end) end
end)
makeToggle(miscPage,"Inf Jump","infJump")
makeSep(miscPage,"  UTILS")
makeToggle(miscPage,"Full Bright","fullbright",function()
    game:GetService("Lighting").Brightness=10
    game:GetService("Lighting").ClockTime=14
end,function()
    game:GetService("Lighting").Brightness=1
    game:GetService("Lighting").ClockTime=12
end)
makeToggle(miscPage,"Anti AFK","antiAfk",function()
    local vrs=game:GetService("VirtualUser")
    game:GetService("Players").LocalPlayer.Idled:Connect(function()
        if cfg.antiAfk then vrs:Button2Down(Vector2.new(0,0),CFrame.new()); task.wait(1); vrs:Button2Up(Vector2.new(0,0),CFrame.new()) end
    end)
end)

cfg.infJump=false
setTab("Combat")

-- AIMBOT RMB
UIS.InputBegan:Connect(function(inp,gpe)
    if gpe then return end
    if inp.UserInputType==Enum.UserInputType.MouseButton2 and cfg.aimbot then
        local t=getTarget()
        if t and t.Character then
            local part=t.Character:FindFirstChild(cfg.hitpart) or t.Character:FindFirstChild("Head")
            if part then
                Camera.CFrame=CFrame.new(Camera.CFrame.Position, part.Position)
            end
        end
    end
end)

-- SILENT AIM metatable hook
local ok,err=pcall(function()
    local mt=getrawmetatable(game)
    setreadonly(mt,false)
    local oldNI=mt.__newindex
    mt.__newindex=function(t,k,v)
        if cfg.silentAim and k=="CFrame" and typeof(v)=="CFrame" then
            if t:IsA and t:IsA("BasePart") and t.Name=="HumanoidRootPart" then
                local tgt=getTarget()
                if tgt and tgt.Character then
                    local part=tgt.Character:FindFirstChild(cfg.hitpart) or tgt.Character:FindFirstChild("Head")
                    if part then
                        return oldNI(t,k,CFrame.new(v.Position, part.Position))
                    end
                end
            end
        end
        return oldNI(t,k,v)
    end
    setreadonly(mt,true)
end)

-- HEARTBEAT
local htick=0
RunService.Heartbeat:Connect(function(dt)
    htick=htick+dt

    if cfg.bhop and hum and hum.FloorMaterial~=Enum.Material.Air then
        hum.Jump=true
    end
    if cfg.speed and hum then hum.WalkSpeed=60 end
    if cfg.infJump and hum then hum.JumpPower=120 end

    if htick>=0.05 then
        htick=0
        updateESP()
    end
end)
