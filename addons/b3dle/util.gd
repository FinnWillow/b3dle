const EYE_EPS = 0.000001

static func fnv_hash(source: String) -> int:
    if not source: return INF

    const FNV_OFFSET_BASIS = 0xcbf29ce484222325
    const FNV_PRIME = 0x100000001b3
    
    var hash = FNV_OFFSET_BASIS
    for i in range(source.length()):
        hash *= FNV_PRIME
        hash ^= source[i]
    
    return hash

static func flatten(axis: Vector3, source: Vector3) -> Vector3:
    require(axis)
    return source.slide(axis.normalized())

static func flatten_local(axis: Vector3, source: Vector3, target: Vector3) -> Vector3:
    require(axis)
    return flatten(axis, source) + target.project(axis.normalized())

static func flatten_local_scaled(axis: Vector3, source: Vector3, target: float) -> Vector3:
    require(axis)
    return flatten_local(axis, source, axis.normalized() * target)

static func look_at(source: Node3D, point: Vector3):
    if not source: return

    var offset: Vector3 = point - source.global_position
    if offset.length_squared() < EYE_EPS: return
    if offset.normalized().cross(Vector3.UP).length_squared() < EYE_EPS: return

    source.look_at(point)

static func look_flat(axis: Vector3, source: Node3D, point: Vector3):
    if not source: return
    look_at(source, flatten_local(axis, point, source.global_position))


static func require(axis: Vector3):
    if is_zero_approx(axis.x) and is_zero_approx(axis.y) and is_zero_approx(axis.z):
        push_error("The axis cannot be Vector3.ZERO.")