-- Run from the project folder: lua tools/test_dev.lua
local tick; function LoopInGameThreadWithDelay(_, f) tick = f end
local function go(code) local f=assert(io.open("CureDev/run.lua","w")); f:write(code); f:close(); tick()
  f=assert(io.open("CureDev/out.txt")); local t=f:read("a"); f:close(); os.remove("CureDev/out.txt")
  assert(not io.open("CureDev/run.lua"),"run.lua not removed"); return t end
dofile("CureDev/Scripts/main.lua"); tick()
assert(go("local w=...; w('a',1)")=="a\t1\nDONE\n")
assert(go("error('x')"):find("ERROR")); assert(go("(("):find("SYNTAX")); print("OK")
