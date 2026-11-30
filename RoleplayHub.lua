
--[[
    ROLEPLAY HUB V2
    Luau | Delta
    Dark draggable interface
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
    WalkSpeed = 16,
    JumpPower = 50,
    FlySpeed = 50,
    Flying = false,
    ESP = false,
    Invisible = false,
}

local Character, Humanoid, Root
local FlyConnection
local Highlights = {}

local function UpdateCharacter()
    Character = Player.Character
    Humanoid = Character and Character:FindFirstChildOfClass("Humanoid")
    Root = Character and Character:FindFirstChild("HumanoidRootPart")
end

UpdateCharacter()

Player.CharacterAdded:Connect(function()
    task.wait(1)
    UpdateCharacter()
    if Humanoid then
        Humanoid.WalkSpeed = Config.WalkSpeed
        Humanoid.UseJumpPower = true
        Humanoid.JumpPower = Config.JumpPower
    end
    Config.Flying = false
    if FlyConnection then
        FlyConnection:Disconnect()
        FlyConnection = nil
    end
end)

-- GUI SETUP

local GUI = Instance.new("ScreenGui")
GUI.Name = "RoleplayHubV2"
GUI.ResetOnSpawn = false
GUI.DisplayOrder = 999
GUI.Parent = Player:WaitForChild("PlayerGui")

local function Create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local Main = Create("Frame", {
    Size = UDim2.fromOffset(310, 440),
    Position = UDim2.new(0.5, -155, 0.5, -220),
    BackgroundColor3 = Color3.fromRGB(20, 21, 29),
    BorderSizePixel = 0,
}, GUI)

Create("UICorner", {
    CornerRadius = UDim.new(0, 14)
}, Main)

Create("UIStroke", {
    Color = Color3.fromRGB(105, 90, 220),
    Thickness = 1.5,
}, Main)

-- DRAGGING

local DragBar = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = Color3.fromRGB(34, 35, 49),
    BorderSizePixel = 0,
}, Main)

Create("UICorner", {
    CornerRadius = UDim.new(0, 14)
}, DragBar)

Create("TextLabel", {
    Size = UDim2.new(1, -15, 1, 0),
    Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1,
    Text = "ROLEPLAY HUB  |  V2",
    TextColor3 = Color3.fromRGB(225, 220, 255),
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, DragBar)

local dragging = false
local dragStart, startPosition

DragBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

-- SCROLL AREA

local Scroll = Create("ScrollingFrame", {
    Position = UDim2.fromOffset(8, 55),
    Size = UDim2.new(1, -16, 1, -65),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Color3.fromRGB(120, 100, 230),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
}, Main)

local Layout = Create("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Scroll)

local function Section(name)
    Create("TextLabel", {
        Size = UDim2.new(1, -5, 0, 28),
        BackgroundTransparency = 1,
        Text = "  " .. name,
        TextColor3 = Color3.fromRGB(165, 150, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, Scroll)
end

local function Button(name, callback)
    local B = Create("TextButton", {
        Size = UDim2.new(1, -5, 0, 38),
        BackgroundColor3 = Color3.fromRGB(43, 44, 61),
        Text = name,
        TextColor3 = Color3.fromRGB(240, 240, 250),
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        AutoButtonColor = true,
    }, Scroll)

    Create("UICorner", {
        CornerRadius = UDim.new(0, 8)
    }, B)

    B.Activated:Connect(callback)
    return B
end

local function TextBox(placeholder)
    local T = Create("TextBox", {
        Size = UDim2.new(1, -5, 0, 38),
        BackgroundColor3 = Color3.fromRGB(34, 35, 49),
        PlaceholderText = placeholder,
        Text = "",
        TextColor3 = Color3.new(1, 1, 1),
        PlaceholderColor3 = Color3.fromRGB(150, 150, 165),
        Font = Enum.Font.Gotham,
        TextSize = 13,
        ClearTextOnFocus = false,
    }, Scroll)

    Create("UICorner", {
        CornerRadius = UDim.new(0, 8)
    }, T)

    return T
end

-- MOVEMENT

Section("MOVEMENT")

local FlyButton

local function StopFly()
    Config.Flying = false

    if FlyConnection then
        FlyConnection:Disconnect()
        FlyConnection = nil
    end

    if Humanoid then
        Humanoid.PlatformStand = false
    end

    if Root then
        Root.AssemblyLinearVelocity = Vector3.zero
    end

    if FlyButton then
        FlyButton.Text = "FLIGHT : OFF"
    end
end

local UpHeld = false
local DownHeld = false

local function StartFly()
    UpdateCharacter()
    if not Root or not Humanoid then return end

    Config.Flying = true
    Humanoid.PlatformStand = true

    FlyConnection = RunService.Heartbeat:Connect(function()
        if not Config.Flying or not Root or not Root.Parent then
            StopFly()
            return
        end

        local Direction = Humanoid.MoveDirection
        local Vertical = 0

        if UpHeld then Vertical = Vertical + 1 end
        if DownHeld then Vertical = Vertical - 1 end

        local Velocity =
            Direction * Config.FlySpeed
            + Vector3.new(0, Vertical * Config.FlySpeed, 0)

        Root.AssemblyLinearVelocity = Velocity
    end)
end

FlyButton = Button("FLIGHT : OFF", function()
    if Config.Flying then
        StopFly()
    else
        StartFly()
        FlyButton.Text = "FLIGHT : ON"
    end
end)

-- MOBILE FLIGHT CONTROLS

local function HoldButton(text, callback)
    local B = Button(text, function() end)

    B.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            callback(true)
        end
    end)

    B.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            callback(false)
        end
    end)
end

HoldButton("HOLD TO ASCEND", function(v)
    UpHeld = v
end)

HoldButton("HOLD TO DESCEND", function(v)
    DownHeld = v
end)

-- SPEED

Section("SPEED & JUMP")

Button("WALK SPEED +", function()
    Config.WalkSpeed = math.clamp(Config.WalkSpeed + 5, 16, 100)
    UpdateCharacter()
    if Humanoid then
        Humanoid.WalkSpeed = Config.WalkSpeed
    end
end)

Button("WALK SPEED -", function()
    Config.WalkSpeed = math.clamp(Config.WalkSpeed - 5, 16, 100)
    UpdateCharacter()
    if Humanoid then
        Humanoid.WalkSpeed = Config.WalkSpeed
    end
end)

Button("JUMP POWER +", function()
    Config.JumpPower = math.clamp(Config.JumpPower + 10, 50, 150)
    UpdateCharacter()
    if Humanoid then
        Humanoid.UseJumpPower = true
        Humanoid.JumpPower = Config.JumpPower
    end
end)

Button("JUMP POWER -", function()
    Config.JumpPower = math.clamp(Config.JumpPower - 10, 50, 150)
    UpdateCharacter()
    if Humanoid then
        Humanoid.UseJumpPower = true
        Humanoid.JumpPower = Config.JumpPower
    end
end)

-- FLIGHT SPEED SLIDER

Section("FLIGHT SPEED")

local SpeedLabel = Create("TextLabel", {
    Size = UDim2.new(1, -5, 0, 25),
    BackgroundTransparency = 1,
    Text = "FLY SPEED: 50",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.Gotham,
    TextSize = 13,
}, Scroll)

local Slider = Create("TextButton", {
    Size = UDim2.new(1, -5, 0, 25),
    BackgroundColor3 = Color3.fromRGB(50, 50, 70),
    Text = "",
}, Scroll)

Create("UICorner", {
    CornerRadius = UDim.new(1, 0)
}, Slider)

local Fill = Create("Frame", {
    Size = UDim2.new(0.5, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(125, 105, 255),
    BorderSizePixel = 0,
}, Slider)

Create("UICorner", {
    CornerRadius = UDim.new(1, 0)
}, Fill)

local Sliding = false

local function SetSlider(input)
    local percent = math.clamp(
        (input.Position.X - Slider.AbsolutePosition.X)
        / Slider.AbsoluteSize.X, 0, 1
    )

    Config.FlySpeed = math.floor(10 + percent * 190)
    Fill.Size = UDim2.new(percent, 0, 1, 0)
    SpeedLabel.Text = "FLY SPEED: " .. Config.FlySpeed
end

Slider.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        Sliding = true
        SetSlider(input)
    end
end)

UIS.InputChanged:Connect(function(input)
    if Sliding and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
    ) then
        SetSlider(input)
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        Sliding = false
    end
end)

-- PLAYER TELEPORT

Section("PLAYER TELEPORT")

local TargetBox = TextBox("Player username or part of name")

Button("TELEPORT TO PLAYER", function()
    local query = string.lower(TargetBox.Text)
    if query == "" then return end

    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= Player
        and string.find(string.lower(target.Name), query, 1, true) then

            local targetRoot = target.Character
                and target.Character:FindFirstChild("HumanoidRootPart")

            UpdateCharacter()

            if Root and targetRoot then
                Root.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 4)
            end
            break
        end
    end
end)

-- ESP

Section("PLAYER ESP")

local function ClearESP()
    for _, h in pairs(Highlights) do
        h:Destroy()
    end
    table.clear(Highlights)
end

local function RefreshESP()
    ClearESP()
    if not Config.ESP then return end

    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= Player and target.Character then
            local h = Instance.new("Highlight")
            h.Adornee = target.Character
            h.FillColor = Color3.fromRGB(115, 85, 255)
            h.OutlineColor = Color3.fromRGB(220, 210, 255)
            h.FillTransparency = 0.8
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.Parent = GUI

            Highlights[target] = h
        end
    end
end

Button("ESP : ON / OFF", function()
    Config.ESP = not Config.ESP
    RefreshESP()
end)

Players.PlayerAdded:Connect(function()
    task.wait(1)
    RefreshESP()
end)

Players.PlayerRemoving:Connect(function(target)
    if Highlights[target] then
        Highlights[target]:Destroy()
        Highlights[target] = nil
    end
end)

-- LOCAL INVISIBILITY

Section("CHARACTER VISIBILITY")

Button("INVISIBILITY : ON / OFF", function()
    Config.Invisible = not Config.Invisible
    UpdateCharacter()

    if not Character then return end

    for _, obj in ipairs(Character:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.LocalTransparencyModifier =
                Config.Invisible and 1 or 0

        elseif obj:IsA("Decal") then
            obj.Transparency = Config.Invisible and 1 or 0
        end
    end
end)

-- COORDINATE TELEPORT

Section("CUSTOM COORDINATES")

local XBox = TextBox("X coordinate")
local YBox = TextBox("Y coordinate")
local ZBox = TextBox("Z coordinate")

Button("TELEPORT TO COORDINATES", function()
    local x = tonumber(XBox.Text)
    local y = tonumber(YBox.Text)
    local z = tonumber(ZBox.Text)

    if x and y and z then
        UpdateCharacter()
        if Root then
            Root.CFrame = CFrame.new(x, y, z)
        end
    end
end)

-- FLOATING TOGGLE

local Toggle = Create("TextButton", {
    Size = UDim2.fromOffset(55, 55),
    Position = UDim2.new(0, 20, 0.5, 0),
    BackgroundColor3 = Color3.fromRGB(95, 75, 210),
    Text = "RP",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 19,
    Font = Enum.Font.GothamBold,
}, GUI)

Create("UICorner", {
    CornerRadius = UDim.new(1, 0)
}, Toggle)

local ToggleDrag = Instance.new("UIDragDetector")
ToggleDrag.Parent = Toggle

Toggle.Activated:Connect(function()
    Main.Visible = not Main.Visible
end)

-- CLEANUP

GUI.Destroying:Connect(function()
    StopFly()
    ClearESP()
end)

print("ROLEPLAY HUB V2 LOADED")
