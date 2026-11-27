-- WindUI Script (Project Zone)
-- Updated: Includes a UIScale hook to make the window icon bigger.

local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local isInfJumpEnabled = false

local Window = WindUI:CreateWindow({
    Title = "Project Zone",
    Icon = "rbxassetid://109347417518776",
    Author = "By pz",
    Folder = "ProjectZoneConfig",
    Size = UDim2.fromOffset(580, 460),
    Transparent = true,
    Theme = "Dark",
    Resizable = true,
    SideBarWidth = 200,
    BackgroundImageTransparency = 0.42,
    HideSearchBar = true,
    ScrollBarEnabled = false,
})

Window:EditOpenButton({
    Title = "Open",
    Image = "rbxassetid://109347417518776",
    CornerRadius = UDim.new(0, 16),
    StrokeThickness = 2,
    Color = ColorSequence.new(Color3.fromHex("FF0F7B"), Color3.fromHex("F89B29")),
    OnlyMobile = false,
    Enabled = true,
    Draggable = true,
})

-- Make the top-left Window Icon bigger
task.spawn(function()
    task.wait(0.5) -- Wait for WindUI to build
    local coreGui = game:GetService("CoreGui")
    local windUI = coreGui:FindFirstChild("WindUI")
    
    if windUI then
        for _, obj in ipairs(windUI:GetDescendants()) do
            if obj:IsA("ImageLabel") and obj.Image == "rbxassetid://109347417518776" then
                -- Check if it's the header icon (usually small, around 24x24 or 32x32)
                if obj.AbsoluteSize.X < 50 then
                    local uiScale = Instance.new("UIScale")
                    uiScale.Scale = 1.5 -- 1.5x bigger
                    uiScale.Parent = obj
                    break
                end
            end
        end
    end
end)

-- ============================================================
-- TAB 1: WELCOME
-- ============================================================
local WelcomeTab = Window:Tab({ Title = "Welcome", Icon = "home" })
WelcomeTab:Paragraph({
    Title = "Welcome to Project Zone",
    Desc = "Supported Game: Obby.\n\nThis script provides essential mechanics to assist you through the obby, including infinite jump, speed/jump adjustments, and teleportation to the end. Use the Obby tab to toggle these features.",
})

-- ============================================================
-- BLIND ANTI-CHEAT (CLIENT)
-- ============================================================
local function blindAntiCheat()
    for _, obj in ipairs(LocalPlayer:GetDescendants()) do
        if obj:IsA("LocalScript") and (string.find(string.lower(obj.Name), "anti") or string.find(string.lower(obj.Name), "cheat")) then
            obj.Disabled = true
        end
    end
end

-- ============================================================
-- INFINITE JUMP LOGIC
-- ============================================================
UserInputService.JumpRequest:Connect(function()
    if isInfJumpEnabled then
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            local root = char:FindFirstChild("HumanoidRootPart")
            if hum and root then
                root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 50, root.AssemblyLinearVelocity.Z)
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end
end)

-- ============================================================
-- TAB 2: OBBY
-- ============================================================
local ObbyTab = Window:Tab({ Title = "Obby", Icon = "activity" })

ObbyTab:Toggle({
    Title = "Infinite Jump",
    Desc = "Allows you to jump continuously in mid-air.",
    Value = false,
    Callback = function(state)
        isInfJumpEnabled = state
        if state then blindAntiCheat() end
    end,
})

ObbyTab:Slider({
    Title = "Speed",
    Step = 1,
    Value = { Min = 16, Max = 200, Default = 16 },
    Callback = function(value)
        local char = LocalPlayer.Character
        if char and char:FindFirstChildOfClass("Humanoid") then
            char.Humanoid.WalkSpeed = value
        end
        blindAntiCheat()
    end,
})

ObbyTab:Slider({
    Title = "Jump",
    Step = 1,
    Value = { Min = 50, Max = 200, Default = 50 },
    Callback = function(value)
        local char = LocalPlayer.Character
        if char and char:FindFirstChildOfClass("Humanoid") then
            char.Humanoid.UseJumpPower = true
            char.Humanoid.JumpPower = value
        end
        blindAntiCheat()
    end,
})

ObbyTab:Button({
    Title = "Teleport to End",
    Desc = "Finds a part named 'end' and teleports you to it.",
    Callback = function()
        local foundEnd = false
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and string.lower(obj.Name) == "end" then
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    char.HumanoidRootPart.CFrame = obj.CFrame + Vector3.new(0, 5, 0)
                    foundEnd = true
                    Window:Notify({ Title = "Success", Desc = "Teleported to the end!" })
                end
                break
            end
        end
        if not foundEnd then
            Window:Notify({ Title = "Not Found", Desc = "Could not find a part named 'end'." })
        end
    end,
})

-- ============================================================
-- TAB 3: OTHER
-- ============================================================
local OtherTab = Window:Tab({ Title = "Other", Icon = "settings" })

OtherTab:Toggle({
    Title = "No Stun",
    Desc = "Prevents your character from being stunned.",
    Value = false,
    Callback = function(state)
        if state then
            blindAntiCheat()
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
                    hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                end
            end
        else
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
                    hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                end
            end
        end
    end,
})

OtherTab:Button({
    Title = "Blind Anti-Cheat",
    Desc = "Disables client-side anti-cheat scripts.",
    Callback = function()
        blindAntiCheat()
        Window:Notify({ Title = "Anti-Cheat", Desc = "Client-side anti-cheat blinded." })
    end,
})

-- ============================================================
-- TAB 4: CREDITS
-- ============================================================
local CreditsTab = Window:Tab({ Title = "Credits", Icon = "user" })
CreditsTab:Paragraph({
    Title = "Credits",
    Desc = "Made By: pz\nDesigner By: pz\nInspired by: trident & dex.notrace\nIdeas: pz, trident and dex.notrace",
})
