package pixel

import "core:math"
import "core:math/linalg"
import SDL "vendor:sdl3"
import "../game"
import "../vector"

Vec2 :: vector.Vec2
Game :: game.Game

write :: proc(game_s: ^Game, x,y: u32, clr: u32) {
    width: u32 = game_s.width
    height: u32 = game_s.height

    if x < 0 || x > width - 1 || y < 0 || y > height - 1 do return 

    game_s.pixels[y * width + x] = clr
}

line :: proc(game_s: ^Game, v1, v2: Vec2, clr: u32) {
    dx := v2.x - v1.x 
    dy := v2.y - v1.y

    dir := max(abs(dx), abs(dy))

    f ::#force_inline proc(x: f32) -> u32 {
        return u32(math.round(x))
    }

    if dir == 0.0 {
        write(game_s, f(v1.x), f(v1.y), clr)
        return
    }

    x_i := dx / dir 
    y_i := dy / dir

    x := v1.x 
    y := v1.y

    for _ in 0..<dir {
        write(game_s, f(x), f(y), clr)

        x += x_i 
        y += y_i
    }
}

rasterize :: proc(game_s: ^Game, x, y, z: Vec2, clr: u32) {
    
    p_in_edge :: #force_inline proc(a, b, p: Vec2) -> bool {
        e := a - b
        e_r := Vec2{e.y, -e.x}

        return linalg.dot(e_r, p - a) >= 0
    }

    p_in :: proc(a, b, c, p: Vec2) -> bool {
        return p_in_edge(a, b, p) && p_in_edge(b, c, p) && p_in_edge(c, a, p)
    }

    rx1, ry1, rx2, ry2: f32

    rx1 = min(x.x, y.x, z.x)
    ry1 = min(x.y, y.y, z.y)
    rx2 = max(x.x, y.x, z.x)
    ry2 = max(x.y, y.y, z.y)

    for iy in ry1..<ry2 {
        for ix in rx1..<rx2 {
            if !p_in(x, y, z, Vec2{ix + 0.5, iy + 0.5}) do continue

            write(game_s, u32(ix), u32(iy), clr + u32(ix) << 8) 
        }
    }
}

pack_rgba :: proc(r, g, b, a: u8) -> u32 {
    return u32(r) | u32(g) << 8 | u32(b) << 16 | u32(a) << 24 
}

unpack_rgba :: proc(clr: u32) -> [4]u8 {
    return {
        u8(clr),
        u8(clr >> 8),
        u8(clr >> 16),
        u8(clr >> 24)
    }
}

