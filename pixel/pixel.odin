package pixel

import SDL "vendor:sdl3"
import "../game"

Game :: game.Game

write :: proc(game_s: ^Game, x,y: u32, clr: u32) {
    width: u32 = game_s.width
    height: u32 = game_s.height

    if x < 0 || x > width - 1 || y < 0 || y > height - 1 do return 

    game_s.pixels[y * width + x] = clr
}

line :: proc (game_s: ^Game, x1,y1,x2,y2: u32, clr: u32) {
    dx: i32 = i32(x2) - i32(x1)
    dy: i32 = i32(y2) - i32(y1)
    d: i32 = 2*dy - dx
    y: i32 = i32(y1)

    for x in 0..<dx {
       write(game_s, u32(x), u32(y), clr)

       if d > 0 {
           y += 1
           d += 2*dy - 2*dx
       } else {
           d += 2*dy 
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


