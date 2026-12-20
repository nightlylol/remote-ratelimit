-- RemoteRateLimit
-- Per-player token-bucket rate limiter for RemoteEvents and RemoteFunctions.
-- Stops exploiters and laggy clients from spamming your server handlers.

local Players = game:GetService("Players")

local RateLimiter = {}
RateLimiter.__index = RateLimiter

--[[
	Creates a new limiter.
	capacity: how many calls a player can make in a burst.
	refillPerSecond: how many calls per second they get back over time.
]]
function RateLimiter.new(capacity: number, refillPerSecond: number)
	assert(type(capacity) == "number" and capacity > 0, "capacity must be a positive number")
	assert(type(refillPerSecond) == "number" and refillPerSecond > 0, "refillPerSecond must be a positive number")

	local self = setmetatable({
		_capacity = capacity,
		_refillPerSecond = refillPerSecond,
		_buckets = {},
		_connection = nil,
	}, RateLimiter)

	-- Clean up when players leave so the table doesn't grow forever.
	self._connection = Players.PlayerRemoving:Connect(function(player)
		self._buckets[player] = nil
	end)

	return self
end

-- Returns true if the player is allowed to make this call, false if they are over the limit.
function RateLimiter:Check(player: Player): boolean
	local now = os.clock()
	local bucket = self._buckets[player]

	if not bucket then
		bucket = { tokens = self._capacity, last = now }
		self._buckets[player] = bucket
	end

	local elapsed = now - bucket.last
	bucket.tokens = math.min(self._capacity, bucket.tokens + elapsed * self._refillPerSecond)
	bucket.last = now

	if bucket.tokens >= 1 then
		bucket.tokens -= 1
		return true
	end

	return false
end

-- Wraps a handler so it only runs when the player is under the limit.
-- Works with RemoteEvent.OnServerEvent and RemoteFunction.OnServerInvoke.
function RateLimiter:Wrap(callback: (Player, ...any) -> ...any)
	return function(player: Player, ...)
		if self:Check(player) then
			return callback(player, ...)
		end
		return nil
	end
end

-- Gives a player a full bucket again.
function RateLimiter:Reset(player: Player)
	self._buckets[player] = nil
end

-- Disconnects events and clears all state.
function RateLimiter:Destroy()
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
	table.clear(self._buckets)
end

return RateLimiter
