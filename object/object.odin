package object

import "core:fmt"
import "core:math/linalg"
import "../game"
import "../pixel"
import "../vector"

Vec2 :: vector.Vec2

Game :: game.Game

Object :: struct {
    angle: f32,
    vertices: [dynamic]Vec2,
    faces: [dynamic][dynamic]u32
}

draw :: proc(obj: ^Object, game_s: ^Game) {
    black := pixel.pack_rgba(0, 0, 0, 255)

    vertices := obj.vertices
    if len(vertices) == 0 do return

    faces := obj.faces

    for face in faces {
        for v_i, i in face {
            if i == 0 do continue 

            cv := vertices[v_i]
            pv := vertices[face[i - 1]]

            pixel.line(game_s, cv, pv, black)
        }
    }
}

rasterize :: proc(obj: ^Object, game_s: ^Game, clr: u32) {
}
