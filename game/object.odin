package game

import "core:fmt"
import "../pixel"
import "../vector"

Object :: struct {
    vertices: []Vec2,
    velocity: Vec2,
    type: enum {
        projectile,
        asteroid
    }
}

add_obj :: proc(o: Object, game_s: ^Game) {
    o_cpy := o
    o_cpy.vertices = make([]Vec2, len(o.vertices))
    copy(o_cpy.vertices, o.vertices)
    vector.wind_cw(o_cpy.vertices)

    append(&game_s.objects, o_cpy)
}

update_obj :: proc(o: ^Object, game_s: ^Game) {
    vertices := o.vertices

    for &vertice in vertices {
        vertice += o.velocity 
    }
}

rast_obj :: proc(o: ^Object, game_s: ^Game) {
    vertices := o.vertices
    
    if len(vertices) <= 2 do return

    pixels := game_s.pixels
    width := game_s.width
    height := game_s.height

    for i in 0..<len(vertices)-2 {
        v1, v2, v3: Vec2

        v1 = vertices[i]
        v2 = vertices[i + 1]
        v3 = vertices[i + 2]

        pixel.rasterize(&pixels, width, height, v1, v2, v3, pixel.WHITE)
    }
}


