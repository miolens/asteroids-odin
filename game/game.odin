package game

import "core:math"
import "core:math/rand"
import "core:math/linalg"
import "core:fmt"
import SDL "vendor:sdl3"
import "../vector"

Vec2 :: vector.Vec2

WINDOW_NAME     :: "Asteroids"
WINDOW_WIDTH    :: 800 
WINDOW_HEIGHT   :: 600 
WINDOW_FLAGS    :: SDL.WindowFlags{}

INIT_FLAGS :: SDL.INIT_VIDEO

Game :: struct {
    window: ^SDL.Window,
    width, height: f32,
    gpu: ^SDL.GPUDevice,
    fb_texture: ^SDL.GPUTexture,
    xfer_buffer: ^SDL.GPUTransferBuffer,
    pixels: []u32,
    objects: [dynamic]Object,
    elapsed_t: f32
}

init :: proc() -> (Game, cstring) {
    if !SDL.Init(INIT_FLAGS) {
        return Game{}, SDL.GetError()
    } 

    game_s: Game

    game_s.gpu = SDL.CreateGPUDevice({.SPIRV, .DXIL, .MSL}, false, nil)

    if game_s.gpu == nil {
        return Game{}, SDL.GetError()
    }

    game_s.window = SDL.CreateWindow(WINDOW_NAME, WINDOW_WIDTH, WINDOW_HEIGHT, WINDOW_FLAGS)

    if game_s.window == nil {
        return Game{}, SDL.GetError()
    }

    game_s.width = WINDOW_WIDTH
    game_s.height = WINDOW_HEIGHT

    if !SDL.ClaimWindowForGPUDevice(game_s.gpu, game_s.window) {
        return Game{}, SDL.GetError()
    }

    fb_info := SDL.GPUTextureCreateInfo{
        type = .D2,
        format = .R8G8B8A8_UNORM,
        usage = {.SAMPLER},
        width = WINDOW_WIDTH,
        height = WINDOW_HEIGHT,
        layer_count_or_depth = 1,
        num_levels = 1
    }

    game_s.fb_texture = SDL.CreateGPUTexture(game_s.gpu, fb_info)

    if game_s.fb_texture == nil {
        return Game{}, SDL.GetError()
    }

    game_s.xfer_buffer = SDL.CreateGPUTransferBuffer(game_s.gpu, SDL.GPUTransferBufferCreateInfo{
        usage = .UPLOAD,
        size = u32(WINDOW_WIDTH * WINDOW_HEIGHT * size_of(u32))
    })

    if game_s.xfer_buffer == nil {
        return Game{}, SDL.GetError()
    }
    
    game_s.pixels = make([]u32, WINDOW_WIDTH * WINDOW_HEIGHT)

    if game_s.pixels == nil {
        return Game{}, "make failed\n"
    }

    game_s.objects = [dynamic]Object{}

    return game_s, nil
}

update :: proc(game_s: ^Game) {
    fmt.println(len(game_s.objects))
    objects := &game_s.objects

    check_collision :: proc(o: ^Object, game_s: ^Game, i: u32) {
        objects := &game_s.objects

        for object, j in objects {
            if i == u32(j) do continue 

        }
    }

    #reverse obj_loop: for &object, i in objects {
        vertices := object.vertices 

        in_frame: bool
        for vertice in &vertices {
            if vertice.x >= 0 && vertice.x <= game_s.width - 1 &&
                vertice.y >= 0 && vertice.y <= game_s.height - 1 {
                in_frame = true
                break
            }
        }

        if !in_frame {
            delete(object.vertices)
            ordered_remove(objects, i)
            
            continue
        }

        update_obj(&object, game_s)
        rast_obj(&object, game_s)
    }
}

AST_MIN_RADIUS  :: 35
AST_MAX_RADIUS  :: 65

AST_MIN_RADIUSF :: 0.7
AST_MAX_RADIUSF :: 1.2

AST_V           :: 1

add_ast :: proc(game_s: ^Game) {
    vn := rand.uint32_range(6, 10)

    ast := Object{
        velocity = {
            rand.float32_range(-AST_V,AST_V),
            rand.float32_range(-AST_V,AST_V)
        },
        type = .asteroid
    }

    ax := rand.float32_range(0, game_s.width)
    ay := rand.float32_range(0, game_s.height)

    cur_ang: f32 = 0.0
    r := rand.float32_range(AST_MIN_RADIUS, AST_MAX_RADIUS)

    for i in 0..<vn {
        vx: f32 = ax + f32(math.cos(math.to_radians(cur_ang))) * r * rand.float32_range(AST_MIN_RADIUSF, AST_MAX_RADIUSF)
        vy: f32 = ay + f32(math.sin(math.to_radians(cur_ang))) * r * rand.float32_range(AST_MIN_RADIUSF, AST_MAX_RADIUSF)

        append(&ast.vertices, Vec2{vx, vy})

        cur_ang += rand.float32_range(20,60)

        if cur_ang >= 360.0 do break
    }


    add_obj(&ast, game_s)
}

destroy :: proc (game_s: ^Game) {
    objects := game_s.objects
    pixels := game_s.pixels
    gpu := game_s.gpu
    window := game_s.window
    xfer_buffer := game_s.xfer_buffer
    fb_texture := game_s.fb_texture

    if objects != nil do delete(game_s.objects)
    if pixels != nil do delete(pixels)
    if xfer_buffer != nil do SDL.ReleaseGPUTransferBuffer(gpu, xfer_buffer)
    if fb_texture != nil do SDL.ReleaseGPUTexture(gpu, fb_texture)
    if window != nil && gpu != nil do SDL.ReleaseWindowFromGPUDevice(gpu, window)
    if window != nil do SDL.DestroyWindow(window) 
    if gpu != nil do SDL.DestroyGPUDevice(gpu)

    SDL.Quit()
}
