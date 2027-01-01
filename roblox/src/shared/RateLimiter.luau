--!strict
-- Balde de fichas: permite rafagas de `burst` y `rate` pedidos por segundo.
local RateLimiter = {}
RateLimiter.__index = RateLimiter

function RateLimiter.new(rate: number, burst: number, clock: () -> number)
	return setmetatable({ rate = rate, burst = burst, clock = clock, buckets = {} :: { [any]: any } }, RateLimiter)
end

function RateLimiter.allow(self: any, key: any): boolean
	local now = self.clock()
	local bucket = self.buckets[key]
	if not bucket then
		bucket = { tokens = self.burst, at = now }
		self.buckets[key] = bucket
	end
	bucket.tokens = math.min(self.burst, bucket.tokens + (now - bucket.at) * self.rate)
	bucket.at = now
	if bucket.tokens < 1 then
		return false
	end
	bucket.tokens -= 1
	return true
end

function RateLimiter.forget(self: any, key: any)
	self.buckets[key] = nil
end

return RateLimiter
