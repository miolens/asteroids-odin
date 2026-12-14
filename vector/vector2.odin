package vector
import "../game"

Game :: game.Game

Vec2 :: [2]f32

to_absolute :: proc(game_s: ^Game, v: Vec2) -> Vec2 {
    return Vec2{
        f32(game_s.width) / 2.0 + v.x,
        f32(game_s.height) / 2.0 - v.y
    }
}

// collision :: proc(x, y: []Vec2) -> bool {
//     c :: proc(a, b: Vec2) -> bool {
//     }
// 
//     return false
// }
