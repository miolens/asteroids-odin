#+feature dynamic-literals

package player 

import "core:fmt"
import "core:math"
import "core:math/linalg"
import SDL "vendor:sdl3"
import "../game"
import "../pixel"
import "../vector"

Game :: game.Game
Object :: game.Object
Vec2 :: vector.Vec2

PLR_CLR :: pixel.WHITE

Player :: struct {
    vertices: [3]Vec2,
    velocity: Vec2,
    angle: f32,
    cd: f32
}

update :: proc(p: ^Player, game_s: ^Game) {
    for &vertice in p.vertices {
        vertice += p.velocity
    }

    read(p, game_s)
    draw(p, game_s)

    p.cd -= 0.01

    p.velocity *= 0.85
}

draw :: proc(p: ^Player, game_s: ^Game) {
    vertices := p.vertices

    a := math.to_radians(p.angle)
    c := (vertices.x + vertices.y + vertices.z) / 3.0 

    for &vertice in vertices {
        dx := vertice.x - c.x 
        dy := vertice.y - c.y 

        vertice.x = c.x + dx * math.cos(a) - dy * math.sin(a)
        vertice.y = c.y + dx * math.sin(a) + dy * math.cos(a)
    }

    // pixel.line(game_s, vertices.x, vertices.y, PLR_CLR)
    // pixel.line(game_s, vertices.y, vertices.z, PLR_CLR)
    // pixel.line(game_s, vertices.z, vertices.x, PLR_CLR)

    pixels  := game_s.pixels
    width   := game_s.width
    height  := game_s.height

    pixel.rasterize(&pixels, width, height, vertices.x, vertices.y, vertices.z, pixel.WHITE)
}

S_DELTA     :: 10.0
S_CD        :: .5
S_SIZE_X    :: 10
S_SIZE_Y    :: 20

shoot :: proc(p: ^Player, game_s: ^Game) {
    if p.cd > 0 do return 

    vertices := p.vertices
    angle := p.angle
    rad := math.to_radians(angle)
    rot := linalg.matrix2_rotate(rad)
    piv := (vertices[0] + vertices[1] + vertices[2]) / 3.0

    forward := Vec2{
        math.cos(math.to_radians(angle - 90.0)),
        math.sin(math.to_radians(angle - 90.0))
    }

    piv += forward * 15.0

    o := Object{
        vertices = {
            piv,
            piv + rot * Vec2{S_SIZE_X, S_SIZE_Y},
            piv + rot * Vec2{-S_SIZE_X, S_SIZE_Y}
        },
        velocity = {
            math.cos(math.to_radians(angle - 90.0)) * S_DELTA,
            math.sin(math.to_radians(angle - 90.0)) * S_DELTA
        }
    }

    game.add_obj(&o, game_s)
    p.cd = S_CD
}

P_DELTA :: 1.0
A_DELTA :: 3.0

read :: proc(p: ^Player, game_s: ^Game) {
    key_states := SDL.GetKeyboardState(nil)


    angle := math.to_radians(p.angle + 90.0)

    if key_states[SDL.Scancode.A] {
        p.angle -= A_DELTA
    }
    if key_states[SDL.Scancode.D] {
        p.angle += A_DELTA
    }
    if key_states[SDL.Scancode.W] {
        p.velocity += -Vec2{math.cos(angle), math.sin(angle)} * P_DELTA
    }
    if key_states[SDL.Scancode.S] {
        p.velocity += Vec2{math.cos(angle), math.sin(angle)} * P_DELTA
    }

    if key_states[SDL.Scancode.SPACE] {
        shoot(p, game_s)
    }
}

