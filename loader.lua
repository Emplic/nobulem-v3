local Translate, Lower
do
    local HttpService = game:GetService("HttpService")
    local Codes = { "en", "es", "pt-BR", "fr", "de", "it", "nl", "pl", "ru", "uk", "tr", "ar", "id", "ms", "vi", "th", "tl", "ja", "ko", "zh-CN", "zh-TW", "hi", "ro", "cs", "hu", "sv" }
    local Words, Code

    local function Load(path)
        local ok, data = pcall(function() return isfile(path) and HttpService:JSONDecode(readfile(path)) end)
        return ok and type(data) == "table" and data or nil
    end

    local look = Load("nobulem/look.json")
    local lowercase = not look or look.Casing == nil or look.Casing == "Lower Case"

    Lower = function(text)
        text = tostring(text)
        if not lowercase then return text end
        if not string.find(text, "[\128-\255]") then return string.lower(text) end
        local ok, result = pcall(function()
            local out = {}
            for _, code in utf8.codes(text) do
                if code >= 65 and code <= 90 or code >= 0xC0 and code <= 0xDE and code ~= 0xD7 or code >= 0x410 and code <= 0x42F then code += 32
                elseif code >= 0x400 and code <= 0x40F then code += 80
                elseif code == 0x130 then code = 105
                elseif (code >= 0x100 and code <= 0x137 or code >= 0x14A and code <= 0x177 or code >= 0x1EA0 and code <= 0x1EFF or code >= 0x490 and code <= 0x491) and code % 2 == 0 then code += 1
                elseif (code >= 0x139 and code <= 0x148 or code >= 0x179 and code <= 0x17E) and code % 2 == 1 then code += 1
                elseif code == 0x1A0 or code == 0x1AF then code += 1 end
                table.insert(out, utf8.char(code))
            end
            return table.concat(out)
        end)
        return ok and result or text
    end

    local function Language()
        local saved = Load("nobulem/language.json")
        if saved and saved.Auto == false then return "en" end
        if saved and table.find(Codes, saved.Language) then return saved.Language end
        local ok, locale = pcall(function() return game:GetService("LocalizationService").RobloxLocaleId end)
        locale = ok and string.lower(tostring(locale)) or "en"
        local prefix = string.match(locale, "^%a+") or "en"
        if prefix == "zh" then
            for _, tag in ipairs({ "tw", "hant", "hk" }) do
                if string.find(locale, tag, 1, true) then return "zh-TW" end
            end
            return "zh-CN"
        end
        if prefix == "pt" then return "pt-BR" end
        if prefix == "fil" then return "tl" end
        return table.find(Codes, prefix) and prefix or "en"
    end

    Translate = function(template, value)
        Code = Code or Language()
        if Code ~= "en" then
            Words = Words or Load("nobulem/translations/key-" .. Code .. ".json") or {}
            if not Words[template] and not Words.Fetched then
                local ok, data = pcall(function()
                    return HttpService:JSONDecode(game:HttpGet("https://raw.githubusercontent.com/Emplic/nobulem-v3/main/assets/lang/key-" .. Code .. ".json"))
                end)
                if ok and type(data) == "table" then Words = data end
                Words.Fetched = true
            end
        end
        local text = Code ~= "en" and type(Words[template]) == "string" and Words[template] or template
        return (string.gsub(text, "{0}", function() return tostring(value) end))
    end
end

local Notify
do
    local TweenService = game:GetService("TweenService")
    local Players = game:GetService("Players")
    local Fast = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local Colors = { success = Color3.fromRGB(112, 205, 132), error = Color3.fromRGB(255, 92, 92), info = Color3.fromRGB(113, 159, 226) }
    local Gui, Area
    local Stack = {}

    local function EnsureGui()
        if Gui and Gui.Parent then return end
        Gui = Instance.new("ScreenGui")
        Gui.Name = "NobulemLoaderNotifications"
        Gui.IgnoreGuiInset = true
        Gui.ResetOnSpawn = false
        Gui.DisplayOrder = 1000
        local placed = false
        if type(gethui) == "function" then placed = pcall(function() Gui.Parent = gethui() end) and Gui.Parent ~= nil end
        if not placed then placed = pcall(function() Gui.Parent = game:GetService("CoreGui") end) and Gui.Parent ~= nil end
        if not placed then Gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui", 10) end
        Area = Instance.new("Frame")
        Area.BackgroundTransparency = 1
        Area.Position = UDim2.fromOffset(16, 16)
        Area.Size = UDim2.fromOffset(600, 600)
        Area.Parent = Gui
    end

    local function Restack()
        local y = 0
        for index = #Stack, 1, -1 do
            local item = Stack[index]
            TweenService:Create(item.Frame, Fast, { Position = UDim2.fromOffset(0, y) }):Play()
            y += item.Height + 8
        end
    end

    local Icons = {
        success = { { "f", 2, 8.4, 6.2, 2, 45 }, { "f", 5.2, 6.8, 10, 2, -45 } },
        error = { { "f", 1, 1, 14, 14 }, { "h", 7, 3.6, 2, 6 }, { "h", 7, 10.8, 2, 2 } },
        info = { { "f", 1, 1, 14, 14 }, { "h", 7, 6.6, 2, 6 }, { "h", 7, 3.4, 2, 2 } },
    }

    local function Push(text, kind, color, duration)
        EnsureGui()
        local frame = Instance.new("Frame")
        frame.BackgroundColor3 = Color3.fromRGB(23, 23, 23)
        frame.BorderSizePixel = 0
        frame.Size = UDim2.fromOffset(60, 28)
        frame.Position = UDim2.fromOffset(-36, 0)
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 6)
        corner.Parent = frame
        local stroke = Instance.new("UIStroke")
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Color = Color3.fromRGB(46, 46, 46)
        stroke.Parent = frame
        local icon = Instance.new("Frame")
        icon.BackgroundTransparency = 1
        icon.Position = UDim2.fromOffset(8, 7)
        icon.Size = UDim2.fromOffset(14, 14)
        icon.Parent = frame
        local parts = {}
        for _, part in ipairs(Icons[kind] or Icons.info) do
            local piece = Instance.new("Frame")
            piece.BorderSizePixel = 0
            piece.BackgroundColor3 = part[1] == "h" and frame.BackgroundColor3 or color
            piece.Position = UDim2.fromScale(part[2] / 16, part[3] / 16)
            piece.Size = UDim2.fromScale(part[4] / 16, part[5] / 16)
            piece.Rotation = part[6] or 0
            local round = Instance.new("UICorner")
            round.CornerRadius = UDim.new(0.5, 0)
            round.Parent = piece
            piece.Parent = icon
            table.insert(parts, piece)
        end
        local label = Instance.new("TextLabel")
        label.BackgroundTransparency = 1
        label.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
        label.TextSize = 13
        label.TextColor3 = Color3.fromRGB(240, 240, 240)
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextYAlignment = Enum.TextYAlignment.Top
        label.TextWrapped = true
        label.Position = UDim2.fromOffset(28, 8)
        label.Size = UDim2.fromOffset(560, 2000)
        label.Text = text
        label.Parent = frame
        local item = { Frame = frame, Height = 28 }
        local function fit()
            local lines = math.max(math.ceil(label.TextBounds.Y), 14)
            local height = math.max(28, lines + 14)
            item.Height = height
            frame.Size = UDim2.fromOffset(math.min(math.ceil(label.TextBounds.X), 560) + 38, height)
            label.Position = UDim2.fromOffset(28, math.floor((height - lines) / 2))
            if table.find(Stack, item) then Restack() end
        end
        label:GetPropertyChangedSignal("TextBounds"):Connect(fit)
        fit()
        frame.Parent = Area
        table.insert(Stack, 1, item)
        Restack()
        task.delay(duration, function()
            local index = table.find(Stack, item)
            if index then table.remove(Stack, index) end
            TweenService:Create(frame, Fast, { Position = UDim2.fromOffset(-36, frame.Position.Y.Offset), BackgroundTransparency = 1 }):Play()
            TweenService:Create(label, Fast, { TextTransparency = 1 }):Play()
            for _, piece in ipairs(parts) do
                TweenService:Create(piece, Fast, { BackgroundTransparency = 1 }):Play()
            end
            TweenService:Create(stroke, Fast, { Transparency = 1 }):Play()
            Restack()
            task.delay(0.3, function()
                frame:Destroy()
                if #Stack == 0 and Gui then
                    Gui:Destroy()
                    Gui, Area = nil, nil
                end
            end)
        end)
    end

    Notify = function(text, kind, duration)
        pcall(Push, Lower(text), kind, Colors[kind] or Colors.info, duration or 6)
    end
end

local function ShowMaintenance(name)
    local TweenService = game:GetService("TweenService")
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local RGB, Offset, Dim2 = Color3.fromRGB, UDim2.fromOffset, UDim2.new
    local round = math.round
    local FULL = 99
    local Theme = {
        Background = RGB(23, 23, 23), Tab = RGB(20, 20, 20), Outline = RGB(46, 46, 46), Inline = RGB(28, 28, 28), Text = RGB(240, 240, 240),
        InactiveText = RGB(150, 150, 150), Accent = RGB(247, 145, 209), Element = RGB(37, 37, 37), HoveredElement = RGB(50, 50, 50),
    }
    local function Art(art)
        local ok, id = pcall(function()
            local path = "nobulem_assets/backdrop_" .. art .. "_1.png"
            return isfile(path) and (getcustomasset or getsynasset)(path)
        end)
        return ok and type(id) == "string" and id ~= "" and id or nil
    end
    local Fast = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local Smooth = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local W, H = 360, 208

    local function New(class, props, parent)
        local inst = Instance.new(class)
        if inst:IsA("GuiObject") then
            inst.BorderSizePixel = 0
            inst.BackgroundTransparency = 1
        end
        if class == "TextButton" then
            inst.AutoButtonColor = false
            inst.Text = ""
        end
        if class == "TextLabel" then
            inst.FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json", props.Weight or Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
            inst.TextXAlignment = Enum.TextXAlignment.Left
            inst.TextYAlignment = Enum.TextYAlignment.Top
        end
        for key, value in props do
            if key == "Bg" then
                inst.BackgroundColor3 = value
                inst.BackgroundTransparency = 0
            elseif key == "Radius" then
                local corner = Instance.new("UICorner")
                corner.CornerRadius = value >= FULL and UDim.new(0.5, 0) or UDim.new(0, value)
                corner.Parent = inst
            elseif key == "Border" then
                local stroke = Instance.new("UIStroke")
                stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                stroke.Color = value
                stroke.Parent = inst
            elseif key ~= "Weight" then
                inst[key] = value
            end
        end
        if parent then inst.Parent = parent end
        return inst
    end

    local function Label(parent, value, x, y, rowH, size, color, weight, align, right)
        return New("TextLabel", {
            Text = Lower(value), TextColor3 = color, TextSize = size + 1, Weight = weight,
            TextXAlignment = align or Enum.TextXAlignment.Left,
            Position = Offset(x, y + math.ceil((rowH - round(size * 0.7)) / 2 - round(size * 0.16))),
            Size = Dim2(1, -x - (right or 0), 0, rowH),
        }, parent)
    end

    local function Hover(button, base)
        local over = false
        local function paint(color) TweenService:Create(button, Fast, { BackgroundColor3 = color }):Play() end
        button.MouseEnter:Connect(function() over = true paint(Theme.HoveredElement) end)
        button.MouseLeave:Connect(function() over = false paint(base) end)
        button.MouseButton1Down:Connect(function() paint(Theme.Inline) end)
        button.MouseButton1Up:Connect(function() paint(over and Theme.HoveredElement or base) end)
    end

    local gui = New("ScreenGui", { Name = "Blossom", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 100000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
    local placed = false
    if type(gethui) == "function" then placed = pcall(function() gui.Parent = gethui() end) and gui.Parent ~= nil end
    if not placed then placed = pcall(function() gui.Parent = game:GetService("CoreGui") end) and gui.Parent ~= nil end
    if not placed then gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui", 10) end

    local shade = New("TextButton", { Modal = true, BackgroundColor3 = RGB(0, 0, 0), Size = UDim2.fromScale(1, 1) }, gui)
    local holder = New("Frame", { Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = Offset(W, H), ZIndex = 10 }, gui)
    local scale = New("UIScale", {}, holder)
    local function fit()
        local size = gui.AbsoluteSize
        if size.X <= 0 then return 1 end
        return math.clamp(math.min((size.X - 24) / W, (size.Y - 80) / H, 2), 0.5, 2)
    end
    scale.Scale = fit() * 0.97
    local root = New("Frame", { Bg = Theme.Background, Active = true, Size = Dim2(1, 0, 1, 0), Radius = 8, Border = Theme.Outline }, holder)
    pcall(function()
        for _, style in { { 34, 4, 0.38 }, { 12, 0, 0.5 } } do
            local shadow = Instance.new("UIShadow")
            shadow.BlurRadius = UDim.new(0, style[1])
            shadow.Spread = Offset(style[2], style[2])
            shadow.Transparency = style[3]
            shadow.Color = Theme.Accent
            shadow.Parent = root
        end
    end)
    local glow = Art("glow")
    if glow then
        New("ImageLabel", { Image = glow, ImageColor3 = Theme.Accent, ImageTransparency = 0.52, Size = Offset(280, 195), Radius = 8, ZIndex = 0 }, root)
    end

    New("ImageLabel", { Image = "rbxassetid://138831083704120", Position = Offset(12, 9), Size = Offset(26, 26) }, root)
    Label(root, "nobulem.wtf", 46, 0, 44, 16, Theme.Text, Enum.FontWeight.Bold)
    local cross = New("TextButton", { Bg = Theme.Inline, Position = Offset(W - 36, 9), Size = Offset(26, 26), Radius = 5, Border = Theme.Outline }, root)
    for _, angle in { 45, -45 } do
        New("Frame", { Bg = Theme.InactiveText, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = Offset(9, 1), Rotation = angle }, cross)
    end
    Hover(cross, Theme.Inline)
    New("Frame", { Bg = Theme.Outline, Position = Offset(0, 44), Size = Dim2(1, 0, 0, 1) }, root)

    local content = New("Frame", { Position = Offset(0, 45), Size = Dim2(1, 0, 1, -45) }, root)
    local card = New("Frame", { Bg = Theme.Inline, Position = Offset(10, 10), Size = Dim2(1, -20, 1, -20), Radius = 5, Border = Theme.Outline }, content)
    card.BackgroundTransparency = 0.18
    local icon = New("Frame", { Position = Offset(9, 7), Size = Offset(16, 16) }, card)
    New("Frame", { Bg = Theme.InactiveText, Position = Offset(1, 1), Size = Offset(14, 14), Radius = FULL }, icon)
    New("Frame", { Bg = Theme.Inline, Position = Offset(7, 4), Size = Offset(2, 5), Radius = FULL }, icon)
    New("Frame", { Bg = Theme.Inline, Position = Offset(7, 10), Size = Offset(2, 2), Radius = FULL }, icon)
    Label(card, name, 32, 0, 30, 13, Theme.Text, Enum.FontWeight.Bold)
    New("Frame", { Bg = Theme.Outline, Position = Offset(0, 30), Size = Dim2(1, 0, 0, 1) }, card)
    Label(card, Translate("Under maintenance"), 9, 40, 28, 24, Theme.Accent, Enum.FontWeight.Bold, Enum.TextXAlignment.Center, 9)
    Label(card, Translate("Please don't run older copies until it's back."), 9, 72, 16, 12, Theme.InactiveText, nil, Enum.TextXAlignment.Center, 9)
    local close = New("TextButton", { Bg = Theme.Element, Position = Offset(10, 104), Size = Dim2(1, -20, 0, 28), Radius = 4, Border = Theme.Outline }, card)
    Label(close, Translate("Close"), 6, 0, 26, 13, Theme.Text, nil, Enum.TextXAlignment.Center, 6)
    Hover(close, Theme.Element)

    local falling
    local gemImage = Art("gem")
    if gemImage then
        local layer = New("Frame", { Name = "Diamonds", Position = Offset(1, 1), Size = Dim2(1, -2, 1, -2), ClipsDescendants = true, ZIndex = 0 }, content)
        local rng, gems = Random.new(), {}
        for index = 1, 7 do
            local size = rng:NextInteger(22, 36)
            table.insert(gems, {
                Frame = New("ImageLabel", { Image = gemImage, ImageColor3 = RGB(151, 28, 105), ImageTransparency = rng:NextNumber(0, 0.25), AnchorPoint = Vector2.new(0.5, 0.5), Size = Offset(size, size) }, layer),
                X = (index - 0.5) / 7, Y = (index * 0.618) % 1, Size = size, Rate = rng:NextNumber(0.35, 0.8), Phase = rng:NextNumber(0, math.pi * 2), Tilt = rng:NextNumber(14, 28),
            })
        end
        local height = H - 47
        falling = RunService.RenderStepped:Connect(function(dt)
            for _, gem in gems do
                gem.Phase += gem.Rate * dt
                gem.Y += (10 + gem.Size * 0.45) / height * dt
                if gem.Y > 1 + gem.Size / height then gem.Y = -gem.Size / height end
                gem.Frame.Position = Dim2(gem.X, math.sin(gem.Phase) * 8, gem.Y, 0)
                gem.Frame.Rotation = math.sin(gem.Phase * 0.8 + gem.Tilt) * gem.Tilt
            end
        end)
    end
    gui.Destroying:Connect(function() if falling then falling:Disconnect() end end)
    gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() scale.Scale = fit() end)
    close.Activated:Connect(function() gui:Destroy() end)
    cross.Activated:Connect(function() gui:Destroy() end)
    TweenService:Create(shade, Smooth, { BackgroundTransparency = 0.35 }):Play()
    TweenService:Create(scale, Smooth, { Scale = fit() }):Play()
    return gui
end

local LoaderEnv = (type(getgenv) == "function" and getgenv()) or shared

local function FindProvidedKey()
    local function Clean(value)
        if type(value) ~= "string" then return nil end
        local cleaned = value:gsub("%s", "")
        return #cleaned > 0 and cleaned or nil
    end
    local key = Clean(script_key)
    if key then return key end
    for level = 1, 3 do
        local ok, env = pcall(getfenv, level)
        if ok and type(env) == "table" then
            local okKey, value = pcall(function() return env.script_key end)
            key = okKey and Clean(value)
            if key then return key end
        end
    end
    return Clean(LoaderEnv.script_key)
        or Clean(_G and _G.script_key)
        or Clean(type(shared) == "table" and shared.script_key or nil)
end

local ProvidedScriptKey = FindProvidedKey()
local previousStart = LoaderEnv.nobulem_loader_started
if type(previousStart) == "number" and os.clock() - previousStart < 15 then
    return
end
LoaderEnv.nobulem_loader_started = os.clock()

local KEYSYSTEM_URL = ("https://raw.githubusercontent.com/Emplic/nobulem-v3/refs/heads/main/key-system.lua")

local LuarmorScriptIds = {
    WarTycoon = "450d986ceeb9678f3455712371a99053",
    BloxFruits = "443bb156072c62a1b2f84b7b353547bb",
    Wanted = "b59527dfe5520d0cd523a37e7ddf2b47",
    BloxFruitsWanted = "185ed36aa2d9c5e6e7e910f805761af8",
    UrbanReload = "40c127c6813852ae8c544277c726345d",
    ProjectSlayers = "87e8b11127b9704a640347ccd6c6c033",
    Hypershot = "df41b2339aac3a6c2e5b10079fd0a0f7",
    AnimeAdventuresShinobiOrigins = "106276c26f19b09121677e26a30d1c93",
    HypershotRivals = "8b838f74ee38005fcef5ecec8aea09e8",
    AOTR = "a63c0c5667d3bff2e6b5416d51e03769",
    AOTRCalamity = "da01dec9cac401326760fe98ae018f7c",
    ABizarreRun = "1beffe3e89f9490b79c1f8d37520d1ee",
    EleonsABizarreRun = "28b33ccfb135112b030c0ff27e07bc50",
    UrbanReloadPhantomForces = "d04464072cea6785328c3a54b72998ee",
    Nights99 = "5f6e43e55f49da0e5488283804c5e97b",
    BloxNG = "fd3ae3fc30a4b504a9e4fd003e680638",
    VoxSeas = "c6babdd7e383c3a8c682860d0949f378",
    DandysWorld = "644062c908b8938baeed4b4475e244e5",
    RagdollSoccer = "f1b0ee66f27e3a388688c3f069ded352",
    Fisch = "87217dca71aa4ee51f5f977113815ac6",
    BeeSwarm = "548c8e94838fad97c4350e3a4eb112e3",
    BeeSwarmAnimePixelLegends = "7643ef7b971919576fa4a5cdf578110c",
    RestaurantTycoon3BarberEmpire = "5f63c15eba7311acae98f3aa56b661c6",
    MM2AdoptMe = "d1abdbcebb05df0469ab9182365a85a5",
    SnipeForAnimals = "bb3ec6a7fc67589734b5e3042a2bd688",
    RenpoSnipeForAnimals = "c06486184415460d74ad8b96e6f748c2",
    BloxNGJailbird = "ad78241e436d46ffd15697e0b479dac5",
    MurderersVsSheriffsRagdollSoccer = "414392f60e487bca6d5fc049729348d8",
    DrivingEmpireGrimwildsDandysWorld = "b1d16bdc4fc1a71af30dfe3d2630cd54",
    LinkStartVoxSeas = "400dd19aff8c647a5464a71e5857c6ea",
    FearlessContract99Nights = "c159009cb01859336275b5cd6017ffc1",
}
local LuarmorAdUrls = {
    Linkvertise = "https://ads.luarmor.net/get_key?for=Linkvertise-WNOSNrUbmMHZ",
    LootLabs = "https://ads.luarmor.net/get_key?for=Lootlabs-uWczMBbSTANN",
    Linkvertise24h = "https://ads.luarmor.net/get_key?for=Linkvertise_2-KLYIoYnluHnT",
}

for name, id in pairs(getgenv().NobulemLuarmorScriptIds or {}) do LuarmorScriptIds[name] = id end
for name, url in pairs(getgenv().NobulemLuarmorAdUrls or {}) do LuarmorAdUrls[name] = url end

local AnimeAdventuresShinobiOriginsScriptId = LuarmorScriptIds.AnimeAdventuresShinobiOrigins or ""
local BloxFruitsWantedScriptId = LuarmorScriptIds.BloxFruitsWanted or ""
local HypershotRivalsScriptId = LuarmorScriptIds.HypershotRivals or ""
local EleonsABizarreRunScriptId = LuarmorScriptIds.EleonsABizarreRun or ""
local UrbanReloadPhantomForcesScriptId = LuarmorScriptIds.UrbanReloadPhantomForces or ""
local RestaurantTycoon3BarberEmpireScriptId = LuarmorScriptIds.RestaurantTycoon3BarberEmpire or ""
local MM2AdoptMeScriptId = LuarmorScriptIds.MM2AdoptMe or ""
local RenpoSnipeForAnimalsScriptId = LuarmorScriptIds.RenpoSnipeForAnimals or ""
local BeeSwarmAnimePixelLegendsScriptId = LuarmorScriptIds.BeeSwarmAnimePixelLegends or LuarmorScriptIds.BeeSwarm or ""
local BloxNGJailbirdScriptId = LuarmorScriptIds.BloxNGJailbird or ""
local DrivingEmpireGrimwildsDandysWorldScriptId = LuarmorScriptIds.DrivingEmpireGrimwildsDandysWorld or ""
local LinkStartVoxSeasScriptId = LuarmorScriptIds.LinkStartVoxSeas or ""
local MurderersVsSheriffsRagdollSoccerScriptId = LuarmorScriptIds.MurderersVsSheriffsRagdollSoccer or ""
local AOTRCalamityScriptId = LuarmorScriptIds.AOTRCalamity or LuarmorScriptIds.AOTR or ""
local FearlessContract99NightsScriptId = LuarmorScriptIds.FearlessContract99Nights or ""

local Games = {
    {
        PlaceIds        = { 126053292546368 },
        SubplaceRoots   = { 126053292546368 },
        UniverseId      = 10768266283,
        GameName        = "Fearless Contract",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = FearlessContract99NightsScriptId,
        GetKeyUrl       = LuarmorAdUrls.FearlessContract99Nights or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 83784149502814 },
        SubplaceRoots   = { 83784149502814 },
        UniverseId      = 10770604649,
        GameName        = "BloxNG",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = BloxNGJailbirdScriptId ~= "" and BloxNGJailbirdScriptId or LuarmorScriptIds.BloxNG or "",
        GetKeyUrl       = LuarmorAdUrls.BloxNG or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 14772802900, 14939963714 },
        SubplaceRoots   = { 14772802900 },
        UniverseId      = 5091490171,
        GameName        = "Jailbird",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = BloxNGJailbirdScriptId,
        GetKeyUrl       = LuarmorAdUrls.Jailbird or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 111313198658501 },
        SubplaceRoots   = { 111313198658501 },
        UniverseId      = 10779477022,
        GameName        = "Steal And Run",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = BloxNGJailbirdScriptId,
        GetKeyUrl       = LuarmorAdUrls.StealAndRun or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 79546208627805, 126371807511901, 126509999114328 },
        SubplaceRoots   = { 79546208627805 },
        UniverseId      = 7326934954,
        GameName        = "99 Nights in the Forest",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = FearlessContract99NightsScriptId ~= "" and FearlessContract99NightsScriptId or LuarmorScriptIds.Nights99 or "",
        GetKeyUrl       = LuarmorAdUrls.Nights99 or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = {
            13379208636, 13379349730, 13904207646, 14012874501, 14638336319, 14916516914, 14932214603,
            15030367419, 15220308770, 15374465998, 15824912319, 17688739434, 112374853034490, 126678335159530,
        },
        SubplaceRoots   = { 13379208636 },
        UniverseId      = 4658598196,
        GameName        = "Attack on Titan Revolution",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = AOTRCalamityScriptId,
        GetKeyUrl       = LuarmorAdUrls.AOTR or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 92364864530407, 113191753203169 },
        SubplaceRoots   = { 92364864530407 },
        UniverseId      = 10771959469,
        GameName        = "Calamity",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = AOTRCalamityScriptId,
        GetKeyUrl       = LuarmorAdUrls.Calamity or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 4639625707, 6856061811, 17267897726, 18161998932, 116355587227251 },
        UniverseId      = 1526814825,
        GameName        = "War Tycoon",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = LuarmorScriptIds.WarTycoon or "",
        GetKeyUrl       = LuarmorAdUrls.WarTycoon or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 2753915549, 4442272183, 7449423635 },
        SubplaceRoots   = { 2753915549 },
        UniverseId      = 994732206,
        GameName        = "Blox Fruits",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = BloxFruitsWantedScriptId ~= "" and BloxFruitsWantedScriptId or LuarmorScriptIds.BloxFruits or "",
        GetKeyUrl       = LuarmorAdUrls.BloxFruitsWanted or LuarmorAdUrls.BloxFruits or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 14438406081 },
        UniverseId      = 4987856151,
        GameName        = "Wanted",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = BloxFruitsWantedScriptId ~= "" and BloxFruitsWantedScriptId or LuarmorScriptIds.Wanted or "",
        GetKeyUrl       = LuarmorAdUrls.BloxFruitsWanted or LuarmorAdUrls.Wanted or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 84448037861644 },
        UniverseId      = 10769552054,
        GameName        = "Urban Reload",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = UrbanReloadPhantomForcesScriptId ~= "" and UrbanReloadPhantomForcesScriptId or LuarmorScriptIds.UrbanReload or "",
        GetKeyUrl       = LuarmorAdUrls.UrbanReloadPhantomForces or LuarmorAdUrls.UrbanReload or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 292439477 },
        UniverseId      = 113491250,
        GameName        = "Phantom Forces",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = UrbanReloadPhantomForcesScriptId,
        GetKeyUrl       = LuarmorAdUrls.UrbanReloadPhantomForces or LuarmorAdUrls.PhantomForces or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 8304191830, 8349889591, 10098525303, 14229762361, 14229839966, 14918509670 },
        SubplaceRoots   = { 8304191830 },
        UniverseId      = 3183403065,
        GameName        = "Anime Adventures",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = AnimeAdventuresShinobiOriginsScriptId,
        GetKeyUrl       = LuarmorAdUrls.AnimeAdventuresShinobiOrigins or LuarmorAdUrls.AnimeAdventures or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 134359460940511 },
        UniverseId      = 10773435967,
        GameName        = "Shinobi Origins",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = AnimeAdventuresShinobiOriginsScriptId,
        GetKeyUrl       = LuarmorAdUrls.AnimeAdventuresShinobiOrigins or LuarmorAdUrls.ShinobiOrigins or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = {
            71315343, 1357512648, 1362482151, 3336119605, 3371469539, 15669378828,
            102432987635197, 105326626626130, 116421598222230,
        },
        SubplaceRoots   = { 71315343 },
        UniverseId      = 98929893,
        GameName        = "Dragon Ball Rage",
        PlaceNames      = {
            [1357512648]  = "Dragon Ball Rage (Yardrat)",
            [1362482151]  = "Dragon Ball Rage (Time Chamber)",
            [3336119605]  = "Dragon Ball Rage (Beerus Planet)",
            [3371469539]  = "Dragon Ball Rage (Gravity Chamber)",
            [15669378828] = "Dragon Ball Rage (Hell)",
        },
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = AnimeAdventuresShinobiOriginsScriptId,
        GetKeyUrl       = LuarmorAdUrls.AnimeAdventuresShinobiOrigins or LuarmorAdUrls.DragonBallRage or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = {
            136406881576517, 13883059853, 11468075017, 5956785391, 9627847912, 75556147183481,
            16205713724, 17047024836, 109676363279588, 130395143593224, 76545296926496,
        },
        UniverseId      = 5595353122,
        GameName        = "Project Slayers 2",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = LuarmorScriptIds.ProjectSlayers or "",
        GetKeyUrl       = LuarmorAdUrls.ProjectSlayers or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = {
            86696142930150, 100040622766961, 108428559529058, 17516596118, 92980558919575, 97804379417079,
            105357751512007, 110169684430399, 122181485177067, 128220027114734, 131008473296170, 134474332601640,
        },
        UniverseId      = 5995470825,
        GameName        = "Hypershot",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = HypershotRivalsScriptId ~= "" and HypershotRivalsScriptId or LuarmorScriptIds.Hypershot or "",
        GetKeyUrl       = LuarmorAdUrls.HypershotRivals or LuarmorAdUrls.Hypershot or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 17625359962, 18126510175, 71874690745115, 117398147513099, 129604661913557, 133215910299950 },
        UniverseId      = 6035872082,
        GameName        = "Rivals",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = HypershotRivalsScriptId,
        GetKeyUrl       = LuarmorAdUrls.HypershotRivals or LuarmorAdUrls.Rivals or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 108055619068945 },
        UniverseId      = 9867225552,
        GameName        = "A Bizarre Run",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = EleonsABizarreRunScriptId ~= "" and EleonsABizarreRunScriptId or LuarmorScriptIds.ABizarreRun or "",
        GetKeyUrl       = LuarmorAdUrls.ABizarreRun or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 135338626509366, 128481325622882 },
        UniverseId      = 10066492989,
        GameName        = "Eleons",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = EleonsABizarreRunScriptId,
        GetKeyUrl       = LuarmorAdUrls.Eleons or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 104067066727140 },
        SubplaceRoots   = { 104067066727140 },
        UniverseId      = 7174773198,
        GameName        = "Vox Seas",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = LinkStartVoxSeasScriptId ~= "" and LinkStartVoxSeasScriptId or LuarmorScriptIds.VoxSeas or "",
        GetKeyUrl       = LuarmorAdUrls.VoxSeas or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 16116270224, 16552821455 },
        SubplaceRoots   = { 16116270224 },
        UniverseId      = 5569032992,
        GameName        = "Dandy's World",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = DrivingEmpireGrimwildsDandysWorldScriptId ~= "" and DrivingEmpireGrimwildsDandysWorldScriptId or LuarmorScriptIds.DandysWorld or "",
        GetKeyUrl       = LuarmorAdUrls.DandysWorld or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 106931373443671, 76989843787467, 134415766792804 },
        SubplaceRoots   = { 106931373443671 },
        UniverseId      = 10770730129,
        GameName        = "Ragdoll Soccer",
        PlaceNames      = {
            [76989843787467]  = "Ragdoll Soccer (8v8)",
            [134415766792804] = "Ragdoll Soccer (Private Servers)",
        },
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = MurderersVsSheriffsRagdollSoccerScriptId ~= "" and MurderersVsSheriffsRagdollSoccerScriptId or LuarmorScriptIds.RagdollSoccer or "",
        GetKeyUrl       = LuarmorAdUrls.RagdollSoccer or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 135856908115931, 124848751642883, 92876937625630 },
        SubplaceRoots   = { 135856908115931 },
        UniverseId      = 7219654364,
        GameName        = "Murderers VS Sheriffs",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = MurderersVsSheriffsRagdollSoccerScriptId,
        GetKeyUrl       = LuarmorAdUrls.MurderersVsSheriffs or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 140143617091915 },
        SubplaceRoots   = { 140143617091915 },
        UniverseId      = 10786038008,
        GameName        = "Velo",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = MurderersVsSheriffsRagdollSoccerScriptId,
        GetKeyUrl       = LuarmorAdUrls.Velo or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 126607615038559, 79696697291467, 95274786237968, 79592993776638, 111863299469979 },
        UniverseId      = 10773025436,
        GameName        = "Link Start",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = LinkStartVoxSeasScriptId,
        GetKeyUrl       = LuarmorAdUrls.LinkStart or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 3351674303, 5918142776, 12633767856, 71775212858107, 99421106727783, 126851911577827 },
        SubplaceRoots   = { 3351674303 },
        UniverseId      = 1202096104,
        GameName        = "Driving Empire",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = DrivingEmpireGrimwildsDandysWorldScriptId,
        GetKeyUrl       = LuarmorAdUrls.DrivingEmpire or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 131265944306448, 80862109700822 },
        SubplaceRoots   = { 131265944306448 },
        UniverseId      = 9926275858,
        GameName        = "Grimwilds",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = DrivingEmpireGrimwildsDandysWorldScriptId,
        GetKeyUrl       = LuarmorAdUrls.Grimwilds or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = {
            16732694052, 17800150007, 70451556031302, 72907489978215, 85537329004957,
            99519129453387, 105044186406168, 106011698424775, 112780263016678, 131716211654599,
        },
        SubplaceRoots   = { 16732694052 },
        UniverseId      = 5750914919,
        GameName        = "Fisch",
        PlaceNames      = {
            [72907489978215]  = "Fisch (Second Sea)",
            [70451556031302]  = "Fisch (Deep Sea)",
            [106011698424775] = "Fisch (Deep Sea)",
            [85537329004957]  = "Fisch (Back In Time)",
            [99519129453387]  = "Fisch (Trade Plaza)",
            [112780263016678] = "Fisch (AFK Mine)",
        },
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = LuarmorScriptIds.Fisch or "",
        GetKeyUrl       = LuarmorAdUrls.Fisch or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 1537690962, 15579077077, 17579225831, 17579226768, 137594107439804 },
        SubplaceRoots   = { 1537690962 },
        UniverseId      = 601130232,
        GameName        = "Bee Swarm Simulator",
        PlaceNames      = {
            [15579077077]     = "Bee Swarm Simulator (Hive Hub)",
            [17579225831]     = "Bee Swarm Simulator (Retro Swarm Challenge)",
            [17579226768]     = "Bee Swarm Simulator (Retro Swarm Lobby)",
            [137594107439804] = "Bee Swarm Simulator (Test Place)",
        },
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = BeeSwarmAnimePixelLegendsScriptId,
        GetKeyUrl       = LuarmorAdUrls.BeeSwarm or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 127888232241302 },
        SubplaceRoots   = { 127888232241302 },
        UniverseId      = 10774764208,
        GameName        = "Anime Pixel Legends",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = BeeSwarmAnimePixelLegendsScriptId,
        GetKeyUrl       = LuarmorAdUrls.AnimePixelLegends or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 127962920034579 },
        SubplaceRoots   = { 127962920034579 },
        UniverseId      = 10781882949,
        GameName        = "The Bleak",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = BeeSwarmAnimePixelLegendsScriptId,
        GetKeyUrl       = LuarmorAdUrls.TheBleak or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 119048529960596, 99889627739043 },
        SubplaceRoots   = { 119048529960596 },
        UniverseId      = 7094518649,
        GameName        = "Restaurant Tycoon 3",
        PlaceNames      = {
            [99889627739043] = "Restaurant Tycoon 3 (Testing World)",
        },
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = RestaurantTycoon3BarberEmpireScriptId,
        GetKeyUrl       = LuarmorAdUrls.RestaurantTycoon3BarberEmpire or LuarmorAdUrls.RestaurantTycoon3 or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 129516203408961 },
        SubplaceRoots   = { 129516203408961 },
        UniverseId      = 10773971368,
        GameName        = "Barber Empire",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = RestaurantTycoon3BarberEmpireScriptId,
        GetKeyUrl       = LuarmorAdUrls.RestaurantTycoon3BarberEmpire or LuarmorAdUrls.BarberEmpire or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 117141287453995 },
        SubplaceRoots   = { 117141287453995 },
        UniverseId      = 10778937218,
        GameName        = "Crash Down a Hill",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = RestaurantTycoon3BarberEmpireScriptId,
        GetKeyUrl       = LuarmorAdUrls.RestaurantTycoon3BarberEmpire or LuarmorAdUrls.CrashDownAHill or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 142823291 },
        SubplaceRoots   = { 142823291 },
        UniverseId      = 66654135,
        GameName        = "Murder Mystery 2",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = MM2AdoptMeScriptId,
        GetKeyUrl       = LuarmorAdUrls.MM2AdoptMe or LuarmorAdUrls.MM2 or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 920587237 },
        SubplaceRoots   = { 920587237 },
        UniverseId      = 383310974,
        GameName        = "Adopt Me!",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = MM2AdoptMeScriptId,
        GetKeyUrl       = LuarmorAdUrls.MM2AdoptMe or LuarmorAdUrls.AdoptMe or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 125149437999491 },
        SubplaceRoots   = { 125149437999491 },
        UniverseId      = 10775229467,
        GameName        = "RoSiege",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = MM2AdoptMeScriptId,
        GetKeyUrl       = LuarmorAdUrls.MM2AdoptMe or LuarmorAdUrls.RoSiege or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 134649509355224 },
        SubplaceRoots   = { 134649509355224 },
        UniverseId      = 10776692342,
        GameName        = "Snipe For Animals",
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = RenpoSnipeForAnimalsScriptId,
        GetKeyUrl       = LuarmorAdUrls.RenpoSnipeForAnimals or LuarmorAdUrls.SnipeForAnimals or LuarmorAdUrls.Default or "",
    },
    {
        PlaceIds        = { 128197406771552, 135410338240390 },
        SubplaceRoots   = { 128197406771552 },
        UniverseId      = 10712893823,
        GameName        = "RENPO",
        PlaceNames      = {
            [135410338240390] = "RENPO (Run)",
        },
        SaveFile        = "nobulem_key.txt",
        LuarmorScriptId = RenpoSnipeForAnimalsScriptId,
        GetKeyUrl       = LuarmorAdUrls.RenpoSnipeForAnimals or LuarmorAdUrls.Renpo or LuarmorAdUrls.Default or "",
    },
}

local HttpService = game:GetService("HttpService")

local function FetchSubplaceIds(rootPlaceId)
    local okU, uniBody = pcall(function()
        return game:HttpGet(("https://apis.roblox.com/universes/v1/places/%d/universe"):format(rootPlaceId))
    end)
    if not okU then return {} end
    local okD, uniData = pcall(function() return HttpService:JSONDecode(uniBody) end)
    if not okD or type(uniData) ~= "table" or not uniData.universeId then return {} end

    local ids = {}
    local cursor = nil
    repeat
        local url = ("https://develop.roblox.com/v1/universes/%d/places?sortOrder=Asc&limit=100"):format(uniData.universeId)
        if cursor then url = url .. "&cursor=" .. cursor end
        local okP, body = pcall(function() return game:HttpGet(url) end)
        if not okP then break end
        local okJ, decoded = pcall(function() return HttpService:JSONDecode(body) end)
        if not okJ or type(decoded) ~= "table" then break end
        for _, place in ipairs(decoded.data or {}) do
            table.insert(ids, place.id)
        end
        cursor = decoded.nextPageCursor
    until not cursor or cursor == ""
    return ids
end

local SubplaceCache = {}

local function ResolveGame(placeId)
    for _, entry in ipairs(Games) do
        if placeId == game.PlaceId and entry.UniverseId and entry.UniverseId == game.GameId then
            return entry
        end
        for _, id in ipairs(entry.PlaceIds) do
            if id == placeId then return entry end
        end
    end
    for _, entry in ipairs(Games) do
        local roots = entry.SubplaceRoots or { entry.PlaceIds[1] }
        for _, rootId in ipairs(roots) do
            if rootId then
                if not SubplaceCache[rootId] then
                    SubplaceCache[rootId] = FetchSubplaceIds(rootId)
                end
                for _, id in ipairs(SubplaceCache[rootId]) do
                    if id == placeId then return entry end
                end
            end
        end
    end
    return nil
end

local cfg = ResolveGame(game.PlaceId)
if not cfg then
    Notify(Translate("nobulem.wtf doesn't support this game yet."), "error", 10)
    getgenv().nobulem_loader_started = nil
    return
end

local ResolvedName = (cfg.PlaceNames and cfg.PlaceNames[game.PlaceId]) or cfg.GameName

if cfg.Maintenance then
    Notify(Translate("{0} is under maintenance. Try again later.", ResolvedName), "error", 20)
    local previous = LoaderEnv.nobulem_maintenance_gui
    if typeof(previous) == "Instance" then pcall(function() previous:Destroy() end) end
    local shown, gui = pcall(ShowMaintenance, ResolvedName)
    LoaderEnv.nobulem_maintenance_gui = shown and gui or nil
    LoaderEnv.nobulem_loader_started = nil
    return
end

if cfg.LobbyPlaceIds and table.find(cfg.LobbyPlaceIds, game.PlaceId) then
    Notify(Translate("You're in the lobby. Join a game, then execute again."), "info", 10)
    getgenv().nobulem_loader_started = nil
    return
end

local scriptId = LuarmorScriptIds[game.PlaceId] or cfg.LuarmorScriptId
if type(scriptId) ~= "string" or #scriptId ~= 32 or not scriptId:match("^[0-9a-fA-F]+$") then
    Notify(Translate("{0} isn't set up on Luarmor yet.", ResolvedName), "error", 10)
    getgenv().nobulem_loader_started = nil
    return
end

if cfg.Discontinued then
    Notify(Translate("{0} is discontinued for now. Try again later.", ResolvedName), "error", 10)
    getgenv().nobulem_loader_started = nil
    return
end

getgenv().NobulemLoaderConfig = {
    PlaceId         = game.PlaceId,
    GameName        = ResolvedName,
    SaveFile        = cfg.SaveFile,
    LuarmorScriptId = scriptId,
    ScriptKey       = ProvidedScriptKey,
    GetKeyUrl       = cfg.GetKeyUrl,
    LinkvertiseUrl  = LuarmorAdUrls.Linkvertise,
    Linkvertise12hUrl = LuarmorAdUrls.Linkvertise12h or LuarmorAdUrls.Linkvertise,
    Linkvertise24hUrl = LuarmorAdUrls.Linkvertise24h,
    LootLabsUrl     = LuarmorAdUrls.LootLabs,
}

local function InviteDiscord()
    local HttpService = game:GetService("HttpService")
    local UserInputService = game:GetService("UserInputService")
    
    local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled and not UserInputService.MouseEnabled
    
    if isMobile then
        pcall(function() setclipboard("https://discord.gg/mugcSRnpuG") end)
        Notify(Translate("Discord invite copied."), "success", 5)
    else
        pcall(function()
            request({
                Url = "http://127.0.0.1:6463/rpc?v=1",
                Method = "POST",
                Headers = { ["Content-Type"] = "application/json", Origin = "https://discord.com" },
                Body = HttpService:JSONEncode({
                    cmd = "INVITE_BROWSER",
                    nonce = HttpService:GenerateGUID(false),
                    args = { code = "mugcSRnpuG" }
                })
            })
        end)
    end
end

local DISCORD_INVITE_FILE = "nobulem_discord.txt"
local DISCORD_INVITE_LIMIT = 5

local function ShouldInviteDiscord()
    local count = 0
    pcall(function()
        if isfile and isfile(DISCORD_INVITE_FILE) then
            count = tonumber(readfile(DISCORD_INVITE_FILE)) or 0
        end
    end)
    if count >= DISCORD_INVITE_LIMIT then return false end
    pcall(function()
        if writefile then writefile(DISCORD_INVITE_FILE, tostring(count + 1)) end
    end)
    return true
end

if ShouldInviteDiscord() then
    task.spawn(InviteDiscord)
end

local function Download(url)
    local okGet, body = pcall(function() return game:HttpGet(url) end)
    if okGet and type(body) == "string" and #body > 0 then return body end
    local http = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or (syn and syn.request)
    if http then
        local okReq, response = pcall(http, { Url = url, Method = "GET" })
        if okReq and type(response) == "table" and type(response.Body) == "string" and #response.Body > 0 then return response.Body end
    end
    error("could not download " .. url .. " (" .. tostring(body) .. ")")
end

local function GuardConsole()
    if game.GameId ~= 10779477022 then return end
    local env = getgenv()
    if env.NobulemQuiet then return end
    if type(getconnections) ~= "function" then return end
    local log = game:GetService("LogService")
    local words = { "nobulem", "luarmor", "blox ng", "jailbird", "blossom", "steal and run" }
    local heard = {}
    local deadline = os.clock() + 30
    repeat
        local okList, list = pcall(getconnections, log.MessageOut)
        for _, link in ipairs(okList and type(list) == "table" and list or {}) do
            local okFn, fn = pcall(function() return link.Function end)
            if okFn and type(fn) == "function" then
                local okSource, source = pcall(debug.info, fn, "s")
                if okSource and type(source) == "string" and string.find(source, "RobRun", 1, true) then
                    heard[#heard + 1] = { link, fn }
                end
            end
        end
        if #heard == 0 then task.wait(0.5) end
    until #heard > 0 or os.clock() > deadline
    if #heard == 0 then return end
    for _, pair in ipairs(heard) do
        if not pcall(function() pair[1]:Disable() end) then
            for _, other in ipairs(heard) do pcall(function() other[1]:Enable() end) end
            return
        end
    end
    env.NobulemQuiet = log.MessageOut:Connect(function(message, kind)
        local text = string.lower(tostring(message))
        for _, word in ipairs(words) do
            if string.find(text, word, 1, true) then return end
        end
        for _, pair in ipairs(heard) do pcall(pair[2], message, kind) end
    end)
    env.NobulemQuietLinks = heard
end

pcall(GuardConsole)

local ok, err = pcall(function()
    local source = Download(KEYSYSTEM_URL)
    local chunk, compileErr = loadstring(source)
    if not chunk then error("compile: " .. tostring(compileErr)) end
    chunk(getgenv().NobulemLoaderConfig)
end)

if ok then
    getgenv().nobulem_loader_started = nil
else
    Notify(Translate("The key system failed to open: {0}", err), "error", 15)
    getgenv().nobulem_loader_started = nil
    getgenv().NobulemLoaderConfig = nil
end
