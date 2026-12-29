-- Shocky combined loader: original WindUI warning, then script selection.
local WindUI = loadstring(game:HttpGet(
    "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"
))()

local function waitForChoice(title, content, buttons)
    local event = Instance.new("BindableEvent")
    WindUI:Popup({
        Title = title,
        Icon = "shield-alert",
        Content = content,
        Buttons = buttons(event),
    })
    local choice = event.Event:Wait()
    event:Destroy()
    return choice
end

-- Same warning popup and Continue button used by the original Shocky scripts.
waitForChoice("ShockyHub",
    "This script is made for main accounts and might kick you on an alt due to Roblox's restrictions. Don't worry it won't ban you on your main, it's banproof!",
    function(event)
        return {{
            Title = "Continue",
            Icon = "arrow-right",
            Variant = "Primary",
            Callback = function() event:Fire("continue") end,
        }}
    end
)

-- Keep the same WindUI popup style; only the content/buttons change.
local selected = waitForChoice("Shocky Loader", "Which script do you want to load?",
    function(event)
        return {
            {
                Title = "Shocky Hub",
                Icon = "layout-dashboard",
                Variant = "Primary",
                Callback = function() event:Fire("hub") end,
            },
            {
                Title = "Shocky Farm",
                Icon = "coins",
                Variant = "Secondary",
                Callback = function() event:Fire("farm") end,
            },
        }
    end
)

local urls = {
    farm = "https://raw.githubusercontent.com/shockyexploits/files/refs/heads/main/farm.lua",
    hub = "https://raw.githubusercontent.com/shockyexploits/files/refs/heads/main/loader.lua",
}

local ok, err = pcall(function()
    local source = game:HttpGet(urls[selected])

    -- The selected GitHub scripts still contain their own startup warning.
    -- Remove only that initial popup block; keep the rest of each script intact.
    if source:match('^local Players = game:GetService%("Players"%)') then
        local _, noticeEnd = source:find("startupGui:Destroy%(%)[^\r\n]*\r?\n")
        if noticeEnd then
            source = source:sub(noticeEnd + 1)
        end
