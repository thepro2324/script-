local BASE_RAW_URL = "https://raw.githubusercontent.com/<USER>/<REPO>/<BRANCH>/"

local function loadRemoteModule(fileName)
	local url = BASE_RAW_URL .. fileName .. "?nocache=" .. tostring(math.random(1, 1000000))

	local okHttp, source = pcall(function()
		return game:HttpGet(url)
	end)
	assert(okHttp and type(source) == "string" and source ~= "", "Failed to fetch: " .. fileName)

	local fn, compileErr = loadstring(source)
	assert(type(fn) == "function", "Compile error in " .. fileName .. ": " .. tostring(compileErr))

	local okRun, result = pcall(fn)
	assert(okRun, "Runtime error while returning " .. fileName .. ": " .. tostring(result))

	return result
end

local UI = loadRemoteModule("ui_menu.lua")
local Features = loadRemoteModule("features.lua")

assert(type(UI) == "table" and type(UI.addButton) == "function", "Invalid ui_menu.lua return")
assert(type(Features) == "table" and type(Features.attach) == "function", "Invalid features.lua return")

Features.attach(UI)
print("All modules loaded and connected successfully")
