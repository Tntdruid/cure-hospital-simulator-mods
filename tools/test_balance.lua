-- Run from the project folder: lua tools/test_balance.lua
local K = "MoneyRequired_4_6D7B972044C945AB715690B2ABD47BFE"
local LEVEL, STAFF = "DT_HospitalLevelCosts", "DT_HiredEmployeesData"
local fresh = {
    [LEVEL] = function() return { ["2"] = { [K] = 500.0 }, ["20"] = { [K] = 46000.0 } } end,
    [STAFF] = function() return { Stan = { LevelUnlocked = 3, InventorySize = 6, DailyWage = 170.0, HiringCost = 200.0, MovementSpeed = 0.5, PauseLength = 5.0 },
        Kelly = { LevelUnlocked = 6, InventorySize = 6, DailyWage = 170.0, HiringCost = 220.0, MovementSpeed = 0.5, PauseLength = 3.0 },
        John = { LevelUnlocked = 8, InventorySize = 3, DailyWage = 250.0, HiringCost = 280.0, MovementSpeed = 0.9, PauseLength = 0.0 } } end,
}
local data, loads, tick = {}, 0, nil
local key = function(p) return p:match("[^.]+$") end
function StaticFindObject(p) local d = data[key(p)]
    return { IsValid = function() return d ~= nil end, ForEachRow = function(_, f) for n, r in pairs(d) do f(n, r) end end } end
local missing = false
function LoadAsset(p) loads = loads + 1; if not missing then data[key(p)] = fresh[key(p)]() end end
function LoopInGameThreadWithDelay(_, f) tick = f end
local realprint = print; print = function() end
local function start(cfg) data, loads, tick = {}, 0, nil
    local real = dofile
    dofile = function(p) if p:match("config%.lua$") then if cfg == "bad" then error("syntax") end return cfg or real(p) end return real(p) end
    dofile("CureBalance/Scripts/main.lua"); dofile = real end
local function eq(a, b) assert(math.abs(a - b) < 1e-6, tostring(a) .. " ~= " .. tostring(b)) end

start() -- the shipped config
tick(); tick(); tick()
eq(data[LEVEL]["2"][K], 375); eq(data[LEVEL]["20"][K], 34500)
eq(data[STAFF].Stan.InventorySize, 9); eq(data[STAFF].John.InventorySize, 5); eq(data[STAFF].Stan.DailyWage, 170)
assert(math.type(data[STAFF].John.InventorySize) == "integer")
eq(data[STAFF].Kelly.LevelUnlocked, 1); eq(data[STAFF].Stan.LevelUnlocked, 3)
data[LEVEL] = nil; tick(); eq(data[LEVEL]["2"][K], 375) -- unloaded by the game
start({ EmployeeInventorySize = 0.01, LevelCost = "x" }); tick()
eq(data[STAFF].John.InventorySize, 1); eq(data[LEVEL]["2"][K], 500)
start({ EmployeeUnlockLevel = { kelly = 2, Stan = "x", John = 0 } }); tick()
eq(data[STAFF].Kelly.LevelUnlocked, 2); eq(data[STAFF].Stan.LevelUnlocked, 3); eq(data[STAFF].John.LevelUnlocked, 8)
start("bad"); assert(tick == nil)
missing = true; start(); for _ = 1, 50 do tick() end; assert(loads == 10, loads) -- gives up, no endless loading
realprint("OK")
