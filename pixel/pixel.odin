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

connect :: proc (game_s: ^Game, x1,y1,x2,y2: u32, clr: u32) {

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


