local BASE_RAW_URL = "https://raw.githubusercontent.com/<USER>/<REPO>/<BRANCH>/"

local function loadRemoteModule(fileName)
	local url = BASE_RAW_URL .. fileName .. "?nocache=" .. tostring(math.random(1, 1000000))
	local source = game:HttpGet(url)
	local fn = loadstring(source)
	assert(type(fn) == "function", "Failed to compile module: " .. fileName)
	return fn()
end

local UI = loadRemoteModule("ui_menu.lua")
local Features = loadRemoteModule("features.lua")

assert(type(UI) == "table" and type(UI.addButton) == "function", "Invalid ui_menu.lua return")
assert(type(Features) == "table" and type(Features.attach) == "function", "Invalid features.lua return")

Features.attach(UI)
print("All modules loaded and connected successfully")
