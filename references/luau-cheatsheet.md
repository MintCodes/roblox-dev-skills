# Luau Cheatsheet

The Luau you will actually write every day in Roblox. Luau is Roblox's
typed, gradually-typed descendant of Lua 5.1 — mostly Lua, plus types,
string interpolation, `continue`, compound assignment, and a modern
standard library. Official language site: https://luau.org ·
Roblox scripting docs: https://create.roblox.com/docs/scripting

## Variables, types, comments

```lua
--!strict  -- top of file: strict type checking (use it)

local coins: number = 100
local name: string = "Justas"
local alive: boolean = true
local maybe: string? = nil          -- optional type
local anything: any = workspace     -- escape hatch, avoid
local CONSTANT = 42                 -- convention: SCREAMING = constant

--[[ block comment ]]
coins += 5        -- compound assignment (+= -= *= /= //= %= ^= ..=)
coins //= 2       -- floor division assignment
```

## Strings

```lua
local msg = `Coins: {coins}`            -- interpolation (backticks)
local joined = "a" .. "b"               -- concatenation
#msg                                    -- length
string.format("%d coins", coins)
string.upper("hi")  string.lower("HI")
string.split("a,b,c", ",")              -- -> {"a","b","c"}
string.find("hello", "ell")             -- -> 2, 4
string.sub("hello", 2, 4)               -- -> "ell"
string.gsub("aaa", "a", "b")            -- -> "bbb", 3
tonumber("42")  tostring(42)
```

## Tables (arrays + dictionaries)

```lua
local fruits = { "apple", "pear" }              -- array, 1-indexed!
table.insert(fruits, "plum")
table.remove(fruits, 1)
#fruits                                          -- length (arrays only)
table.find(fruits, "pear")                       -- index or nil
table.sort(fruits)
table.concat(fruits, ", ")

local player = { Name = "Ana", Level = 3 }       -- dictionary
player.Level += 1
player.Title = "Pro"                             -- add key

for i, fruit in fruits do print(i, fruit) end    -- generalized iteration
for key, value in player do print(key, value) end
for i = 1, 10, 2 do print(i) end                 -- numeric for (step 2)
for i = 10, 1, -1 do print(i) end                -- countdown

type PlayerData = { Coins: number, Level: number }   -- type alias
local data: PlayerData = { Coins = 0, Level = 1 }
```

Gotchas: arrays start at **1**. `#` is unreliable on tables with nil
holes or dictionary keys. Tables are passed by reference — assigning
`local b = a` shares the same table; use `table.clone(a)` for a copy
(shallow).

## Functions

```lua
local function add(a: number, b: number): number
	return a + b
end

local function greet(name: string?): string
	return `Hi {name or "stranger"}`
end

local function sum(...: number): number   -- variadic
	local total = 0
	for _, n in { ... } do total += n end
	return total
end

-- Multiple returns
local function divmod(a: number, b: number): (number, number)
	return a // b, a % b
end
local q, r = divmod(10, 3)
```

## Control flow

```lua
if coins >= 100 then
	print("rich")
elseif coins > 0 then
	print("some")
else
	print("broke")
end

while coins > 0 do coins -= 1 end
repeat coins += 1 until coins >= 10

for _, part in workspace:GetChildren() do
	if not part:IsA("BasePart") then
		continue          -- Luau has continue (Lua doesn't)
	end
	print(part.Name)
end

local label = if coins > 0 then "has coins" else "broke"  -- if-expression
```

Truthiness: only `nil` and `false` are falsy. **`0` and `""` are
truthy** — this bites everyone once.

## Roblox essentials

```lua
local Players = game:GetService("Players")       -- always GetService
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local part = workspace:WaitForChild("Spawn")     -- yield until exists
local maybePart = workspace:FindFirstChild("Nope")  -- nil if missing

part:IsA("BasePart")
part:GetAttribute("Health")      part:SetAttribute("Health", 50)
part.Touched:Connect(function(hit) end)          -- events
local conn = part.Touched:Connect(handler)
conn:Disconnect()                                -- clean up!

Instance.new("Part")             -- create; set Parent LAST
local p = Instance.new("Part")
p.Size = Vector3.new(4, 1, 2)
p.Position = Vector3.new(0, 5, 0)
p.Anchored = true
p.Parent = workspace

task.wait(1)                     -- modern wait (not wait())
task.spawn(function() end)       -- run in new thread
task.delay(2, function() end)    -- run later
task.defer(function() end)       -- run at end of frame

print()  warn()                  -- warn = yellow, for problems
error("something broke")         -- throw
local ok, err = pcall(function()  -- catch errors (DataStores!)
	return riskyCall()
end)
```

## Common datatypes

```lua
Vector3.new(1, 2, 3)        -- position/size; .Magnitude, .Unit
CFrame.new(0, 5, 0)         -- position + rotation; CFrame.lookAt(a, b)
Color3.fromRGB(255, 201, 60)   Color3.fromHex("#FFC93C")
UDim2.fromScale(0.5, 0.5)      -- UI size/position (Scale, Offset)
UDim2.new(0.5, 0, 0.5, 0)
Enum.Material.Neon          -- enums
BrickColor.new("Bright red")
Random.new():NextInteger(1, 100)
math.clamp(x, 0, 100)  math.floor(3.7)  math.round(3.5)
math.random(1, 10)     -- prefer Random.new() for games
os.time()  os.clock()  tick() -- tick() is legacy; prefer os.clock()
```

## Modules

```lua
-- ModuleScript (Shared/Coins.luau)
local Coins = {}
function Coins.add(player: Player, amount: number) end
return Coins

-- Using it
local Coins = require(ReplicatedStorage.Shared.Coins)
Coins.add(player, 10)
```

One module = one job. Server code in `ServerScriptService`, client in
`StarterPlayerScripts`, shared in `ReplicatedStorage`. Never put
secrets or authoritative logic in shared/client code — exploiters can
read and run anything on the client.

## Types worth using

```lua
type Callback = (player: Player) -> ()
type Result = { ok: true, value: number } | { ok: false, error: string }
local list: { string } = {}
local map: { [string]: number } = {}
local fn: ((number) -> string)? = nil
export type PlayerData = { Coins: number }  -- export from a module
```

Turn on `--!strict`, run luau-lsp in your editor, and let the type
checker catch typos before players do.

## Performance habits

- Cache `GetService` and frequently used instances at the top.
- Events/signals over `while true do task.wait()` polling loops.
- Disconnect connections and destroy instances you create (Trove-style
  cleanup) — leaks grow memory until the server dies.
- Don't create instances in tight loops; clone templates.
- `math`/`string`/`table` library calls beat hand-rolled loops.
- Profile before optimising: Studio MicroProfiler + Developer Console
  (F9 in-game) show where time actually goes.

## Classic mistakes

| Mistake | Fix |
|---|---|
| `wait()` / `spawn()` / `delay()` | `task.wait` / `task.spawn` / `task.delay` |
| Indexing arrays from 0 | Luau arrays start at 1 |
| `if x == nil or x == false` everywhere | `if not x then` |
| Trusting client-sent values | Validate on server (see remote-events cheatsheet) |
| Setting `Parent` first on `Instance.new` | Set properties, parent last |
| `game.Workspace` / `game.Players` | `workspace` / `game:GetService("Players")` |
| Yielding in a RemoteFunction handler forever | Client hangs; always return |
| Comparing floats with `==` | `math.abs(a - b) < 0.001` |
