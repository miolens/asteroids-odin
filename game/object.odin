package game

import "../pixel"
import "../vector"

Object :: struct {
    vertices: []Vec2,
    velocity: Vec2
}

update :: proc(o: ^Object, game_s: ^Game) {
}

rast_obj :: proc(o: ^Object, game_s: ^Game) {
}


