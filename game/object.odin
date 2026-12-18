package game

import "core:fmt"
import "../pixel"
import "../vector"

Object :: struct {
    vertices: [dynamic]Vec2,
    velocity: Vec2,
    type: enum {
        projectile,
        asteroid
    }
}

add_obj :: proc(o: ^Object, game_s: ^Game) {
    vector.wind_cw(o.vertices[:])

    append(&game_s.objects, o^)
}

update_obj :: proc(o: ^Object, game_s: ^Game) {
    vertices := o.vertices

    for &vertice in vertices {
        vertice += o.velocity 
    }
}

AST_CLR         :: 0xFF77_5555

rast_obj :: proc(o: ^Object, game_s: ^Game) {
    vertices := o.vertices
    
    if len(vertices) <= 2 do return

    pixels := game_s.pixels
    width := game_s.width
    height := game_s.height

    v1 := vertices[0]

    clr: u32

    if o.type == .asteroid {
        clr = AST_CLR
    } else {
        clr = pixel.WHITE
    }

    for i in 1..<len(vertices)-1 {
        v2, v3: Vec2

        v2 = vertices[i]
        v3 = vertices[i + 1]

        pixel.rasterize(&pixels, width, height, v1, v2, v3, clr / u32(i))
    }
}


