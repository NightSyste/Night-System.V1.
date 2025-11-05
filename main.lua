-- loader.lua
-- Lädt die main.lua aus dem Repo herunter und führt sie aus.
-- Nutzt die Commit-spezifische raw-URL, damit immer dieselbe Version geladen wird.
local RAW_URL = "https://raw.githubusercontent.com/NightSyste/Night-System.V1/eb99aa9946175095a30a1c4cea96430c06f0c07e/main.lua"

local function http_get(url)
    -- Versuche mehrere HTTP-APIs, damit der Loader in verschiedenen Exploits/Environments funktioniert
    local ok, res

    if syn and syn.request then
        ok, res = pcall(syn.request, {Url = url, Method = "GET"})
        if ok and res and res.Body then return res.Body end
    end

    if request then
        ok, res = pcall(request, {Url = url, Method = "GET"})
        if ok and res and res.Body then return res.Body end
    end

    if http and http.request then
        ok, res = pcall(http.request, {Url = url, Method = "GET"})
        if ok and res and res.Body then return res.Body end
    end

    -- Roblox HttpService:GetAsync (falls verfügbar und HttpService aktiviert)
    local HttpService = game and game:GetService and (pcall(function() return game:GetService("HttpService") end) and game:GetService("HttpService") or nil)
    if HttpService and HttpService.GetAsync then
        ok, res = pcall(function() return HttpService:GetAsync(url) end)
        if ok and res then return res end
    end

    -- Fallback: game:HttpGet (ältere/exploit-spezifische)
    if game and game.HttpGet then
        ok, res = pcall(function() return game:HttpGet(url) end)
        if ok and res then return res end
    end

    return nil, "keine verfübare HTTP-Funktion gefunden"
end

local function load_and_run(code)
    if not code or code == "" then
        return false, "leerer code"
    end

    local loader_fn, load_err
    if loadstring then
        loader_fn, load_err = loadstring(code)
    else
        loader_fn, load_err = load(code)
    end

    if not loader_fn then
        return false, ("Fehler beim parsen: %s"):format(tostring(load_err))
    end

    local ok, exec_err = pcall(loader_fn)
    if not ok then
        return false, ("Fehler zur Laufzeit: %s"):format(tostring(exec_err))
    end

    return true
end

-- Ausführung
local code, err = http_get(RAW_URL)
if not code then
    error(("Fehler beim Herunterladen der main.lua: %s"):format(tostring(err)))
end

local ok, run_err = load_and_run(code)
if not ok then
    error(("Fehler beim Laden/Ausführen der main.lua: %s"):format(tostring(run_err)))
end

print("main.lua erfolgreich geladen und ausgeführt.")
