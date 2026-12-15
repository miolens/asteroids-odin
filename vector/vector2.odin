package vector

Vec2 :: [2]f32

to_absolute :: proc(width, height: f32, v: Vec2) -> Vec2 {
    return Vec2{
        f32(width) / 2.0 + v.x,
        f32(height) / 2.0 - v.y
    }
}

