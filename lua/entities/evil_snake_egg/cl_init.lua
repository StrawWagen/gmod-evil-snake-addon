include("shared.lua")

-- The snake's skin, already painted by evil_snake/cl_skin.lua, as the shell's detail: its markings for free.
local skin = EvilSnake and EvilSnake.SkinMaterial
if skin then ENT.ShellDetail = skin:GetTexture("$basetexture"):GetName() end
