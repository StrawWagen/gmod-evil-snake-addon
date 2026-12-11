-- The snake's egg, on the evil base egg (gmod-evil-api, entities/evil_egg), which does everything an
-- egg does. init.lua here is what makes it a snake's.
ENT.Type = "anim"
ENT.Base = "evil_egg"
ENT.PrintName = "Evil Snake Egg"
ENT.Category = "Syhgma's Evil Entities"
ENT.Spawnable = EvilSnake ~= nil

-- The bigger hunter sphere at its own size. Its radius is EvilSnake.EGG_RADIUS, in evil_snake/sh_settings.lua,
-- where the snake laying it reads it too.
ENT.Model = "models/hunter/misc/sphere1x1.mdl"
ENT.EggRest = EvilSnake and EvilSnake.EGG_RADIUS or 24
ENT.Blood = BLOOD_COLOR_YELLOW

-- A leathery egg, bone with a bruise of purple: the PHX egg's own texture and relief, a dull sheen, and
-- the snake's own markings showing faintly through (set in cl_init.lua, from the snake's skin).
ENT.ShellBase = "phoenix_storms/egg"
ENT.ShellBump = "phoenix_storms/egg_bump"
ENT.ShellTint = Vector(0.78, 0.66, 0.84)
ENT.ShellShine = 2
ENT.ShellShineBoost = 0.5
ENT.ShellDetailBlend = 0.35
