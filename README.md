# RemoteRateLimit

A tiny per-player rate limiter for Roblox RemoteEvents and RemoteFunctions.

Exploiters can fire remotes thousands of times a second. This module uses a token bucket so each player gets a short burst of calls, then a steady refill. Calls over the limit are dropped before your handler runs.

## Install

Copy `src/init.luau` into a ModuleScript named `RemoteRateLimit` in `ServerScriptService` or `ReplicatedStorage`.

## Usage

```lua
local RemoteRateLimit = require(game.ServerScriptService.RemoteRateLimit)

-- 5 calls in a burst, then 2 per second after that
local limiter = RemoteRateLimit.new(5, 2)

local remote = game.ReplicatedStorage.BuyItem

remote.OnServerEvent:Connect(limiter:Wrap(function(player, itemId)
	print(player.Name, "bought", itemId)
end))
```

You can also check manually:

```lua
remote.OnServerEvent:Connect(function(player, ...)
	if not limiter:Check(player) then
		warn(player.Name, "is sending too many requests")
		return
	end
	-- handle the request
end)
```

## API

| Method | What it does |
| --- | --- |
| `RemoteRateLimit.new(capacity, refillPerSecond)` | Creates a limiter |
| `limiter:Check(player)` | Returns `true` if the call is allowed |
| `limiter:Wrap(callback)` | Returns a handler that only runs when allowed |
| `limiter:Reset(player)` | Refills a player's bucket |
| `limiter:Destroy()` | Disconnects events and clears state |

Player data is cleaned up automatically when a player leaves.

## License

MIT
