-- Ngxbao Developer Hub | ModuleScript for Roblox Studio playtests
local Hub = {}

function Hub.Start()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UIS = game:GetService("UserInputService")
    -- This diagnostic tool is intentionally restricted to Studio playtests.
    if not RunService:IsStudio() or not RunService:IsClient() then return end
    local me = Players.LocalPlayer
    local pg = me:WaitForChild("PlayerGui")
    if pg:FindFirstChild("NgxbaoDeveloperHub") then return end
    local state = {speed = false, esp = false, aim = "Off", radius = 120, walkSpeed = 60}
    local marks = {}
    local originalSpeeds = setmetatable({}, {__mode = "k"})
    local connections = {}
    local function connect(signal, callback)
        local c = signal:Connect(callback)
        table.insert(connections, c)
        return c
    end
    local function create(class, parent, props)
        local obj = Instance.new(class)
        for k, v in pairs(props or {}) do obj[k] = v end
        obj.Parent = parent
        return obj
    end
    local function round(obj, n)
        create("UICorner", obj, {CornerRadius = UDim.new(0,n)})
    end
    local gui = create("ScreenGui", pg, {Name="NgxbaoDeveloperHub", ResetOnSpawn=false, IgnoreGuiInset=true, DisplayOrder=20})
    local circle = create("Frame", gui, {Name="AimRadius", AnchorPoint=Vector2.new(.5,.5), Position=UDim2.fromScale(.5,.5), BackgroundTransparency=1, Size=UDim2.fromOffset(240,240), Visible=false, ZIndex=1})
    create("UICorner", circle, {CornerRadius=UDim.new(.5,0)})
    create("UIStroke", circle, {Color=Color3.fromRGB(100,220,255), Thickness=1.5, Transparency=.15})
    local panel = create("Frame", gui, {AnchorPoint=Vector2.new(0,.5), Position=UDim2.new(0,12,.5,0), Size=UDim2.fromOffset(206,300), BackgroundColor3=Color3.fromRGB(20,25,35), BorderSizePixel=0, ZIndex=3})
    round(panel,12)
    local function label(text, y, h)
        return create("TextLabel",panel,{Position=UDim2.fromOffset(10,y),Size=UDim2.new(1,-20,0,h),BackgroundTransparency=1,Text=text,TextColor3=Color3.fromRGB(225,235,248),Font=Enum.Font.GothamBold,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,ZIndex=4})
    end
    label("NGXBAO • DEV HUB",8,25)
    local function button(text,y,callback)
        local b = create("TextButton",panel,{Position=UDim2.fromOffset(10,y),Size=UDim2.new(1,-20,0,32),BackgroundColor3=Color3.fromRGB(42,51,68),TextColor3=Color3.new(1,1,1),Text=text,Font=Enum.Font.GothamMedium,TextSize=13,BorderSizePixel=0,ZIndex=4})
        round(b,7)
        connect(b.Activated,callback)
        return b
    end
    local function humanoid()
        return me.Character and me.Character:FindFirstChildOfClass("Humanoid")
    end
    local function applySpeed(h)
        if not h then return end
        if state.speed then
            if originalSpeeds[h] == nil then originalSpeeds[h] = h.WalkSpeed end
            h.WalkSpeed = state.walkSpeed
        elseif originalSpeeds[h] ~= nil then
            h.WalkSpeed = originalSpeeds[h]
            originalSpeeds[h] = nil
        end
    end
    connect(me.CharacterAdded,function(char)
        local h = char:WaitForChild("Humanoid",10)
        if gui.Parent then applySpeed(h) end
    end)
    local function clearMarks()
        for p, mark in pairs(marks) do mark:Destroy(); marks[p]=nil end
    end
    local function updateMarks()
        for p, mark in pairs(marks) do
            if not state.esp or p.Parent ~= Players or mark.Adornee ~= p.Character or not p.Character then
                mark:Destroy(); marks[p] = nil
            end
        end
        if not state.esp then return end
        for _,p in ipairs(Players:GetPlayers()) do
            local ch = p.Character
            if p ~= me and ch and not marks[p] then
                marks[p] = create("Highlight",gui,{Adornee=ch,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop,FillColor=Color3.fromRGB(255,95,80),OutlineColor=Color3.fromRGB(255,220,130),FillTransparency=.75,OutlineTransparency=.05})
            end
        end
    end
    local speedButton,espButton,headButton,bodyButton
    local lockedPlayer
    local function updateButtons()
        local function paint(b,on,text)
            b.Text=text..(on and "  ON" or "  OFF")
            b.BackgroundColor3=on and Color3.fromRGB(20,115,100) or Color3.fromRGB(42,51,68)
        end
        paint(speedButton,state.speed,"Speed (60)")
        paint(espButton,state.esp,"Player ESP")
        paint(headButton,state.aim=="Head","Aim Head")
        paint(bodyButton,state.aim=="Body","Aim Body")
        circle.Visible=state.aim~="Off"
    end
    speedButton=button("Speed",40,function() state.speed=not state.speed; applySpeed(humanoid()); updateButtons() end)
    espButton=button("ESP",78,function() state.esp=not state.esp; updateMarks(); updateButtons() end)
    local function toggleAim(mode)
        state.aim=state.aim==mode and "Off" or mode
        lockedPlayer=nil
        updateButtons()
    end
    headButton=button("Aim Head",116,function() toggleAim("Head") end)
    bodyButton=button("Aim Body",154,function() toggleAim("Body") end)
    local radiusLabel=label("Aim radius: 120 px",195,24)
    local track=create("TextButton",panel,{Position=UDim2.fromOffset(12,228),Size=UDim2.new(1,-24,0,22),BackgroundColor3=Color3.fromRGB(42,51,68),Text="",AutoButtonColor=false,BorderSizePixel=0,ZIndex=4})
    round(track,8)
    local fill=create("Frame",track,{Size=UDim2.fromScale((120-40)/260,1),BackgroundColor3=Color3.fromRGB(65,165,235),BorderSizePixel=0,ZIndex=5,Active=false})
    round(fill,8)
    local function setRadius(x)
        local t=math.clamp((x-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)
        state.radius=math.floor(40+t*260+.5)
        radiusLabel.Text="Aim radius: "..state.radius.." px"
        fill.Size=UDim2.fromScale(t,1)
        circle.Size=UDim2.fromOffset(state.radius*2,state.radius*2)
    end
    local drag
    connect(track.InputBegan,function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            drag=input; setRadius(input.Position.X)
        end
    end)
    connect(UIS.InputChanged,function(input)
        if drag and (input==drag or (drag.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement)) then setRadius(input.Position.X) end
    end)
    connect(UIS.InputEnded,function(input) if input==drag then drag=nil end end)
    local bindName="NgxbaoStudioAim"
    button("Close / Reset",258,function()
        state.speed=false; applySpeed(humanoid()); state.esp=false; clearMarks()
        RunService:UnbindFromRenderStep(bindName)
        for _,c in ipairs(connections) do c:Disconnect() end
        gui:Destroy()
    end)
    updateButtons()
    local elapsed=0
    connect(RunService.Heartbeat,function(dt)
        elapsed+=dt
        if elapsed>=.25 then elapsed=0; if state.esp then updateMarks() end end
    end)
    local function targetPart(p)
        if not p or p==me then return nil end
        local ch=p.Character
        local h=ch and ch:FindFirstChildOfClass("Humanoid")
        if not h or h.Health<=0 then return nil end
        if state.aim=="Head" then return ch:FindFirstChild("Head") end
        return ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso") or ch:FindFirstChild("HumanoidRootPart")
    end
    local function distance(camera,part,center)
        if not part then return math.huge end
        local point,visible=camera:WorldToViewportPoint(part.Position)
        if not visible or point.Z<=0 then return math.huge end
        return (Vector2.new(point.X,point.Y)-center).Magnitude
    end
    RunService:BindToRenderStep(bindName,Enum.RenderPriority.Camera.Value+1,function()
        if state.aim=="Off" then return end
        local camera=workspace.CurrentCamera
        if not camera then return end
        local center=camera.ViewportSize/2
        local part=targetPart(lockedPlayer)
        if distance(camera,part,center)>state.radius then
            part=nil; lockedPlayer=nil
            local best=state.radius
            for _,p in ipairs(Players:GetPlayers()) do
                local candidate=targetPart(p)
                local d=distance(camera,candidate,center)
                if d<best then best=d; part=candidate; lockedPlayer=p end
            end
        end
        if part and (part.Position-camera.CFrame.Position).Magnitude>.01 then
            camera.CFrame=CFrame.lookAt(camera.CFrame.Position,part.Position)
        end
    end)
end

return Hub
