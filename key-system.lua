repeat task.wait() until game:IsLoaded()

local PassedLoaderConfig = ...
local LoaderConfig =
    (type(PassedLoaderConfig) == "table" and PassedLoaderConfig)
    or (getgenv and getgenv().NobulemLoaderConfig)
    or (_G and _G.NobulemLoaderConfig)
    or (type(shared) == "table" and shared.NobulemLoaderConfig)
    or {}

local cloneref = cloneref or function(instance) return instance end
local function Service(name)
    local service = game:GetService(name)
    local ok, ref = pcall(cloneref, service)
    return ok and ref or service
end

local CoreGui = Service("CoreGui")
local HttpService = Service("HttpService")
local Players = Service("Players")
local TweenService = Service("TweenService")
local UserInputService = Service("UserInputService")
local RunService = Service("RunService")

local getgenv = getgenv or function() return shared end
local setclipboard = setclipboard or toclipboard or (syn and syn.write_clipboard) or nil
local protectgui = protectgui or (syn and syn.protect_gui) or function() end
local gethui = gethui or function() return CoreGui end

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local PreviewMode = LoaderConfig.Preview == true
local IsPhone = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

local GameName = tostring(LoaderConfig.GameName or "this game")
local RawScriptId = LoaderConfig.LuarmorScriptId and tostring(LoaderConfig.LuarmorScriptId) or ""

local InvalidScriptId = not PreviewMode and (#RawScriptId ~= 32 or not RawScriptId:match("^[0-9a-fA-F]+$"))

local config = {
    Title = "nobulem.wtf",
    Folder = "nobulem",
    KeyFile = "key.txt",
    LegacyFile = LoaderConfig.SaveFile or "nobulem_key.txt",
    LuarmorScriptId = RawScriptId,
    LuarmorSdkUrl = "https://sdkapi-public.luarmor.net/library.lua",
    LuarmorLoaderUrl = "https://api.luarmor.net/files/v4/loaders/%s.lua",
    Keyless = { Starts = 1798848000, Ends = 1799020800, Url = "https://nobulem.com/api/keyless?script=" },
    Links = {
        [12] = {
            { Name = "Linkvertise", Url = LoaderConfig.Linkvertise12hUrl or LoaderConfig.LinkvertiseUrl or LoaderConfig.GetKeyUrl
                or "https://ads.luarmor.net/get_key?for=Linkvertise-WNOSNrUbmMHZ" },
            { Name = "Lootlabs", Url = (type(LoaderConfig.LootLabsUrl) == "string" and LoaderConfig.LootLabsUrl ~= "" and LoaderConfig.LootLabsUrl)
                or "https://ads.luarmor.net/get_key?for=Lootlabs-uWczMBbSTANN" },
        },
        [24] = {
            { Name = "Linkvertise", Url = LoaderConfig.Linkvertise24hUrl
                or "https://ads.luarmor.net/get_key?for=Linkvertise_2-KLYIoYnluHnT" },
        },
    },
    Logo = "rbxassetid://138831083704120",
    DiscordInvite = "https://discord.gg/mugcSRnpuG",
    BuyUrl = "https://nobulem.com/pricing/",
    ExecutorsUrl = "https://nobulem.com/executors",
    UnsupportedExecutors = { "solara", "velocity", "xeno", "yub", "jjsploit", "wrd", "wearedevs" },
    MalwareExecutors = { "jjsploit", "wrd", "wearedevs" },
    LifetimePrice = "$19.99",
    MonthlyPrice = "$9.99",
    LifetimeRobux = "3,000",
    Sale = { Code = "XMAS", Label = "-10%", Ends = 1798459200, LifetimePrice = "$17.99", MonthlyPrice = "$8.99", LifetimeRobux = "2,700" },
    MinutesPerCheckpoint = 3,
    PreloadNudgeSeconds = 3.5,
    UpsellSeconds = 6,
    UpsellFromKey = 2,
    ExpiryNudgeSeconds = 3 * 3600,
    LifetimeThreshold = 3 * 86400,
    ShowPremiumPopup = LoaderConfig.ShowPremiumPopup ~= false,
}

local Sale = os.time() < config.Sale.Ends and config.Sale or nil
if Sale then
    Sale.OldPrice = config.LifetimePrice
    config.LifetimePrice, config.MonthlyPrice, config.LifetimeRobux = Sale.LifetimePrice, Sale.MonthlyPrice, Sale.LifetimeRobux
end

local Art = {
    Data = {
        gem = "iVBORw0KGgoAAAANSUhEUgAAAGAAAABgCAMAAADVRocKAAAAkFBMVEUAAADY2Nj5+fnGxsbo6OiIiIi3t7eWlpanp6cREREoKCg5OTm3t7eqqqpZWVmXl5eIiIhISEgcHBx1dXWFhYVjY2NsbGyYmJg1NTV0dHRNTU1bW1s2NjZ9fX2ampojIyPBwcGhoaEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARuDV1AAAAMHRSTlMA/v7+/v79/v4RMEnTzW2yq1Yjj5t4ick9fGVbDKCIE9O/AAAAAAAAAAAAAAAAAAAb/uJ5AAADPklEQVR42u2Z63LjIAyFURDg2Ent3Npkb919/5dcSHPhImHs2DM7sz7/OtNIgfNJCCLEokWLFv2/WvdLrMeH3yGEkkoBhjKqAhkI3oq/PqzCYCut1CpSpSoMkto/6sIEmyg+YqVMnEArEy0TcFMW/5LEt/uh4wSglIx3Eo8l8c9pfBsM4gSolMZkDbuCBJDER+sxxglWxpmQaN8bv00XQFngXDZpfNz2xX8j4jsk0wQOXSLDIR+/JsI7C2SagHLZZWiyCX5TC5CEx6wJKHMVfqTio6YsYEywGdpMiyDjW48rKoGmEwCe+BZBxqfKLGOCzVAXtwi2zNhSy7WMCx3fWkCUGe8y2zLOTHy6zHImMC2DMYC14FpqkslAtIyWWwBdZlkTqJbxxsWnO12PCWnLqLnw7jRjLGBLjWgZ6w2y/+m+JnJ8GQm0DRL0p98ijJpendeUuhniq9bvep3UnIzdB1pQKVUxn6r0x48yE2ydZSjiclsLokrYsyUj2TqwFVJxCWTS8OocRmwla24BTcG8eJelHbky4OKTU+SJyaC5dm24HQLm5D8iZwJ34NA7BB07E+EQEzSTADKzEQ0rAyoHqc6MFWvJmCDJZl2VAdoPK3nkcJA2Ay83N1BLIe2/5lCwUqAiaQG894/vByzqFmSf4AHtgZUAlYIUPsruUFss6BbUDunCm20Ka2oCCWnpLTOFVSagUpA2A27iqQmmD9Lye/h1TMJkjzBvQQmgGVhjUBNIywDNwBqBGkNaCigPawRqbMFmxNNLCGsIanKY1WKEav5YiyFtxCg1LKg62CH4NvZhyoc1ONYCSIcCysDqgxpAOhxQXx1SoPoWjAGUhtUD1Yd0K158ftykoPqQ6v2LCZ6wPkH1J65GvKwmMeHZJ8YDSsH6APUBKZymeQZ+x2D+ehxm8HOqh+YbrLdj7Q4ptNM9ZX/Bepu/7pBuxYRv5ZsnqPeJ63VAA1jlo1vc+0QjJlXzAPULUtiJieWm4mu3uO7QsBGiTHYqdiZcIYXDHL+KdOjmL9cnpgTU1x/X5Ww9TwpoeIXT7pGjmhbQAFbtnn2q83w/TtU2gWnEjPpu1GXeH9h+tWJurcWiRYv+Nf0F8qEyYl8j+SwAAAAASUVORK5CYII=",
        glow = "iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAQAAAAAYLlVAAADk0lEQVR42sVZ247qMAycXfX//3dpYp8HROPLOAks7GklWkGJp+O786UKQKFQCBQdgo6Oho6GhobTnDecuF2f9/PH3I9f7b/u69zXvK9/l6VQ4Bv2UMQjf2O/1eL32X/DcZjFxqLqrnbB+BQTqenpCZzjejyfcFD0WnTnredvrxGA0lOK76vnPXOWtQkTB+RiQCCXUFnCmHEWWZsAOcwfxZzq7gYUWTKDxEC2D8dADwxYEOrAWAiyyYzlIlqBDhUMugX9+uzm3kMQB3iuLCuUGPGdAQtgCM5nDwpSw9LaXKkiKgD2FHNX28ncQkr3PdCMDaghP4KwLHTCx0o89wXKwMgGnULpzi5qVnRiE+oZUODCzxngEDoRrsFpmUGqjQPNMeABtJDJdmDk+KEhg2i0AZuQvRk2c30GQuWUNBCdFyWS/OBRFdg7DoMZJQNBcsFpyHmoQAKAwUAjMFjsUKoGkq48gBwJmrGEVnDAA5cSFrBiQJ2vd0O+LaxqMDLxCp4TFgAYAxULPIhroQZqhMMMOzHEzEIO10KS10MZCBHxAnALDHgzrDhgXhFdMnoBLdQ4A9EQKxZ64RPr3DBloFZCBrHjC1IZoAeAxICQcDTE2wA184ZFSj5wujJSiqQ8s4Rshry8LeLAzdiAD8csIPWJSw5H7LvvPwPA7ICz4IHMM6KuADyU0IkdRA6qWqEXblgaoVI/YMVZSwkqKqEqUcqGbQZgBaETZ5xnAsrAT6hWxLUozBu6c0Df+XdqgJOG9hEH4JpSH44YC/7Tv39PncO0PWcANLQizNxauGYVbLw/B6CkH+qFMqryTEII1mcBKGlFWK8UwxALQNhnAKaQEtKsCm3X4tsrScQTAKcpFTgDTBHxU8oYuBxS3VzXVkPITLA+MYvXPQC+ZJYJCzIVnRPQkgGmAnWjiDgdqK6+IdmcFFoGGABdjCqqTgA7+vdleYQgSxD1eGJbvFXBjAMl/T9rwZ4Wb0sykBFkjAmaxLLqF/viOQMI4jWIksSOvip+2AD3BKYKC0x2JgC7AFYQmOBM/JPix5SsMsQ8up7NBF84KgB4cnr+ongLAG6p9WA+TsfxKoCethm04AF03PIL4YwBhJ2RvGfyRuF2XJ93fCogxaDhHQDYppMm23ijcLtlk+0AE7FvEp4ZABX0IdFx267eetvbivu1Cvgm08cE551T0I2ljx9HEPMnQu3x9ecSw/H9n+XjHxDymJvdcMuFAAAAAElFTkSuQmCC",
    },
}

function Art.Decode(text)
    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local lookup, out, bits, count = {}, {}, 0, 0
    for index = 1, 64 do lookup[string.byte(alphabet, index)] = index - 1 end
    for index = 1, #text do
        local value = lookup[string.byte(text, index)]
        if value then
            bits = bits * 64 + value
            count += 6
            if count >= 8 then
                count -= 8
                table.insert(out, string.char(bits // 2 ^ count))
                bits %= 2 ^ count
            end
        end
    end
    return table.concat(out)
end

do
    local loader, save = getcustomasset or getsynasset, writefile
    function Art.Get(name)
        if Art[name] ~= nil then return Art[name] or nil end
        Art[name] = false
        if typeof(loader) ~= "function" or typeof(isfile) ~= "function" or typeof(save) ~= "function" then return nil end
        pcall(function()
            local path = "nobulem_assets/backdrop_" .. name .. "_1.png"
            if not isfile(path) then
                if not isfolder("nobulem_assets") then makefolder("nobulem_assets") end
                save(path, Art.Decode(Art.Data[name]))
            end
            local id = loader(path)
            Art[name] = type(id) == "string" and id ~= "" and id or false
        end)
        return Art[name] or nil
    end
end

local writefile = not PreviewMode and writefile or nil
local delfile = not PreviewMode and delfile or nil

local function EnsureFolder()
    if not (isfolder and makefolder) then return false end
    if isfolder(config.Folder) then return true end
    return (pcall(makefolder, config.Folder))
end

local function KeyPath()
    return config.Folder .. "/" .. config.KeyFile
end

local function StatsPath()
    return config.Folder .. "/usage.json"
end

local function ReadText(path)
    if not (isfile and readfile) then return nil end
    local okExists, exists = pcall(isfile, path)
    if not okExists or not exists then return nil end
    local ok, data = pcall(readfile, path)
    if ok and type(data) == "string" then return data end
    return nil
end

local function IsSilent()
    if PreviewMode and LoaderConfig.PreviewSilent ~= nil then return LoaderConfig.PreviewSilent == true end
    if writefile or PreviewMode then return ReadText(config.Folder .. "/silent.txt") == "1" end
    return getgenv().NobulemSilentExecute == true
end

local Lang = {
    File = config.Folder .. "/language.json",
    Url = "https://raw.githubusercontent.com/Emplic/nobulem-v3/main/assets/lang/key-",
    Code = "en", Auto = true, Words = {}, Bound = {},
    List = {
        { "en", "English" }, { "es", "Español" }, { "pt-BR", "Português" }, { "fr", "Français" }, { "de", "Deutsch" }, { "it", "Italiano" },
        { "nl", "Nederlands" }, { "pl", "Polski" }, { "ru", "Русский" }, { "uk", "Українська" }, { "tr", "Türkçe" }, { "ar", "العربية" },
        { "id", "Indonesia" }, { "ms", "Melayu" }, { "vi", "Tiếng Việt" }, { "th", "ไทย" }, { "tl", "Filipino" }, { "ja", "日本語" },
        { "ko", "한국어" }, { "zh-CN", "简体中文" }, { "zh-TW", "繁體中文" }, { "hi", "हिन्दी" }, { "ro", "Română" }, { "cs", "Čeština" },
        { "hu", "Magyar" }, { "sv", "Svenska" },
    },
}

local function L(template, ...)
    return { Template = template, Args = { ... } }
end

local function Raw(value)
    return { Raw = tostring(value) }
end

function Lang.SwapCase(text, upper)
    if not string.find(text, "[\128-\255]") then return upper and string.upper(text) or string.lower(text) end
    local ok, result = pcall(function()
        local out = {}
        for _, code in utf8.codes(text) do
            if code < 128 then
                code = string.byte((upper and string.upper or string.lower)(string.char(code)))
            elseif upper then
                if code >= 0xE0 and code <= 0xFE and code ~= 0xF7 or code >= 0x430 and code <= 0x44F then code -= 32
                elseif code >= 0x450 and code <= 0x45F then code -= 80
                elseif (code >= 0x100 and code <= 0x12F or code >= 0x132 and code <= 0x137 or code >= 0x14A and code <= 0x177 or code >= 0x1EA0 and code <= 0x1EFF or code >= 0x490 and code <= 0x491) and code % 2 == 1 then code -= 1
                elseif (code >= 0x139 and code <= 0x148 or code >= 0x179 and code <= 0x17E) and code % 2 == 0 then code -= 1
                elseif code == 0x1A1 or code == 0x1B0 then code -= 1 end
            else
                if code >= 0xC0 and code <= 0xDE and code ~= 0xD7 or code >= 0x410 and code <= 0x42F then code += 32
                elseif code >= 0x400 and code <= 0x40F then code += 80
                elseif code == 0x130 then code = 105
                elseif (code >= 0x100 and code <= 0x12F or code >= 0x132 and code <= 0x137 or code >= 0x14A and code <= 0x177 or code >= 0x1EA0 and code <= 0x1EFF or code >= 0x490 and code <= 0x491) and code % 2 == 0 then code += 1
                elseif (code >= 0x139 and code <= 0x148 or code >= 0x179 and code <= 0x17E) and code % 2 == 1 then code += 1
                elseif code == 0x1A0 or code == 0x1AF then code += 1 end
            end
            table.insert(out, utf8.char(code))
        end
        return table.concat(out)
    end)
    return ok and result or text
end

function Lang.Case(text)
    return Lang.Lower and Lang.SwapCase(text, false) or text
end

function Lang.Render(value)
    if type(value) ~= "table" then return Lang.Case(tostring(value)) end
    if value.Raw then return value.Raw end
    local template = Lang.Case(Lang.Auto and Lang.Words[value.Template] or value.Template)
    return (string.gsub(template, "{(%d+)}", function(index)
        local argument = value.Args[tonumber(index) + 1]
        return argument ~= nil and Lang.Render(argument) or ""
    end))
end

function Lang.Put(instance, value, prop)
    prop = prop or "Text"
    local bound = Lang.Bound[instance]
    if not bound then
        bound = {}
        Lang.Bound[instance] = bound
        instance.Destroying:Once(function() Lang.Bound[instance] = nil end)
    end
    bound[prop] = value
    instance[prop] = Lang.Render(value)
end

function Lang.Apply()
    for instance, bound in Lang.Bound do
        for prop, value in bound do instance[prop] = Lang.Render(value) end
    end
    if Lang.Changed then Lang.Changed() end
end

function Lang.Decode(text)
    local ok, data = pcall(function() return text and HttpService:JSONDecode(text) end)
    return ok and type(data) == "table" and data or nil
end

function Lang.Known(code)
    for _, entry in Lang.List do
        if entry[1] == code then return true end
    end
    return false
end

function Lang.Detect()
    local ok, locale = pcall(function() return Service("LocalizationService").RobloxLocaleId end)
    locale = ok and string.lower(tostring(locale)) or "en"
    local prefix = string.match(locale, "^%a+") or "en"
    if prefix == "zh" then
        for _, tag in { "tw", "hant", "hk" } do
            if string.find(locale, tag, 1, true) then return "zh-TW" end
        end
        return "zh-CN"
    end
    if prefix == "pt" then return "pt-BR" end
    if prefix == "fil" then return "tl" end
    return Lang.Known(prefix) and prefix or "en"
end

function Lang.Accept(code, text)
    local data = Lang.Decode(text)
    if not data or code ~= Lang.Code then return false end
    Lang.Words = data
    Lang.Apply()
    return true
end

function Lang.Load()
    local code = Lang.Code
    Lang.Words = {}
    if code == "en" or not Lang.Auto then
        Lang.Apply()
        return
    end
    local path = config.Folder .. "/translations/key-" .. code .. ".json"
    local cached = ReadText(path)
    if not Lang.Accept(code, cached) then Lang.Apply() end
    task.spawn(function()
        local ok, body = pcall(function() return game:HttpGet(Lang.Url .. code .. ".json") end)
        if not ok or body == cached or not Lang.Accept(code, body) then return end
        if not writefile or not EnsureFolder() then return end
        pcall(function()
            if not isfolder(config.Folder .. "/translations") then makefolder(config.Folder .. "/translations") end
            writefile(path, body)
        end)
    end)
end

function Lang.Configure(code, auto)
    Lang.Code, Lang.Auto = code, auto
    if writefile and EnsureFolder() then
        pcall(function() writefile(Lang.File, HttpService:JSONEncode({ Language = code, Auto = auto })) end)
    end
    Lang.Load()
end

do
    local look = Lang.Decode(ReadText(config.Folder .. "/look.json"))
    Lang.Lower = not look or look.Casing == nil or look.Casing == "Lower Case"
    if PreviewMode and LoaderConfig.PreviewCasing then Lang.Lower = LoaderConfig.PreviewCasing == "Lower Case" end
    local saved = Lang.Decode(ReadText(Lang.File))
    Lang.Code = saved and Lang.Known(saved.Language) and saved.Language or Lang.Detect()
    Lang.Auto = not saved or saved.Auto ~= false
    if PreviewMode and LoaderConfig.PreviewLanguage then Lang.Code, Lang.Auto = LoaderConfig.PreviewLanguage, true end
    Lang.Load()
end

local function ReadKey(path)
    local data = ReadText(path)
    if not data then return nil end
    local cleaned = data:gsub("%s", "")
    return #cleaned > 0 and cleaned or nil
end

local function LegacyKeyPaths()
    local paths = {
        config.Folder .. "/key_" .. config.LuarmorScriptId .. ".txt",
        config.LegacyFile,
    }
    if listfiles and isfolder and isfolder(config.Folder) then
        local ok, files = pcall(listfiles, config.Folder)
        if ok and type(files) == "table" then
            for _, entry in files do
                if type(entry) == "string" then
                    local normalized = entry:gsub("\\", "/")
                    if normalized:match("/key_[^/]*%.txt$") then
                        table.insert(paths, normalized)
                    end
                end
            end
        end
    end
    return paths
end

local function SaveKey(key)
    if not writefile then return end
    if EnsureFolder() then
        pcall(writefile, KeyPath(), key)
    else
        pcall(writefile, config.LegacyFile, key)
    end
end

local function LoadSavedKey()
    if PreviewMode then return LoaderConfig.PreviewSavedKey end
    local key = ReadKey(KeyPath())
    if key then return key end
    for _, path in LegacyKeyPaths() do
        local legacy = ReadKey(path)
        if legacy then
            SaveKey(legacy)
            return legacy
        end
    end
    return nil
end

local function ForgetSavedKey()
    if not (isfile and delfile) then return end
    for _, path in { KeyPath(), table.unpack(LegacyKeyPaths()) } do
        if isfile(path) then pcall(delfile, path) end
    end
end

local Stats = { checkpoints = 0, lastKey = 0, keyId = "", keyFirstSeen = 0 }

do
    local raw = ReadText(StatsPath())
    local ok, decoded = pcall(function() return raw and HttpService:JSONDecode(raw) end)
    if ok and type(decoded) == "table" then
        Stats.checkpoints = tonumber(decoded.checkpoints) or 0
        Stats.lastKey = tonumber(decoded.lastKey) or 0
        Stats.keyId = tostring(decoded.keyId or "")
        Stats.keyFirstSeen = tonumber(decoded.keyFirstSeen) or 0
        Stats.lifetimeKey = type(decoded.lifetimeKey) == "string" and decoded.lifetimeKey or nil
    end
end

if PreviewMode and type(LoaderConfig.PreviewStats) == "table" then
    for name, value in LoaderConfig.PreviewStats do Stats[name] = value end
end

local function SaveStats()
    if not writefile or not EnsureFolder() then return end
    local ok, encoded = pcall(HttpService.JSONEncode, HttpService, Stats)
    if ok then pcall(writefile, StatsPath(), encoded) end
end

local function HashKey(key)
    local total = 7
    for i = 1, #key do
        total = (total * 31 + key:byte(i)) % 2147483647
    end
    return tostring(total) .. "-" .. tostring(#key)
end

local function NoteKeyInUse(key)
    local id = HashKey(key)
    if Stats.keyId == id then return false end
    Stats.keyId = id
    Stats.keyFirstSeen = os.time()
    SaveStats()
    return true
end

local function CountCheckpoint()
    Stats.checkpoints += 1
    Stats.lastKey = os.time()
    SaveStats()
end

local function KeyTier(key, result)
    if result.neverExpires then
        if (result.executions or 0) > 0 or Stats.lifetimeKey == HashKey(key) then return "lifetime" end
        return "paid"
    end
    if result.expiresAt and result.expiresAt - os.time() > config.LifetimeThreshold then return "paid" end
    return "free"
end

local function UsageLine()
    local count = Stats.checkpoints
    if count < 2 then return nil end
    return L("You've unlocked {0} free keys here, about {1} minutes of links.", count, count * config.MinutesPerCheckpoint)
end

local function FormatDuration(seconds)
    seconds = math.max(0, math.floor(seconds))
    local days = seconds // 86400
    local hours = (seconds % 86400) // 3600
    local minutes = (seconds % 3600) // 60
    if days > 0 then return ("%dd %dh"):format(days, hours) end
    if hours > 0 then return ("%dh %dm"):format(hours, minutes) end
    return ("%dm"):format(math.max(1, minutes))
end

local function MonthsToMatch()
    local lifetime = tonumber((config.LifetimePrice:gsub("[^%d%.]", "")))
    local monthly = tonumber((config.MonthlyPrice:gsub("[^%d%.]", "")))
    if not lifetime or not monthly or monthly <= 0 then return nil end
    return math.round(lifetime / monthly)
end

local function IsValidKeyFormat(key)
    return type(key) == "string" and #key == 32 and key:match("^%a+$") ~= nil
end

local function ExtractKey(text)
    text = tostring(text or "")
    for run in text:gmatch("%a+") do
        if #run == 32 then return run end
    end
    return (text:gsub("%s", ""))
end

local function SetKeyGlobals(key)
    _G.ScriptKey = key
    _G.script_key = key
    local env = getgenv()
    env.ScriptKey = key
    env.script_key = key
    env.Key = key
end

local function ClearKeyGlobals()
    SetKeyGlobals(nil)
end

local KeyMessages = {
    KEY_EXPIRED = { L("Your key ran out. Grab a new one above, or stop renewing with Lifetime."), "dead" },
    KEY_BANNED = { L("This key has been banned."), "dead" },
    KEY_HWID_LOCKED = { L("HWID doesn't match this key. Reset your HWID in the get-script channel on the Discord."), "rejected" },
    KEY_INCORRECT = { L("Key not found - make sure you copied all of it."), "rejected" },
    KEY_INVALID = { L("Key not found - make sure you copied all of it."), "rejected" },
    SCRIPT_ID_INCORRECT = { L("{0} is not set up on Luarmor yet.", GameName), "error" },
    SCRIPT_ID_INVALID = { L("{0} is not set up on Luarmor yet.", GameName), "error" },
}

local CachedSdk = nil
local function GetSdk()
    if CachedSdk then return CachedSdk end
    local source = game:HttpGet(config.LuarmorSdkUrl)
    local chunk, compileErr = loadstring(source)
    if not chunk then error("SDK compile: " .. tostring(compileErr), 0) end
    local sdk = chunk()
    if type(sdk) ~= "table" or type(sdk.check_key) ~= "function" then
        error("SDK returned an invalid value", 0)
    end
    sdk.script_id = config.LuarmorScriptId
    CachedSdk = sdk
    return sdk
end

local function CheckOnce(key)
    if PreviewMode then
        task.wait(0.9)
        if key == string.rep("A", 32) then
            local preview = { ok = true, sdk = { load_script = function() end } }
            for name, value in LoaderConfig.PreviewResult or { expiresAt = os.time() + 11 * 3600 + 42 * 60 } do preview[name] = value end
            return preview
        end
        local code = LoaderConfig.PreviewCode or "KEY_INCORRECT"
        return { ok = false, kind = KeyMessages[code][2], message = KeyMessages[code][1], code = code }
    end

    local sdkOk, sdk = pcall(GetSdk)
    if not sdkOk then
        return { ok = false, kind = "transient", message = L("Couldn't reach Luarmor. Check your connection and try again.") }
    end
    local checkOk, result = pcall(sdk.check_key, key)
    if not checkOk or type(result) ~= "table" or result.code == nil then
        return { ok = false, kind = "transient", message = L("Luarmor didn't answer properly. Try again in a moment.") }
    end

    local code = tostring(result.code)
    if code == "KEY_VALID" then
        local data = type(result.data) == "table" and result.data or {}
        local expiresAt = tonumber(data.auth_expire)
        if expiresAt and expiresAt > 1e11 then expiresAt //= 1000 end
        local neverExpires = expiresAt ~= nil and expiresAt <= 0
        if neverExpires then expiresAt = nil end
        local executions = tonumber(data.total_executions) or 0
        return { ok = true, sdk = sdk, expiresAt = expiresAt, neverExpires = neverExpires, executions = executions }
    end
    if code == "INVALID_EXECUTOR" then
        return { ok = true, sdk = sdk, unverified = true }
    end

    local known = KeyMessages[code]
    if known then
        return { ok = false, kind = known[2], message = known[1], code = code }
    end
    return {
        ok = false, kind = "transient", code = code,
        message = L("Luarmor couldn't verify right now ({0}).", tostring(result.message or code)),
    }
end

local function CheckKey(key)
    local result
    for attempt = 1, 3 do
        result = CheckOnce(key)
        if result.ok or result.kind ~= "transient" then break end
        if attempt < 3 then task.wait(1.25 * attempt) end
    end
    return result
end

local function GetExecutorName()
    if PreviewMode and type(LoaderConfig.PreviewExecutor) == "string" then return LoaderConfig.PreviewExecutor end
    local ok, name, version = pcall(function()
        if not identifyexecutor then return "Unknown" end
        local n, v = identifyexecutor()
        if type(n) == "table" then return n[1], n[2] end
        return n, v
    end)
    if not ok or not name then return "Unknown" end
    return tostring(name), version and tostring(version) or nil
end

local UnsupportedName = (function()
    local name = GetExecutorName()
    local lower = name:lower()
    for _, bad in config.UnsupportedExecutors do
        if lower:find(bad, 1, true) then return name end
    end
    return nil
end)()

local UnsupportedMalware = (function()
    if not UnsupportedName then return false end
    local lower = UnsupportedName:lower()
    for _, bad in config.MalwareExecutors do
        if lower:find(bad, 1, true) then return true end
    end
    return false
end)()

local function GetDeviceType()
    if IsMobile then return "Mobile" end
    if UserInputService.GamepadEnabled and not UserInputService.KeyboardEnabled then return "Console" end
    return "PC"
end

local function GetHWID()
    local ok, id = pcall(function()
        return game:GetService("RbxAnalyticsService"):GetClientId()
    end)
    return ok and id and tostring(id) or tostring(LocalPlayer.UserId)
end

local GuiService = Service("GuiService")

local RGB = Color3.fromRGB
local Offset = UDim2.fromOffset
local Dim2 = UDim2.new
local floor, round = math.floor, math.round
local FULL = 99
local FONT_FAMILY = "rbxasset://fonts/families/BuilderSans.json"
local FONT_BOOST = 1

local Theme = {
    Background = RGB(23, 23, 23),
    Tab = RGB(20, 20, 20),
    Outline = RGB(46, 46, 46),
    Inline = RGB(28, 28, 28),
    Text = RGB(240, 240, 240),
    InactiveText = RGB(150, 150, 150),
    Accent = RGB(247, 145, 209),
    Element = RGB(37, 37, 37),
    Gradient = RGB(255, 255, 255),
    HoveredElement = RGB(50, 50, 50),
    Success = RGB(112, 205, 132),
    Error = RGB(255, 92, 92),
    Warning = RGB(245, 184, 76),
}

local M = {
    Pad = 10, Gap = 6, SectionGap = 10,
    Radius = 4, CardRadius = 5, PillRadius = 5, FloatRadius = 6, WindowRadius = 8,
    TopBarH = 44, Row = 16, HeaderH = 30, InputH = 26, ButtonH = 28,
}

local COLUMN_W = IsPhone and 232 or 276
local WINDOW_W, WINDOW_H = COLUMN_W * 2 + M.Pad * 3, 400

local Fast = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local Smooth = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local Soft = TweenInfo.new(0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function Tween(instance, info, props)
    local tween = TweenService:Create(instance, info, props)
    tween:Play()
    return tween
end

local function FontOf(weight)
    return Font.new(FONT_FAMILY, weight or Enum.FontWeight.SemiBold, Enum.FontStyle.Normal)
end

local function Hex(color)
    return "#" .. color:ToHex()
end

local TextClasses = { TextLabel = true, TextButton = true, TextBox = true }

local function New(className, props, parent)
    local instance = Instance.new(className)
    if instance:IsA("GuiObject") then
        instance.BorderSizePixel = 0
        instance.BackgroundTransparency = 1
    end
    if className == "TextButton" then
        instance.AutoButtonColor = false
        instance.Text = ""
    end
    if TextClasses[className] then
        instance.FontFace = FontOf()
        instance.TextSize = 13
        instance.TextColor3 = Theme.Text
        instance.TextXAlignment = Enum.TextXAlignment.Left
        instance.TextYAlignment = Enum.TextYAlignment.Top
    end
    local radius, border
    for key, value in props or {} do
        if key == "Bg" then
            instance.BackgroundColor3 = Theme[value]
            if props.BackgroundTransparency == nil then instance.BackgroundTransparency = 0 end
        elseif key == "Fg" then
            instance.TextColor3 = Theme[value]
        elseif key == "Radius" then
            radius = value
        elseif key == "Border" then
            border = value
        elseif key == "Weight" then
            instance.FontFace = FontOf(value)
        elseif (key == "Text" or key == "PlaceholderText") and type(value) == "table" then
            Lang.Put(instance, value, key)
        elseif key == "Text" and className == "TextLabel" then
            instance.Text = Lang.Case(value)
        else
            instance[key] = value
        end
    end
    if TextClasses[className] then instance.TextSize += FONT_BOOST end
    if radius then
        local corner = Instance.new("UICorner")
        corner.CornerRadius = radius >= FULL and UDim.new(0.5, 0) or UDim.new(0, radius)
        corner.Parent = instance
    end
    if border then
        local stroke = Instance.new("UIStroke")
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        stroke.Thickness = 1
        stroke.Color = typeof(border) == "Color3" and border or Theme[border]
        stroke.Parent = instance
    end
    if parent then instance.Parent = parent end
    return instance
end

local function CapOffset(rowH, size)
    local capHeight = round(size * 0.7)
    return math.ceil((rowH - capHeight) / 2 - round(size * 0.16))
end

local function Text(parent, o)
    local size, rowH, x = o.TextSize or 12, o.RowH or M.Row, o.X or 0
    return New("TextLabel", {
        Fg = o.Fg or "Text",
        Text = o.Text or "",
        TextSize = size,
        Weight = o.Weight,
        TextTruncate = o.Truncate,
        RichText = o.Rich or false,
        TextXAlignment = o.Align or Enum.TextXAlignment.Left,
        ZIndex = o.ZIndex or 1,
        Position = Offset(x, (o.Y or 0) + CapOffset(rowH, size)),
        Size = o.W and Offset(o.W, rowH) or Dim2(1, -x - (o.Right or 0), 0, rowH),
    }, parent)
end

local function Gradient(instance)
    local gradient = Instance.new("UIGradient")
    gradient.Rotation = 90
    gradient.Color = ColorSequence.new(Color3.new(1, 1, 1), Theme.Gradient)
    gradient.Parent = instance
    return gradient
end

local ShadowsAvailable = not IsPhone and pcall(function() Instance.new("UIShadow"):Destroy() end)

local function AddGlow(instance)
    if not ShadowsAvailable then return end
    pcall(function()
        for _, style in { { 34, 4, 0.38 }, { 12, 0, 0.5 } } do
            local shadow = Instance.new("UIShadow")
            shadow.BlurRadius = UDim.new(0, style[1])
            shadow.Spread = Offset(style[2], style[2])
            shadow.Transparency = style[3]
            shadow.Color = Theme.Accent
            shadow.Parent = instance
        end
    end)
end

local Icons = {
    cube = {
        { "f", 4, 1.1, 8, 13.8, 0, 0 }, { "f", 4, 1.1, 8, 13.8, 0, 60 }, { "f", 4, 1.1, 8, 13.8, 0, 120 },
        { "h", 7.5, 8, 1, 6.6, 0, 0 }, { "h", 4.6, 2.6, 1, 6.8, 0, 120 }, { "h", 10.4, 2.6, 1, 6.8, 0, 60 },
    },
    key = {
        { "f", 1, 8.5, 7, 7, FULL }, { "f", 6.2, 5, 9, 2.2, 0.6, -45 }, { "f", 11.2, 4.6, 3.4, 2, 0.4, 45 },
        { "h", 3.1, 10.6, 2.8, 2.8, FULL },
    },
    user = { { "f", 5, 1, 6, 6, FULL }, { "f", 2.5, 8.5, 11, 6.5, 3 } },
    check = { { "f", 2, 8.4, 6.2, 2, FULL, 45 }, { "f", 5.2, 6.8, 10, 2, FULL, -45 } },
    cross = { { "f", 1.5, 7, 13, 2, FULL, 45 }, { "f", 1.5, 7, 13, 2, FULL, -45 } },
    alert = { { "f", 1, 1, 14, 14, FULL }, { "h", 7, 3.6, 2, 6, FULL }, { "h", 7, 10.8, 2, 2, FULL } },
    info = { { "f", 1, 1, 14, 14, FULL }, { "h", 7, 6.6, 2, 6, FULL }, { "h", 7, 3.4, 2, 2, FULL } },
    gem = { { "f", 3.2, 3.2, 9.6, 9.6, 1.5, 45 }, { "h", 5.6, 5.6, 4.8, 4.8, 0.8, 45 } },
    file = {
        { "f", 3, 1, 10, 14, 1.5 }, { "h", 10.6, -0.8, 4.2, 4.2, 0, 45 }, { "h", 5.5, 7.5, 5, 1.1, 0 },
        { "h", 5.5, 10.3, 5, 1.1, 0 },
    },
    globe = {
        { "f", 1, 1, 14, 14, FULL }, { "h", 3, 3.2, 4.4, 3, FULL, -20 }, { "h", 8.2, 8, 4.6, 3.8, FULL, 20 },
        { "h", 9.8, 2.8, 2.6, 2, FULL }, { "h", 3.4, 9.6, 2.6, 2.6, FULL },
    },
    gear = {
        { "f", 6.5, 0.8, 3, 14.4, 0.6, 0 }, { "f", 6.5, 0.8, 3, 14.4, 0.6, 45 }, { "f", 6.5, 0.8, 3, 14.4, 0.6, 90 },
        { "f", 6.5, 0.8, 3, 14.4, 0.6, 135 }, { "f", 2.6, 2.6, 10.8, 10.8, FULL }, { "h", 5.6, 5.6, 4.8, 4.8, FULL },
    },
}

local LucideLib
do
    local env = getgenv and getgenv() or _G
    if type(env.NobulemLucide) == "table" then
        LucideLib = env.NobulemLucide
    elseif not IsPhone then
        local ok, lib = pcall(function()
            return loadstring(game:HttpGet("https://raw.githubusercontent.com/notpoiu/lucide-roblox-direct/refs/heads/main/source.lua"))()
        end)
        if ok and type(lib) == "table" and type(lib.GetAsset) == "function" then
            LucideLib = lib
            env.NobulemLucide = lib
        end
    end
end

local LucideNames = {
    key = "key",
    check = "circle-check",
    cross = "x",
    alert = "triangle-alert",
    info = "info",
    gem = "gem",
    globe = "globe",
    user = "user",
    file = "file-text",
    gear = "settings",
    cube = "box",
    tick = "check",
}

Icons.tick = Icons.check

local function LucideData(name)
    if not LucideLib then return nil end
    local ok, data = pcall(LucideLib.GetAsset, LucideNames[name] or name)
    if ok and type(data) == "table" and data.Url then return data end
    return nil
end

local function MakeIcon(parent, name, size, color, hole, props)
    props = props or {}
    local root = New("Frame", {
        Name = "Icon",
        Size = Offset(size, size),
        Position = props.Position or Offset(0, 0),
        AnchorPoint = props.AnchorPoint or Vector2.zero,
        ZIndex = props.ZIndex or 1,
    }, parent)
    local sprite = LucideData(name)
    if sprite then
        local image = New("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            Image = sprite.Url,
            ImageRectOffset = sprite.ImageRectOffset,
            ImageRectSize = sprite.ImageRectSize,
            ImageColor3 = color,
            ZIndex = props.ZIndex or 1,
        }, root)
        local lucideIcon = { Root = root }
        function lucideIcon.Set(newColor, _, instant)
            if instant then image.ImageColor3 = newColor else Tween(image, Fast, { ImageColor3 = newColor }) end
        end
        return lucideIcon
    end
    local fills, holes = {}, {}
    local scale = size / 16
    for _, part in Icons[name] or Icons.cube do
        local kind, x, y, w, h, radius, rotation = table.unpack(part, 1, 7)
        local frame = New("Frame", {
            Position = UDim2.fromScale(x / 16, y / 16),
            Size = UDim2.fromScale(w / 16, h / 16),
            Rotation = rotation or 0,
            BackgroundTransparency = 0,
            BackgroundColor3 = kind == "h" and hole or color,
            ZIndex = props.ZIndex or 1,
            Radius = radius and radius > 0 and (radius >= FULL and FULL or math.max(1, round(radius * scale))) or nil,
        }, root)
        table.insert(kind == "h" and holes or fills, frame)
    end
    local icon = { Root = root }
    function icon.Set(newColor, newHole, instant)
        for _, frame in fills do
            if instant then frame.BackgroundColor3 = newColor else Tween(frame, Fast, { BackgroundColor3 = newColor }) end
        end
        if newHole then
            for _, frame in holes do
                if instant then frame.BackgroundColor3 = newHole else Tween(frame, Fast, { BackgroundColor3 = newHole }) end
            end
        end
    end
    return icon
end

local function CaptureFade(root)
    local entries = {}
    local function add(instance, prop)
        local base = instance[prop]
        if base < 1 then table.insert(entries, { instance, prop, base }) end
    end
    local function visit(instance)
        if instance:IsA("GuiObject") then
            if instance ~= root and (not instance.Visible or instance:GetAttribute("NoFade")) then return end
            add(instance, "BackgroundTransparency")
            if TextClasses[instance.ClassName] then add(instance, "TextTransparency") end
            if instance:IsA("ImageLabel") then add(instance, "ImageTransparency") end
        elseif instance:IsA("UIStroke") or instance.ClassName == "UIShadow" then
            add(instance, "Transparency")
        end
        for _, child in instance:GetChildren() do visit(child) end
    end
    visit(root)
    return entries
end

local function Fade(root, show, info, done)
    if IsPhone then
        root.Visible = show
        if done then task.defer(done) end
        return
    end
    local entries = CaptureFade(root)
    local driver = Instance.new("NumberValue")
    local function apply(alpha)
        for _, entry in entries do
            entry[1][entry[2]] = 1 - (1 - entry[3]) * alpha
        end
    end
    driver.Value = show and 0 or 1
    apply(driver.Value)
    if show then root.Visible = true end
    driver.Changed:Connect(apply)
    local tween = TweenService:Create(driver, info, { Value = show and 1 or 0 })
    tween.Completed:Connect(function()
        if not show then root.Visible = false end
        apply(1)
        driver:Destroy()
        if done then done() end
    end)
    tween:Play()
end

local function ParentGui(gui)
    local placed = pcall(function()
        pcall(protectgui, gui)
        gui.Parent = gethui()
    end)
    if not (placed and gui.Parent) then
        placed = pcall(function() gui.Parent = CoreGui end)
    end
    if not (placed and gui.Parent) then
        gui.Parent = LocalPlayer:WaitForChild("PlayerGui", math.huge)
    end
end

do
    local cleanup = getgenv().NobulemKeySystemCleanup
    getgenv().NobulemKeySystemCleanup = nil
    if type(cleanup) == "function" then pcall(cleanup) end
end

for _, name in { "NobulemKeySystem", "NobulemKeyNotifications", "NobulemLoaderStatus", "ObsidianKeySystem", "ObsidianKeyNotification" } do
    local hiddenOk, hidden = pcall(gethui)
    for _, parent in { CoreGui, hiddenOk and hidden or nil } do
        pcall(function()
            local existing = parent:FindFirstChild(name)
            if existing then existing:Destroy() end
        end)
    end
end

local NotifyGui, NotifyArea = nil, nil
local NotifyStack = {}
local NotifyMaxW = 560
local NotifyColors = { success = Theme.Success, error = Theme.Error, info = RGB(113, 159, 226), warning = Theme.Warning }
local NotifyIcons = { success = "check", error = "alert", info = "info", warning = "alert" }

local function EnsureNotifyGui()
    if NotifyGui and NotifyGui.Parent then return end
    NotifyGui = New("ScreenGui", {
        Name = "NobulemKeyNotifications",
        DisplayOrder = 1000,
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    ParentGui(NotifyGui)
    local screenWidth = NotifyGui.AbsoluteSize.X
    if screenWidth <= 0 then
        local camera = workspace.CurrentCamera
        screenWidth = camera and camera.ViewportSize.X or 0
    end
    if screenWidth > 0 then NotifyMaxW = math.clamp(floor(screenWidth) - 70, 160, 560) end
    NotifyArea = New("Frame", { Name = "Notifications", Position = Offset(16, 16), Size = Offset(NotifyMaxW + 40, 600), ZIndex = 50 }, NotifyGui)
end

local function Restack()
    local y = 0
    for index = #NotifyStack, 1, -1 do
        local item = NotifyStack[index]
        if not item.Placed then
            item.Placed = true
            item.Frame.Position = Offset(-36, y)
        end
        Tween(item.Frame, Smooth, { Position = Offset(0, y) })
        y += item.Height + 8
    end
end

local function PushNotification(text, kind, duration)
    EnsureNotifyGui()
    local frame = New("Frame", {
        Bg = "Background",
        Size = Offset(60, 28),
        Radius = M.FloatRadius,
        Border = "Outline",
        Visible = false,
        ZIndex = 50,
    }, NotifyArea)
    MakeIcon(frame, NotifyIcons[kind] or "check", 14, NotifyColors[kind] or Theme.Success, Theme.Background, { Position = Offset(8, 7), ZIndex = 50 })
    local label = Text(frame, { Text = text, TextSize = 12, X = 28, RowH = 28, W = NotifyMaxW, ZIndex = 50 })
    label.TextWrapped = true
    label.TextYAlignment = Enum.TextYAlignment.Top
    label.Size = Offset(NotifyMaxW, 2000)

    local entry = { Frame = frame, Height = 28 }
    local function fit()
        local lines = math.max(math.ceil(label.TextBounds.Y), 14)
        local height = math.max(28, lines + 14)
        entry.Height = height
        frame.Size = Offset(math.min(math.ceil(label.TextBounds.X), NotifyMaxW) + 38, height)
        label.Position = Offset(28, math.floor((height - lines) / 2))
        if table.find(NotifyStack, entry) then Restack() end
    end
    label:GetPropertyChangedSignal("TextBounds"):Connect(fit)
    fit()

    table.insert(NotifyStack, 1, entry)
    function entry.Dismiss()
        if entry.Gone then return end
        entry.Gone = true
        local index = table.find(NotifyStack, entry)
        if index then table.remove(NotifyStack, index) end
        Tween(frame, Smooth, { Position = Offset(-36, frame.Position.Y.Offset) })
        Fade(frame, false, Fast, function()
            frame:Destroy()
            if #NotifyStack == 0 then
                task.delay(0.5, function()
                    if #NotifyStack == 0 and NotifyGui then
                        NotifyGui:Destroy()
                        NotifyGui, NotifyArea = nil, nil
                    end
                end)
            end
        end)
        Restack()
    end
    Restack()
    Fade(frame, true, Smooth)
    if #NotifyStack > 6 then NotifyStack[#NotifyStack].Dismiss() end
    task.delay(duration or 4, entry.Dismiss)
    return entry
end

local function Notify(text, kind, duration)
    pcall(PushNotification, text, kind or "info", duration)
end

if InvalidScriptId then
    Notify(L("{0} isn't set up on Luarmor yet, so no key can work here.", GameName), "error", 10)
    return
end

local function CopyText(value, message)
    if setclipboard and pcall(setclipboard, value) then
        Notify(message, "success", 4)
        return true
    end
    Notify(L("Your executor can't copy. Here it is: {0}", Raw(value)), "info", 12)
    return false
end

local function CopyCheckout()
    local message = L("Checkout link copied. Paste it in your browser.")
    return CopyText(config.BuyUrl, Sale and L("{0} {1}", message, Raw(Sale.Code .. " = " .. Sale.Label)) or message)
end

local function CopyRobux()
    return CopyText(config.DiscordInvite, L("Discord invite copied. Open a ticket to pay {0} Robux.", config.LifetimeRobux))
end

local Gui = nil

local function EnsureGui()
    if Gui and Gui.Parent then return Gui end
    Gui = New("ScreenGui", {
        Name = "NobulemKeySystem",
        DisplayOrder = 999,
        IgnoreGuiInset = true,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    ParentGui(Gui)
    return Gui
end

local function DestroyGui()
    if Gui then pcall(Gui.Destroy, Gui) end
    Gui = nil
end

local function IsClick(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function MousePos()
    local location = UserInputService:GetMouseLocation()
    if Gui then return location + Gui.AbsolutePosition end
    return location
end

local function Inside(frame, point)
    local position, size = frame.AbsolutePosition, frame.AbsoluteSize
    return point.X >= position.X and point.X <= position.X + size.X and point.Y >= position.Y and point.Y <= position.Y + size.Y
end

local function IsShown(instance)
    local node = instance
    while node and node:IsA("GuiObject") do
        if not node.Visible then return false end
        node = node.Parent
    end
    return true
end

local Controls = {}

local function RegisterControl(instance)
    Controls[instance] = true
    instance.Destroying:Once(function() Controls[instance] = nil end)
end

local function OverControl(point)
    for control in Controls do
        if control.Parent and IsShown(control) and Inside(control, point) then return true end
    end
    return false
end

local function Button(parent, opts)
    local primary, solid = opts.Primary == true, opts.Solid == true
    local button = New("TextButton", {
        Bg = solid and "Accent" or "Element",
        Size = opts.Size or Dim2(1, 0, 0, M.ButtonH),
        LayoutOrder = opts.Order or 0,
        Radius = M.Radius,
        Border = (primary or solid) and "Accent" or "Outline",
    }, parent)
    if not solid then Gradient(button) end
    local stroke = button:FindFirstChildOfClass("UIStroke")
    RegisterControl(button)
    local label = New("TextLabel", {
        TextColor3 = solid and Theme.Background or (primary and Theme.Accent or Theme.Text),
        Text = opts.Text or "",
        TextSize = 13,
        Weight = solid and Enum.FontWeight.Bold or nil,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Position = Offset(6, CapOffset(M.ButtonH - 2, 13)),
        Size = Dim2(1, -12, 0, M.ButtonH - 2),
    }, button)

    local enabled, hovered, pressed = true, false, false
    local function Paint()
        local color = solid and Theme.Accent or Theme.Element
        if enabled and pressed then
            color = solid and Theme.Accent:Lerp(Color3.new(0, 0, 0), 0.18) or Theme.Inline
        elseif enabled and hovered then
            color = solid and Theme.Accent:Lerp(Color3.new(1, 1, 1), 0.14) or Theme.HoveredElement
        end
        Tween(button, Fast, { BackgroundColor3 = color })
        Tween(label, Fast, { TextTransparency = enabled and 0 or 0.5 })
    end
    button.MouseEnter:Connect(function() hovered = true; Paint() end)
    button.MouseLeave:Connect(function() hovered, pressed = false, false; Paint() end)
    button.MouseButton1Down:Connect(function() pressed = true; Paint() end)
    button.MouseButton1Up:Connect(function() pressed = false; Paint() end)

    local controller = { Instance = button, Label = label }
    function controller.SetText(text) Lang.Put(label, text) end
    function controller.SetPrimary(state)
        if primary == state then return end
        primary = state
        Tween(stroke, Fast, { Color = state and Theme.Accent or Theme.Outline })
        Tween(label, Fast, { TextColor3 = state and Theme.Accent or Theme.Text })
    end
    function controller.SetEnabled(state)
        enabled = state
        Paint()
    end
    function controller.OnClick(callback)
        button.Activated:Connect(function()
            if enabled then callback() end
        end)
    end
    if opts.Callback then controller.OnClick(opts.Callback) end
    return controller
end

local function ButtonRow(parent, order)
    local row = New("Frame", {
        Size = Dim2(1, 0, 0, M.ButtonH),
        LayoutOrder = order,
    }, parent)
    local layout = New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalFlex = Enum.UIFlexAlignment.Fill,
        Padding = UDim.new(0, M.Gap),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, row)
    return row, layout
end

local function Row(parent, order, height)
    local row, layout = ButtonRow(parent, order)
    layout:Destroy()
    row.Size = Dim2(1, 0, 0, height or M.Row)
    return row
end

local function Paragraph(parent, order, text, color)
    return New("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = Dim2(1, 0, 0, 0),
        LayoutOrder = order,
        Text = text,
        TextSize = 12,
        TextColor3 = color or Theme.InactiveText,
        TextWrapped = true,
        RichText = true,
        LineHeight = 1.1,
    }, parent)
end

local function MakeColumn(page, index)
    local column = New("Frame", {
        Position = Offset(M.Pad + (index - 1) * (COLUMN_W + M.Pad), 0),
        Size = Dim2(0, COLUMN_W, 1, 0),
    }, page)
    New("UIListLayout", { Padding = UDim.new(0, M.SectionGap), SortOrder = Enum.SortOrder.LayoutOrder }, column)
    return column
end

local SectionCount = 0

local function Section(column, name, icon, tint)
    SectionCount += 1
    local root = New("Frame", {
        Bg = "Inline",
        BackgroundTransparency = IsPhone and 0 or 0.18,
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = Dim2(1, 0, 0, 0),
        LayoutOrder = SectionCount,
        Radius = M.CardRadius,
        Border = tint and Theme.Outline:Lerp(tint, 0.6) or "Outline",
    }, column)
    local header = New("Frame", { Size = Dim2(1, 0, 0, M.HeaderH) }, root)
    MakeIcon(header, icon, 14, tint or Theme.InactiveText, Theme.Inline, { Position = Offset(M.Pad, 8) })
    local nameLabel = Text(header, { Text = name, TextSize = 13, Weight = Enum.FontWeight.Bold, X = M.Pad + 22, RowH = M.HeaderH, Right = 60, Truncate = Enum.TextTruncate.AtEnd })
    if tint then nameLabel.TextColor3 = tint end
    local aside = Text(header, { Text = "", Fg = "InactiveText", TextSize = 11, RowH = M.HeaderH, Right = M.Pad, Align = Enum.TextXAlignment.Right })
    New("Frame", { Bg = "Outline", Position = Offset(0, M.HeaderH), Size = Dim2(1, 0, 0, 1) }, root)
    local card = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        Position = Offset(0, M.HeaderH + 1),
        Size = Dim2(1, 0, 0, 0),
    }, root)
    New("UIPadding", {
        PaddingTop = UDim.new(0, 9),
        PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, M.Pad),
        PaddingRight = UDim.new(0, M.Pad),
    }, card)
    New("UIListLayout", { Padding = UDim.new(0, M.Gap), SortOrder = Enum.SortOrder.LayoutOrder }, card)
    local section = { Root = root, Card = card, Aside = aside, Count = 0 }
    function section.Order()
        section.Count += 1
        return section.Count
    end
    return section
end

local function InfoRow(section, name, value)
    local row = Row(section.Card, section.Order())
    Text(row, { Text = name, Fg = "Text", Right = 90, Truncate = Enum.TextTruncate.AtEnd })
    return Text(row, { Text = value, Fg = "InactiveText", TextSize = 12, X = 70, Align = Enum.TextXAlignment.Right, Truncate = Enum.TextTruncate.AtEnd })
end

local function CheckRow(section, text)
    local row = Row(section.Card, section.Order())
    MakeIcon(row, "tick", 12, Theme.Accent, Theme.Inline, { Position = Offset(0, 2) })
    Text(row, { Text = text, X = 20, TextSize = 12, Truncate = Enum.TextTruncate.AtEnd })
end

local Window = nil
local State = { busy = false, accepted = false }

local OpenWindow

local function PublishKeyInfo(key, result)
    local env = getgenv()
    local info = { Lifetime = false, ExpiresAt = type(result) == "table" and result.expiresAt or nil }
    env.NobulemKeyInfo = info
    if info.ExpiresAt or type(result) ~= "table" or not result.neverExpires or PreviewMode then return info end
    local id = HashKey(key)
    if (result.executions or 0) > 0 or Stats.lifetimeKey == id then
        info.Lifetime = true
        return info
    end
    task.spawn(function()
        local waited = 0
        while not info.Started and waited < 30 do
            waited += task.wait(0.25)
        end
        for attempt = 1, 6 do
            task.wait(attempt == 1 and 0.5 or 3)
            if env.NobulemKeyInfo ~= info then return end
            local again = CheckOnce(key)
            if env.NobulemKeyInfo ~= info then return end
            if again.ok and again.expiresAt then
                info.ExpiresAt = again.expiresAt
                return
            end
            if again.ok and again.neverExpires then
                info.Lifetime = true
                Stats.lifetimeKey = id
                SaveStats()
                return
            end
        end
    end)
    return info
end

local function StartScript(key, sdk, result)
    SetKeyGlobals(key)
    local keyInfo = PublishKeyInfo(key, result)
    local function Run()
        DestroyGui()
        getgenv().NobulemKeySystemClosed = true
        task.wait()
        sdk.script_id = config.LuarmorScriptId
        local ok, err
        for attempt = 1, 4 do
            ok, err = pcall(sdk.load_script)
            if ok or getgenv().NobulemKeySystemClosed ~= true then break end
            if attempt < 4 then task.wait(attempt * 2) end
        end
        keyInfo.Started = true
        if not ok then
            ClearKeyGlobals()
            getgenv().NobulemKeyInfo = nil
            State.accepted = false
            OpenWindow({ Prefill = key, Status = { "error", L("The script failed to start ({0}). Press Unlock to try again.", Raw(err)) } })
        end
    end
    if Window then
        Window.Close(Run)
    else
        Run()
    end
end

function OpenWindow(opts)
    opts = opts or {}
    if Window then Window.Destroy() end
    EnsureGui()
    getgenv().NobulemKeySystemClosed = false
    State.busy = false

    local connections = {}
    local function Track(connection)
        table.insert(connections, connection)
        return connection
    end

    local holder = New("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = Offset(WINDOW_W, WINDOW_H),
        ZIndex = 10,
        Visible = false,
    }, Gui)
    local scale = New("UIScale", { Scale = 0.97 })
    local root = New("Frame", {
        Bg = "Background",
        Active = true,
        Size = Dim2(1, 0, 1, 0),
        Radius = M.WindowRadius,
        Border = "Outline",
    }, holder)
    AddGlow(root)
    do
        local glow = Art.Get("glow")
        if glow then
            New("ImageLabel", { Name = "CornerGlow", Image = glow, Size = Offset(330, 230), Radius = M.WindowRadius, ImageColor3 = Theme.Accent, ImageTransparency = 0.52, ZIndex = 0 }, root)
        end
    end

    local fit, moved, opening, closing = 1, false, true, false
    local Relayout
    local liftedFrom, typing = nil, false
    local function Fit()
        if typing then return end
        local size = Gui and Gui.AbsoluteSize
        if not size or size.X <= 0 then return end
        local inset = GuiService:GetGuiInset().Y
        fit = math.clamp(math.min((size.X - 24) / WINDOW_W, (size.Y - inset - 16) / WINDOW_H, 1), 0.5, 1)
        if not moved then
            local middle = (size.Y + (fit < 1 and inset or 0)) / 2
            if IsPhone and size.Y > size.X then
                local top = inset + 8
                middle = math.max(top + WINDOW_H * fit / 2, (top + size.Y / 2) / 2)
            end
            holder.Position = Offset(floor(size.X / 2), floor(middle))
        end
        if not opening and not closing then
            if math.abs(scale.Scale - fit) > 0.001 then scale.Scale = fit end
            local parent = fit < 1 and holder or nil
            if scale.Parent ~= parent then scale.Parent = parent end
        end
    end
    Fit()
    Track(Gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
        Fit()
        if Relayout then Relayout() end
    end))

    local header = New("Frame", { Size = Dim2(1, 0, 0, M.TopBarH) }, root)
    New("ImageLabel", {
        Image = config.Logo,
        Position = Offset(M.Pad + 2, floor((M.TopBarH - 26) / 2)),
        Size = Offset(26, 26),
    }, header)
    local titleX = M.Pad + 2 + 26 + 8
    local title = Text(header, { Text = config.Title, TextSize = 16, Weight = Enum.FontWeight.Bold, X = titleX, RowH = M.TopBarH, W = 120 })
    Track(title:GetPropertyChangedSignal("TextBounds"):Connect(function()
        title.Size = Offset(math.ceil(title.TextBounds.X) + 1, M.TopBarH)
    end))
    title.Size = Offset(math.ceil(title.TextBounds.X) + 1, M.TopBarH)

    local closeSize = 26
    local closeButton = New("TextButton", {
        Bg = "Inline",
        AnchorPoint = Vector2.new(1, 0),
        Position = Dim2(1, -M.Pad, 0, floor((M.TopBarH - closeSize) / 2)),
        Size = Offset(closeSize, closeSize),
        Radius = M.PillRadius,
        Border = "Outline",
    }, header)
    RegisterControl(closeButton)
    local closeIcon = MakeIcon(closeButton, "cross", 10, Theme.InactiveText, Theme.Inline, { Position = Offset(8, 8) })
    closeButton.MouseEnter:Connect(function()
        Tween(closeButton, Fast, { BackgroundColor3 = Theme.HoveredElement })
        closeIcon.Set(Theme.Text, nil)
    end)
    closeButton.MouseLeave:Connect(function()
        Tween(closeButton, Fast, { BackgroundColor3 = Theme.Inline })
        closeIcon.Set(Theme.InactiveText, nil)
    end)

    local gameLabel = Text(header, {
        Text = GameName,
        Fg = "InactiveText",
        TextSize = 12,
        X = titleX + 140,
        Right = M.Pad + closeSize + 78,
        RowH = M.TopBarH,
        Align = Enum.TextXAlignment.Right,
        Truncate = Enum.TextTruncate.AtEnd,
    })

    New("Frame", { Bg = "Outline", Position = Offset(0, M.TopBarH), Size = Dim2(1, 0, 0, 1) }, root)
    local content = New("Frame", {
        Position = Offset(0, M.TopBarH + 1),
        Size = Dim2(1, 0, 1, -(M.TopBarH + 1)),
    }, root)

    do
        local rowH, shown = IsPhone and 30 or 24, IsPhone and 6 or 8
        local popupW = 236
        local pill = New("TextButton", {
            Bg = "Inline",
            AnchorPoint = Vector2.new(1, 0),
            Position = Dim2(1, -(M.Pad + closeSize + M.Gap), 0, floor((M.TopBarH - closeSize) / 2)),
            Size = Offset(62, closeSize),
            Radius = M.PillRadius,
            Border = "Outline",
        }, header)
        RegisterControl(pill)
        MakeIcon(pill, "globe", 12, Theme.InactiveText, Theme.Inline, { Position = Offset(7, 7) })
        local pillLabel = Text(pill, { Text = Lang.Code, TextSize = 11, X = 24, RowH = closeSize - 1, Right = 4, Truncate = Enum.TextTruncate.AtEnd })
        local function FitLanguage()
            local width = math.ceil(pillLabel.TextBounds.X) + 34
            pill.Size = Offset(width, closeSize)
            gameLabel.Size = Dim2(1, -(titleX + 140) - (M.Pad + closeSize + M.Gap + width + 10), 0, M.TopBarH)
        end
        Track(pillLabel:GetPropertyChangedSignal("TextBounds"):Connect(FitLanguage))
        FitLanguage()
        pill.MouseEnter:Connect(function() Tween(pill, Fast, { BackgroundColor3 = Theme.HoveredElement }) end)
        pill.MouseLeave:Connect(function() Tween(pill, Fast, { BackgroundColor3 = Theme.Inline }) end)

        local popup = New("TextButton", {
            Bg = "Background",
            AnchorPoint = Vector2.new(1, 0),
            Position = Dim2(1, -(M.Pad + closeSize + M.Gap), 0, M.TopBarH - 4),
            Size = Offset(popupW, 36 + rowH * shown + 5),
            Radius = M.PillRadius,
            Border = "Outline",
            ZIndex = 20,
            Visible = false,
        }, root)
        RegisterControl(popup)
        local toggle = New("TextButton", { Size = Dim2(1, 0, 0, 34), ZIndex = 21 }, popup)
        local toggleLabel = Text(toggle, { Text = L("Auto-translate everything"), X = 10, Right = 46, RowH = 34, ZIndex = 21, Truncate = Enum.TextTruncate.AtEnd })
        local track = New("Frame", {
            Bg = "Element",
            AnchorPoint = Vector2.new(1, 0),
            Position = Dim2(1, -10, 0, 10),
            Size = Offset(26, 14),
            Radius = FULL,
            Border = "Outline",
            ZIndex = 21,
        }, toggle)
        local knob = New("Frame", { Bg = "Text", Position = Offset(2, 2), Size = Offset(10, 10), Radius = FULL, ZIndex = 22 }, track)
        New("Frame", { Bg = "Outline", Position = Offset(0, 34), Size = Dim2(1, 0, 0, 1), ZIndex = 21 }, popup)
        local list = New("ScrollingFrame", {
            Position = Offset(4, 38),
            Size = Dim2(1, -8, 0, rowH * shown),
            CanvasSize = Offset(0, rowH * #Lang.List),
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Outline,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ZIndex = 21,
        }, popup)
        local rows = {}

        local function Paint()
            pillLabel.Text = Lang.Code
            Tween(track, Fast, { BackgroundColor3 = Lang.Auto and Theme.Accent or Theme.Element })
            Tween(knob, Fast, { Position = Offset(Lang.Auto and 14 or 2, 2), BackgroundColor3 = Lang.Auto and Theme.Text or Theme.InactiveText })
            Tween(toggleLabel, Fast, { TextColor3 = Lang.Auto and Theme.Text or Theme.InactiveText })
            for code, row in rows do
                local selected = code == Lang.Code
                row.Button.BackgroundTransparency = selected and 0 or 1
                for _, label in row.Labels do label.TextColor3 = selected and Theme.Text or Theme.InactiveText end
            end
        end

        for index, entry in Lang.List do
            local row = New("TextButton", {
                Bg = "Inline",
                BackgroundTransparency = 1,
                Position = Offset(0, (index - 1) * rowH),
                Size = Dim2(1, -4, 0, rowH),
                Radius = M.Radius,
                ZIndex = 21,
            }, list)
            rows[entry[1]] = { Button = row, Labels = {
                Text(row, { Text = entry[1], X = 8, W = 46, RowH = rowH, ZIndex = 22 }),
                Text(row, { Text = entry[2], X = 56, Right = 4, RowH = rowH, ZIndex = 22, Truncate = Enum.TextTruncate.AtEnd }),
            } }
            row.MouseEnter:Connect(function() row.BackgroundTransparency = 0 end)
            row.MouseLeave:Connect(function() row.BackgroundTransparency = entry[1] == Lang.Code and 0 or 1 end)
            row.Activated:Connect(function()
                popup.Visible = false
                Lang.Configure(entry[1], Lang.Auto)
                Paint()
            end)
        end
        toggle.Activated:Connect(function()
            Lang.Configure(Lang.Code, not Lang.Auto)
            Paint()
        end)
        pill.Activated:Connect(function()
            popup.Visible = not popup.Visible
            if not popup.Visible then return end
            for index, entry in Lang.List do
                if entry[1] == Lang.Code then list.CanvasPosition = Vector2.new(0, math.max(0, (index - shown / 2) * rowH)) end
            end
        end)
        Track(UserInputService.InputBegan:Connect(function(pressed)
            if not popup.Visible or not IsClick(pressed) then return end
            local point = pressed.UserInputType == Enum.UserInputType.Touch and Vector2.new(pressed.Position.X, pressed.Position.Y) or MousePos()
            if not Inside(popup, point) and not Inside(pill, point) then popup.Visible = false end
        end))
        Paint()
    end

    local function NewPage(visible, single)
        local page = New("Frame", {
            Position = Offset(0, M.Pad),
            Size = Dim2(1, 0, 1, -M.Pad * 2),
            Visible = visible,
        }, content)
        if single then
            local column = MakeColumn(page, 1)
            column.Size = Dim2(1, -M.Pad * 2, 1, 0)
            return page, { column }
        end
        return page, { MakeColumn(page, 1), MakeColumn(page, 2) }
    end

    local mainPage, columns = NewPage(true)
    local banner = UnsupportedName and New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        Position = Offset(M.Pad, 0),
        Size = Dim2(1, -M.Pad * 2, 0, 0),
    }, mainPage)
    if banner then New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, banner) end

    local layouts = {}
    local minimumHeight, passes, queued = 0, 0, false
    local function Resize()
        local tallest = 0
        for _, layout in layouts do
            if layout.Parent and layout.Parent.Parent and layout.Parent.Parent.Visible then
                tallest = math.max(tallest, layout.AbsoluteContentSize.Y)
            end
        end
        local factor = holder.AbsoluteSize.Y > 0 and holder.Size.Y.Offset > 0 and holder.AbsoluteSize.Y / holder.Size.Y.Offset or 1
        local height = math.ceil(tallest / math.max(factor, 0.01))
        local top = 0
        if banner and mainPage.Visible then
            top = math.ceil(banner.AbsoluteSize.Y / math.max(factor, 0.01)) + M.SectionGap
            for _, column in columns do
                column.Position = Offset(column.Position.X.Offset, top)
                column.Size = Dim2(0, COLUMN_W, 1, -top)
            end
        end
        local target = M.TopBarH + 1 + M.Pad * 2 + top + height
        target += target % 2
        target = math.max(target, minimumHeight)
        if height > 0 then minimumHeight = target end
        if target ~= WINDOW_H and height > 0 then
            WINDOW_H = target
            holder.Size = Offset(WINDOW_W, WINDOW_H)
            Fit()
        end
    end
    local function QueueResize()
        if queued or passes >= 6 or typing then return end
        queued = true
        task.delay(0, function()
            queued = false
            if closing or not holder.Parent then return end
            passes += 1
            Resize()
        end)
    end
    Relayout = function()
        minimumHeight, passes = 0, 0
        QueueResize()
    end
    Lang.Changed = function()
        if holder.Parent and not closing then Relayout() end
    end
    local function WatchColumns(list)
        for _, column in list do
            local layout = column:FindFirstChildOfClass("UIListLayout")
            table.insert(layouts, layout)
            Track(layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(QueueResize))
        end
    end
    WatchColumns(columns)
    if banner then Track(banner:GetPropertyChangedSignal("AbsoluteSize"):Connect(QueueResize)) end

    local getKey = Section(columns[1], L("Get a key"), "key")
    Paragraph(getKey.Card, getKey.Order(), L("Copy a link, open it in your browser, then paste your key below."))

    local hours = 12
    local segment = New("Frame", {
        Bg = "Element",
        Size = Dim2(1, 0, 0, M.InputH),
        Radius = M.Radius,
        Border = "Outline",
        LayoutOrder = getKey.Order(),
    }, getKey.Card)
    Gradient(segment)
    local segmentIndicator = New("Frame", {
        Bg = "Inline",
        Position = Offset(2, 2),
        Size = Dim2(0.5, -4, 1, -4),
        Radius = M.Radius,
        Border = "Outline",
    }, segment)
    local segmentLabels = {}
    local providerHolder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = Dim2(1, 0, 0, 0),
        LayoutOrder = getKey.Order(),
    }, getKey.Card)
    New("UIListLayout", { Padding = UDim.new(0, M.Gap), SortOrder = Enum.SortOrder.LayoutOrder }, providerHolder)

    local SetStatus
    local providerButtons = {}

    local function RenderProviders()
        for _, existing in providerButtons do existing.Instance:Destroy() end
        table.clear(providerButtons)
        for index, provider in config.Links[hours] do
            local button = Button(providerHolder, { Text = L("Copy {0} link", provider.Name), Order = index })
            button.OnClick(function()
                if type(provider.Url) ~= "string" or not provider.Url:match("^https://") then
                    Notify(L("This key link isn't set up yet."), "error")
                    return
                end
                CopyText(provider.Url, L("{0} link copied. Open it in your browser.", provider.Name))
                SetStatus("info", L("Finish the {0} steps, then paste your key below.", provider.Name))
            end)
            table.insert(providerButtons, button)
        end
        Lang.Put(getKey.Aside, L("{0} hours", hours))
        Relayout()
    end

    local function SelectHours(value)
        hours = value
        Tween(segmentIndicator, Soft, { Position = value == 12 and Offset(2, 2) or Dim2(0.5, 2, 0, 2) })
        for option, label in segmentLabels do
            Tween(label, Fast, { TextColor3 = option == value and Theme.Text or Theme.InactiveText })
        end
        RenderProviders()
    end

    for index, value in { 12, 24 } do
        local option = New("TextButton", {
            Position = UDim2.fromScale((index - 1) * 0.5, 0),
            Size = UDim2.fromScale(0.5, 1),
            ZIndex = 2,
        }, segment)
        RegisterControl(option)
        segmentLabels[value] = New("TextLabel", {
            Fg = value == hours and "Text" or "InactiveText",
            Text = L("{0} hours", value),
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Center,
            Position = Offset(0, CapOffset(M.InputH - 2, 13)),
            Size = Dim2(1, 0, 0, M.InputH - 2),
            ZIndex = 2,
        }, option)
        option.Activated:Connect(function() SelectHours(value) end)
    end
    RenderProviders()

    local redeem = Section(columns[1], L("Redeem"), "check")
    local field = New("Frame", {
        Bg = "Element",
        Size = Dim2(1, 0, 0, M.InputH),
        Radius = M.Radius,
        Border = "Outline",
        LayoutOrder = redeem.Order(),
    }, redeem.Card)
    Gradient(field)
    local fieldStroke = field:FindFirstChildOfClass("UIStroke")
    local fieldHit = New("TextButton", {
        Size = Dim2(1, 0, 1, 0),
        ZIndex = 1,
    }, field)
    RegisterControl(fieldHit)
    local input = New("TextBox", {
        ZIndex = 2,
        Fg = "Text",
        PlaceholderText = L("Paste your key..."),
        PlaceholderColor3 = Theme.InactiveText,
        Text = "",
        TextSize = 13,
        Position = Offset(7, CapOffset(M.InputH - 2, 13)),
        Size = Dim2(1, -14, 0, 18),
        ClearTextOnFocus = false,
        ClipsDescendants = true,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, field)
    RegisterControl(input)
    fieldHit.Activated:Connect(function()
        if input.TextEditable and not input:IsFocused() then input:CaptureFocus() end
    end)

    local actionRow = ButtonRow(redeem.Card, redeem.Order())
    local unlock = Button(actionRow, { Text = L("Unlock"), Order = 1, Size = UDim2.fromScale(0, 1) })
    local statusLabel = Paragraph(redeem.Card, redeem.Order(), "")

    if banner then
        local warn = Section(banner, L("Unsupported executor"), "alert", Theme.Warning)
        local warnRow = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            Size = Dim2(1, 0, 0, M.ButtonH),
            LayoutOrder = warn.Order(),
        }, warn.Card)
        local warnText = Paragraph(warnRow, 0,
            UnsupportedMalware
                and L("{0} is not supported and is malware. Change your executor now. Get a safe, supported executor at {1}.",
                    ("<font color=\"%s\">%s</font>"):format(Hex(Theme.Text), UnsupportedName), ("<font color=\"%s\">nobulem.com/executors</font>"):format(Hex(Theme.Warning)))
                or L("{0} isn't supported, so the script may break or not load at all. Get a supported executor at {1}.",
                    ("<font color=\"%s\">%s</font>"):format(Hex(Theme.Text), UnsupportedName), ("<font color=\"%s\">nobulem.com/executors</font>"):format(Hex(Theme.Warning))))
        warnText.Size = Dim2(1, -150, 0, 0)
        local copyLink = Button(warnRow, {
            Text = L("Copy link"),
            Size = Offset(130, M.ButtonH),
            Callback = function() CopyText(config.ExecutorsUrl, L("Executors link copied. Open it in your browser.")) end,
        })
        copyLink.Instance.AnchorPoint = Vector2.new(1, 0.5)
        copyLink.Instance.Position = Dim2(1, 0, 0.5, 0)
    end

    local lifetime = Section(columns[2], L("Lifetime"), "gem", Theme.Accent)
    if Sale then
        task.spawn(function()
            while holder.Parent do
                local left = Sale.Ends - os.time()
                Lang.Put(lifetime.Aside, left > 0 and L("sale ends in {0}", FormatDuration(left)) or "")
                task.wait(30)
            end
        end)
    end
    local priceRow = Row(lifetime.Card, lifetime.Order(), 30)
    Text(priceRow, {
        Text = Sale and ("%s <font size=\"14\" color=\"%s\"><s>%s</s></font>"):format(config.LifetimePrice, Hex(Theme.InactiveText), Sale.OldPrice)
            or L("{0}{1}{2}", config.LifetimePrice .. (" <font size=\"13\" color=\"%s\">"):format(Hex(Theme.InactiveText)), L("one time"), "</font>"),
        TextSize = 26,
        Weight = Enum.FontWeight.Bold,
        RowH = 30,
        Rich = true,
    })
    if Sale then
        local codePill = New("TextButton", {
            Bg = "Element",
            AnchorPoint = Vector2.new(1, 0),
            Position = Dim2(1, 0, 0, 4),
            Size = Offset(86, 22),
            Radius = M.PillRadius,
            Border = "Accent",
        }, priceRow)
        RegisterControl(codePill)
        Text(codePill, {
            Text = L("{0}", Raw(Sale.Code .. " " .. Sale.Label)),
            Fg = "Accent",
            TextSize = 12,
            Weight = Enum.FontWeight.Bold,
            RowH = 22,
            Align = Enum.TextXAlignment.Center,
        })
        codePill.Activated:Connect(function() CopyText(Sale.Code, L("Code {0} copied. Enter it at checkout.", Raw(Sale.Code))) end)
    end
    local months = MonthsToMatch()
    if months and months >= 2 then
        Paragraph(lifetime.Card, lifetime.Order(), L("Paid once. About the same as {0} months at {1}.", months, config.MonthlyPrice), Theme.Text)
    end
    CheckRow(lifetime, L("No more key links"))
    CheckRow(lifetime, L("Every current and future script"))
    CheckRow(lifetime, L("Priority Discord support"))
    local usage = UsageLine()
    if usage then Paragraph(lifetime.Card, lifetime.Order(), usage) end
    local buyRow = ButtonRow(lifetime.Card, lifetime.Order())
    Button(buyRow, { Text = L("Get Lifetime"), Order = 1, Size = UDim2.fromScale(0, 1), Solid = true, Callback = CopyCheckout })
    Button(buyRow, { Text = L("{0} Robux", config.LifetimeRobux), Order = 2, Size = UDim2.fromScale(0, 1), Callback = CopyRobux })

    local support = Section(columns[2], L("Support"), "globe")
    local executorName, executorVersion = GetExecutorName()
    local known = executorName ~= "Unknown"
    local statusColor = UnsupportedName and Theme.Warning or (known and Theme.Success or Theme.InactiveText)
    Lang.Put(support.Aside, UnsupportedName and L("unsupported") or (known and L("supported") or ""))
    support.Aside.TextColor3 = statusColor
    local setupRow = Row(support.Card, support.Order(), 22)
    New("Frame", { BackgroundColor3 = statusColor, BackgroundTransparency = 0, Position = Offset(1, 8), Size = Offset(6, 6), Radius = FULL }, setupRow)
    Text(setupRow, {
        Text = executorVersion and ("%s <font color=\"%s\">v%s</font>"):format(executorName, Hex(Theme.InactiveText), (executorVersion:gsub("^[vV]", ""))) or executorName,
        X = 14,
        Right = 70,
        RowH = 22,
        Rich = true,
        Truncate = Enum.TextTruncate.AtEnd,
    })
    local devicePill = New("Frame", {
        Bg = "Element",
        AnchorPoint = Vector2.new(1, 0),
        Position = Dim2(1, 0, 0, 1),
        Size = Offset(40, 20),
        Radius = M.PillRadius,
        Border = "Outline",
    }, setupRow)
    local deviceLabel = Text(devicePill, {
        Text = L(GetDeviceType()),
        Fg = "InactiveText",
        TextSize = 11,
        RowH = 20,
        Align = Enum.TextXAlignment.Center,
    })
    local function FitPill() devicePill.Size = Offset(math.ceil(deviceLabel.TextBounds.X) + 16, 20) end
    Track(deviceLabel:GetPropertyChangedSignal("TextBounds"):Connect(FitPill))
    FitPill()
    local supportRow = ButtonRow(support.Card, support.Order())
    Button(supportRow, {
        Text = "Discord",
        Order = 1,
        Size = UDim2.fromScale(0, 1),
        Callback = function() CopyText(config.DiscordInvite, L("Discord invite copied.")) end,
    })
    Button(supportRow, {
        Text = L("Copy HWID"),
        Order = 2,
        Size = UDim2.fromScale(0, 1),
        Callback = function() CopyText(GetHWID(), L("HWID copied. Send it to support for a key reset.")) end,
    })

    local statusKind, statusKey = "idle", nil
    local focused = false
    local StatusColors = { idle = Theme.InactiveText, info = Theme.InactiveText, loading = Theme.Warning, success = Theme.Success, error = Theme.Error }

    local function PaintField()
        local color = Theme.Outline
        if statusKind == "error" or statusKind == "success" then
            color = StatusColors[statusKind]
        elseif focused then
            color = Theme.Accent
        end
        Tween(fieldStroke, Fast, { Color = color })
    end

    SetStatus = function(kind, text)
        statusKind = kind
        statusKey = ExtractKey(input.Text)
        local previous = statusLabel.Text
        Lang.Put(statusLabel, text)
        if statusLabel.Text ~= previous then Relayout() end
        Tween(statusLabel, Fast, { TextColor3 = StatusColors[kind] or Theme.InactiveText })
        PaintField()
    end

    local function UpdateCounter()
        local letters = select(2, ExtractKey(input.Text):gsub("%a", ""))
        local valid = IsValidKeyFormat(ExtractKey(input.Text))
        redeem.Aside.Text = ("%d / 32"):format(math.min(letters, 99))
        unlock.SetPrimary(valid)
        redeem.Aside.TextColor3 = valid and Theme.Success or (letters > 32 and Theme.Error or Theme.InactiveText)
    end

    local function SetBusy(busy)
        State.busy = busy
        unlock.SetEnabled(not busy)
        input.TextEditable = not busy
        unlock.SetText(busy and L("Checking...") or L("Unlock"))
    end

    local function Lift()
        if not typing or closing or not holder.Parent then return end
        if not UserInputService.OnScreenKeyboardVisible then return end
        local keyboardTop = UserInputService.OnScreenKeyboardPosition.Y
        if keyboardTop <= 0 then return end
        local fieldTop = field.AbsolutePosition.Y - Gui.AbsolutePosition.Y
        local overlap = fieldTop + field.AbsoluteSize.Y + 20 - keyboardTop
        local shift = math.min(overlap, fieldTop - 8)
        if shift < 1 then return end
        liftedFrom = liftedFrom or holder.Position
        holder.Position -= Offset(0, math.ceil(shift))
    end

    local liftQueued = false
    local function QueueLift()
        if not typing or liftQueued then return end
        liftQueued = true
        task.delay(0.15, function()
            liftQueued = false
            Lift()
        end)
    end

    local lowerToken = 0
    local function BeginTyping()
        lowerToken += 1
        if not IsPhone or closing then return end
        typing = true
        QueueLift()
    end

    local function EndTyping()
        if not typing then return end
        lowerToken += 1
        local token = lowerToken
        task.spawn(function()
            local deadline = os.clock() + 3
            repeat
                task.wait(0.35)
                if token ~= lowerToken or closing or not holder.Parent then return end
            until not UserInputService.OnScreenKeyboardVisible or os.clock() > deadline
            typing = false
            if liftedFrom then holder.Position = liftedFrom end
            liftedFrom = nil
            Fit()
            Relayout()
        end)
    end

    Track(UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible"):Connect(QueueLift))
    Track(UserInputService:GetPropertyChangedSignal("OnScreenKeyboardPosition"):Connect(QueueLift))

    local function Shake()
        if IsPhone then return end
        local base = holder.Position
        task.spawn(function()
            for _, offset in { 8, -7, 5, -3, 0 } do
                Tween(holder, TweenInfo.new(0.05), { Position = base + Offset(offset, 0) }).Completed:Wait()
            end
        end)
    end

    Track(root.InputBegan:Connect(function(dragStart)
        if not IsClick(dragStart) then return end
        local touch = dragStart.UserInputType == Enum.UserInputType.Touch
        local function Point()
            if touch then return Vector2.new(dragStart.Position.X, dragStart.Position.Y) end
            return MousePos()
        end
        local start = Point()
        if OverControl(start) or input:IsFocused() then return end
        local origin = holder.Position
        local threshold = touch and 8 or 1
        local dragging = false
        local step, ended
        step = Track(RunService.RenderStepped:Connect(function()
            local delta = Point() - start
            if not dragging then
                if delta.Magnitude < threshold then return end
                dragging = true
                liftedFrom = nil
            end
            moved = true
            local screen = Gui and Gui.AbsoluteSize or Vector2.new(1920, 1080)
            local half = holder.AbsoluteSize / 2
            local x = math.clamp(origin.X.Offset + delta.X, 60 - half.X, screen.X - 60 + half.X)
            local y = math.clamp(origin.Y.Offset + delta.Y, half.Y, math.max(half.Y, screen.Y - 30 + half.Y))
            holder.Position = Offset(round(x), round(y))
        end))
        ended = Track(UserInputService.InputEnded:Connect(function(released)
            if IsClick(released) then
                step:Disconnect()
                ended:Disconnect()
            end
        end))
    end))

    local controller = {}

    local function Destroy()
        for _, connection in connections do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(connections)
        if holder.Parent then holder:Destroy() end
        if Window == controller then Window = nil end
        if getgenv().NobulemKeySystemCleanup == Destroy then getgenv().NobulemKeySystemCleanup = nil end
    end
    getgenv().NobulemKeySystemCleanup = Destroy

    function controller.Close(callback)
        if closing then return end
        closing = true
        scale.Parent = holder
        Tween(scale, Fast, { Scale = fit * 0.97 })
        Fade(holder, false, Fast, function()
            Destroy()
            if callback then callback() end
        end)
    end

    function controller.ShowSuccess(details)
        closeButton.Visible = false
        local page, successColumns = NewPage(false, true)
        WatchColumns(successColumns)
        local done = Section(successColumns[1], L("Unlocked"), "check")
        local headline = Row(done.Card, done.Order(), 22)
        Text(headline, { Text = L("You're in."), TextSize = 18, Weight = Enum.FontWeight.Bold, RowH = 22 })
        local detail = L("Starting {0} now.", GameName)
        if details.ExpiresAt then
            detail = L("{0} {1}", detail, L("Your key is good for another {0}.", ("<font color=\"%s\">%s</font>"):format(
                Hex(Theme.Text), FormatDuration(details.ExpiresAt - os.time()))))
        elseif details.Tier == "lifetime" then
            detail = L("{0} {1}", detail, L("Lifetime key, you won't see this screen again."))
        end
        Paragraph(done.Card, done.Order(), detail)

        mainPage.Visible = false
        page.Visible = true
        page.Position = Offset(0, M.Pad + 10)
        Tween(page, Soft, { Position = Offset(0, M.Pad) })
        Relayout()

        local finished = false
        local function Continue()
            if finished then return end
            finished = true
            details.OnContinue()
        end

        if details.Tier ~= "free" or not config.ShowPremiumPopup or Stats.checkpoints < config.UpsellFromKey then
            task.delay(1.1, Continue)
            return
        end

        local upsell = Section(successColumns[1], L("Make this your last key"), "gem", Theme.Accent)
        Paragraph(upsell.Card, upsell.Order(), L("{0} {1}",
            L("That was free key number {0}.", ("<font color=\"%s\">%d</font>"):format(Hex(Theme.Text), Stats.checkpoints)),
            L("Lifetime is {0} once, with no more links.",
                ("<font color=\"%s\">%s</font>"):format(Hex(Theme.Text), config.LifetimePrice .. (Sale and " (" .. Sale.Code .. " " .. Sale.Label .. ")" or "")))))
        local buttons = ButtonRow(upsell.Card, upsell.Order())
        local buy = Button(buttons, { Text = L("Get Lifetime"), Order = 1, Size = UDim2.fromScale(0, 1), Solid = true })
        local skip = Button(buttons, { Text = L("Continue"), Order = 2, Size = UDim2.fromScale(0, 1) })
        local track = New("Frame", {
            Bg = "Element",
            Size = Dim2(1, 0, 0, 3),
            Radius = FULL,
            LayoutOrder = upsell.Order(),
        }, upsell.Card)
        local bar = New("Frame", { Bg = "Accent", Size = Dim2(1, 0, 1, 0), Radius = FULL }, track)
        Tween(bar, TweenInfo.new(config.UpsellSeconds, Enum.EasingStyle.Linear), { Size = Dim2(0, 0, 1, 0) })

        buy.OnClick(function()
            CopyCheckout()
            Continue()
        end)
        skip.OnClick(Continue)
        task.spawn(function()
            for remaining = config.UpsellSeconds, 1, -1 do
                if finished then return end
                skip.SetText(L("Continue ({0})", remaining))
                task.wait(1)
            end
            Continue()
        end)
    end

    controller.Destroy = Destroy
    controller.SetStatus = SetStatus
    controller.SetBusy = SetBusy
    controller.Shake = Shake
    controller.Input = input
    Window = controller

    local function Submit(raw)
        if State.busy or State.accepted then return end
        local key = ExtractKey(raw)
        if key == "" then
            SetStatus("error", L("Paste your key first."))
            Shake()
            return
        end
        if not IsValidKeyFormat(key) then
            SetStatus("error", L("That doesn't look like a key. Keys are exactly 32 letters."))
            Shake()
            return
        end
        if input.Text ~= key then input.Text = key end
        SetBusy(true)
        SetStatus("loading", L("Checking your key..."))
        task.spawn(function()
            local result = CheckKey(key)
            if Window ~= controller then return end
            if not result.ok then
                SetBusy(false)
                ClearKeyGlobals()
                if result.kind == "dead" then ForgetSavedKey() end
                SetStatus("error", result.message)
                Notify(result.message, "error", 5)
                Shake()
                return
            end

            State.accepted = true
            SetBusy(false)
            if input:IsFocused() then input:ReleaseFocus() end
            SetStatus("success", L("Key accepted."))
            Notify(L("Key accepted."), "success", 3)
            if result.unverified then
                StartScript(key, result.sdk, result)
                return
            end
            SaveKey(key)
            local tier = KeyTier(key, result)
            if NoteKeyInUse(key) and tier == "free" then CountCheckpoint() end
            task.wait(0.35)
            if Window ~= controller then return end
            controller.ShowSuccess({
                Tier = tier,
                ExpiresAt = result.expiresAt,
                OnContinue = function() StartScript(key, result.sdk, result) end,
            })
        end)
    end

    closeButton.Activated:Connect(function()
        controller.Close(function()
            if not State.accepted then
                DestroyGui()
                ClearKeyGlobals()
                getgenv().NobulemKeySystemClosed = true
                getgenv().nobulem_loader_started = nil
            end
        end)
    end)

    unlock.OnClick(function() Submit(input.Text) end)

    local idleText = L("Paste a key and press Unlock.")
    local lastAuto = nil
    Track(input:GetPropertyChangedSignal("Text"):Connect(function()
        UpdateCounter()
        if State.busy then return end
        local key = ExtractKey(input.Text)
        if statusKind == "error" and key ~= statusKey then SetStatus("idle", idleText) end
        if IsValidKeyFormat(key) and key ~= lastAuto then
            lastAuto = key
            task.delay(0.25, function()
                if Window == controller and ExtractKey(input.Text) == key then Submit(key) end
            end)
        end
    end))
    Track(input.Focused:Connect(function()
        focused = true
        PaintField()
        BeginTyping()
    end))
    Track(input.FocusLost:Connect(function(enter)
        focused = false
        EndTyping()
        PaintField()
        if enter then Submit(input.Text) end
    end))

    SetStatus("idle", idleText)
    if opts.Prefill then
        lastAuto = ExtractKey(opts.Prefill)
        input.Text = opts.Prefill
    end
    UpdateCounter()
    if opts.Status then SetStatus(opts.Status[1], opts.Status[2]) end

    local gemImage = not IsPhone and Art.Get("gem")
    if gemImage then
        local layer = New("Frame", { Name = "Diamonds", Position = Offset(1, 1), Size = Dim2(1, -2, 1, -2), ClipsDescendants = true, ZIndex = 0 }, content)
        layer:SetAttribute("NoFade", true)
        local h, s, v = Theme.Accent:ToHSV()
        local tint = Theme.Tab:Lerp(Color3.fromHSV(h, math.min(1, s * 1.95), v * 0.62), 0.95)
        local rng, gems = Random.new(), {}
        for index = 1, 12 do
            local size = rng:NextInteger(24, 42)
            table.insert(gems, {
                Frame = New("ImageLabel", { Image = gemImage, ImageColor3 = tint, ImageTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Size = Offset(size, size) }, layer),
                X = (index - 0.5 + rng:NextNumber(-0.4, 0.4)) / 12, Y = (index * 0.618) % 1, Size = size, Speed = 10 + size * 0.45,
                Sway = rng:NextNumber(4, 12), Rate = rng:NextNumber(0.35, 0.8), Phase = rng:NextNumber(0, math.pi * 2),
                Tilt = rng:NextNumber(14, 28), Base = rng:NextNumber(0, 0.25),
            })
        end
        local alpha = 0
        Track(RunService.RenderStepped:Connect(function(dt)
            alpha = math.clamp(alpha + (closing and -dt * 8 or dt * 4), 0, 1)
            local area = layer.AbsoluteSize
            if area.X <= 0 or area.Y <= 0 then return end
            for _, gem in gems do
                gem.Phase += gem.Rate * dt
                gem.Y += gem.Speed / area.Y * dt
                local margin = gem.Size / area.Y
                if gem.Y > 1 + margin then gem.Y = -margin end
                gem.Frame.Position = UDim2.fromScale(gem.X + math.sin(gem.Phase) * gem.Sway / area.X, gem.Y)
                gem.Frame.Rotation = math.sin(gem.Phase * 0.8 + gem.Tilt) * gem.Tilt
                gem.Frame.ImageTransparency = 1 - (1 - gem.Base) * alpha
            end
        end))
    end

    scale.Scale = fit * 0.97
    scale.Parent = holder
    Tween(scale, Smooth, { Scale = fit }).Completed:Connect(function()
        opening = false
        if not closing then
            scale.Scale = fit
            scale.Parent = fit < 1 and holder or nil
            Relayout()
        end
    end)
    Fade(holder, true, Smooth)
    return controller
end

local Keyless = { Test = getgenv().NobulemKeylessTest == true }

function Keyless.Now()
    local ok, now = pcall(function() return workspace:GetServerTimeNow() end)
    return ok and type(now) == "number" and now > 1700000000 and now or os.time()
end

function Keyless.Download(url, good)
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and good(body) then return body end
    local send = (type(request) == "function" and request) or (type(http_request) == "function" and http_request) or (type(syn) == "table" and syn.request)
    if send then
        local sent, response = pcall(send, { Url = url, Method = "GET" })
        if sent and type(response) == "table" and good(response.Body) then return response.Body end
    end
    return nil, ok and "unexpected answer" or tostring(body)
end

function Keyless.Read(body)
    local ok, answer = pcall(function() return HttpService:JSONDecode(body) end)
    return ok and type(answer) == "table" and type(answer.keyless) == "boolean" and answer or nil
end

function Keyless.Ask()
    local plan, now = config.Keyless, Keyless.Now()
    if PreviewMode or not Keyless.Test and (now < plan.Starts or now >= plan.Ends) then return "closed" end
    local url = plan.Url .. config.LuarmorScriptId .. (Keyless.Test and "&test=1" or "")
    local answer
    for attempt = 1, 2 do
        local done = false
        task.spawn(function()
            local found = Keyless.Read(Keyless.Download(url, Keyless.Read))
            if found and not (answer and answer.ends) then answer = found end
            done = true
        end)
        local started = os.clock()
        while not done and not (answer and answer.ends) and os.clock() - started < 5 do task.wait() end
        if answer and (answer.keyless or answer.ends) then break end
        if attempt < 2 then task.wait(1) end
    end
    if not answer then return "unreachable" end
    return answer.keyless and "open" or "closed"
end

function Keyless.Start()
    local state = Keyless.Ask()
    if state == "closed" then return false end
    local env = getgenv()
    ClearKeyGlobals()
    State.accepted = true
    if state == "open" and not IsSilent() then Notify(L("Nobulem is keyless this weekend. Starting {0}.", GameName), "success", 5) end
    env.NobulemKeyInfo = { Lifetime = false, ExpiresAt = config.Keyless.Ends, Started = true }
    env.NobulemKeySystemClosed = true
    local url = config.LuarmorLoaderUrl:format(config.LuarmorScriptId)
    for attempt = 1, 3 do
        local ok, err = pcall(function()
            local source, why = Keyless.Download(url, function(body) return type(body) == "string" and loadstring(body) ~= nil end)
            if not source then error(why, 0) end
            loadstring(source)()
        end)
        if ok then return true end
        Keyless.Error = tostring(err)
        if attempt < 3 then task.wait(attempt * 2) end
    end
    env.NobulemKeyInfo = nil
    State.accepted = false
    return false
end

local function ProvidedKey()
    local env = getgenv()
    for _, value in { LoaderConfig.ScriptKey, env.script_key, _G.script_key } do
        if type(value) == "string" then
            local key = ExtractKey(value)
            if key ~= "" then return key end
        end
    end
    return nil
end

local Silent = IsSilent()

if UnsupportedName and not Silent then
    if UnsupportedMalware then
        Notify(L("{0} is not supported and is malware. Change your executor now: {1}", UnsupportedName, "nobulem.com/executors"), "warning", 20)
    else
        Notify(L("{0} isn't supported. Get a supported executor at {1}", UnsupportedName, "nobulem.com/executors"), "warning", 12)
    end
end

local providedKey = ProvidedKey()
local savedKey = LoadSavedKey()
local candidates = {}
if providedKey and IsValidKeyFormat(providedKey) then table.insert(candidates, providedKey) end
if savedKey and IsValidKeyFormat(savedKey) and savedKey ~= providedKey then table.insert(candidates, savedKey) end

local lastFailure = nil
for _, key in candidates do
    local isSaved = key == savedKey
    local result = CheckKey(key)
    if result.ok and result.unverified then
        State.accepted = true
        StartScript(key, result.sdk, result)
        return
    end
    if result.ok then
        State.accepted = true
        if not isSaved then SaveKey(key) end
        local tier = KeyTier(key, result)
        if NoteKeyInUse(key) and not isSaved and tier == "free" then CountCheckpoint() end
        if not Silent then
            Notify(isSaved and L("Welcome back. Starting {0}.", GameName) or L("Key accepted. Starting {0}.", GameName), "success", 4)
        end
        local left = result.expiresAt and result.expiresAt - os.time()
        if config.ShowPremiumPopup and tier == "free" and left and left < config.ExpiryNudgeSeconds and not Silent then
            Notify(L("Your key runs out in {0}. Lifetime is {1} once at {2}", FormatDuration(left), config.LifetimePrice .. (Sale and " (" .. Sale.Code .. " " .. Sale.Label .. ")" or ""), "nobulem.com"), "info", 7)
        end
        StartScript(key, result.sdk, result)
        return
    end

    ClearKeyGlobals()
    if result.kind == "dead" and isSaved then ForgetSavedKey() end
    if not lastFailure then lastFailure = { key = key, result = result } end
end

if not (lastFailure and lastFailure.result.code == "KEY_BANNED") and Keyless.Start() then return end

if Keyless.Error then
    OpenWindow({ Status = { "error", L("No key needed right now, but {0} didn't load ({1}). Run it again.", GameName, Raw(string.sub(Keyless.Error, 1, 80))) } })
elseif lastFailure then
    local result = lastFailure.result
    if result.kind == "dead" then
        OpenWindow({ Status = { "error", result.message } })
    elseif result.kind == "transient" then
        OpenWindow({ Prefill = lastFailure.key, Status = { "error", L("{0} {1}", result.message, L("Press Unlock to retry.")) } })
    else
        OpenWindow({ Prefill = lastFailure.key, Status = { "error", result.message } })
    end
elseif providedKey then
    OpenWindow({ Prefill = providedKey, Status = { "error", L("That doesn't look like a key. Keys are exactly 32 letters.") } })
else
    OpenWindow()
end
