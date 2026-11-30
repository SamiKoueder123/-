"""Weapon module gadgets for Loot a Planet, modelled in Blender.
Builds 4 low-poly models (flamethrower, rocket pod, drone dock, mini drone), exports each as
Lua mesh data (positions, normals, vertex colours, triangles, attachment points) and renders previews.
Blender axes: +Y = forward, +Z = up. Roblox: (x, y, z) = (bx, bz, -by), so forward becomes -Z.
Usage: python gadgets.py -- <out_dir>
"""
import bpy, bmesh, math, sys, os
from mathutils import Vector, Matrix

OUT = sys.argv[sys.argv.index("--") + 1]
os.makedirs(OUT, exist_ok=True)

PAL = {
    "gun": (0.16, 0.17, 0.2),      # dark gunmetal
    "gun2": (0.28, 0.3, 0.34),     # lighter metal
    "steel": (0.55, 0.57, 0.6),
    "orange": (0.95, 0.42, 0.08),
    "hazard": (0.98, 0.75, 0.1),
    "black": (0.06, 0.06, 0.07),
    "red": (0.85, 0.12, 0.1),
    "glowO": (1.0, 0.55, 0.15),
    "cyan": (0.3, 0.9, 1.0),
    "white": (0.92, 0.93, 0.95),
}
EMIT = {"glowO", "cyan"}


def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True)


MATS = {}


def mat(name):
    if name in MATS:
        return MATS[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    c = PAL[name]
    lin = tuple(x ** 2.2 for x in c)
    b.inputs["Base Color"].default_value = (*lin, 1)
    b.inputs["Metallic"].default_value = 0.5 if name in ("gun", "gun2", "steel") else 0.1
    b.inputs["Roughness"].default_value = 0.4
    if name in EMIT:
        b.inputs["Emission Color"].default_value = (*lin, 1)
        b.inputs["Emission Strength"].default_value = 4
    m["pal"] = name
    MATS[name] = m
    return m


PARTS = []
ATTACH = {}


def fin(o, m, bevel=0.0, smooth=True, segs=1):
    o.data.materials.append(mat(m))
    if bevel > 0:
        b = o.modifiers.new("bev", "BEVEL")
        b.width = bevel
        b.segments = segs
        b.limit_method = "ANGLE"
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    if smooth:
        bpy.ops.object.shade_auto_smooth(angle=math.radians(40))
    else:
        bpy.ops.object.shade_flat()
    o.select_set(False)
    PARTS.append(o)
    return o


def box(size, loc, m, bevel=0.04, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc, rotation=rot)
    o = bpy.context.object
    o.scale = size
    bpy.ops.object.transform_apply(scale=True)
    return fin(o, m, bevel, smooth=True)


def cyl(r, depth, loc, m, axis="Y", verts=16, bevel=0.0, r2=None):
    rot = {"X": (0, math.pi / 2, 0), "Y": (math.pi / 2, 0, 0), "Z": (0, 0, 0)}[axis]
    if r2 is None:
        bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=depth, location=loc, rotation=rot)
    else:
        bpy.ops.mesh.primitive_cone_add(vertices=verts, radius1=r, radius2=r2, depth=depth, location=loc, rotation=rot)
    o = bpy.context.object
    return fin(o, m, bevel, smooth=True)


def sphere(r, loc, m, seg=12, scale=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=seg // 2 + 1, radius=r, location=loc)
    o = bpy.context.object
    o.scale = scale
    bpy.ops.object.transform_apply(scale=True)
    return fin(o, m, 0, smooth=True)


def torus(R, r, loc, m, axis="Z", seg=20):
    rot = {"X": (0, math.pi / 2, 0), "Y": (math.pi / 2, 0, 0), "Z": (0, 0, 0)}[axis]
    bpy.ops.mesh.primitive_torus_add(major_radius=R, minor_radius=r, major_segments=seg, minor_segments=6, location=loc, rotation=rot)
    return fin(bpy.context.object, m, 0, smooth=True)


def attach(name, loc):
    ATTACH[name] = Vector(loc)


# ---------------------------------------------------------------- models
def flamethrower():
    # origin = where it clamps to the robot's arm; points forward (+Y)
    box((0.5, 0.7, 0.55), (0, 0, 0), "gun", 0.06)                       # arm clamp
    box((0.62, 0.12, 0.62), (0, -0.2, 0), "hazard", 0.03)                # clamp band
    box((0.62, 0.12, 0.62), (0, 0.2, 0), "hazard", 0.03)
    box((0.58, 1.5, 0.6), (0, 0.85, 0.05), "gun2", 0.08)                 # receiver body
    box((0.64, 0.5, 0.18), (0, 0.75, 0.42), "gun", 0.05)                 # top rail
    box((0.2, 0.35, 0.5), (0, 0.55, -0.45), "gun", 0.05, rot=(math.radians(-15), 0, 0))  # grip
    # fuel tank under the body, orange with dark caps
    cyl(0.3, 1.2, (0, 0.65, -0.55), "orange", "Y", 18)
    cyl(0.32, 0.12, (0, 0.08, -0.55), "gun", "Y", 18, bevel=0.02)
    cyl(0.32, 0.12, (0, 1.22, -0.55), "gun", "Y", 18, bevel=0.02)
    torus(0.31, 0.03, (0, 0.65, -0.55), "black", "Y", 18)
    # feed hose from tank to barrel
    cyl(0.07, 0.6, (0.32, 1.3, -0.25), "black", "Z", 8)
    # barrel with a vented heat shroud
    cyl(0.13, 1.7, (0, 2.3, 0.1), "steel", "Y", 14)
    cyl(0.24, 1.0, (0, 1.95, 0.1), "gun", "Y", 14, bevel=0.02)
    for i in range(4):
        torus(0.245, 0.035, (0, 1.6 + i * 0.24, 0.1), "black", "Y", 14)
    # flared nozzle + hot glowing mouth
    cyl(0.17, 0.42, (0, 3.25, 0.1), "gun", "Y", 16, r2=0.29)
    cyl(0.22, 0.04, (0, 3.47, 0.1), "glowO", "Y", 16)
    # pilot light under the nozzle
    cyl(0.04, 0.3, (0, 3.2, -0.13), "steel", "Y", 6)
    sphere(0.07, (0, 3.36, -0.13), "glowO", 8)
    # stripe along the body
    box((0.6, 1.2, 0.06), (0, 0.9, -0.22), "hazard", 0.01)
    attach("Nozzle", (0, 3.5, 0.1))
    attach("Pilot", (0, 3.38, -0.13))


def rocketpod():
    # origin = bottom of the mount on the robot's shoulder; tubes point up (+Z), rockets come out of the top
    box((0.5, 0.5, 0.35), (0, 0, 0.17), "gun", 0.05)                     # shoulder mount
    box((0.25, 0.35, 0.4), (0, 0, 0.5), "gun2", 0.04)                    # pivot arm
    box((1.5, 1.05, 1.25), (0, 0, 1.25), "gun2", 0.1)                    # launcher housing
    box((1.56, 1.1, 0.16), (0, 0, 0.75), "hazard", 0.03)                 # hazard band
    for i in range(5):
        box((0.12, 1.12, 0.17), (-0.6 + i * 0.3, 0, 0.75), "black", 0.0)
    box((0.08, 0.9, 1.0), (0.79, 0, 1.3), "gun", 0.03)                   # side armour plates
    box((0.08, 0.9, 1.0), (-0.79, 0, 1.3), "gun", 0.03)
    n = 0
    for row in range(2):
        for col in range(3):
            x, y = -0.45 + col * 0.45, -0.22 + row * 0.44
            cyl(0.18, 0.2, (x, y, 1.92), "gun", "Z", 14, bevel=0.02)     # tube rim
            cyl(0.14, 0.05, (x, y, 2.02), "black", "Z", 14)              # dark tube mouth
            cyl(0.09, 0.14, (x, y, 2.02), "red", "Z", 10, r2=0.0)        # red rocket tip peeking out
            n += 1
            attach("Tube%d" % n, (x, y, 2.15))
    box((0.5, 0.12, 0.12), (0, 0.55, 1.55), "glowO", 0.0)                # status light
    attach("Top", (0, 0, 2.2))


def dock():
    # origin = bottom centre, sits on top of the drone; the mini drones lift out of the open top
    bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=1.0, depth=0.55, location=(0, 0, 0.28))
    o = bpy.context.object
    fin(o, "gun2", 0.06, smooth=False)
    bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=1.05, depth=0.12, location=(0, 0, 0.12))
    fin(bpy.context.object, "hazard", 0.02, smooth=False)
    cyl(0.62, 0.06, (0, 0, 0.57), "cyan", "Z", 24)                       # glowing landing pad
    torus(0.68, 0.08, (0, 0, 0.58), "gun", "Z", 24)
    for i in range(6):
        a = i * math.pi / 3 + math.pi / 6
        box((0.18, 0.18, 0.35), (math.cos(a) * 0.86, math.sin(a) * 0.86, 0.7), "gun", 0.03)  # docking clamps
    for i in range(3):
        a = i * 2 * math.pi / 3
        sphere(0.07, (math.cos(a) * 0.96, math.sin(a) * 0.96, 0.32), "cyan", 8)
    attach("Pad", (0, 0, 0.75))


def minidrone():
    # one small drone, about 1 stud across; faces forward (+Y)
    sphere(0.32, (0, 0, 0), "gun2", 14, scale=(1, 1, 0.62))
    sphere(0.15, (0, 0.25, 0.03), "cyan", 10)
    box((0.7, 0.1, 0.05), (0, 0, -0.2), "hazard", 0.01)
    for k in range(4):
        a = k * math.pi / 2 + math.pi / 4
        p = Vector((math.cos(a), math.sin(a), 0.06)) * 0.5
        bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=0.035, depth=0.45, location=p / 2)
        arm = bpy.context.object
        arm.rotation_euler = (0, math.pi / 2, a)
        fin(arm, "gun", 0)
        cyl(0.19, 0.03, (p.x, p.y, 0.1), "cyan", "Z", 16)
        cyl(0.05, 0.08, (p.x, p.y, 0.07), "gun", "Z", 8)
    attach("Eye", (0, 0.4, 0.03))


MODELS = {"Flamethrower": flamethrower, "RocketPod": rocketpod, "Dock": dock, "MiniDrone": minidrone}


# ---------------------------------------------------------------- export
def to_rbx(v):
    return (v.x, v.z, -v.y)


def export(name):
    dg = bpy.context.evaluated_depsgraph_get()
    verts, idx, tris, colors = [], {}, [], []
    cidx = {}
    for o in PARTS:
        oe = o.evaluated_get(dg)
        me = oe.to_mesh()
        me.calc_loop_triangles()
        mw = o.matrix_world
        nm = mw.to_3x3().inverted().transposed()
        for lt in me.loop_triangles:
            pal = o.material_slots[lt.material_index].material["pal"] if o.material_slots else "gun"
            if pal not in cidx:
                cidx[pal] = len(colors)
                colors.append(PAL[pal])
            tri = []
            for k in range(3):
                p = mw @ me.vertices[lt.vertices[k]].co
                n = (nm @ Vector(lt.split_normals[k])).normalized()
                key = (round(p.x, 3), round(p.y, 3), round(p.z, 3), round(n.x, 2), round(n.y, 2), round(n.z, 2), pal)
                if key not in idx:
                    idx[key] = len(verts)
                    verts.append(key)
                tri.append(idx[key])
            tris.append((tri, cidx[pal]))
        oe.to_mesh_clear()
    f = lambda x: ("%.3f" % x).rstrip("0").rstrip(".") if x != 0 else "0"
    g = lambda x: ("%.2f" % x).rstrip("0").rstrip(".") if x != 0 else "0"
    P, N, C = [], [], []
    for (px, py, pz, nx, ny, nz, pal) in verts:
        rp = to_rbx(Vector((px, py, pz)))
        rn = to_rbx(Vector((nx, ny, nz)))
        P += [f(c) for c in rp]
        N += [g(c) for c in rn]
    T = []
    for tri, ci in tris:
        T += [str(i + 1) for i in tri] + [str(ci + 1)]
    cols = ",".join("{%d,%d,%d}" % tuple(round(c * 255) for c in col) for col in colors)
    glow = ",".join("true" if any(PAL[k] == col and k in EMIT for k in PAL) else "false" for col in colors)
    att = ",".join("%s={%s}" % (k, ",".join(f(c) for c in to_rbx(v))) for k, v in ATTACH.items())
    lua = "{P={%s},N={%s},T={%s},C={%s},Glow={%s},A={%s}}" % (",".join(P), ",".join(N), ",".join(T), cols, glow, att)
    print(name, "verts", len(verts), "tris", len(tris))
    return lua


def render(name):
    # bounds for the camera
    lo = Vector((1e9, 1e9, 1e9)); hi = -lo
    for o in PARTS:
        for c in o.bound_box:
            w = o.matrix_world @ Vector(c)
            lo = Vector(map(min, lo, w)); hi = Vector(map(max, hi, w))
    mid = (lo + hi) / 2
    ext = (hi - lo).length
    bpy.ops.object.camera_add(location=mid + Vector((1.0, -0.9, 0.75)).normalized() * ext * 2.2)
    cam = bpy.context.object
    sc = bpy.context.scene
    sc.camera = cam
    cam.rotation_euler = (mid - cam.location).to_track_quat("-Z", "Y").to_euler()
    cam.data.type = "ORTHO"
    cam.data.ortho_scale = ext * 1.05
    bpy.ops.object.light_add(type="SUN"); l = bpy.context.object; l.data.energy = 4
    l.rotation_euler = (math.radians(40), math.radians(20), math.radians(30))
    bpy.ops.object.light_add(type="SUN"); l = bpy.context.object; l.data.energy = 1.5
    l.rotation_euler = (math.radians(70), 0, math.radians(220))
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (0.35, 0.38, 0.45, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = 0.5
    sc.render.engine = "CYCLES"; sc.cycles.device = "CPU"; sc.cycles.samples = 32
    sc.render.film_transparent = True
    sc.render.resolution_x = sc.render.resolution_y = 512
    sc.view_settings.view_transform = "Standard"
    sc.render.use_freestyle = True
    sc.render.line_thickness_mode = "ABSOLUTE"
    vl = sc.view_layers[0].freestyle_settings
    ls = vl.linesets[0] if vl.linesets else vl.linesets.new("ls")
    if ls.linestyle is None:
        ls.linestyle = bpy.data.linestyles.new("ink")
    ls.linestyle.color = (0.02, 0.02, 0.03); ls.linestyle.thickness = 2.2
    sc.render.filepath = os.path.join(OUT, "gadget_%s.png" % name)
    bpy.ops.render.render(write_still=True)


chunks = []
for name, fn in MODELS.items():
    reset(); MATS.clear(); PARTS.clear(); ATTACH.clear()
    fn()
    chunks.append("\t%s = %s," % (name, export(name)))
    if "--norender" not in sys.argv:
        render(name)

with open(os.path.join(OUT, "ModuleMeshes.lua"), "w") as fh:
    fh.write("-- Weapon module gadget meshes, modelled in Blender (repo: loot-a-planet/module-gadgets/gadgets.py).\n"
             "-- Each: P = positions (studs, x y z), N = normals, T = triangles (3 vertex indices + colour index),\n"
             "-- C = colours, Glow = which colours glow, A = attachment points (nozzle, rocket tubes, pad).\n"
             "-- UI.ModuleFX builds them into MeshParts with EditableMesh. Generated: don't edit by hand.\n"
             "return {\n" + "\n".join(chunks) + "\n}\n")
print("done")
