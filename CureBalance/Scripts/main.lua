-- CureBalance: scales values in the game's data tables in memory. No game files are changed.
local DIR = debug.getinfo(1, "S").source:gsub("^@", ""):gsub("\\", "/"):match("^(.*)/[Ss]cripts/[^/]*$") or "."
local INTERVAL_MS = 2000
local MAX_LOAD_TRIES = 5

local function log(s) print("[CureBalance] " .. s .. "\n") end

local TABLES = {
    {
        path = "/Game/MS/Game/DataTables/DT_HospitalLevelCosts.DT_HospitalLevelCosts",
        fields = { { "MoneyRequired_4_6D7B972044C945AB715690B2ABD47BFE", "LevelCost", whole = true } },
    },
    {
        path = "/Game/MS/Game/Aff/DT_HiredEmployeesData.DT_HiredEmployeesData",
        fields = {
            { "InventorySize", "EmployeeInventorySize", whole = true, min = 1 },
            { "DailyWage", "EmployeeDailyWage" },
            { "HiringCost", "EmployeeHiringCost" },
            { "MovementSpeed", "EmployeeMovementSpeed" },
            { "PauseLength", "EmployeePauseLength" },
            { "LevelUnlocked", "EmployeeUnlockLevel", perRow = true },
        },
    },
}

local ok, config = pcall(dofile, DIR .. "/config.lua")
if not ok or type(config) ~= "table" then
    log("config.lua could not be read, nothing is changed: " .. tostring(config))
    return
end

local function multiplier(key)
    local m = config[key]
    if m == nil then return 1 end
    if type(m) ~= "number" or m ~= m or m < 0 or m > 1000 then
        log("ignoring invalid value for " .. key .. ": " .. tostring(m))
        config[key] = 1
        return 1
    end
    return m
end

-- A fixed value for one row, e.g. EmployeeUnlockLevel = { Kelly = 1 }. Row names ignore case.
local function rowValue(key, name)
    if type(config[key]) ~= "table" then return nil end
    for k, v in pairs(config[key]) do
        if tostring(k):lower() == name:lower() and type(v) == "number" and v >= 1 and v <= 1000 then return math.floor(v) end
    end
end

local function same(a, b) return math.abs(a - b) < 0.001 end

local function apply(t, dt)
    local changed = 0
    dt:ForEachRow(function(name, row)
        name = tostring(name)
        for _, f in ipairs(t.fields) do
            local fixed = f.perRow and rowValue(f[2], name)
            local m = f.perRow and 1 or multiplier(f[2])
            if fixed or m ~= 1 then
                local id, current = name .. "/" .. f[1], row[f[1]]
                local s = t.seen[id]
                if not s then
                    local target = fixed or current * m
                    if f.whole then target = math.floor(target + 0.5) end
                    if f.min and current >= f.min then target = math.max(f.min, target) end
                    s = { original = current, target = target }
                    t.seen[id] = s
                end
                -- Only from the original value: a table the game has unloaded and loaded again is changed again, never twice.
                if same(current, s.original) and not same(current, s.target) then
                    row[f[1]] = s.target
                    changed = changed + 1
                end
            end
        end
    end)
    if changed > 0 then log(changed .. " values changed in " .. t.path:match("[^.]+$")) end
end

local function tick()
    for _, t in ipairs(TABLES) do
        t.seen = t.seen or {}
        local good, err = pcall(function()
            local dt = StaticFindObject(t.path)
            if not dt:IsValid() then
                if (t.tries or 0) >= MAX_LOAD_TRIES then return end
                t.tries = (t.tries or 0) + 1
                LoadAsset(t.path)
                dt = StaticFindObject(t.path)
                if not dt:IsValid() then return end
            end
            t.tries = 0
            apply(t, dt)
        end)
        if not good and t.err ~= tostring(err) then
            t.err = tostring(err)
            log("error in " .. t.path:match("[^.]+$") .. ": " .. t.err)
        end
    end
end

LoopInGameThreadWithDelay(INTERVAL_MS, tick)
log("loaded")
