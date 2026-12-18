package pixel

import "core:time"
import "core:math"
import "core:math/linalg"
import SDL "vendor:sdl3"
import "../vector"

Vec2 :: vector.Vec2

WHITE :: 0xFFFF_FFFF
BLACK :: 0x0000_0000

to_u32 ::#force_inline proc(x: f32) -> u32 {
    return u32(math.round(x))
}

write :: proc(pixels: ^[]u32, width, height, x, y, clr: u32) {

    if x < 0 || x > width - 1 || y < 0 || y > height - 1 do return 

    pixels[y * width + x] = clr
}

line :: proc(pixels: ^[]u32, width, height: f32, v1, v2: Vec2, clr: u32) {
    dx := v2.x - v1.x 
    dy := v2.y - v1.y

    dir := max(abs(dx), abs(dy))


    if dir == 0.0 {
        write(pixels, to_u32(width), to_u32(height), to_u32(v1.x), to_u32(v1.y), clr)
        return
    }

    x_i := dx / dir 
    y_i := dy / dir

    x := v1.x 
    y := v1.y

    for _ in 0..<dir {
        write(pixels, to_u32(width), to_u32(height), to_u32(x), to_u32(y), clr) 

        x += x_i 
        y += y_i
    }
}

EPSILON :: -50

rasterize :: proc(pixels: ^[]u32, width, height: f32, x, y, z: Vec2, clr: u32) {
    p_in_edge :: #force_inline proc(a, b, p: Vec2) -> bool {
        e := a - b
        e_r := Vec2{e.y, -e.x}

        return linalg.dot(e_r, p - a) >= EPSILON
    }

    p_in :: proc(a, b, c, p: Vec2) -> bool {
        return p_in_edge(a, b, p) && p_in_edge(b, c, p) && p_in_edge(c, a, p)
    }

    rx1 := clamp(min(x.x, y.x, z.x), 0, width)
    ry1 := clamp(min(x.y, y.y, z.y), 0, height)
    rx2 := clamp(max(x.x, y.x, z.x), 0, width) 
    ry2 := clamp(max(x.y, y.y, z.y), 0, height)

    for iy in ry1..<ry2 {
        for ix in rx1..<rx2 {
            if !p_in(x, y, z, Vec2{ix + 0.5, iy + 0.5}) do continue

            write(pixels, to_u32(width), to_u32(height), to_u32(ix), to_u32(iy), clr) 
        }
    }
}

pack_rgba :: proc(r, g, b, a: u8) -> u32 {
    return u32(a) | u32(r) << 8 | u32(g) << 16 | u32(b) << 24 
}

unpack_rgba :: proc(clr: u32) -> [4]u8 {
    return {
        u8(clr),
        u8(clr >> 8),
        u8(clr >> 16),
        u8(clr >> 24)
    }
}

