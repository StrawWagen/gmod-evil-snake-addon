AddCSLuaFile("shared.lua")
AddCSLuaFile("cl_init.lua")
include("shared.lua")
if not EvilSnake then return end

-- The snake's egg. Everything an egg does is in the base egg (gmod-evil-api, entities/evil_egg).
-- This is what makes it a snake's: a hard shell, 100 health, a snake that hatches coiled where the egg
-- lay, and broken open early, a stillborn snake that lies dead like any other snake corpse.

ENT.EggHealth = 100
ENT.ImpactDamage = 0.5 -- tough against shots, but still splits when slammed at 420
-- A hard shell: knocks and shots on it sound like this instead of flesh.
ENT.ShellSurface = "plastic_box"
ENT.KnockSounds = {
	"physics/plastic/plastic_box_impact_hard1.wav", "physics/plastic/plastic_box_impact_hard2.wav",
	"physics/plastic/plastic_box_impact_hard3.wav", "physics/plastic/plastic_box_impact_hard4.wav",
}

local STILLBORN_SIZE = 0.35 -- the dead snake inside, against a newly hatched one: thickness and length
local HATCH_FORCE = 5       -- tries for room before it hatches right where it lies anyway

function ENT:EggTime() return EvilSnake.Setting("egg_time") end
function ENT:AtCap() return EvilSnake.AtCap() end

-- Snakes crawl about their own eggs without knocking them down, hitboxes included.
function ENT:IsKin(ent)
	return ent.EvilHitboxOwner ~= nil or ent:GetClass() == "evil_snake"
end

-- A snake is long, so it wants room past the shell to come out into. Boxed in, it waits a little in
-- case the egg gets moved, then comes out where it lies regardless.
function ENT:HatchSpot(normal)
	local at = self:GetPos() + normal * (self.EggRest + 12)
	local room = util.TraceHull({
		start = at, endpos = at,
		mins = Vector(-12, -12, -12), maxs = Vector(12, 12, 12),
		mask = MASK_SOLID_BRUSHONLY,
	})
	if not room.StartSolid then return at end
	self.HatchTries = (self.HatchTries or 0) + 1
	if self.HatchTries < HATCH_FORCE then return nil end
	return self:WorldSpaceCenter()
end

function ENT:HatchOut(at)
	local snake = ents.Create("evil_snake")
	if not IsValid(snake) then return end
	-- Loose on the floor it comes out curled up right where the egg lay.
	snake:SetPos(self.Glued and at or self:GetPos())
	snake:SetAngles(Angle(0, math.Rand(0, 360), 0))
	snake.EggCoil = true
	-- The nest it came from, which it goes back to to lay its own. See Evil.Nest.
	snake.Home = self.NestPos or self:GetPos()
	snake:Spawn()
	snake:Activate()
	-- The hatched snake belongs to whoever placed the egg, by creator: undoable and cleaned up with
	-- their props, without touching the engine's owner field.
	local maker = self:GetCreator()
	if IsValid(maker) then
		snake:SetCreator(maker)
		maker:AddCleanup("npcs", snake)
	end
	return snake
end

-- What was growing inside: a small snake, already dead, curled up where the egg lay. Die() leaves it
-- lying as a corpse and removes it after the snake's corpse time, the same as a snake killed in a fight.
function ENT:BreakOut(pos, up)
	local dead = ents.Create("evil_snake")
	if not IsValid(dead) then return end
	dead:SetPos((self.Glued and pos or self:GetPos()) + up * 4)
	dead:SetAngles(Angle(0, math.Rand(0, 360), 0))
	dead.EggScale = STILLBORN_SIZE
	dead.EggCoil = true
	dead.Stillborn = true
	dead:Spawn()
	dead:Activate()
	timer.Simple(0, function()
		if IsValid(dead) and dead.Die and not dead.Dead then dead:Die(DamageInfo()) end
	end)
end
