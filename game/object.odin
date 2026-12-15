package game

import "core:fmt"
import "../pixel"
import "../vector"

Object :: struct {
    vertices: []Vec2,
    velocity: Vec2
}

update :: proc(o: ^Object, game_s: ^Game) {
}

rast_obj :: proc(o: ^Object, game_s: ^Game) {
    vertices := o.vertices
    
    if len(vertices) <= 2 do return

    for i in 0..<len(vertices)-2 {
        v1, v2, v3: Vec2

        v1 = vertices[i]
        v2 = vertices[i + 1]
        v3 = vertices[i + 2]

        pixel.rasterize(&game_s.pixels, game_s.width, game_s.height, v1, v2, v3, pixel.WHITE - u32(i) * 255)
    }
}


