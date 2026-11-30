-- Weapon module gadgets (Sami): the flamethrower, the rocket pod and the mini drone.
-- Designed in Blender (repo: loot-a-planet/module-gadgets/gadgets.py); the game builds the same shapes here out of
-- ordinary Parts (blocks, cylinders, balls). EditableMesh ran out of its memory budget, worst on phones.
-- Coordinates are Blender's: +Y = forward, +Z = up, in studs. Roblox gets (x, z, -y), so forward is -Z.
-- A = attachment points (nozzle, rocket tubes), same coordinates; D = optional direction for an attachment's UpVector.
local ModuleMeshes = {}

local COL = {
	gun = Color3.fromRGB(41, 43, 51),
	gun2 = Color3.fromRGB(71, 76, 87),
	steel = Color3.fromRGB(140, 145, 153),
	orange = Color3.fromRGB(242, 107, 20),
	hazard = Color3.fromRGB(250, 191, 26),
	black = Color3.fromRGB(15, 15, 18),
	red = Color3.fromRGB(217, 31, 26),
	glowO = Color3.fromRGB(255, 140, 38),
	cyan = Color3.fromRGB(77, 230, 255),
}
local GLOW = { glowO = true, cyan = true }
local METAL = { steel = true }

local function box(size, at, col, rx)
	return { "box", size, at, col, rx or 0 }
end
local function cylY(r, len, at, col, r2) -- along Y (forward); r at the back, r2 at the front
	return { "cyl", { at[1], at[2] - len / 2, at[3] }, { at[1], at[2] + len / 2, at[3] }, r, r2 or r, col }
end
local function cylZ(r, len, at, col, r2) -- upright
	return { "cyl", { at[1], at[2], at[3] - len / 2 }, { at[1], at[2], at[3] + len / 2 }, r, r2 or r, col }
end
local function sph(r, at, col, sz)
	return { "sph", at, r, col, sz or 1 }
end
local function torY(R, r, at, col)
	return { "tor", at, R, r, "Y", col }
end

local Defs = {}

-- held in the robot's right hand (or under a drone), pointing forward; origin = the clamp
do
	local p = {
		box({ 0.5, 0.7, 0.55 }, { 0, 0, 0 }, "gun"),
		box({ 0.62, 0.12, 0.62 }, { 0, -0.2, 0 }, "hazard"),
		box({ 0.62, 0.12, 0.62 }, { 0, 0.2, 0 }, "hazard"),
		box({ 0.58, 1.5, 0.6 }, { 0, 0.85, 0.05 }, "gun2"),
		box({ 0.64, 0.5, 0.18 }, { 0, 0.75, 0.42 }, "gun"),
		box({ 0.2, 0.35, 0.5 }, { 0, 0.55, -0.45 }, "gun", -15),
		box({ 0.6, 1.2, 0.06 }, { 0, 0.9, -0.22 }, "hazard"),
		cylY(0.3, 1.2, { 0, 0.65, -0.55 }, "orange"),
		cylY(0.32, 0.12, { 0, 0.08, -0.55 }, "gun"),
		cylY(0.32, 0.12, { 0, 1.22, -0.55 }, "gun"),
		torY(0.31, 0.03, { 0, 0.65, -0.55 }, "black"),
		cylZ(0.07, 0.6, { 0.32, 1.3, -0.25 }, "black"),
		cylY(0.13, 1.7, { 0, 2.3, 0.1 }, "steel"),
		cylY(0.24, 1.0, { 0, 1.95, 0.1 }, "gun"),
		cylY(0.23, 0.42, { 0, 3.25, 0.1 }, "gun"),
		cylY(0.27, 0.1, { 0, 3.42, 0.1 }, "gun"),
		cylY(0.2, 0.04, { 0, 3.48, 0.1 }, "glowO"),
		cylY(0.04, 0.3, { 0, 3.2, -0.13 }, "steel"),
		sph(0.07, { 0, 3.36, -0.13 }, "glowO"),
	}
	for i = 0, 3 do
		table.insert(p, torY(0.245, 0.035, { 0, 1.6 + i * 0.24, 0.1 }, "black"))
	end
	Defs.Flamethrower = { Parts = p, A = { Nozzle = { 0, 3.5, 0.1 }, Pilot = { 0, 3.38, -0.13 } } }
end

-- (Sami: replaces the right shoulder piece) a compact launcher: a post that sinks into the shoulder, a housing and
-- six tubes facing forward with the red rocket tips showing. origin = where the post meets the shoulder top
do
	local p = {
		cylZ(0.26, 0.7, { 0, 0, -0.15 }, "gun"), -- post, mostly inside the shoulder
		box({ 0.95, 0.85, 0.12 }, { 0, 0, 0.26 }, "gun"), -- base plate
		box({ 1.3, 1.1, 0.8 }, { 0, 0, 0.72 }, "gun2"), -- housing
		box({ 1.34, 0.12, 0.84 }, { 0, -0.42, 0.72 }, "hazard"),
		box({ 0.08, 0.95, 0.66 }, { 0.68, 0.02, 0.72 }, "gun"),
		box({ 0.08, 0.95, 0.66 }, { -0.68, 0.02, 0.72 }, "gun"),
		box({ 1.1, 0.9, 0.06 }, { 0, 0, 1.14 }, "gun"), -- top plate
		box({ 0.32, 0.08, 0.05 }, { 0.38, -0.2, 1.18 }, "glowO"), -- status light
		box({ 1.2, 0.04, 0.72 }, { 0, 0.55, 0.72 }, "black"), -- front face
	}
	local A, D = { Top = { 0, 0, 1.2 } }, {}
	local n = 0
	for row = 0, 1 do
		for col = 0, 2 do
			local x, z = -0.38 + col * 0.38, 0.92 - row * 0.38
			table.insert(p, cylY(0.16, 0.22, { x, 0.62, z }, "gun"))
			table.insert(p, cylY(0.125, 0.03, { x, 0.72, z }, "black"))
			table.insert(p, sph(0.1, { x, 0.71, z }, "red"))
			n += 1
			A["Tube" .. n] = { x, 0.75, z }
			D["Tube" .. n] = { 0, 0.85, 0.5 } -- forward and a little up
		end
	end
	Defs.RocketPod = { Parts = p, A = A, D = D }
end

-- one mini drone, about 1 stud across, facing forward
do
	local p = {
		sph(0.32, { 0, 0, 0 }, "gun2", 0.62),
		sph(0.15, { 0, 0.25, 0.03 }, "cyan"),
		box({ 0.7, 0.1, 0.05 }, { 0, 0, -0.2 }, "hazard"),
	}
	for k = 0, 3 do
		local a = k * math.pi / 2 + math.pi / 4
		local x, y = math.cos(a) * 0.5, math.sin(a) * 0.5
		table.insert(p, { "cyl", { 0, 0, 0.03 }, { x, y, 0.03 }, 0.035, 0.035, "gun" })
		table.insert(p, cylZ(0.19, 0.03, { x, y, 0.1 }, "cyan"))
		table.insert(p, cylZ(0.05, 0.08, { x, y, 0.07 }, "gun"))
	end
	Defs.MiniDrone = { Parts = p, A = { Eye = { 0, 0.4, 0.03 } } }
end

-- Blender (x, y, z) -> Roblox
local function V(x, y, z)
	return Vector3.new(x, z, -y)
end
local function Vt(t)
	return V(t[1], t[2], t[3])
end

-- a CFrame at pos whose X axis runs along dir (a Cylinder part's axis)
local function alongX(pos, dir)
	local side = math.abs(dir.Y) < 0.9 and Vector3.yAxis or Vector3.zAxis
	local up = dir:Cross(side).Unit
	return CFrame.fromMatrix(pos, dir, up)
end

local function newPart(cname, shape, size, cf)
	local p = Instance.new("Part")
	p.Shape = shape
	p.Size = size
	p.CFrame = cf
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Color = COL[cname] or COL.gun
	p.Material = GLOW[cname] and Enum.Material.Neon or METAL[cname] and Enum.Material.Metal or Enum.Material.SmoothPlastic
	p.Name = cname
	p:SetAttribute("Col", cname)
	return p
end

local function buildPart(pr)
	local kind = pr[1]
	if kind == "box" then
		local s = pr[2]
		local size = Vector3.new(s[1], s[3], s[2])
		return newPart(pr[4], Enum.PartType.Block, size, CFrame.new(Vt(pr[3])) * CFrame.Angles(math.rad(pr[5]), 0, 0))
	elseif kind == "cyl" then
		local a, b = Vt(pr[2]), Vt(pr[3])
		local len = (b - a).Magnitude
		local r1, r2 = pr[4], pr[5]
		local dir = (b - a).Unit
		if r2 < 0.01 or r1 < 0.01 then -- a cone: a ball does it at this size
			local r = math.max(r1, r2)
			local at = r1 > r2 and a + dir * len * 0.3 or b - dir * len * 0.3
			return newPart(pr[6], Enum.PartType.Ball, Vector3.one * r * 1.6, CFrame.new(at))
		end
		local r = (r1 + r2) / 2
		return newPart(pr[6], Enum.PartType.Cylinder, Vector3.new(len, r * 2, r * 2), alongX((a + b) / 2, dir))
	elseif kind == "sph" then
		local r, sz = pr[3], pr[5]
		if math.abs(sz - 1) < 0.01 then
			return newPart(pr[4], Enum.PartType.Ball, Vector3.one * r * 2, CFrame.new(Vt(pr[2])))
		end
		local p = newPart(pr[4], Enum.PartType.Block, Vector3.new(r * 2, r * 2 * sz, r * 2), CFrame.new(Vt(pr[2])))
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType = Enum.MeshType.Sphere
		mesh.Parent = p
		return p
	elseif kind == "tor" then
		local R, r = pr[3], pr[4]
		local axis = pr[5] == "Y" and Vector3.new(0, 0, -1) or Vector3.yAxis
		return newPart(pr[6], Enum.PartType.Cylinder, Vector3.new(r * 2, (R + r) * 2, (R + r) * 2), alongX(Vt(pr[2]), axis))
	end
	return nil
end

local cache = {}

-- a ready-to-place Model of the gadget (a clone of a cached template), or nil for an unknown name.
-- Its pivot is the gadget's origin, facing forward (-Z). Root has the attachments named like Defs[name].A.
-- pal = optional colours by name (gun, gun2, hazard, glowO, cyan) so the gadget wears the robot's own paint.
-- Every part has its colour name in the "Col" attribute.
function ModuleMeshes.Get(name, pal)
	local def = Defs[name]
	if not def then
		return nil
	end
	if not cache[name] then
		local model = Instance.new("Model")
		model.Name = "Gadget" .. name
		local root = Instance.new("Part")
		root.Name = "Root"
		root.Size = Vector3.one * 0.1
		root.Transparency = 1
		root.Anchored = true
		root.CanCollide = false
		root.CanQuery = false
		root.CanTouch = false
		root.CFrame = CFrame.new()
		root.Parent = model
		model.PrimaryPart = root
		for _, pr in ipairs(def.Parts) do
			local p = buildPart(pr)
			if p then
				p.Parent = model
			end
		end
		for an, pos in pairs(def.A) do
			local att = Instance.new("Attachment")
			att.Name = an
			local d = def.D and def.D[an]
			if d then
				local dir = Vt(d).Unit
				att.CFrame = CFrame.fromMatrix(Vt(pos), Vector3.xAxis, dir)
			else
				att.Position = Vt(pos)
			end
			att.Parent = root
		end
		cache[name] = model
	end
	local m = cache[name]:Clone()
	if pal then
		for _, mp in ipairs(m:GetChildren()) do
			local c = mp:GetAttribute("Col")
			if c and pal[c] then
				mp.Color = pal[c]
			end
		end
	end
	return m
end

function ModuleMeshes.Defs()
	return Defs
end

return ModuleMeshes
