-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- LOAD RAYFIELD
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- RAYFIELD WINDOW
local Window = Rayfield:CreateWindow({
   Name = "ShadowBlade Hub | All in One",
   Icon = 131860278075681, -- Icon in Topbar. Can use Lucide Icons (string) or Roblox Image (number). 0 to use no icon (default).
   LoadingTitle = "ShadowBlade Hub | All in One",
   LoadingSubtitle = "by Consolecraze",
   ShowText = "ShadowBlade Hub | All in One", -- for mobile users to unhide Rayfield, change if you'd like
   Theme = "Default", -- Check https://docs.sirius.menu/rayfield/configuration/themes

   ToggleUIKeybind = "K", -- The keybind to toggle the UI visibility (string like "K" or Enum.KeyCode)

   DisableRayfieldPrompts = false,
   DisableBuildWarnings = false, -- Prevents Rayfield from emitting warnings when the script has a version mismatch with the interface.

   -- ScriptID = "sid_xxxxxxxxxxxx", -- Your Script ID from developer.sirius.menu — enables analytics, managed keys, and script hosting

   ConfigurationSaving = {
      Enabled = true,
      FolderName = nil, -- Create a custom folder for your hub/game
      FileName = "ShadowBlade Hub | All in One"
   },

   Discord = {
      Enabled = false, -- Prompt the user to join your Discord server if their executor supports it
      Invite = "yW8ETGES2p", -- The Discord invite code, do not include Discord.gg/. E.g. Discord.gg/ABCD would be ABCD
      RememberJoins = true -- Set this to false to make them join the Discord every time they load it up
   },

   KeySystem = false, -- Set this to true to use our key system
   KeySettings = {
      Title = "ShadowBlade Hub | All in One",
      Subtitle = "Key System",
      Note = "No method of obtaining the key is provided", -- Use this to tell the user how to get a key
      FileName = "Key", -- It is recommended to use something unique, as other scripts using Rayfield may overwrite your key file
      SaveKey = true, -- The user's key will be saved, but if you change the key, they will be unable to use your script
      GrabKeyFromSite = false, -- If this is true, set Key below to the RAW site you would like Rayfield to get the key from
      Key = {"Hello"} -- List of keys that the system will accept, can be RAW file links (pastebin, github, etc.) or simple strings ("hello", "key22")
   }
})

--  NOTIFICATIONS
Rayfield:Notify({
   Title = "Finished Loading",
   Content = "Done Loading ShadowBlade Hub",
   Duration = 4.5,
   Image = 4483362458,
})

-- Tab
local MainTab = Window:CreateTab("Wellcome", 4483362458) -- Title, Image

local ScriptTab = Window:CreateTab("Script", 4483362458)

local ExtraTab = Window:CreateTab("Extra", 4483362458)

-- Interactive elements
local Button = MainTab:CreateButton({
   Name = "Join Discord",
   Callback = function()
    setclipboard("discord.gg/yW8ETGES2p")
 Rayfield:Notify({
   Title = "Copied",
   Content = "Discord invite copied to clipboard",
   Duration = 4.5,
   Image = 4483362458,
  })
 end
})

-- Blox Fruit Tab
local Slider = ExtraTab:CreateSlider({
   Name = "WaikSpeed",
   Range = {10, 1000},
   Increment = 1,
   Suffix = "Speed",
   CurrentValue = 10,
   Flag = "Slider1", -- A flag is the identifier for the configuration file; make sure every element has a different flag if you're using configuration saving to ensure no overlaps
   Callback = function(Value)
   game.Players.LocalPlayer.Character:SetAttribute("SpeedMultiplier", Value)
   end,
})

local Divider = ExtraTab:CreateDivider()

local Slider = ExtraTab:CreateSlider({
   Name = "Dash length",
   Range = {10, 1000},
   Increment = 10,
   Suffix = "Length",
   CurrentValue = 10,
   Flag = "Slider2", -- A flag is the identifier for the configuration file; make sure every element has a different flag if you're using configuration saving to ensure no overlaps
   Callback = function(Value)
   game.Players.LocalPlayer.Character:SetAttribute("DashLength", Value)
   end,
})

local Divider = ExtraTab:CreateDivider()

local Slider = ExtraTab:CreateSlider({
   Name = "Jump Height",
   Range = {10, 600},
   Increment = 10,
   Suffix = "Height",
   CurrentValue = 10,
   Flag = "Slider3", -- A flag is the identifier for the configuration file; make sure every element has a different flag if you're using configuration saving to ensure no overlaps
   Callback = function(Value)
   game.Players.LocalPlayer.Character.Humanoid.JumpPower - Value
   end,
})

-- MM2 Tab
local Section = ExtraTab:CreateSection("MM2")Roles

---------------------------------------------------
-- ROLE DETECTION
---------------------------------------------------

local Roles = {} -- [player] = role

local function HasTool(plr, toolName)
    if plr:FindFirstChild("Backpack") then
        for _, t in ipairs(plr.Backpack:GetChildren()) do
            if t:IsA("Tool") and t.Name == toolName then
                return true
            end
        end
    end

    if plr.Character then
        for _, t in ipairs(plr.Character:GetChildren()) do
            if t:IsA("Tool") and t.Name == toolName then
                return true
            end
        end
    end
    return false
end

local function GetRole(plr)
    if HasTool(plr, "Knife") then
        return "Murderer"
    elseif HasTool(plr, "Gun") then
        return "Sheriff"
    else
        return "Innocent"
    end
end

---------------------------------------------------
-- UI LABELS
---------------------------------------------------

local MurdererDisplay = MainTab:CreateParagraph({
    Title = "🔴 Murderer",
    Content = "Scanning..."
})

local SheriffDisplay = MainTab:CreateParagraph({
    Title = "🔵 Sheriff",
    Content = "Scanning..."
})

---------------------------------------------------
-- UPDATE ROLES (EVERY 1 SECOND)
---------------------------------------------------

local function UpdateRoles()
    local murdererName = "None"
    local sheriffName = "None"

    for _, plr in ipairs(Players:GetPlayers()) do
        local role = GetRole(plr)
        Roles[plr] = role

        if role == "Murderer" then
            murdererName = plr.Name
        elseif role == "Sheriff" then
            sheriffName = plr.Name
        end
    end

    MurdererDisplay:Set({
        Title = "🔴 Murderer",
        Content = murdererName
    })

    SheriffDisplay:Set({
        Title = "🔵 Sheriff",
        Content = sheriffName
    })
end

task.spawn(function()
    while task.wait(1) do
        UpdateRoles()
    end
end)

local Divider = ExtraTab:CreateDivider()

---------------------------------------------------
-- ESP SYSTEM (SYNCED)
---------------------------------------------------

local ESPEnabled = {
    Murderer = false,
    Sheriff = false,
    Innocent = false
}

local Highlights = {}

local RoleColors = {
    Murderer = Color3.fromRGB(255, 0, 0),
    Sheriff = Color3.fromRGB(0, 120, 255),
    Innocent = Color3.fromRGB(0, 255, 0)
}

local function ClearESP(plr)
    if Highlights[plr] then
        Highlights[plr]:Destroy()
        Highlights[plr] = nil
    end
end

local function ApplyESP(plr)
    if plr == LocalPlayer then return end
    if not plr.Character then return end
    if not plr.Character:FindFirstChild("HumanoidRootPart") then return end

    local role = Roles[plr]
    if not ESPEnabled[role] then
        ClearESP(plr)
        return
    end

    if Highlights[plr] then return end

    local h = Instance.new("Highlight")
    h.Adornee = plr.Character
    h.FillColor = RoleColors[role]
    h.OutlineColor = Color3.new(0,0,0)
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = plr.Character

    Highlights[plr] = h
end

-- LIVE ESP SYNC
RunService.Heartbeat:Connect(function()
    for _, plr in ipairs(Players:GetPlayers()) do
        ApplyESP(plr)
    end
end)

-- CLEANUP
Players.PlayerRemoving:Connect(function(plr)
    ClearESP(plr)
    Roles[plr] = nil
end)

---------------------------------------------------
-- ESP TOGGLES
---------------------------------------------------

MainTab:CreateToggle({
    Name = "🔴 Murderer ESP",
    CurrentValue = false,
    Callback = function(v)
        ESPEnabled.Murderer = v
    end
})

MainTab:CreateToggle({
    Name = "🔵 Sheriff ESP",
    CurrentValue = false,
    Callback = function(v)
        ESPEnabled.Sheriff = voice
    end
})

MainTab:CreateToggle({
    Name = "🟢 Innocent ESP",
    CurrentValue = false,
    Callback = function(v)
        ESPEnabled.Innocent = v
    end
})

---------------------------------------------------
-- NOCLIP
---------------------------------------------------
local noclipEnabled = false

ExtraTab:CreateToggle({
    Name = "NoClip",
    CurrentValue = false,
    Callback = function(v)
        noclipEnabled = v
    end
})

RunService.Stepped:Connect(function()
    if noclipEnabled and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end
end)


local Section = ExtraTab:CreateSection("All")

local Toggle = ExtraTab:CreateToggle({
   Name = "Infinite Jump",
   CurrentValue = false,
   Flag = "Toggle2", -- A flag is the identifier for the configuration file; make sure every element has a different flag if you're using configuration saving to ensure no overlaps
   Callback = function(InfiniteJumpEnabled)
    local InfiniteJumpEnabled = true
    game:getService("UserInputService").JumpRequest:connect(function()
        if InfiniteJumpEnabled then
            game:getService"Players".LocalPlayer.character:FindFirstChilOfclass 'Humanoid' :ChangeState("Jumping")
        end
    end)
end,    
})

local Slider = ExtraTab:CreateSlider({
   Name = "walkspeed",
   Range = {16, 1000},
   Increment = 10,
   Suffix = "walkspeede",
   CurrentValue = 10,
   Flag = "Slider4", -- A flag is the identifier for the configuration file; make sure every element has a different flag if you're using configuration saving to ensure no overlaps
   Callback = function(V)
       game.Players.LocalPlayer.Character.Humanoid.Walkspeed = v
   end,
})

local Slider = ExtraTab:CreateSlider({
   Name = "JumpPower",
   Range = {5, 1000},
   Increment = 10,
   Suffix = "JumpPower",
   CurrentValue = 10,
   Flag = "Slider5", -- A flag is the identifier for the configuration file; make sure every element has a different flag if you're using configuration saving to ensure no overlaps
   Callback = function(V)
       game.Players.LocalPlayer.Character.Humanoid.JumpPower = v
   end,
})


---------------------------------------------------
-- NOCLIP
---------------------------------------------------
local noclipEnabled = false

ExtraTab:CreateToggle({
    Name = "NoClip",
    CurrentValue = false,
    Callback = function(v)
        noclipEnabled = v
    end
})

RunService.Stepped:Connect(function()
    if noclipEnabled and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end
end)


---------------------------------------------------
-- SCRIPTS TAB
---------------------------------------------------

local Section = ScriptTab:CreateSection("Blox fruit")

local Button = ScriptTab:CreateButton({
   Name = "Quantum Onyx Project",
   Callback = function()
-- Load the Script
loadstring(game:HttpGet("https://raw.githubusercontent.com/flazhy/QuantumOnyx/refs/heads/main/QuantumOnyx.lua"))()
   end,
})

local Divider = Tab:CreateDivider()

local Button = ScriptTab:CreateButton({
   Name = "BackUP of Quantum Onyx Project",
   Callback = function()
-- Load the Script
loadstring(game:HttpGet("https://raw.githubusercontent.com/ConsoleCrazeApp/Copy-of-Quantum-Onyx-Project/refs/heads/main/QuantumOnyx.lua"))()
   end,
})

local Divider = Tab:CreateDivider()

local Button = ScriptTab:CreateButton({
   Name = "Neji hub No key",
   Callback = function()
repeat wait() until game:IsLoaded() and game.Players.LocalPlayer
-- Load the Script
loadstring(game:HttpGet("https://raw.githubusercontent.com/Dev-NejiDepzai/Bloxfruits/refs/heads/main/Main.lua"))()
   end,
})

local Section = ScriptTab:CreateSection("Utillities")

local Button = ScriptTab:CreateButton({
   Name = "Flying",
   Callback = function()
-- Load the Script
loadstring("\108\111\97\100\115\116\114\105\110\103\40\103\97\109\101\58\72\116\116\112\71\101\116\40\40\39\104\116\116\112\115\58\47\47\103\105\115\116\46\103\105\116\104\117\98\117\115\101\114\99\111\110\116\101\110\116\46\99\111\109\47\109\101\111\122\111\110\101\89\84\47\98\102\48\51\55\100\102\102\57\102\48\97\55\48\48\49\55\51\48\52\100\100\100\54\55\102\100\99\100\51\55\48\47\114\97\119\47\101\49\52\101\55\52\102\52\50\53\98\48\54\48\100\102\53\50\51\51\52\51\99\102\51\48\98\55\56\55\48\55\52\101\98\51\99\53\100\50\47\97\114\99\101\117\115\37\50\53\50\48\120\37\50\53\50\48\102\108\121\37\50\53\50\48\50\37\50\53\50\48\111\98\102\108\117\99\97\116\111\114\39\41\44\116\114\117\101\41\41\40\41\10\10")()
   end,
})

local Divider = Tab:CreateDivider()

local Button = ScriptTab:CreateButton({
   Name = "Antiafk",
   Callback = function()
-- Load the Script
loadstring(game:HttpGet("https://raw.githubusercontent.com/hassanxzayn-lua/Anti-afk/main/antiafkbyhassanxzyn"))();
   end,
})
