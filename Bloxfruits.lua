local repo = 'https://raw.githubusercontent.com/violin-suzutsuki/LinoriaLib/main/'
local Library      = loadstring(game:HttpGet(repo .. 'Library.lua'))()
local ThemeManager = loadstring(game:HttpGet(repo .. 'addons/ThemeManager.lua'))()
local SaveManager  = loadstring(game:HttpGet(repo .. 'addons/SaveManager.lua'))()

local Window = Library:CreateWindow({
    Title    = 'Blox Fruits | No Key',
    Center   = true,
    AutoShow = true,
})

local Players    = game:GetService('Players')
local RunService = game:GetService('RunService')
local UIS        = game:GetService('UserInputService')
local Player     = Players.LocalPlayer
local Character  = Player.Character or Player.CharacterAdded:Wait()
local HRP, Hum

local function refresh(c)
    Character = c
    HRP = c:WaitForChild('HumanoidRootPart')
    Hum = c:WaitForChild('Humanoid')
end
refresh(Character)
Player.CharacterAdded:Connect(refresh)

local Tabs = {
    Farm     = Window:AddTab('Auto Farm'),
    Teleport = Window:AddTab('Teleport'),
    Player   = Window:AddTab('Player'),
    Visual   = Window:AddTab('Visual'),
    Settings = Window:AddTab('Settings'),
}

-- ═══════════════════════════════════════
--  AUTO FARM
-- ═══════════════════════════════════════
local AF  = Tabs.Farm:AddLeftGroupbox('Farm')
local AF2 = Tabs.Farm:AddRightGroupbox('Config')

local farmOn    = false
local farmRange = 60
local farmMob   = ''

AF:AddToggle('FarmToggle', {
    Text    = 'Auto Farm Mobs',
    Default = false,
    Callback = function(v)
        farmOn = v
        task.spawn(function()
            while farmOn do
                task.wait(0.1)
                if not HRP then task.wait(1) continue end
                local best, bd = nil, farmRange
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA('Model') then
                        local h = obj:FindFirstChildOfClass('Humanoid')
                        local r = obj:FindFirstChild('HumanoidRootPart')
                        if h and h.Health > 0 and r and obj ~= Character then
                            if farmMob == '' or obj.Name:lower():find(farmMob:lower()) then
                                local d = (r.Position - HRP.Position).Magnitude
                                if d < bd then best, bd = r, d end
                            end
                        end
                    end
                end
                if best then
                    HRP.CFrame = CFrame.new(best.Position + Vector3.new(0,2,4))
                    task.wait(0.05)
                    local tool = Character:FindFirstChildOfClass('Tool')
                    if tool then
                        local h = tool:FindFirstChild('Handle')
                        if h then
                            firetouchinterest(HRP, h, 0)
                            task.wait(0.03)
                            firetouchinterest(HRP, h, 1)
                        end
                    end
                end
            end
        end)
    end,
})

AF:AddToggle('SkillSpam', {
    Text    = 'Auto Skill (Z X C V)',
    Default = false,
    Callback = function(v)
        task.spawn(function()
            while v do
                for _, k in ipairs({
                    Enum.KeyCode.Z,
                    Enum.KeyCode.X,
                    Enum.KeyCode.C,
                    Enum.KeyCode.V,
                }) do
                    if not v then break end
                    keypress(k.Value)
                    task.wait(0.07)
                    keyrelease(k.Value)
                    task.wait(0.05)
                end
                task.wait(0.08)
            end
        end)
    end,
})

AF:AddToggle('AutoChest', {
    Text    = 'Auto Collect Chest',
    Default = false,
    Callback = function(v)
        task.spawn(function()
            while v do
                task.wait(0.4)
                for _, obj in ipairs(workspace:GetDescendants()) do
                    local n = obj.Name:lower()
                    if n:find('chest') or n:find('loot') then
                        local p = obj:IsA('BasePart') and obj
                                  or obj:FindFirstChildOfClass('BasePart')
                        if p and HRP then
                            HRP.CFrame = CFrame.new(p.Position)
                            task.wait(0.1)
                        end
                    end
                end
            end
        end)
    end,
})

AF:AddToggle('AutoFruit', {
    Text    = 'Auto Eat Floor Fruit',
    Default = false,
    Callback = function(v)
        task.spawn(function()
            while v do
                task.wait(0.5)
                for _, obj in ipairs(workspace:GetDescendants()) do
                    local n = obj.Name:lower()
                    if n:find('fruit') or n:find('devil') then
                        local p = obj:IsA('BasePart') and obj
                                  or obj:FindFirstChildOfClass('BasePart')
                        if p and HRP and
                           (p.Position - HRP.Position).Magnitude < 120 then
                            HRP.CFrame = CFrame.new(p.Position)
                            task.wait(0.15)
                            firetouchinterest(HRP, p, 0)
                            task.wait(0.05)
                            firetouchinterest(HRP, p, 1)
                        end
                    end
                end
            end
        end)
    end,
})

AF2:AddInput('MobName', {
    Default  = '',
    Text     = 'Mob Name (blank = all)',
    Numeric  = false,
    Callback = function(v) farmMob = v end,
})

AF2:AddSlider('FarmRange', {
    Text     = 'Farm Range',
    Min      = 20, Max = 500, Default = 60, Rounding = 0,
    Callback = function(v) farmRange = v end,
})

-- ═══════════════════════════════════════
--  TELEPORT
-- ═══════════════════════════════════════
local TP  = Tabs.Teleport:AddLeftGroupbox('Islands')
local TP2 = Tabs.Teleport:AddRightGroupbox('Player TP')

local locs = {
    ['Starter Island']  = Vector3.new(-1272,  2,  1626),
    ['Marine Fortress'] = Vector3.new(-4954,  7,   388),
    ['Skylands']        = Vector3.new(  -10, 1500, -960),
    ['Colosseum']       = Vector3.new(  492, 51,  1619),
    ['Magma Village']   = Vector3.new(-4868, 15, -2019),
    ['Hot & Cold']      = Vector3.new(-13455,15,  1021),
    ['Cake Island']     = Vector3.new(-1174,  5,-13444),
    ['Haunted Castle']  = Vector3.new(-11465,15,  2102),
    ['Floating Turtle'] = Vector3.new(-13394,254,-13479),
}

for name, pos in pairs(locs) do
    TP:AddButton(name, function()
        if HRP then HRP.CFrame = CFrame.new(pos) end
    end)
end

local tpName = ''
TP2:AddInput('TPPlayer', {
    Default = '', Text = 'Player Name', Numeric = false,
    Callback = function(v) tpName = v end,
})
TP2:AddButton('TP to Player', function()
    local t = Players:FindFirstChild(tpName)
    if t and t.Character then
        local r = t.Character:FindFirstChild('HumanoidRootPart')
        if r and HRP then
            HRP.CFrame = CFrame.new(r.Position + Vector3.new(3,0,0))
        end
    end
end)
TP2:AddButton('Bring Player Here', function()
    local t = Players:FindFirstChild(tpName)
    if t and t.Character then
        local r = t.Character:FindFirstChild('HumanoidRootPart')
        if r and HRP then
            r.CFrame = CFrame.new(HRP.Position + Vector3.new(3,0,0))
        end
    end
end)

-- ═══════════════════════════════════════
--  PLAYER
-- ═══════════════════════════════════════
local PL  = Tabs.Player:AddLeftGroupbox('Movement')
local PL2 = Tabs.Player:AddRightGroupbox('Misc')

PL:AddSlider('WalkSpeed', {
    Text = 'Walk Speed', Min = 16, Max = 500, Default = 16, Rounding = 0,
    Callback = function(v) if Hum then Hum.WalkSpeed = v end end,
})
PL:AddSlider('JumpPower', {
    Text = 'Jump Power', Min = 50, Max = 1000, Default = 50, Rounding = 0,
    Callback = function(v) if Hum then Hum.JumpPower = v end end,
})
PL:AddToggle('InfJump', {
    Text = 'Infinite Jump', Default = false,
    Callback = function(v)
        UIS.JumpRequest:Connect(function()
            if v and Hum then
                Hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end,
})
PL:AddToggle('NoClip', {
    Text = 'No Clip', Default = false,
    Callback = function(v)
        RunService.Stepped:Connect(function()
            if v and Character then
                for _, p in ipairs(Character:GetDescendants()) do
                    if p:IsA('BasePart') then
                        p.CanCollide = false
                    end
                end
            end
        end)
    end,
})

PL2:AddToggle('GodMode', {
    Text = 'God Mode', Default = false,
    Callback = function(v)
        if v and Hum then
            Hum.MaxHealth = math.huge
            Hum.Health    = math.huge
        end
    end,
})
PL2:AddToggle('AntiAFK', {
    Text = 'Anti AFK', Default = false,
    Callback = function(v)
        task.spawn(function()
            local VU = game:GetService('VirtualUser')
            while v do
                task.wait(55)
                VU:CaptureController()
                VU:ClickButton2(Vector2.new())
            end
        end)
    end,
})
PL2:AddButton('Reset Character', function()
    if Hum then Hum.Health = 0 end
end)

-- ═══════════════════════════════════════
--  VISUAL
-- ═══════════════════════════════════════
local VS  = Tabs.Visual:AddLeftGroupbox('Visual')
local VS2 = Tabs.Visual:AddRightGroupbox('Server')

VS:AddToggle('ESP', {
    Text = 'Player ESP', Default = false,
    Callback = function(v)
        task.spawn(function()
            while v do
                task.wait(0.5)
                for _, plr in ipairs(Players:GetPlayers()) do
                    if plr ~= Player and plr.Character then
                        local r = plr.Character:FindFirstChild('HumanoidRootPart')
                        if r and not r:FindFirstChild('_ESP') then
                            local bb = Instance.new('BillboardGui', r)
                            bb.Name        = '_ESP'
                            bb.AlwaysOnTop = true
                            bb.Size        = UDim2.new(0,120,0,30)
                            local lbl = Instance.new('TextLabel', bb)
                            lbl.Size                   = UDim2.new(1,0,1,0)
                            lbl.BackgroundTransparency = 1
                            lbl.TextColor3             = Color3.fromRGB(255,50,50)
                            lbl.TextStrokeTransparency = 0
                            lbl.Text                   = plr.Name
                        end
                    end
                end
            end
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr.Character then
                    local r = plr.Character:FindFirstChild('HumanoidRootPart')
                    if r then
                        local b = r:FindFirstChild('_ESP')
                        if b then b:Destroy() end
                    end
                end
            end
        end)
    end,
})

VS:AddToggle('FullBright', {
    Text = 'Full Bright', Default = false,
    Callback = function(v)
        local L = game:GetService('Lighting')
        if v then
            L.Brightness     = 10
            L.ClockTime      = 14
            L.GlobalShadows  = false
            L.Ambient        = Color3.new(1,1,1)
            L.OutdoorAmbient = Color3.new(1,1,1)
        else
            L.Brightness    = 1
            L.ClockTime     = 12
            L.GlobalShadows = true
        end
    end,
})

VS2:AddButton('Rejoin Same Server', function()
    game:GetService('TeleportService'):TeleportToPlaceInstance(
        game.PlaceId, game.JobId, Player)
end)
VS2:AddButton('Copy Server ID', function()
    setclipboard(game.JobId)
end)
VS2:AddButton('List All Players', function()
    for _, p in ipairs(Players:GetPlayers()) do
        print(p.Name)
    end
end)

-- ═══════════════════════════════════════
--  SETTINGS
-- ═══════════════════════════════════════
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:SetFolder('RKSScript')
SaveManager:BuildConfigSection(Tabs.Settings)
ThemeManager:ApplyToTab(Tabs.Settings)

Library:Notify('Loaded! No key required.', 4)
