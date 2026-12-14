package player 

import "core:math"
import "core:math/linalg"
import "../game"
import "../pixel"
import "../vector"

Game :: game.Game
Vec2 :: vector.Vec2

PLR_CLR :: pixel.WHITE

Player :: struct {
    vertices: [3]Vec2,
    angle: f32
}

draw :: proc(p: ^Player, game_s: ^Game) {
    vertices := p.vertices
    a := math.to_radians(p.angle)

    if a != 0 {
        c := (vertices.x + vertices.y + vertices.z) / 3.0 

        for &vertice in vertices {
            dx := vertice.x - c.x 
            dy := vertice.y - c.y 

            vertice.x = c.x + dx * math.cos(a) - dy * math.sin(a)
            vertice.y = c.y + dx * math.sin(a) + dy * math.cos(a)
        }
    }

    pixel.line(game_s, vertices.x, vertices.y, PLR_CLR)
    pixel.line(game_s, vertices.y, vertices.z, PLR_CLR)
    pixel.line(game_s, vertices.z, vertices.x, PLR_CLR)
}

update :: proc(p: ^Player) {
}
