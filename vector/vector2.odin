package vector

import "../game"

Game :: game.Game

Vec2 :: struct {
    x, y: f32
} 

to_pixel_pos :: proc(game_s: ^Game, v: Vec2) -> Vec2 {
    return Vec2{}
}
