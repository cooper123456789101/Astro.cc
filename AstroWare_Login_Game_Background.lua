--[[
    ASTRO HUB - Neon Portal Edition
    Delta-compatible visual launcher with Cloudflare key verification.
    This is a UI/game-page launcher only; it does not inject or run game cheats.
]]

local VERIFY_URL = "https://astro-keyless-api.cooperduval24.workers.dev/verify"
local GET_KEY_URL = "https://link-center.net/11372445/WpiHE0WSMtze"

local GAMES = {
    {
        name = "OPERATION ONE",
        short = "OPERATION ONE",
        description = "Launch Operation One script",
        scriptUrl = "https://raw.githubusercontent.com/cooper123456789101/Astro.cc/refs/heads/main/Astro.cc",
        placeId = 72920620366355,
        image = "rbxthumb://type=GameThumbnail&id=72920620366355&w=768&h=432",
        accent = Color3.fromRGB(47, 139, 255),
    },
    {
        name = "🎄 CLIMB THE LEADERBOARD",
        short = "CLIMB THE LEADERBOARD",
        description = "Launch Climb the Leaderboard script",
        scriptUrl = "https://raw.githubusercontent.com/cooper123456789101/Astro.cc/refs/heads/main/AstroModz.lua",
        placeId = 76208781432953,
        image = "rbxthumb://type=GameThumbnail&id=76208781432953&w=768&h=432",
        accent = Color3.fromRGB(66, 220, 125),
    },
    {
        name = "🎄 STEAL TIME FROM OTHERS",
        short = "STFO",
        description = "Launch Steal Time From Others script",
        scriptUrl = "https://raw.githubusercontent.com/cooper123456789101/Leaderboard-climb-/refs/heads/main/Vetrix62_Astro_Hub_Clean_Overlays.lua",
        placeId = 76208781432953,
        image = "rbxthumb://type=GameThumbnail&id=10191847911&w=768&h=432",
        accent = Color3.fromRGB(66, 220, 125),
    },
    -- Editable placeholder cards: fill in the details when you're ready.
    {
        name = "MURDER MYSTERY 2",
        short = "MM2",
        description = "Astro X Mm2 soon",
        scriptUrl = "",
        image = "rbxthumb://type=GameThumbnail&id=142823291&w=768&h=432",
        accent = Color3.fromRGB(154, 83, 255),
    },
    {
        name = "RIVALS",
        short = "RIVALS",
        description = "Undetected AstroWare SOON",
        scriptUrl = "",
        image = "rbxthumb://type=GameThumbnail&id=17625359962&w=768&h=432",
        accent = Color3.fromRGB(154, 83, 255),
    },
    {
        name = "SOON",
        short = "SOON",
        description = "SOON",
        scriptUrl = "",
        image = "",
        accent = Color3.fromRGB(154, 83, 255),
    },
}

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local function getRequestFunction()
    local fn = request or http_request
    if not fn and syn then fn = syn.request end
    return fn
end

local function verifyKey(key)
    local requestFn = getRequestFunction()
    assert(type(requestFn) == "function", "HTTP requests are unavailable in this executor.")

    local response = requestFn({
        Url = VERIFY_URL,
        Method = "POST",
        Headers = { ["Content-Type"] = "application/json" },
        Body = HttpService:JSONEncode({ key = key })
    })

    assert(type(response) == "table", "No response from the key server.")
    local statusCode = tonumber(response.StatusCode or response.Status or 0)
    assert(statusCode >= 200 and statusCode < 300, "Server HTTP " .. tostring(statusCode))

    local body = response.Body or response.body
    assert(type(body) == "string", "Unreadable server response.")
    local decoded = HttpService:JSONDecode(body)
    return decoded and decoded.valid == true
end

local parent
if typeof(gethui) == "function" then
    parent = gethui()
else
    parent = CoreGui
end

pcall(function()
    local old = parent:FindFirstChild("AstroHub")
    if old then old:Destroy() end
end)

local function make(className, props, parentObject)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do
        object[key] = value
    end
    object.Parent = parentObject
    return object
end

local function corner(object, radius)
    make("UICorner", { CornerRadius = UDim.new(0, radius or 12) }, object)
end

local function stroke(object, color, thickness, transparency)
    return make("UIStroke", {
        Color = color or Color3.fromRGB(135, 66, 255),
        Thickness = thickness or 1.5,
        Transparency = transparency or 0.12,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, object)
end

local function gradient(object, first, second, rotation)
    make("UIGradient", {
        Color = ColorSequence.new(first, second),
        Rotation = rotation or 0,
    }, object)
end

local function tween(object, duration, properties, style)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(duration, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        properties
    )
    animation:Play()
    return animation
end

local gui = make("ScreenGui", {
    Name = "AstroHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parent)

-- Full-screen, high-display-order input shield. It prevents clicks reaching
-- the Roblox game UI while the key login is active.
local dim = make("Frame", {
    Name = "Dim",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(3, 3, 14),
    BackgroundTransparency = 1, -- transparent so the live game remains visible behind login
    BorderSizePixel = 0,
    Active = false, -- lets clicks pass through the full-screen background
}, gui)

local main = make("Frame", {
    Name = "Portal",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.new(0.88, 0, 0.82, 0),
    BackgroundColor3 = Color3.fromRGB(8, 8, 28),
    BorderSizePixel = 0,
    ClipsDescendants = false,
    Active = true,
    Visible = false, -- do not show the actual hub until key verification succeeds
}, dim)
make("UISizeConstraint", {
    MinSize = Vector2.new(560, 390),
    MaxSize = Vector2.new(1120, 720),
}, main)
corner(main, 27)
local mainStroke = stroke(main, Color3.fromRGB(154, 83, 255), 2.5, 0.02)
gradient(main, Color3.fromRGB(12, 10, 39), Color3.fromRGB(5, 7, 24), 28)

-- Soft neon shadow behind the portal.
-- No full-screen purple glow; the neon border stays on the hub window only.
main.ZIndex = 1

-- Window is fixed in place (not draggable).

-- Header brand.
local brand = make("TextLabel", {
    Name = "Brand",
    Position = UDim2.new(0, 28, 0, 12),
    Size = UDim2.new(0.62, 0, 0, 66),
    BackgroundTransparency = 1,
    Text = "★ ASTRO HUB",
    TextColor3 = Color3.fromRGB(245, 241, 255),
    Font = Enum.Font.GothamBlack,
    TextSize = 39,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 3,
    Visible = false, -- reveal the hub only after a valid key
}, main)
gradient(brand, Color3.fromRGB(255, 255, 255), Color3.fromRGB(153, 83, 255), 0)

local tagline = make("TextLabel", {
    Position = UDim2.new(0, 34, 0, 70),
    Size = UDim2.new(0.62, 0, 0, 24),
    BackgroundTransparency = 1,
    Text = "YOUR GAMES. ONE KEY. ONE HUB.",
    TextColor3 = Color3.fromRGB(190, 177, 239),
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 3,
    Visible = false, -- reveal the complete hub after successful login
}, main)

local logged = make("Frame", {
    Position = UDim2.new(1, -205, 0, 22),
    Size = UDim2.fromOffset(160, 43),
    BackgroundColor3 = Color3.fromRGB(3, 42, 33),
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 4,
}, main)
corner(logged, 14)
stroke(logged, Color3.fromRGB(0, 226, 143), 1.3, 0.2)
local loggedText = make("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "✓  LOGGED IN",
    TextColor3 = Color3.fromRGB(60, 255, 176),
    Font = Enum.Font.GothamBlack,
    TextSize = 15,
    ZIndex = 5,
}, logged)

local close = make("TextButton", {
    Position = UDim2.new(1, -48, 0, 24),
    Size = UDim2.fromOffset(31, 31),
    BackgroundColor3 = Color3.fromRGB(48, 25, 93),
    Text = "×",
    TextColor3 = Color3.fromRGB(232, 214, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 25,
    BorderSizePixel = 0,
    ZIndex = 5,
}, main)
corner(close, 16)
close.MouseButton1Click:Connect(function() gui:Destroy() end)

-- Minimize control: hide the hub and leave a movable square "ASTRO MODS" button.
local minimize = make("TextButton", {
    Name = "Minimize",
    Position = UDim2.new(1, -88, 0, 24),
    Size = UDim2.fromOffset(31, 31),
    BackgroundColor3 = Color3.fromRGB(48, 25, 93),
    Text = "—",
    TextColor3 = Color3.fromRGB(232, 214, 255),
    Font = Enum.Font.GothamBlack,
    TextSize = 20,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 5,
}, main)
corner(minimize, 10)
stroke(minimize, Color3.fromRGB(155, 93, 255), 1.1, 0.1)

local miniButton = make("TextButton", {
    Name = "AstroModsFloatingButton",
    AnchorPoint = Vector2.new(0, 0),
    Position = UDim2.new(0, 24, 0.42, 0),
    Size = UDim2.fromOffset(66, 66),
    BackgroundColor3 = Color3.fromRGB(16, 10, 43),
    Text = "★",
    TextColor3 = Color3.fromRGB(190, 105, 255),
    Font = Enum.Font.GothamBlack,
    TextSize = 34,
    TextWrapped = false,
    BorderSizePixel = 0,
    Visible = false,
    Active = true,
    ZIndex = 100,
}, gui)
corner(miniButton, 33)
local miniStroke = stroke(miniButton, Color3.fromRGB(160, 78, 255), 2, 0.02)
gradient(miniButton, Color3.fromRGB(48, 20, 100), Color3.fromRGB(12, 15, 48), 45)

-- Soft white-to-purple breathing animation for the floating star button.
task.spawn(function()
    while gui.Parent and miniButton.Parent do
        local toWhite = TweenService:Create(
            miniButton,
            TweenInfo.new(1.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
            {TextColor3 = Color3.fromRGB(255, 255, 255)}
        )
        local borderToWhite = TweenService:Create(
            miniStroke,
            TweenInfo.new(1.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
            {Color = Color3.fromRGB(235, 220, 255)}
        )
        toWhite:Play()
        borderToWhite:Play()
        toWhite.Completed:Wait()
        if not miniButton.Parent then break end

        local toPurple = TweenService:Create(
            miniButton,
            TweenInfo.new(1.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
            {TextColor3 = Color3.fromRGB(160, 78, 255)}
        )
        local borderToPurple = TweenService:Create(
            miniStroke,
            TweenInfo.new(1.15, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
            {Color = Color3.fromRGB(125, 65, 220)}
        )
        toPurple:Play()
        borderToPurple:Play()
        toPurple.Completed:Wait()
    end
end)

local miniDragging = false
local miniDragStart
local miniStartPosition
local miniMoved = false

miniButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        miniDragging = true
        miniMoved = false
        miniDragStart = input.Position
        miniStartPosition = miniButton.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if miniDragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - miniDragStart
        if math.abs(delta.X) > 5 or math.abs(delta.Y) > 5 then
            miniMoved = true
        end
        miniButton.Position = UDim2.new(
            miniStartPosition.X.Scale,
            miniStartPosition.X.Offset + delta.X,
            miniStartPosition.Y.Scale,
            miniStartPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        miniDragging = false
    end
end)

miniButton.Activated:Connect(function()
    if miniMoved then
        miniMoved = false
        return
    end
    main.Visible = true
    miniButton.Visible = false
end)

minimize.MouseButton1Click:Connect(function()
    main.Visible = false
    miniButton.Visible = true
end)

-- Main body layout: fixed sidebar + content region.
local body = make("Frame", {
    Position = UDim2.new(0, 12, 0, 112),
    Size = UDim2.new(1, -24, 1, -132),
    BackgroundTransparency = 1,
    ZIndex = 2,
}, main)

local sidebar = make("Frame", {
    Size = UDim2.new(0, 164, 1, 0),
    BackgroundColor3 = Color3.fromRGB(10, 10, 34),
    BackgroundTransparency = 0.1,
    BorderSizePixel = 0,
    ZIndex = 2,
}, body)
corner(sidebar, 15)
stroke(sidebar, Color3.fromRGB(71, 50, 144), 1, 0.35)

local content = make("Frame", {
    Position = UDim2.new(0, 176, 0, 0),
    Size = UDim2.new(1, -176, 1, 0),
    BackgroundTransparency = 1,
    ZIndex = 2,
}, body)

local pages = {}
local navButtons = {}
local currentPage = "Main"

local function createPage(name)
    local page = make("Frame", {
        Name = name .. "Page",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
        ZIndex = 2,
    }, content)
    pages[name] = page
    return page
end

local mainPage = createPage("Main")
local gamesPage = createPage("Games")
local infoPage = createPage("Info")
local settingsPage = createPage("Settings")
local themesPage = createPage("Themes")

local function setPage(name)
    currentPage = name
    for pageName, page in pairs(pages) do
        page.Visible = (pageName == name)
    end
    for buttonName, button in pairs(navButtons) do
        local selected = buttonName == name
        button.BackgroundColor3 = selected and Color3.fromRGB(105, 47, 245)
            or Color3.fromRGB(16, 15, 43)
        button.TextColor3 = selected and Color3.fromRGB(255, 255, 255)
            or Color3.fromRGB(168, 164, 213)
        if selected then
            stroke(button, Color3.fromRGB(128, 85, 255), 1.2, 0.1)
        end
    end
end

local navItems = {
    {name = "Main", label = "★   Main"},
    {name = "Games", label = "▣   Games"},
    {name = "Info", label = "ⓘ   Info"},
    {name = "Settings", label = "⚙   Settings"},
    {name = "Themes", label = "✦   Themes"},
}
for index, item in ipairs(navItems) do
    local button = make("TextButton", {
        Position = UDim2.new(0, 8, 0, 16 + (index - 1) * 52),
        Size = UDim2.new(1, -16, 0, 42),
        BackgroundColor3 = Color3.fromRGB(16, 15, 43),
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Text = item.label,
        TextColor3 = Color3.fromRGB(168, 164, 213),
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
    }, sidebar)
    corner(button, 11)
    button.MouseButton1Click:Connect(function() setPage(item.name) end)
    navButtons[item.name] = button
end

local version = make("TextLabel", {
    Position = UDim2.new(0, 12, 1, -48),
    Size = UDim2.new(1, -24, 0, 40),
    BackgroundTransparency = 1,
    Text = "ASTRO\nv1.0.0",
    TextColor3 = Color3.fromRGB(178, 158, 244),
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Center,
    ZIndex = 4,
}, sidebar)

-- Card builder.
local function createGameCard(parentObject, gameInfo, layoutOrder)
    local card = make("Frame", {
        LayoutOrder = layoutOrder,
        BackgroundColor3 = Color3.fromRGB(13, 13, 43),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 3,
    }, parentObject)
    corner(card, 19)
    stroke(card, Color3.fromRGB(112, 49, 255), 1.8, 0.05)

    local thumbnail = make("ImageLabel", {
        Position = UDim2.new(0, 7, 0, 7),
        Size = UDim2.new(1, -14, 0.58, 0),
        BackgroundColor3 = Color3.fromRGB(29, 30, 65),
        BorderSizePixel = 0,
        Image = gameInfo.image,
        ScaleType = Enum.ScaleType.Crop,
        ZIndex = 4,
    }, card)
    corner(thumbnail, 13)

    local gameName = make("TextLabel", {
        Position = UDim2.new(0, 14, 0.60, 0),
        Size = UDim2.new(1, -28, 0, 26),
        BackgroundTransparency = 1,
        Text = gameInfo.name,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBlack,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 4,
    }, card)

    local description = make("TextLabel", {
        Position = UDim2.new(0, 14, 0.70, 0),
        Size = UDim2.new(1, -28, 0, 22),
        BackgroundTransparency = 1,
        Text = gameInfo.description,
        TextColor3 = Color3.fromRGB(177, 171, 215),
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
    }, card)

    local launch = make("TextButton", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -12, 1, -12),
        Size = UDim2.new(0, 142, 0, 40),
        BackgroundColor3 = Color3.fromRGB(109, 43, 255),
        BorderSizePixel = 0,
        Text = "▶  Launch",
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBlack,
        TextSize = 14,
        ZIndex = 5,
    }, card)
    corner(launch, 13)
    gradient(launch, Color3.fromRGB(154, 68, 255), Color3.fromRGB(81, 38, 237), 0)

    launch.MouseEnter:Connect(function()
        tween(launch, 0.14, {Size = UDim2.new(0, 148, 0, 43)})
    end)
    launch.MouseLeave:Connect(function()
        tween(launch, 0.14, {Size = UDim2.new(0, 142, 0, 40)})
    end)
    local launching = false
    launch.MouseButton1Click:Connect(function()
        if launching then return end

        local scriptUrl = tostring(gameInfo.scriptUrl or "")
        if scriptUrl == "" or scriptUrl:find("PASTE_", 1, true) then
            launch.Text = "Add script URL first"
            task.delay(2, function()
                if launch and launch.Parent then launch.Text = "▶  Launch" end
            end)
            return
        end

        launching = true
        launch.Text = "LOADING SCRIPT..."

        -- Fetch and compile first. Keep Astro Hub open if this step fails.
        local ok, compiledOrError = pcall(function()
            assert(type(loadstring) == "function", "loadstring is unavailable in this executor")
            local source = game:HttpGet(scriptUrl)
            assert(type(source) == "string" and #source > 0, "The script URL returned no code")
            local compiled, compileError = loadstring(source)
            assert(type(compiled) == "function", compileError or "Could not compile the downloaded script")
            return compiled
        end)

        if not ok then
            launching = false
            launch.Text = "LAUNCH FAILED"
            warn("[Astro Hub] Script launch failed: " .. tostring(compiledOrError))
            task.delay(2, function()
                if launch and launch.Parent then launch.Text = "▶  Launch" end
            end)
            return
        end

        -- Start the selected game's script now; close Astro Hub five seconds later.
        task.spawn(function()
            local runOk, runError = pcall(compiledOrError)
            if not runOk then
                warn("[Astro Hub] Selected script error: " .. tostring(runError))
            end
        end)

        task.delay(5, function()
            if gui and gui.Parent then
                gui:Destroy()
            end
        end)
    end)

    return card
end

local function makeGameGrid(page)
    local grid = make("ScrollingFrame", {
        Name = "GameCardScroller",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 6,
        ScrollBarImageColor3 = Color3.fromRGB(145, 86, 255),
        ScrollingDirection = Enum.ScrollingDirection.Y,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Active = true,
        ZIndex = 2,
    }, page)
    make("UIPadding", {
        PaddingRight = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 10),
    }, grid)
    make("UIGridLayout", {
        CellPadding = UDim2.fromOffset(16, 14),
        CellSize = UDim2.new(0.5, -16, 0, 250),
        FillDirection = Enum.FillDirection.Horizontal,
        FillDirectionMaxCells = 2,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, grid)
    for i, gameInfo in ipairs(GAMES) do
        createGameCard(grid, gameInfo, i)
    end
    return grid
end

makeGameGrid(gamesPage)

-- Main dashboard styled after the supplied VHub reference.
local player = Players.LocalPlayer
local displayName = (player and (player.DisplayName or player.Name)) or "Player"

local function dashboardPanel(parentObject, name, position, size)
    local panel = make("Frame", {
        Name = name,
        Position = position,
        Size = size,
        BackgroundColor3 = Color3.fromRGB(17, 17, 42),
        BorderSizePixel = 0,
        ZIndex = 3,
    }, parentObject)
    corner(panel, 14)
    stroke(panel, Color3.fromRGB(92, 78, 145), 1.1, 0.25)
    return panel
end

local welcomePanel = dashboardPanel(
    mainPage, "WelcomePanel",
    UDim2.new(0, 4, 0, 4), UDim2.new(0.56, -8, 0, 104)
)
local helloLabel = make("TextLabel", {
    Position = UDim2.fromOffset(14, 10),
    Size = UDim2.new(1, -28, 1, -20),
    BackgroundTransparency = 1,
    Text = "👋  Hello,\n" .. displayName .. "!",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBlack,
    TextSize = 23,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Center,
    TextWrapped = true,
    ZIndex = 4,
}, welcomePanel)

task.spawn(function()
    while helloLabel.Parent do
        tween(helloLabel, 1.2, {TextColor3 = Color3.fromRGB(190, 150, 255)}, Enum.EasingStyle.Sine).Completed:Wait()
        if not helloLabel.Parent then break end
        tween(helloLabel, 1.2, {TextColor3 = Color3.fromRGB(255, 255, 255)}, Enum.EasingStyle.Sine).Completed:Wait()
    end
end)


local gameInfoPanel = dashboardPanel(
    mainPage, "GameInformation",
    UDim2.new(0.58, 0, 0, 4), UDim2.new(0.42, -4, 0, 174)
)
make("TextLabel", {
    Position = UDim2.fromOffset(12, 8),
    Size = UDim2.new(1, -24, 0, 28),
    BackgroundTransparency = 1,
    Text = "◉  Game Information",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 4,
}, gameInfoPanel)
make("Frame", {
    Position = UDim2.new(0, 10, 0, 39),
    Size = UDim2.new(1, -20, 0, 1),
    BackgroundColor3 = Color3.fromRGB(91, 82, 131),
    BorderSizePixel = 0,
    ZIndex = 4,
}, gameInfoPanel)

local statsLabel = make("TextLabel", {
    Name = "PlayerGameStats",
    Position = UDim2.fromOffset(12, 48),
    Size = UDim2.new(1, -24, 1, -56),
    BackgroundTransparency = 1,
    Text = "Username: " .. displayName .. "\nUser ID: " .. tostring(player and player.UserId or "N/A")
        .. "\nFPS: calculating...\nGame: " .. ((game and game.Name) or "Roblox")
        .. "\nPlace ID: " .. tostring(game.PlaceId),
    TextColor3 = Color3.fromRGB(205, 199, 230),
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    ZIndex = 4,
}, gameInfoPanel)

local RunService = game:GetService("RunService")
local frameCount, lastFpsUpdate, currentFps = 0, os.clock(), 0
RunService.RenderStepped:Connect(function()
    frameCount += 1
    local now = os.clock()
    if now - lastFpsUpdate >= 1 then
        currentFps = math.floor(frameCount / (now - lastFpsUpdate) + 0.5)
        frameCount, lastFpsUpdate = 0, now
        if statsLabel.Parent then
            statsLabel.Text = "Username: " .. displayName
                .. "\nUser ID: " .. tostring(player and player.UserId or "N/A")
                .. "\nFPS: " .. tostring(currentFps)
                .. "\nGame: " .. ((game and game.Name) or "Roblox")
                .. "\nPlace ID: " .. tostring(game.PlaceId)
        end
    end
end)

local activityPanel = dashboardPanel(
    mainPage, "ActivityPanel",
    UDim2.new(0, 4, 0, 118), UDim2.new(0.56, -8, 1, -164)
)
make("TextLabel", {
    Position = UDim2.fromOffset(13, 10),
    Size = UDim2.new(1, -26, 0, 25),
    BackgroundTransparency = 1,
    Text = "✦  ASTRO UPDATES",
    TextColor3 = Color3.fromRGB(221, 210, 255),
    Font = Enum.Font.GothamBlack,
    TextSize = 14,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 4,
}, activityPanel)
make("TextLabel", {
    Position = UDim2.fromOffset(13, 43),
    Size = UDim2.new(1, -26, 1, -54),
    BackgroundTransparency = 1,
    Text = "[+] Astro Main dashboard\n[+] Game library available\n[+] Login verification enabled\n[+] More updates coming soon",
    TextColor3 = Color3.fromRGB(194, 188, 220),
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true,
    ZIndex = 4,
}, activityPanel)


local footer = make("Frame", {
    Name = "MainFooter",
    Position = UDim2.new(0, 4, 1, -38),
    Size = UDim2.new(1, -8, 0, 32),
    BackgroundColor3 = Color3.fromRGB(12, 12, 34),
    BorderSizePixel = 0,
    ZIndex = 3,
}, mainPage)
corner(footer, 9)
make("TextLabel", {
    Position = UDim2.fromOffset(10, 0),
    Size = UDim2.new(0.65, -10, 1, 0),
    BackgroundTransparency = 1,
    Text = "Key Change: 12/18/26     Version: v1.0.0",
    TextColor3 = Color3.fromRGB(197, 190, 220),
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 4,
}, footer)
local discordButton = make("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -7, 0.5, 0),
    Size = UDim2.fromOffset(76, 24),
    BackgroundColor3 = Color3.fromRGB(75, 93, 220),
    BorderSizePixel = 0,
    Text = "Discord",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    ZIndex = 4,
}, footer)
corner(discordButton, 7)
discordButton.Activated:Connect(function()
    discordButton.Text = "Invite TBD"
    task.delay(1.5, function()
        if discordButton.Parent then discordButton.Text = "Discord" end
    end)
end)


local function simplePageText(page, title, message)
    local heading = make("TextLabel", {
        Position = UDim2.fromOffset(8, 10),
        Size = UDim2.new(1, -16, 0, 42),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBlack,
        TextSize = 25,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 3,
    }, page)
    local bodyText = make("TextLabel", {
        Position = UDim2.fromOffset(10, 60),
        Size = UDim2.new(1, -20, 0, 100),
        BackgroundTransparency = 1,
        Text = message,
        TextColor3 = Color3.fromRGB(188, 180, 224),
        Font = Enum.Font.Gotham,
        TextSize = 15,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        ZIndex = 3,
    }, page)
end

simplePageText(infoPage, "CREDITS", "Created by\ncooper2379cwD8\n\nASTRO HUB • One access key unlocks the hub menu.")

make("TextLabel", {
    Position = UDim2.fromOffset(8, 10),
    Size = UDim2.new(1, -16, 0, 42),
    BackgroundTransparency = 1,
    Text = "THEMES",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBlack,
    TextSize = 25,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 3,
}, themesPage)
make("TextLabel", {
    Position = UDim2.fromOffset(10, 48),
    Size = UDim2.new(1, -20, 0, 22),
    BackgroundTransparency = 1,
    Text = "Choose a look for ASTRO HUB.",
    TextColor3 = Color3.fromRGB(188, 180, 224),
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 3,
}, themesPage)

local function addThemeButton(label, y, baseColor, panelColor, accentColor)
    local themeButton = make("TextButton", {
        Position = UDim2.new(0, 12, 0, y),
        Size = UDim2.new(1, -24, 0, 48),
        BackgroundColor3 = panelColor,
        BorderSizePixel = 0,
        Text = label,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4,
    }, themesPage)
    corner(themeButton, 11)
    local pad = make("UIPadding", {PaddingLeft = UDim.new(0, 14)}, themeButton)
    themeButton.Activated:Connect(function()
        main.BackgroundColor3 = baseColor
        sidebar.BackgroundColor3 = panelColor
        for _, panel in ipairs({welcomePanel, gameInfoPanel, activityPanel, footer}) do
            panel.BackgroundColor3 = panelColor
        end
        mainStroke.Color = accentColor
        for _, page in pairs(pages) do
            for _, child in ipairs(page:GetDescendants()) do
                if child:IsA("UIStroke") then child.Color = accentColor end
            end
        end
        themeButton.Text = label .. "  ✓"
        task.delay(1.2, function()
            if themeButton.Parent then themeButton.Text = label end
        end)
    end)
end

addThemeButton("Futuristic Neon", 74, Color3.fromRGB(4, 10, 31), Color3.fromRGB(10, 24, 52), Color3.fromRGB(0, 220, 255))
addThemeButton("Purple Galaxy", 132, Color3.fromRGB(8, 8, 28), Color3.fromRGB(17, 17, 42), Color3.fromRGB(154, 83, 255))

simplePageText(settingsPage, "SETTINGS", "Astro Hub visual settings\n\nDrag the panel to move it. Use the × button to close the hub.")

-- Login and animated loading overlays.
local loginOverlay = make("Frame", {
    Name = "LoginOverlay",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(5, 5, 20),
    BackgroundTransparency = 1, -- show the live game behind the login panel
    BorderSizePixel = 0,
    Active = false, -- only the login controls capture input
    ZIndex = 10,
}, gui)
corner(loginOverlay, 25)

local loginBox = make("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.52),
    Size = UDim2.new(0, 380, 0, 285),
    BackgroundColor3 = Color3.fromRGB(17, 14, 48),
    BorderSizePixel = 0,
    Active = true,
    ZIndex = 11,
}, loginOverlay)
local loginScale = Instance.new("UIScale")
loginScale.Scale = 0.741 -- approximately 1.35x smaller than the original login panel
loginScale.Parent = loginBox
corner(loginBox, 18)
stroke(loginBox, Color3.fromRGB(132, 68, 255), 1.7, 0.08)

local loginTitle = make("TextLabel", {
    Position = UDim2.new(0, 15, 0, 20),
    Size = UDim2.new(1, -30, 0, 40),
    BackgroundTransparency = 1,
    Text = "★ ASTRO HUB",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBlack,
    TextSize = 27,
    ZIndex = 12,
}, loginBox)
gradient(loginTitle, Color3.fromRGB(255, 255, 255), Color3.fromRGB(157, 91, 255), 0)

make("TextLabel", {
    Position = UDim2.new(0, 15, 0, 62),
    Size = UDim2.new(1, -30, 0, 25),
    BackgroundTransparency = 1,
    Text = "ENTER YOUR ACCESS KEY",
    TextColor3 = Color3.fromRGB(191, 178, 238),
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    ZIndex = 12,
}, loginBox)

local keyInput = make("TextBox", {
    Position = UDim2.new(0, 22, 0, 94),
    Size = UDim2.new(1, -44, 0, 42),
    BackgroundColor3 = Color3.fromRGB(29, 26, 65),
    BorderSizePixel = 0,
    PlaceholderText = "Enter your Astro key",
    PlaceholderColor3 = Color3.fromRGB(137, 128, 171),
    Text = "",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.Gotham,
    TextSize = 14,
    ClearTextOnFocus = false,
    ZIndex = 12,
}, loginBox)
corner(keyInput, 10)
stroke(keyInput, Color3.fromRGB(103, 76, 178), 1)

local loginButton = make("TextButton", {
    Position = UDim2.new(0, 22, 0, 146),
    Size = UDim2.new(1, -44, 0, 42),
    BackgroundColor3 = Color3.fromRGB(109, 43, 255),
    BorderSizePixel = 0,
    Text = "UNLOCK ASTRO HUB",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBlack,
    TextSize = 14,
    ZIndex = 12,
}, loginBox)
corner(loginButton, 10)
gradient(loginButton, Color3.fromRGB(151, 69, 255), Color3.fromRGB(77, 38, 229), 0)

local getKeyButton = make("TextButton", {
    Name = "GetKeyButton",
    Position = UDim2.new(0, 22, 0, 198),
    Size = UDim2.new(1, -44, 0, 38),
    BackgroundColor3 = Color3.fromRGB(31, 25, 65),
    BorderSizePixel = 0,
    Text = "↗  GET KEY",
    TextColor3 = Color3.fromRGB(226, 211, 255),
    Font = Enum.Font.GothamBlack,
    TextSize = 14,
    ZIndex = 12,
}, loginBox)
corner(getKeyButton, 10)
stroke(getKeyButton, Color3.fromRGB(145, 85, 255), 1.25, 0.12)

local loginStatus = make("TextLabel", {
    Position = UDim2.new(0, 12, 0, 246),
    Size = UDim2.new(1, -24, 0, 25),
    BackgroundTransparency = 1,
    Text = "SECURE KEY CHECK ENABLED",
    TextColor3 = Color3.fromRGB(170, 160, 205),
    Font = Enum.Font.Gotham,
    TextSize = 11,
    ZIndex = 12,
}, loginBox)

local function copyGetKeyLink()
    local clipboardFunction = setclipboard or toclipboard
    if type(clipboardFunction) ~= "function" and syn then
        clipboardFunction = syn.setclipboard
    end

    if type(clipboardFunction) ~= "function" then
        loginStatus.Text = "COPY NOT SUPPORTED - USE THE LINK IN SCRIPT"
        loginStatus.TextColor3 = Color3.fromRGB(255, 177, 96)
        warn("[Astro Hub] Clipboard API unavailable. Get-key URL: " .. GET_KEY_URL)
        return
    end

    local ok, err = pcall(clipboardFunction, GET_KEY_URL)
    if ok then
        loginStatus.Text = "7-DAY KEY LINK COPIED TO CLIPBOARD"
        loginStatus.TextColor3 = Color3.fromRGB(76, 238, 166)
    else
        loginStatus.Text = "COULD NOT COPY LINK - CHECK EXECUTOR"
        loginStatus.TextColor3 = Color3.fromRGB(255, 104, 128)
        warn("[Astro Hub] Clipboard copy failed: " .. tostring(err))
    end
end

getKeyButton.MouseButton1Click:Connect(copyGetKeyLink)

local loadingOverlay = make("Frame", {
    Name = "LoadingOverlay",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(5, 5, 20),
    BackgroundTransparency = 0.04,
    BorderSizePixel = 0,
    Visible = false,
    Active = false, -- loading background does not capture clicks
    ZIndex = 20,
}, main)
corner(loadingOverlay, 25)

make("TextLabel", {
    Position = UDim2.new(0, 20, 0.30, 0),
    Size = UDim2.new(1, -40, 0, 55),
    BackgroundTransparency = 1,
    Text = "WELCOME TO ASTRO",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBlack,
    TextSize = 30,
    ZIndex = 21,
}, loadingOverlay)

local loadingMessage = make("TextLabel", {
    Position = UDim2.new(0, 20, 0.43, 0),
    Size = UDim2.new(1, -40, 0, 28),
    BackgroundTransparency = 1,
    Text = "Preparing your game hub...",
    TextColor3 = Color3.fromRGB(190, 180, 228),
    Font = Enum.Font.Gotham,
    TextSize = 14,
    ZIndex = 21,
}, loadingOverlay)

local barBack = make("Frame", {
    Position = UDim2.new(0.17, 0, 0.55, 0),
    Size = UDim2.new(0.66, 0, 0, 17),
    BackgroundColor3 = Color3.fromRGB(38, 31, 73),
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 21,
}, loadingOverlay)
corner(barBack, 10)

local barFill = make("Frame", {
    Size = UDim2.new(0, 0, 1, 0),
    BackgroundColor3 = Color3.fromRGB(137, 66, 255),
    BorderSizePixel = 0,
    ZIndex = 22,
}, barBack)
corner(barFill, 10)
gradient(barFill, Color3.fromRGB(72, 196, 255), Color3.fromRGB(177, 68, 255), 0)

local loadingPercent = make("TextLabel", {
    Position = UDim2.new(0, 20, 0.61, 0),
    Size = UDim2.new(1, -40, 0, 25),
    BackgroundTransparency = 1,
    Text = "0%",
    TextColor3 = Color3.fromRGB(223, 214, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    ZIndex = 21,
}, loadingOverlay)

local busy = false
loginButton.MouseButton1Click:Connect(function()
    if busy then return end
    local key = tostring(keyInput.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if key == "" then
        loginStatus.Text = "PLEASE ENTER YOUR KEY"
        loginStatus.TextColor3 = Color3.fromRGB(255, 104, 128)
        return
    end

    busy = true
    loginButton.Text = "VERIFYING..."
    loginStatus.Text = "CONTACTING ASTRO SERVER..."
    loginStatus.TextColor3 = Color3.fromRGB(190, 180, 228)

    local ok, validOrError = pcall(verifyKey, key)
    if not ok or validOrError ~= true then
        busy = false
        loginButton.Text = "UNLOCK ASTRO HUB"
        loginStatus.Text = ok and "INVALID, EXPIRED OR REVOKED KEY" or "SERVER ERROR - TRY AGAIN"
        loginStatus.TextColor3 = Color3.fromRGB(255, 104, 128)
        if not ok then warn("[Astro Hub] " .. tostring(validOrError)) end
        return
    end

    loginOverlay.Visible = false
    main.Visible = true
    logged.Visible = true
    loadingOverlay.Visible = true

    local stages = {
        {0.20, "Checking your access..."},
        {0.42, "Preparing the game library..."},
        {0.66, "Loading game thumbnails..."},
        {0.86, "Polishing the interface..."},
        {1.00, "ASTRO HUB READY"},
    }

    for _, stage in ipairs(stages) do
        loadingMessage.Text = stage[2]
        local animation = tween(barFill, 0.62, {
            Size = UDim2.new(stage[1], 0, 1, 0)
        })
        animation.Completed:Wait()
        loadingPercent.Text = tostring(math.floor(stage[1] * 100)) .. "%"
        task.wait(0.12)
    end

    task.wait(0.35)
    loadingOverlay.Visible = false
    -- Reveal the game world and hub only after login and loading are complete.
    tween(dim, 0.25, {BackgroundTransparency = 1})
    brand.Visible = true
    tagline.Visible = true
    body.Visible = true
    minimize.Visible = true
    setPage("Main")
    busy = false
end)

-- Intro glow pulse.
task.spawn(function()
    while gui.Parent do
        tween(mainStroke, 1.1, {Transparency = 0.02, Thickness = 3})
        task.wait(1.1)
        tween(mainStroke, 1.1, {Transparency = 0.28, Thickness = 2})
        task.wait(1.1)
    end
end)

setPage("Main")
