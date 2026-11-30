-- Weapon module gadgets (Sami): the flamethrower, the shoulder rocket pod, the drone dock and the mini drone.
-- Designed in Blender (repo: loot-a-planet/module-gadgets/gadgets.py has the same parts list and preview renders);
-- the game builds the same shapes here with EditableMesh, one MeshPart per gadget (plus a Neon one for the glowing bits).
-- Coordinates are Blender's: +Y = forward, +Z = up, in studs. Roblox gets (x, z, -y), so forward is -Z.
-- A = attachment points (nozzle, rocket tubes, landing pad), same coordinates.
local AssetService = game:GetService("AssetService")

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

local function box(size, at, col, rx)
	return { "box", size, at, col, rx or 0 }
end
local function cylY(r, len, at, col, n, r2) -- along Y (forward); r at the back, r2 at the front
	return { "cyl", { at[1], at[2] - len / 2, at[3] }, { at[1], at[2] + len / 2, at[3] }, r, r2 or r, n or 10, col }
end
local function cylZ(r, len, at, col, n, r2) -- upright; r at the bottom, r2 at the top
	return { "cyl", { at[1], at[2], at[3] - len / 2 }, { at[1], at[2], at[3] + len / 2 }, r, r2 or r, n or 10, col }
end
local function sph(r, at, col, sz)
	return { "sph", at, r, col, sz or 1 }
end
local function torY(R, r, at, col)
	return { "tor", at, R, r, "Y", col }
end
local function torZ(R, r, at, col)
	return { "tor", at, R, r, "Z", col }
end

local Defs = {}

-- held on the robot's arm, pointing forward; origin = the arm clamp
do
	local p = {
		box({ 0.5, 0.7, 0.55 }, { 0, 0, 0 }, "gun"),
		box({ 0.62, 0.12, 0.62 }, { 0, -0.2, 0 }, "hazard"),
		box({ 0.62, 0.12, 0.62 }, { 0, 0.2, 0 }, "hazard"),
		box({ 0.58, 1.5, 0.6 }, { 0, 0.85, 0.05 }, "gun2"),
		box({ 0.64, 0.5, 0.18 }, { 0, 0.75, 0.42 }, "gun"),
		box({ 0.2, 0.35, 0.5 }, { 0, 0.55, -0.45 }, "gun", -15),
		box({ 0.6, 1.2, 0.06 }, { 0, 0.9, -0.22 }, "hazard"),
		cylY(0.3, 1.2, { 0, 0.65, -0.55 }, "orange", 12),
		cylY(0.32, 0.12, { 0, 0.08, -0.55 }, "gun", 12),
		cylY(0.32, 0.12, { 0, 1.22, -0.55 }, "gun", 12),
		torY(0.31, 0.03, { 0, 0.65, -0.55 }, "black"),
		cylZ(0.07, 0.6, { 0.32, 1.3, -0.25 }, "black", 6),
		cylY(0.13, 1.7, { 0, 2.3, 0.1 }, "steel", 10),
		cylY(0.24, 1.0, { 0, 1.95, 0.1 }, "gun", 10),
		cylY(0.17, 0.42, { 0, 3.25, 0.1 }, "gun", 12, 0.29),
		cylY(0.22, 0.04, { 0, 3.47, 0.1 }, "glowO", 12),
		cylY(0.04, 0.3, { 0, 3.2, -0.13 }, "steel", 6),
		sph(0.07, { 0, 3.36, -0.13 }, "glowO"),
	}
	for i = 0, 3 do
		table.insert(p, torY(0.245, 0.035, { 0, 1.6 + i * 0.24, 0.1 }, "black"))
	end
	Defs.Flamethrower = { Parts = p, A = { Nozzle = { 0, 3.5, 0.1 }, Pilot = { 0, 3.38, -0.13 } } }
end

-- sits on the robot's shoulder; tubes point up, rockets leave from the top. origin = bottom of the mount
do
	local p = {
		box({ 0.5, 0.5, 0.35 }, { 0, 0, 0.17 }, "gun"),
		box({ 0.25, 0.35, 0.4 }, { 0, 0, 0.5 }, "gun2"),
		box({ 1.5, 1.05, 1.25 }, { 0, 0, 1.25 }, "gun2"),
		box({ 1.56, 1.1, 0.16 }, { 0, 0, 0.75 }, "hazard"),
		box({ 0.08, 0.9, 1.0 }, { 0.79, 0, 1.3 }, "gun"),
		box({ 0.08, 0.9, 1.0 }, { -0.79, 0, 1.3 }, "gun"),
		box({ 0.5, 0.12, 0.12 }, { 0, 0.55, 1.55 }, "glowO"),
	}
	for i = 0, 4 do
		table.insert(p, box({ 0.12, 1.12, 0.17 }, { -0.6 + i * 0.3, 0, 0.75 }, "black"))
	end
	local A = { Top = { 0, 0, 2.2 } }
	local n = 0
	for row = 0, 1 do
		for col = 0, 2 do
			local x, y = -0.45 + col * 0.45, -0.22 + row * 0.44
			table.insert(p, cylZ(0.18, 0.2, { x, y, 1.92 }, "gun", 10))
			table.insert(p, cylZ(0.14, 0.05, { x, y, 2.02 }, "black", 10))
			table.insert(p, cylZ(0.09, 0.14, { x, y, 2.02 }, "red", 8, 0))
			n += 1
			A["Tube" .. n] = { x, y, 2.15 }
		end
	end
	Defs.RocketPod = { Parts = p, A = A }
end

-- sits on top of a drone; the mini drones lift off the glowing pad. origin = bottom centre
do
	local p = {
		cylZ(1.0, 0.55, { 0, 0, 0.28 }, "gun2", 6),
		cylZ(1.05, 0.12, { 0, 0, 0.12 }, "hazard", 6),
		cylZ(0.62, 0.06, { 0, 0, 0.57 }, "cyan", 16),
		torZ(0.68, 0.08, { 0, 0, 0.58 }, "gun"),
	}
	for i = 0, 5 do
		local a = i * math.pi / 3 + math.pi / 6
		table.insert(p, box({ 0.18, 0.18, 0.35 }, { math.cos(a) * 0.86, math.sin(a) * 0.86, 0.7 }, "gun"))
	end
	for i = 0, 2 do
		local a = i * 2 * math.pi / 3
		table.insert(p, sph(0.07, { math.cos(a) * 0.96, math.sin(a) * 0.96, 0.32 }, "cyan"))
	end
	Defs.Dock = { Parts = p, A = { Pad = { 0, 0, 0.75 } } }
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
		table.insert(p, { "cyl", { 0, 0, 0.03 }, { x, y, 0.03 }, 0.035, 0.035, 6, "gun" })
		table.insert(p, cylZ(0.19, 0.03, { x, y, 0.1 }, "cyan", 12))
		table.insert(p, cylZ(0.05, 0.08, { x, y, 0.07 }, "gun", 6))
	end
	Defs.MiniDrone = { Parts = p, A = { Eye = { 0, 0.4, 0.03 } } }
end

-- Blender (x, y, z) -> Roblox
local function V(x, y, z)
	return Vector3.new(x, z, -y)
end

-- one EditableMesh from a list of parts; returns nil when nothing in it
local function build(parts, wantGlow)
	local em = AssetService:CreateEditableMesh()
	local cols = {}
	local any = false
	local function colorId(name)
		if not cols[name] then
			cols[name] = em:AddColor(COL[name] or COL.gun, 1)
		end
		return cols[name]
	end
	-- a triangle with its own normals (round parts shade smooth, boxes stay crisp). It is turned to face
	-- the way its normals point (FRONT flips that if the engine's winding is the other way round)
	local FRONT = 1
	local function tri(c, a, b, d, na, nb, nd)
		local cr = (b - a):Cross(d - a)
		if cr.Magnitude < 1e-7 then
			return
		end
		if cr:Dot(na + nb + nd) * FRONT < 0 then
			b, d, nb, nd = d, b, nd, nb
		end
		local va, vb, vd = em:AddVertex(a), em:AddVertex(b), em:AddVertex(d)
		local f = em:AddTriangle(va, vb, vd)
		em:SetFaceColors(f, { c, c, c })
		em:SetFaceNormals(f, { em:AddNormal(na), em:AddNormal(nb), em:AddNormal(nd) })
		any = true
	end
	local function quad(c, a, b, d, e, na, nb, nd, ne)
		tri(c, a, b, d, na, nb, nd)
		tri(c, a, d, e, na, nd, ne)
	end
	for _, pr in ipairs(parts) do
		local kind = pr[1]
		local cname = kind == "box" and pr[4] or kind == "cyl" and pr[7] or kind == "sph" and pr[4] or pr[6]
		if (GLOW[cname] == true) == wantGlow then
			local c = colorId(cname)
			if kind == "box" then
				local s, at, rx = pr[2], pr[3], math.rad(pr[5])
				local cf = CFrame.new(V(at[1], at[2], at[3])) * CFrame.Angles(rx, 0, 0)
				local h = V(s[1] / 2, s[2] / 2, s[3] / 2)
				h = Vector3.new(math.abs(h.X), math.abs(h.Y), math.abs(h.Z))
				-- six faces (tri() turns each to face outwards)
				local faces = {
					{ Vector3.xAxis, Vector3.yAxis, Vector3.zAxis },
					{ -Vector3.xAxis, Vector3.yAxis, -Vector3.zAxis },
					{ Vector3.yAxis, Vector3.zAxis, Vector3.xAxis },
					{ -Vector3.yAxis, Vector3.zAxis, -Vector3.xAxis },
					{ Vector3.zAxis, Vector3.xAxis, Vector3.yAxis },
					{ -Vector3.zAxis, Vector3.xAxis, -Vector3.yAxis },
				}
				for _, fc in ipairs(faces) do
					local n, u, v = fc[1], fc[2], fc[3]
					local o = n * h
					local uu, vv = u * h, v * h
					local p1 = cf * (o - uu - vv)
					local p2 = cf * (o + uu - vv)
					local p3 = cf * (o + uu + vv)
					local p4 = cf * (o - uu + vv)
					local wn = cf:VectorToWorldSpace(n)
					quad(c, p1, p2, p3, p4, wn, wn, wn, wn)
				end
			elseif kind == "cyl" then
				local a, b = V(pr[2][1], pr[2][2], pr[2][3]), V(pr[3][1], pr[3][2], pr[3][3])
				local r1, r2, n = pr[4], pr[5], pr[6]
				local axis = (b - a).Unit
				local side = math.abs(axis.Y) < 0.9 and Vector3.yAxis or Vector3.xAxis
				local u = axis:Cross(side).Unit
				local v = axis:Cross(u).Unit
				local len = (b - a).Magnitude
				local slope = (r1 - r2) / len
				local ring1, ring2, norms = {}, {}, {}
				for i = 0, n - 1 do
					local t = i / n * math.pi * 2
					local d = u * math.cos(t) + v * math.sin(t)
					ring1[i] = a + d * r1
					ring2[i] = b + d * r2
					norms[i] = (d + axis * slope).Unit
				end
				for i = 0, n - 1 do
					local j = (i + 1) % n
					local p1, p2, p3, p4 = ring1[i], ring1[j], ring2[j], ring2[i]
					local n1, n2 = norms[i], norms[j]
					quad(c, p1, p2, p3, p4, n1, n2, n2, n1)
					if r1 > 0.001 then -- caps
						tri(c, a, p1, p2, -axis, -axis, -axis)
					end
					if r2 > 0.001 then
						tri(c, b, p3, p4, axis, axis, axis)
					end
				end
			elseif kind == "sph" then
				local at, r, sz = V(pr[2][1], pr[2][2], pr[2][3]), pr[3], pr[5]
				local seg, rings = 10, 6
				local function pt(i, j)
					local th = j / rings * math.pi
					local ph = i / seg * math.pi * 2
					local d = Vector3.new(math.sin(th) * math.cos(ph), math.cos(th), math.sin(th) * math.sin(ph))
					return at + Vector3.new(d.X * r, d.Y * r * sz, d.Z * r), Vector3.new(d.X, d.Y / sz, d.Z).Unit
				end
				for j = 0, rings - 1 do
					for i = 0, seg - 1 do
						local p1, n1 = pt(i, j)
						local p2, n2 = pt(i + 1, j)
						local p3, n3 = pt(i + 1, j + 1)
						local p4, n4 = pt(i, j + 1)
						quad(c, p1, p2, p3, p4, n1, n2, n3, n4)
					end
				end
			elseif kind == "tor" then
				local at, R, r = V(pr[2][1], pr[2][2], pr[2][3]), pr[3], pr[4]
				local axis = pr[5] == "Y" and Vector3.new(0, 0, -1) or Vector3.yAxis
				local u = Vector3.xAxis
				local v = axis:Cross(u).Unit
				local seg, sides = 12, 5
				local function pt(i, k)
					local t = i / seg * math.pi * 2
					local s = k / sides * math.pi * 2
					local radial = u * math.cos(t) + v * math.sin(t)
					local nn = radial * math.cos(s) + axis * math.sin(s)
					return at + radial * R + nn * r, nn
				end
				for i = 0, seg - 1 do
					for k = 0, sides - 1 do
						local p1, n1 = pt(i, k)
						local p2, n2 = pt(i + 1, k)
						local p3, n3 = pt(i + 1, k + 1)
						local p4, n4 = pt(i, k + 1)
						quad(c, p1, p2, p3, p4, n1, n2, n3, n4)
					end
				end
			end
		end
	end
	return any and em or nil
end

local cache = {}
local keep = {} -- the EditableMeshes stay referenced while their MeshParts are in use

-- a ready-to-place Model of the gadget (a clone of a cached template), or nil when EditableMesh isn't available.
-- Its pivot is the gadget's origin (clamp / mount / dock bottom), facing forward (-Z). Attachments are named
-- like Defs[name].A (Nozzle, Tube1..6, Top, Pad, Eye).
function ModuleMeshes.Get(name)
	local def = Defs[name]
	if not def then
		return nil
	end
	if cache[name] == nil then
		cache[name] = false
		local ok, res = pcall(function()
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
			for _, glow in ipairs({ false, true }) do
				local em = build(def.Parts, glow)
				if em then
					table.insert(keep, em)
					local mp = AssetService:CreateMeshPartAsync(Content.fromObject(em))
					mp.Name = glow and "Glow" or "Body"
					mp.Anchored = true
					mp.CanCollide = false
					mp.CanQuery = false
					mp.CanTouch = false
					mp.CastShadow = not glow
					mp.Material = glow and Enum.Material.Neon or Enum.Material.SmoothPlastic
					mp.Color = Color3.new(1, 1, 1)
					-- the MeshPart is centred on its own bounds: put it back where the vertices say
					local lo, hi = Vector3.one * math.huge, -Vector3.one * math.huge
					for _, vid in ipairs(em:GetVertices()) do
						local p = em:GetPosition(vid)
						lo, hi = lo:Min(p), hi:Max(p)
					end
					mp.CFrame = CFrame.new((lo + hi) / 2)
					mp.Parent = model
				end
			end
			for an, p in pairs(def.A) do
				local att = Instance.new("Attachment")
				att.Name = an
				att.Position = V(p[1], p[2], p[3])
				att.Parent = root
			end
			return model
		end)
		if ok and res then
			cache[name] = res
		else
			warn("[ModuleMeshes] " .. name .. ": " .. tostring(res))
		end
	end
	return cache[name] and cache[name]:Clone() or nil
end

function ModuleMeshes.Defs()
	return Defs
end

return ModuleMeshes
