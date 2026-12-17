package vector

import "core:math/linalg"
import "core:slice"

Vec2 :: [2]f32

to_absolute :: proc(width, height: f32, v: Vec2) -> Vec2 {
    return Vec2{
        f32(width) / 2.0 + v.x,
        f32(height) / 2.0 - v.y
    }
}

wind_cw :: proc(vs: []Vec2) {
    ab := vs[1] - vs[0]
    ac := vs[2] - vs[0]

    cross := linalg.cross(ab, ac)

    if cross < 0.0 {
        vs[1], vs[2] = vs[2], vs[1]
    }
}

vertices_avg :: proc(vs: []Vec2) -> Vec2 {
    lvs := len(vs)

    if lvs == 0 do return Vec2{}
    if lvs == 1 do return vs[0]

    sum: Vec2

    for &vertice in vs {
        sum += vertice
    }

    sum /= Vec2{f32(lvs), f32(lvs)}

    return sum
}
