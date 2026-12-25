-- CureDev: development only, never ship it. Runs run.lua from this mod's folder on the game thread and writes out.txt.
local DIR = debug.getinfo(1, "S").source:gsub("^@", ""):gsub("\\", "/"):match("^(.*)/[Ss]cripts/[^/]*$") or "."

local function tick()
    local f = io.open(DIR .. "/run.lua", "r")
    if not f then return end
    local code = f:read("*a")
    f:close()
    os.remove(DIR .. "/run.lua") -- before running, so a crashing script is not run again at the next start
    local out = assert(io.open(DIR .. "/out.txt", "w"))
    local function w(...)
        local t = table.pack(...)
        for i = 1, t.n do t[i] = tostring(t[i]) end
        out:write(table.concat(t, "\t"), "\n")
        out:flush()
    end
    local fn, err = load(code, "@run.lua")
    if fn then
        local ok, e = xpcall(fn, debug.traceback, w, DIR)
        if not ok then w("ERROR " .. tostring(e)) end
    else
        w("SYNTAX " .. tostring(err))
    end
    w("DONE")
    out:close()
end

LoopInGameThreadWithDelay(1000, tick)
print("[CureDev] ready\n")
