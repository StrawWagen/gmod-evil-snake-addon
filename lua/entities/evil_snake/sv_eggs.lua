-- Laying. A snake that has finished digesting someone carries one egg until it lays it, and laying uses
-- the meal up, so it has to digest someone else before it lays again.
--
-- Where it lays, and how its young come back to lay there too, is the nest library in the evil base
-- (gmod-evil-api, evil_api/sv_nest.lua), shared with the crawler. What's here is the snake's own: when
-- it is too busy to go laying, and how it crawls to a nest. EggSeek runs from Decide.

local Setting = EvilSnake.Setting

-- evil_snake_debug_eggs turns on the checks and their world drawings.
CreateConVar("evil_snake_debug_eggs", "0", 0, "Reports every egg-laying check with its numbers and thresholds. The world drawings need developer 1 on the client")

-- Eggs already in the world count against the cap too, so a pile of eggs cannot
-- keep growing while hatching waits for room.
local function Eggs()
	local n = 0
	for _, egg in ipairs(ents.FindByClass("evil_snake_egg")) do
		if not egg.Broken and not egg.Hatched then n = n + 1 end
	end
	return n
end

-- Why a snake with an egg can't go laying right now, or nil when it can. At the cap it keeps the egg
-- and lays once there is room again.
local function Busy()
	if Setting("wander") == 0 then return "not wandering" end
	local cap = Setting("egg_cap")
	if cap > 0 and EvilSnake.Population() + Eggs() >= cap then return "at the cap" end
end

Evil.Nest.Install(ENT, {
	radius = EvilSnake.EGG_RADIUS,
	egg = "evil_snake_egg",
	debug = "evil_snake_debug_eggs",
	Enabled = function() return Setting("eggs") > 0 end,
	-- Laid from the head, which lies on the surface it crawls over.
	Pose = function(snake) return snake.Chain.x[1], snake.Chain.up, 0 end,
	Busy = Busy,
	-- Crawls at it like at prey, climbing when it is up a wall and dropping when it is below.
	Walk = function(snake, pos, c, head)
		local to = pos - head
		local r = snake:Radius()
		if to.z > r then c.climb = 1 elseif to.z < -r then c.climb = -1 end
		EvilSnake.Chain.Drive(c, math.deg(math.atan2(to.y, to.x)), Setting("wander_speed") * snake.Sharp.speed, pos)
	end,
})

-- The snake lays as it crawls past a good spot from Decide, through EggSeek, where the crawler does
-- it from Think.
local Seek = ENT.EggSeek
function ENT:EggSeek(now, c, head)
	self:EggCheck(now)
	return Seek(self, now, c, head)
end
