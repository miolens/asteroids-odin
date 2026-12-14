package player 

import SDL "vendor:sdl3"
import "../vector"

P_DELTA :: 2.5
A_DELTA :: 3.0

read :: proc(p: ^Player) {
    key_states := SDL.GetKeyboardState(nil)

    f_each :: #force_inline proc(vs: ^[3]Vec2, dv: Vec2) {
        vs.x += dv
        vs.y += dv
        vs.z += dv
    }

    if key_states[SDL.Scancode.A] {
        f_each(&p.vertices, Vec2{-P_DELTA, 0})
        p.angle -= A_DELTA
    }
    if key_states[SDL.Scancode.D] {
        f_each(&p.vertices, Vec2{P_DELTA, 0})
        p.angle += A_DELTA
    }
    if key_states[SDL.Scancode.W] {
        f_each(&p.vertices, Vec2{0, -P_DELTA})
    }
    if key_states[SDL.Scancode.S] {
        f_each(&p.vertices, Vec2{0, P_DELTA})
    }
}
