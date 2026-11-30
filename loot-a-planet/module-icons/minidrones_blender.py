import bpy, math, sys
from mathutils import Vector

out = sys.argv[sys.argv.index("--") + 1]
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene

def mat(name, color, metal=0.6, rough=0.35, emit=None, strength=6):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*color, 1)
    b.inputs["Metallic"].default_value = metal
    b.inputs["Roughness"].default_value = rough
    if emit:
        b.inputs["Emission Color"].default_value = (*emit, 1)
        b.inputs["Emission Strength"].default_value = strength
    return m

GUN = mat("gun", (0.045, 0.05, 0.065), 0.35, 0.42)
GUN2 = mat("gun2", (0.1, 0.11, 0.135), 0.35, 0.38)
STRIPE = mat("stripe", (0.9, 0.5, 0.02), 0.1, 0.5)
CYAN = mat("cyan", (0.2, 0.9, 1.0), 0, 0.3, emit=(0.25, 0.9, 1.0), strength=2.2)
CYANSOFT = mat("cyansoft", (0.2, 0.9, 1.0), 0, 0.3, emit=(0.2, 0.85, 1.0), strength=0.9)
INK = mat("ink", (0, 0, 0), 0, 1)
INK.use_backface_culling = True

def outline(o, t=0.06):
    return
    o.data.materials.append(INK)
    s = o.modifiers.new("ol", "SOLIDIFY")
    s.thickness = -t
    s.use_flip_normals = True
    s.material_offset = len(o.data.materials) - 1
    s.use_rim = False

def add(obj, m, ol=0.06, smooth=True):
    obj.data.materials.append(m)
    if smooth:
        bpy.ops.object.shade_smooth()
    if ol:
        outline(obj, ol)
    return obj

# --- the dock: a hexagonal pod with an open top ring
bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=1.25, depth=0.9, location=(0, 0, 0))
dock = add(bpy.context.object, GUN, 0.07, smooth=False)
bev = dock.modifiers.new("bev", "BEVEL"); bev.width = 0.08; bev.segments = 2
pass
bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=1.32, depth=0.18, location=(0, 0, -0.2))
add(bpy.context.object, STRIPE, 0.05, smooth=False)
bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=0.72, depth=0.12, location=(0, 0, 0.47))
add(bpy.context.object, CYANSOFT, 0.04)
bpy.ops.mesh.primitive_torus_add(major_radius=0.8, minor_radius=0.1, location=(0, 0, 0.47))
add(bpy.context.object, GUN2, 0.04)
for i in range(6):
    a = i * math.pi / 3 + math.pi / 6
    bpy.ops.mesh.primitive_cube_add(size=0.22, location=(math.cos(a) * 1.1, math.sin(a) * 1.1, 0.25))
    add(bpy.context.object, GUN2, 0.03, smooth=False)

# --- a mini drone: round body, a big cyan eye, 4 arms with glowing rotor discs
def drone(loc, rot_z=0.0, tilt=0.25, s=1.0):
    parts = []
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.42 * s, location=(0, 0, 0))
    b = bpy.context.object; b.scale.z = 0.62; add(b, GUN2, 0.05); parts.append(b)
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.2 * s, location=(0.33 * s, 0, 0.04))
    add(bpy.context.object, CYAN, 0.035); parts.append(bpy.context.object)
    for k in range(4):
        a = k * math.pi / 2 + math.pi / 4
        p = Vector((math.cos(a), math.sin(a), 0.05)) * 0.62 * s
        bpy.ops.mesh.primitive_cylinder_add(radius=0.05 * s, depth=0.6 * s, location=p / 2)
        arm = bpy.context.object; arm.rotation_euler = (0, math.pi / 2, a); add(arm, GUN, 0.025); parts.append(arm)
        bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=0.24 * s, depth=0.04 * s, location=p + Vector((0, 0, 0.1 * s)))
        add(bpy.context.object, CYANSOFT, 0.03); parts.append(bpy.context.object)
    bpy.ops.object.empty_add(location=(0, 0, 0))
    root = bpy.context.object
    for o in parts:
        o.parent = root
    root.location = loc
    root.rotation_euler = (tilt, 0, rot_z)
    return root

drone((-0.95, -0.5, 1.55), rot_z=-0.6, tilt=0.3, s=0.95)
drone((0.25, 0.2, 2.05), rot_z=-0.8, tilt=-0.2, s=1.05)
drone((1.2, -0.75, 1.35), rot_z=-1.0, tilt=0.25, s=0.9)
# little cyan trails from the dock up to each drone
for loc in [(-0.95, -0.5, 1.55), (0.25, 0.2, 2.05), (1.2, -0.75, 1.35)]:
    v = Vector(loc) - Vector((0, 0, 0.5))
    mid = Vector((0, 0, 0.5)) + v / 2
    bpy.ops.mesh.primitive_cylinder_add(radius=0.04, depth=v.length * 0.7, location=mid)
    t = bpy.context.object
    t.rotation_mode = "QUATERNION"
    t.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(v.normalized())
    t.data.materials.append(CYANSOFT)

# --- camera, light, transparent film
bpy.ops.object.camera_add(location=(5.2, -5.6, 4.1))
cam = bpy.context.object
sc.camera = cam
d = Vector((0.1, -0.1, 0.95)) - cam.location
cam.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
cam.data.type = "ORTHO"
cam.data.ortho_scale = 4.4
bpy.ops.object.light_add(type="SUN", location=(3, -2, 6)); bpy.context.object.data.energy = 4
bpy.context.object.rotation_euler = (math.radians(40), math.radians(20), math.radians(30))
bpy.ops.object.light_add(type="SUN", location=(-3, 3, 2)); bpy.context.object.data.energy = 1.5
bpy.context.object.rotation_euler = (math.radians(70), 0, math.radians(220))
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.35, 0.38, 0.45, 1)
w.node_tree.nodes["Background"].inputs[1].default_value = 0.45
sc.render.engine = "CYCLES"
sc.cycles.device = "CPU"
sc.cycles.samples = 48
sc.render.film_transparent = True
sc.render.resolution_x = 768
sc.render.resolution_y = 768
sc.view_settings.view_transform = "Standard"
sc.render.use_freestyle = True
sc.render.line_thickness_mode = "ABSOLUTE"
sc.render.line_thickness = 3.2
ls = sc.view_layers[0].freestyle_settings.linesets[0] if sc.view_layers[0].freestyle_settings.linesets else sc.view_layers[0].freestyle_settings.linesets.new("ls")
ls.select_by_visibility = True
ls.select_silhouette = True; ls.select_border = True; ls.select_crease = True
if ls.linestyle is None:
    ls.linestyle = bpy.data.linestyles.new("ink")
ls.linestyle.color = (0.02, 0.02, 0.03)
ls.linestyle.thickness = 3.2
sc.render.filepath = out
bpy.ops.render.render(write_still=True)
print("done", out)
