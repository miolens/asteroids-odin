package vector

import "core:slice"

Vec2 :: [2]f32

to_absolute :: proc(width, height: f32, v: Vec2) -> Vec2 {
    return Vec2{
        f32(width) / 2.0 + v.x,
        f32(height) / 2.0 - v.y
    }
}

cw_sort :: proc(vs: []Vec2) {
    slice.sort_by(vs, proc(a, b: Vec2) -> bool{
        return a.y <= b.y
    })
}
