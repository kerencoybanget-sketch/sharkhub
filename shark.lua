-- SHARK HUB | Arsenal v3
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
    aimbot=false, norecoil=false,
    espBox=false, espTracer=false, espName=false, espDist=false,
    bhop=false, speed=false, godmode=false,
    fullbright=false, antiAfk=false, infJump=false,
    hitpart="Head",
}

local function getTarget()
    local best, bd = nil, math.huge
    local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local part = p.Character:FindFirstChild(cfg.hitpart)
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

local espData = {}
local function updateESP()
    for p, d in pairs(espData) do
        if not Players:FindFirstChild(p.Name) or not p.Character then
            for _, v in pairs(d) do if typeof(v)=="userdata" then pcall(function() v:Remove() end) end end
            espData[p]=nil
        end
    end
    local anyESP = cfg.espBox or cfg.espTracer or cfg.espName or cfg.espDist
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local root=p.Character:FindFirstChild("HumanoidRootPart")
            local head=p.Character:FindFirstChild("Head")
            local hm=p.Character:FindFirstChildOfClass("Humanoid")
            if root and head and hm and hm.Health>0 then
                if not espData[p] then
                    local box=Drawing.new("Square")
                    box.Color=Color3.fromRGB(220,60,60); box.Thickness=1; box.Filled=false
                    local tracer=Drawing.new("Line")
                    tracer.Color=Color3.fromRGB(220,60,60); tracer.Thickness=1
                    local name=Drawing.new("Text")
                    name.Color=Color3.fromRGB(255,255,255); name.Size=13; name.Center=true; name.Outline=true
                    local dist=Drawing.new("Text")
                    dist.Color=Color3.fromRGB(200,200,200); dist.Size=11; dist.Center=true; dist.Outline=true
                    espData[p]={box=box,tracer=tracer,name=name,dist=dist}
                end
                local d=espData[p]
                local topPos,tv=Camera:WorldToViewportPoint(head.Position+Vector3.new(0,0.7,0))
                local botPos,_=Camera:WorldToViewportPoint(root.Position-Vector3.new(0,2.5,0))
                local vis=tv and topPos.Z>0
                local bh=math.abs(topPos.Y-botPos.Y)
                local bw=bh*0.5
                local cx=topPos.X
                local distance=hrp and math.floor((hrp.Position-root.Position).Magnitude) or 0

                d.box.Visible=vis and cfg.espBox
                d.tracer.Visible=vis and cfg.espTracer
                d.name.Visible=vis and cfg.espName
                d.dist.Visible=vis and cfg.espDist

                if vis then
                    d.box.Size=Vector2.new(bw,bh)
                    d.box.Position=Vector2.new(cx-bw/2,topPos.Y)
                    d.tracer.From=Vector2.new(Camera.ViewportSize.X/2,Camera.ViewportSize.Y)
                    d.tracer.To=Vector2.new(cx,botPos.Y)
                    d.name.Text=p.DisplayName
                    d.name.Position=Vector2.new(cx,topPos.Y-15)
                    d.dist.Text=distance.."m"
                    d.dist.Position=Vector2.new(cx,botPos.Y+2)
                end
            end
        end
    end
end

-- GUI
local sg=Instance.new("ScreenGui")
sg.Name="SharkHub"; sg.ResetOnSpawn=false
sg.DisplayOrder=999; sg.IgnoreGuiInset=true; sg.Parent=lp.PlayerGui

local win=Instance.new("Frame")
win.Size=UDim2.new(0,280,0,400)
win.Position=UDim2.new(0,50,0,50)
win.BackgroundColor3=Color3.fromRGB(28,28,32)
win.BorderSizePixel=0; win.Active=true; win.Draggable=true; win.Parent=sg
Instance.new("UICorner").Parent=win

local topbar=Instance.new("Frame")
topbar.Size=UDim2.new(1,0,0,36)
topbar.BackgroundColor3=Color3.fromRGB(20,20,24)
topbar.BorderSizePixel=0; topbar.Parent=win
local tbc=Instance.new("UICorner"); tbc.Parent=topbar
local tbfix=Instance.new("Frame")
tbfix.Size=UDim2.new(1,0,0.5,0); tbfix.Position=UDim2.new(0,0,0.5,0)
tbfix.BackgroundColor3=Color3.fromRGB(20,20,24); tbfix.BorderSizePixel=0; tbfix.Parent=topbar
local logo=Instance.new("TextLabel")
logo.Size=UDim2.new(1,-30,1,0); logo.BackgroundTransparency=1
logo.Text="🦈 SHARK HUB | Arsenal"
logo.TextColor3=Color3.fromRGB(220,210,255)
logo.TextSize=12; logo.Font=Enum.Font.GothamBold; logo.Parent=topbar

local closeBtn=Instance.new("TextButton")
closeBtn.Size=UDim2.new(0,24,0,24); closeBtn.Position=UDim2.new(1,-28,0,6)
closeBtn.BackgroundColor3=Color3.fromRGB(180,50,50)
closeBtn.Text="×"; closeBtn.TextColor3=Color3.new(1,1,1)
closeBtn.TextSize=16; closeBtn.Font=Enum.Font.GothamBold
closeBtn.BorderSizePixel=0; closeBtn.Parent=topbar
Instance.new("UICorner").Parent=closeBtn
closeBtn.MouseButton1Click:Connect(function() win.Visible=false end)

local sidebar=Instance.new("Frame")
sidebar.Size=UDim2.new(0,80,1,-36); sidebar.Position=UDim2.new(0,0,0,36)
sidebar.BackgroundColor3=Color3.fromRGB(20,20,24)
sidebar.BorderSizePixel=0; sidebar.Parent=win
local sbc=Instance.new("UICorner"); sbc.Parent=sidebar
local sbfix=Instance.new("Frame")
sbfix.Size=UDim2.new(0.5,0,1,0); sbfix.Position=UDim2.new(0.5,0,0,0)
sbfix.BackgroundColor3=Color3.fromRGB(20,20,24); sbfix.BorderSizePixel=0; sbfix.Parent=sidebar

local content=Instance.new("Frame")
content.Size=UDim2.new(1,-88,1,-44)
content.Position=UDim2.new(0,84,0,40)
content.BackgroundTransparency=1; content.Parent=win

local tabs={"Combat","Visuals","Movement","Misc"}
local tabBtns,tabPages={},{}

local function setTab(name)
    for _,t in pairs(tabs) do
        tabBtns[t].BackgroundColor3=t==name and Color3.fromRGB(45,30,110) or Color3.fromRGB(20,20,24)
        tabBtns[t].TextColor3=t==name and Color3.fromRGB(220,210,255) or Color3.fromRGB(100,100,120)
        tabPages[t].Visible=(t==name)
    end
end

for i,name in ipairs(tabs) do
    local btn=Instance.new("TextButton")
    btn.Size=UDim2.new(1,-4,0,34); btn.Position=UDim2.new(0,2,0,(i-1)*38+6)
    btn.BackgroundColor3=Color3.fromRGB(20,20,24)
    btn.Text=name; btn.TextColor3=Color3.fromRGB(100,100,120)
    btn.TextSize=11; btn.Font=Enum.Font.GothamBold
    btn.BorderSizePixel=0; btn.Parent=sidebar
    Instance.new("UICorner").Parent=btn
    tabBtns[name]=btn

    local page=Instance.new("ScrollingFrame")
    page.Size=UDim2.new(1,0,1,0); page.BackgroundTransparency=1
    page.BorderSizePixel=0; page.ScrollBarThickness=3
    page.ScrollBarImageColor3=Color3.fromRGB(80,60,160)
    page.Visible=false; page.Parent=content
    local ul=Instance.new("UIListLayout")
    ul.SortOrder=Enum.SortOrder.LayoutOrder; ul.Padding=UDim.new(0,3); ul.Parent=page
    tabPages[name]=page
    btn.MouseButton1Click:Connect(function() setTab(name) end)
end

local function makeSep(page, text)
    local l=Instance.new("TextLabel")
    l.Size=UDim2.new(1,0,0,20); l.BackgroundTransparency=1
    l.Text="  "..text; l.TextColor3=Color3.fromRGB(80,70,130)
    l.TextSize=10; l.Font=Enum.Font.GothamBold
    l.TextXAlignment=Enum.TextXAlignment.Left
    l.LayoutOrder=#page:GetChildren(); l.Parent=page
end

local function makeToggle(page, label, key, onCb, offCb)
    local row=Instance.new("Frame")
    row.Size=UDim2.new(1,0,0,34); row.BackgroundColor3=Color3.fromRGB(34,34,40)
    row.BorderSizePixel=0; row.LayoutOrder=#page:GetChildren(); row.Parent=page
    Instance.new("UICorner").Parent=row

    local lbl=Instance.new("TextLabel")
    lbl.Size=UDim2.new(1,-50,1,0); lbl.Position=UDim2.new(0,10,0,0)
    lbl.BackgroundTransparency=1; lbl.Text=label
    lbl.TextColor3=Color3.fromRGB(180,175,210)
    lbl.TextSize=11; lbl.Font=Enum.Font.GothamBold
    lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.Parent=row

    local cb=Instance.new("Frame")
    cb.Size=UDim2.new(0,20,0,20); cb.Position=UDim2.new(1,-28,0.5,-10)
    cb.BackgroundColor3=Color3.fromRGB(50,50,60); cb.BorderSizePixel=0; cb.Parent=row
    Instance.new("UICorner").Parent=cb
    local tick=Instance.new("TextLabel")
    tick.Size=UDim2.new(1,0,1,0); tick.BackgroundTransparency=1
    tick.Text=""; tick.TextColor3=Color3.fromRGB(100,220,100)
    tick.TextSize=14; tick.Font=Enum.Font.GothamBold; tick.Parent=cb

    local btn=Instance.new("TextButton")
    btn.Size=UDim2.new(1,0,1,0); btn.BackgroundTransparency=1; btn.Text=""; btn.Parent=row

    local on=false
    btn.MouseButton1Click:Connect(function()
        on=not on; cfg[key]=on
        cb.BackgroundColor3=on and Color3.fromRGB(80,60,160) or Color3.fromRGB(50,50,60)
        tick.Text=on and "✓" or ""
        row.BackgroundColor3=on and Color3.fromRGB(38,30,55) or Color3.fromRGB(34,34,40)
        if on and onCb then task.spawn(onCb) end
        if not on and offCb then offCb() end
    end)
end

local function makeSelector(page, label, options, onSelect)
    local row=Instance.new("Frame")
    row.Size=UDim2.new(1,0,0,34); row.BackgroundColor3=Color3.fromRGB(34,34,40)
    row.BorderSizePixel=0; row.LayoutOrder=#page:GetChildren(); row.Parent=page
    Instance.new("UICorner").Parent=row

    local lbl=Instance.new("TextLabel")
    lbl.Size=UDim2.new(0.5,0,1,0); lbl.Position=UDim2.new(0,10,0,0)
    lbl.BackgroundTransparency=1; lbl.Text=label
    lbl.TextColor3=Color3.fromRGB(180,175,210)
    lbl.TextSize=11; lbl.Font=Enum.Font.GothamBold
    lbl.TextXAlignment=Enum.TextXAlignment.Left; lbl.Parent=row

    local idx=1
    local val=Instance.new("TextButton")
    val.Size=UDim2.new(0,90,0,22); val.Position=UDim2.new(1,-96,0.5,-11)
    val.BackgroundColor3=Color3.fromRGB(50,40,80)
    val.Text=options[1]; val.TextColor3=Color3.fromRGB(200,190,255)
    val.TextSize=10; val.Font=Enum.Font.GothamBold
    val.BorderSizePixel=0; val.Parent=row
    Instance.new("UICorner").Parent=val

    val.MouseButton1Click:Connect(function()
        idx=idx%#options+1; val.Text=options[idx]
        if onSelect then onSelect(options[idx]) end
    end)
end

-- COMBAT
local cp=tabPages["Combat"]
makeSep(cp,"AIM")
makeToggle(cp,"Aimbot  [ RMB ]","aimbot")
makeToggle(cp,"No Recoil","norecoil")
makeSep(cp,"HIT PART")
makeSelector(cp,"Target Part",{"Head","Torso","HumanoidRootPart"},function(v) cfg.hitpart=v end)

-- VISUALS
local vp=tabPages["Visuals"]
makeSep(vp,"ESP")
makeToggle(vp,"Box ESP","espBox")
makeToggle(vp,"Tracer ESP","espTracer")
makeToggle(vp,"Names ESP","espName")
makeToggle(vp,"Distance ESP","espDist")

-- MOVEMENT
local mp=tabPages["Movement"]
makeSep(mp,"MOVEMENT")
makeToggle(mp,"Bhop","bhop")
makeToggle(mp,"Speed Hack","speed",nil,function()
    if char then local h=char:FindFirstChildOfClass("Humanoid"); if h then h.WalkSpeed=16 end end
end)
makeToggle(mp,"Inf Jump","infJump")

-- MISC
local xp=tabPages["Misc"]
makeSep(xp,"PLAYER")
makeToggle(xp,"God Mode","godmode")
makeSep(xp,"WORLD")
makeToggle(xp,"Full Bright","fullbright",
    function() game:GetService("Lighting").Brightness=10; game:GetService("Lighting").ClockTime=14 end,
    function() game:GetService("Lighting").Brightness=1;  game:GetService("Lighting").ClockTime=12  end)
makeToggle(xp,"Anti AFK","antiAfk")

setTab("Combat")

-- AIMBOT
UIS.InputBegan:Connect(function(inp,gpe)
    if gpe then return end
    if inp.UserInputType==Enum.UserInputType.MouseButton2 and cfg.aimbot then
        local t=getTarget()
        if t and t.Character then
            local part=t.Character:FindFirstChild(cfg.hitpart) or t.Character:FindFirstChild("Head")
            if part then Camera.CFrame=CFrame.new(Camera.CFrame.Position,part.Position) end
        end
    end
end)

-- HEARTBEAT
local htick=0
RunService.Heartbeat:Connect(function(dt)
    htick=htick+dt

    if cfg.bhop and hum and hum.FloorMaterial~=Enum.Material.Air then hum.Jump=true end
    if cfg.speed and hum then hum.WalkSpeed=60 end
    if cfg.infJump and hum then hum.JumpPower=120 end
    if cfg.godmode and hum and hum.Health<hum.MaxHealth then hum.Health=hum.MaxHealth end
    if cfg.antiAfk then game:GetService("VirtualUser"):Button2Down(Vector2.new(0,0),CFrame.new()) end

    if htick>=0.05 then htick=0; updateESP() end
end)
