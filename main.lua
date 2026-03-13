-- Services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local RunService = game:GetService("RunService")

-- UI Library (Arcane)
loadstring(game:HttpGet("https://raw.githubusercontent.com/debrainers/scripts/refs/heads/main/ArcaneUiNOTMINE"))()
repeat task.wait() until Arcane

local Window = Arcane:CreateWindow("@vmpzta", Vector2.new(400, 250), "Void System")
local Tab = Window:CreateTab("Main")
local Section = Window:CreateSection("Settings", "Main")

-- Variables
local player = Players.LocalPlayer
local manualVoidEnabled = false
local voidStartPosition = nil
local currentKeybind = Enum.KeyCode.C

-- Protection Logic: Checks if window is focused or if user is typing
local function isInputSafe()
    if not game:IsFocused() then return false end
    if UserInputService:GetFocusedTextBox() then return false end
    local chatInput = TextChatService:FindFirstChild("ChatInputBarConfiguration")
    if chatInput and chatInput.IsFocused then return false end
    return true
end

-- Improved Void Logic (Safe Distance)
local function startVoid()
    local char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    local hrp = char.HumanoidRootPart
    
    voidStartPosition = hrp.Position

    task.spawn(function()
        while manualVoidEnabled do
            -- Slow down if tabbed out to prevent bricking/freezing
            local waitTime = (not game:IsFocused()) and 0.2 or 0.05
            task.wait(waitTime)

            if not hrp.Parent or not manualVoidEnabled then break end

            -- Safe extreme coordinates (High enough to be void, low enough to not crash)
            hrp.CFrame = CFrame.new(
                math.random(-50000, 50000), 
                math.random(15000, 20000), 
                math.random(-50000, 50000)
            )
        end
        
        -- Return when disabled
        if voidStartPosition and char:FindFirstChild("HumanoidRootPart") then
            char.HumanoidRootPart.CFrame = CFrame.new(voidStartPosition)
        end
    end)
end

-- UI Elements
local voidToggle = Section:AddToggle("Manual Void", false, function(state)
    manualVoidEnabled = state
    if state then
        startVoid()
    end
end)

Section:AddKeybind("Void Keybind", "C", function(key)
    if not isInputSafe() then return end
    
    manualVoidEnabled = not manualVoidEnabled
    voidToggle:SetValue(manualVoidEnabled)
    if manualVoidEnabled then
        startVoid()
    end
end)

Window:Finalize()

-- Safety Notification
local function notify(title, text)
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = title,
        Text = text,
        Duration = 5
    })
end

notify("Void Loaded", "Press Bind or use UI to toggle.")
