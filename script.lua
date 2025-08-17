-- LocalScript em StarterPlayerScripts

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- Criar ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CorvoHubUI"
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Frame principal
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 380, 0, 520)
MainFrame.Position = UDim2.new(0.5, -190, 0.5, -260)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

-- Título
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1,0,0,45)
Title.BackgroundColor3 = Color3.fromRGB(40,40,40)
Title.Text = "🦅 Corvo Hub"
Title.TextColor3 = Color3.fromRGB(255,255,255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 22
Title.Parent = MainFrame

-- Container das abas
local TabsFrame = Instance.new("Frame")
TabsFrame.Size = UDim2.new(1,0,0,40)
TabsFrame.Position = UDim2.new(0,0,0,45)
TabsFrame.BackgroundColor3 = Color3.fromRGB(35,35,35)
TabsFrame.Parent = MainFrame

local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1,0,1,-85)
ContentFrame.Position = UDim2.new(0,0,0,85)
ContentFrame.BackgroundColor3 = Color3.fromRGB(20,20,20)
ContentFrame.Parent = MainFrame

-- Abas
local Tabs = {}
local CurrentTab = nil
local function createTab(name)
    local TabButton = Instance.new("TextButton")
    TabButton.Size = UDim2.new(0,120,1,0)
    TabButton.BackgroundColor3 = Color3.fromRGB(60,60,60)
    TabButton.Text = name
    TabButton.TextColor3 = Color3.fromRGB(255,255,255)
    TabButton.Font = Enum.Font.GothamBold
    TabButton.TextSize = 16
    TabButton.Parent = TabsFrame

    local Page = Instance.new("Frame")
    Page.Size = UDim2.new(1,0,1,0)
    Page.BackgroundTransparency = 1
    Page.Visible = false
    Page.Parent = ContentFrame

    Tabs[name] = Page

    TabButton.MouseButton1Click:Connect(function()
        for _,tab in pairs(Tabs) do
            tab.Visible = false
        end
        Page.Visible = true
        CurrentTab = Page
    end)

    if not CurrentTab then
        CurrentTab = Page
        Page.Visible = true
    end
    return Page
end

local function createButton(parent,text,order,callback)
    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(0.9,0,0,40)
    Button.Position = UDim2.new(0.05,0,0,10 + (order*50))
    Button.BackgroundColor3 = Color3.fromRGB(60,60,60)
    Button.Text = text
    Button.TextColor3 = Color3.fromRGB(255,255,255)
    Button.Font = Enum.Font.GothamBold
    Button.TextSize = 18
    Button.Parent = parent
    Button.MouseButton1Click:Connect(callback)
    return Button
end

------------------------------------------------------------------
-- Aba Player
------------------------------------------------------------------
local PlayerTab = createTab("👤 Player")
local speedOn=false
createButton(PlayerTab,"⚡ Super Speed",0,function()
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        speedOn = not speedOn
        hum.WalkSpeed = speedOn and 50 or 16
    end
end)

local jumpOn=false
createButton(PlayerTab,"🦘 Super Jump",1,function()
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        jumpOn = not jumpOn
        hum.JumpPower = jumpOn and 150 or 50
    end
end)

local flying=false
local flyConn
createButton(PlayerTab,"🕊 Fly",2,function()
    flying = not flying
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if flying and hrp then
        flyConn = RunService.RenderStepped:Connect(function()
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                hrp.CFrame = hrp.CFrame + Vector3.new(0,1,0)
            elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                hrp.CFrame = hrp.CFrame + Vector3.new(0,-1,0)
            end
        end)
    else
        if flyConn then flyConn:Disconnect() end
    end
end)

createButton(PlayerTab,"📍 Teleport Spawn",3,function()
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        char.HumanoidRootPart.CFrame = CFrame.new(0,10,0)
    end
end)

-- Teleport Player com dropdown
local selectedPlayer=nil
local PlayerDropdown = Instance.new("Frame")
PlayerDropdown.Size = UDim2.new(0.9,0,0,100)
PlayerDropdown.Position = UDim2.new(0.05,0,0,210)
PlayerDropdown.BackgroundColor3 = Color3.fromRGB(50,50,50)
PlayerDropdown.Visible = false
PlayerDropdown.Parent = PlayerTab

local function updateDropdown()
    PlayerDropdown:ClearAllChildren()
    local y=0
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr~=LocalPlayer then
            local btn=Instance.new("TextButton")
            btn.Size=UDim2.new(1,0,0,30)
            btn.Position=UDim2.new(0,0,0,y)
            btn.Text=plr.Name
            btn.TextColor3=Color3.fromRGB(255,255,255)
            btn.Font=Enum.Font.Gotham
            btn.TextSize=16
            btn.BackgroundColor3=Color3.fromRGB(60,60,60)
            btn.Parent=PlayerDropdown
            y=y+35
            btn.MouseButton1Click:Connect(function()
                selectedPlayer=plr
            end)
        end
    end
end
updateDropdown()

createButton(PlayerTab,"🚀 Teleport Player",4,function()
    PlayerDropdown.Visible = not PlayerDropdown.Visible
    if selectedPlayer and selectedPlayer.Character and LocalPlayer.Character then
        local target=selectedPlayer.Character:FindFirstChild("HumanoidRootPart")
        local hrp=LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if target and hrp then
            hrp.CFrame = target.CFrame + Vector3.new(0,2,0)
        end
    end
end)

-- Ball Fling
createButton(PlayerTab,"⚽ Ball Fling",5,function()
    if selectedPlayer and LocalPlayer.Backpack:FindFirstChild("Ball") then
        local tool = LocalPlayer.Backpack:FindFirstChild("Ball")
        tool.Parent = LocalPlayer.Character
        task.wait(0.1)
        local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local target = selectedPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp and target then
            tool.Handle.CFrame = CFrame.new(target.Position + Vector3.new(0,3,0))
        end
    end
end)

------------------------------------------------------------------
-- Aba Visual
------------------------------------------------------------------
local VisualTab = createTab("👁 Visual")
local espOn=false
createButton(VisualTab,"👀 Toggle ESP",0,function()
    espOn = not espOn
    for _,plr in ipairs(Players:GetPlayers()) do
        if plr~=LocalPlayer and plr.Character then
            local highlight=plr.Character:FindFirstChild("Highlight")
            if espOn then
                if not highlight then
                    local h=Instance.new("Highlight")
                    h.FillTransparency=0.5
                    h.OutlineColor=Color3.fromRGB(0,255,0)
                    h.Parent=plr.Character
                end
            else
                if highlight then highlight:Destroy() end
            end
        end
    end
end)

local nvOn=false
createButton(VisualTab,"🌙 Night Vision",1,function()
    nvOn = not nvOn
    local lighting = game:GetService("Lighting")
    if nvOn then
        lighting.Ambient = Color3.fromRGB(0,255,0)
        lighting.Brightness = 3
    else
        lighting.Ambient = Color3.fromRGB(127,127,127)
        lighting.Brightness = 1
    end
end)

------------------------------------------------------------------
-- Aba Misc
------------------------------------------------------------------
local MiscTab = createTab("⚙ Misc")
local noclip=false
local noclipConn
createButton(MiscTab,"🚪 Noclip",0,function()
    noclip = not noclip
    if noclip then
        noclipConn = RunService.Stepped:Connect(function()
            local char=LocalPlayer.Character
            if char then
                for _,p in ipairs(char:GetDescendants()) do
                    if p:IsA("BasePart") then
                        p.CanCollide = false
                    end
                end
            end
        end)
    else
        if noclipConn then noclipConn:Disconnect() end
    end
end)

local infJump=false
createButton(MiscTab,"♾ Infinite Jump",1,function()
    infJump = not infJump
end)

UserInputService.JumpRequest:Connect(function()
    if infJump and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState("Jumping") end
    end
end)

createButton(MiscTab,"🖱 Teleport Tool",2,function()
    local tool=Instance.new("Tool")
    tool.RequiresHandle=false
    tool.Name="TP Tool"
    tool.Parent=LocalPlayer.Backpack
    tool.Activated:Connect(function()
        local mouse = LocalPlayer:GetMouse()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(mouse.Hit.p + Vector3.new(0,3,0))
        end
    end)
end)

createButton(MiscTab,"💀 God Mode Fake",3,function()
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.Health = 999999
    end
end)

createButton(MiscTab,"🏃 Speed Tool",4,function()
    local tool=Instance.new("Tool")
    tool.RequiresHandle=false
    tool.Name="Speed Tool"
    tool.Parent=LocalPlayer.Backpack
    tool.Activated:Connect(function()
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed=100
            task.wait(3)
            hum.WalkSpeed=16
        end
    end)
end)

createButton(MiscTab,"🗑 Deletar UI",5,function()
    ScreenGui:Destroy()
end)
