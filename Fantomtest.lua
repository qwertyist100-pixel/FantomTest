if game:GetService("CoreGui"):FindFirstChild("TsumCleanGui") then
    game:GetService("CoreGui").TsumCleanGui:Destroy()
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "TsumCleanGui"
Gui.Parent = game:GetService("CoreGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 220, 0, 260)
Frame.Position = UDim2.new(0.1, 0, 0.3, 0)
Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true 
Frame.Parent = Gui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = Frame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
Title.Text = "  TSUM - ESP Filter"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 16
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Frame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = Title

-- FIX 2: All functions are strictly OFF by default to prevent instant lag
local Config = {
    Master = false,
    Rare = false,
    Epic = false,
    Legendary = false,
    Common = false
}

local ActiveESP = {}

local function getRarityInfo(textToShow)
    local lowerText = string.lower(textToShow)
    
    if string.find(lowerText, "legend") or string.find(lowerText, "leg") or string.find(lowerText, "легенд") then
        return "Legendary", Color3.fromRGB(255, 215, 0) 
    elseif string.find(lowerText, "epic") or string.find(lowerText, "ep") or string.find(lowerText, "эпик") then
        return "Epic", Color3.fromRGB(160, 32, 240) 
    elseif string.find(lowerText, "rare") or string.find(lowerText, "rar") or string.find(lowerText, "редк") then
        return "Rare", Color3.fromRGB(0, 191, 255) 
    elseif string.find(lowerText, "common") or string.find(lowerText, "com") or string.find(lowerText, "обыч") then
        return "Common", Color3.fromRGB(0, 255, 255)
    end
    return nil, nil -- FIX 3: Ignore everything else (random symbols, walls, text)
end

local function clearAllESP()
    for _, gui in pairs(ActiveESP) do
        if gui then gui:Destroy() end
    end
    ActiveESP = {}
end

local function applySeparateESP(part, textToShow)
    if not Config.Master then return end
    local rarity, color = getRarityInfo(textToShow)
    
    if not rarity then return end -- Skip trash text instantly
    
    if rarity == "Legendary" and not Config.Legendary then return end
    if rarity == "Epic" and not Config.Epic then return end
    if rarity == "Rare" and not Config.Rare then return end
    if rarity == "Common" and not Config.Common then return end
    
    local uniqueID = "TsumESP_" .. tostring(part:GetDebugId())
    if part:FindFirstChild(uniqueID) then return end

    -- Enhanced anti-stack logic
    local finalYOffset = 4.0
    for _, existingGui in pairs(ActiveESP) do
        if existingGui and existingGui.Parent and existingGui.Adornee and existingGui.Adornee ~= part then
            local distance = (existingGui.Adornee.Position - part.Position).Magnitude
            if distance < 5.0 then
                finalYOffset = finalYOffset + 3.0 -- Push labels significantly higher if items are close
            end
        end
    end

    local bGui = Instance.new("BillboardGui")
    bGui.Name = uniqueID
    bGui.Size = UDim2.new(0, 140, 0, 30)
    bGui.AlwaysOnTop = true 
    bGui.StudsOffset = Vector3.new(0, finalYOffset, 0)
    bGui.Adornee = part

    local label = Instance.new("TextLabel")
    label.Parent = bGui
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = textToShow
    label.TextSize = 14
    label.Font = Enum.Font.SourceSansBold
    label.TextColor3 = color
    label.TextStrokeTransparency = 0 
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.TextScaled = true

    bGui.Parent = part
    table.insert(ActiveESP, bGui)
end

local function scanMap()
    if not Config.Master then clearAllESP() return end
    
    for i = #ActiveESP, 1, -1 do
        if not ActiveESP[i] or not ActiveESP[i].Parent then
            table.remove(ActiveESP, i)
        end
    end

    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("TextLabel") or obj:IsA("TextBox") then
            if obj.Text and obj.Text ~= "" and obj.Parent and obj.Parent:IsA("BasePart") then
                applySeparateESP(obj.Parent, obj.Text)
            end
        end
        if obj:IsA("Model") and obj.Name ~= "" and not game.Players:GetPlayerFromCharacter(obj) then
            local primary = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
            if primary then 
                applySeparateESP(primary, obj.Name) 
            end
        end
    end
end

-- FIX 1: Container for buttons to hide them properly when minimized
local ButtonContainer = Instance.new("Frame")
ButtonContainer.Size = UDim2.new(1, 0, 1, -35)
ButtonContainer.Position = UDim2.new(0, 0, 0, 35)
ButtonContainer.BackgroundTransparency = 1
ButtonContainer.Parent = Frame

local buttonY = 10
local function createToggle(name, configKey)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(0, 200, 0, 35)
    Btn.Position = UDim2.new(0, 10, 0, buttonY)
    Btn.BackgroundColor3 = Color3.fromRGB(170, 0, 0) -- RED by default (OFF)
    Btn.Text = name .. ": OFF"
    Btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    Btn.Font = Enum.Font.SourceSansBold
    Btn.TextSize = 14
    Btn.Parent = ButtonContainer
    
    local BtnCorner = Instance.new("UICorner")
    BtnCorner.CornerRadius = UDim.new(0, 6)
    BtnCorner.Parent = Btn
    
    Btn.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        if Config[configKey] then
            Btn.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
            Btn.Text = name .. ": ON"
        else
            Btn.BackgroundColor3 = Color3.fromRGB(170, 0, 0) 
            Btn.Text = name .. ": OFF"
        end
        clearAllESP()
        scanMap()
    end)
    
    buttonY = buttonY + 40
end

createToggle("Master Switch", "Master")
createToggle("Rare (Blue)", "Rare")
createToggle("Epic (Purple)", "Epic")
createToggle("Legendary (Yellow)", "Legendary")
createToggle("Common Items", "Common")

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -35, 0, 2)
MinBtn.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.SourceSansBold
MinBtn.TextSize = 18
MinBtn.Parent = Frame

local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 6)
MinCorner.Parent = MinBtn

local collapsed = false
MinBtn.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    if collapsed then
        ButtonContainer.Visible = false -- Hide all buttons completely
        Frame:TweenSize(UDim2.new(0, 220, 0, 35), "Out", "Quad", 0.15, true)
        MinBtn.Text = "+"
    else
        Frame:TweenSize(UDim2.new(0, 220, 0, 260), "Out", "Quad", 0.15, true)
        task.wait(0.15)
        ButtonContainer.Visible = true -- Show all buttons back
        MinBtn.Text = "-"
    end
end)

task.spawn(function()
    while true do
        scanMap()
        task.wait(5.0) -- Optimized delay to fully prevent mobile lagging
    end
end)
