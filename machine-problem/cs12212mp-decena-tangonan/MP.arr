use context essentials2021
include reactors
include image


### TYPES ###

data PlatformLevel:
  | top
  | middle
  | bottom
end

data GameStatus:
  | ongoing
  | transitioning(ticks-left :: Number)
  | game-over
end

type Platform = {
  x :: Number,
  y :: Number,
  dx :: Number,
}

type Egg = {
  x :: Number,
  y :: Number,
  dx :: Number,
  dy :: Number,
  ay :: Number,
  is-airborne :: Boolean,
}

type State = {
  game-status :: GameStatus,
  egg :: Egg,
  top-platform :: Platform,
  middle-platform :: Platform,
  bottom-platform :: Platform,
  current-platform :: PlatformLevel,
  other-platforms :: List<Platform>,
  previous-top-dx :: Number,
  score :: Number,
  lives :: Number,
}


### CONSTANTS ###

FPS = 60
TRANSITION-TICKS = 125

SCREEN-WIDTH = 300
SCREEN-HEIGHT = 500

EGG-RADIUS = 16
EGG-TOSS-HEIGHT = -15

PLATFORM-WIDTH = 50
PLATFORM-HEIGHT = 12
TOP-PLATFORM-HEIGHT = SCREEN-HEIGHT / 4
MIDDLE-PLATFORM-HEIGHT = (SCREEN-HEIGHT / 4) * 2
BOTTOM-PLATFORM-HEIGHT = (SCREEN-HEIGHT / 4) * 3

fun PLATFORM-X-VELOCITY(max-x-velocity :: Number) -> Number:
  velocity = num-random(max-x-velocity) + 1
  direction = num-random(2)

  if direction == 0:
    velocity * -1
  else:
    velocity
  end
end

TOP-PLATFORM = {
  x: num-random((SCREEN-WIDTH - PLATFORM-WIDTH) - 1) + 1,
  y: TOP-PLATFORM-HEIGHT,
  dx: PLATFORM-X-VELOCITY(5),
}

MIDDLE-PLATFORM = {
  x: num-random((SCREEN-WIDTH - PLATFORM-WIDTH) - 1) + 1,
  y: MIDDLE-PLATFORM-HEIGHT,
  dx: PLATFORM-X-VELOCITY(5),
}

BOTTOM-PLATFORM = {
  x: num-random((SCREEN-WIDTH - PLATFORM-WIDTH) - 1) + 1,
  y: BOTTOM-PLATFORM-HEIGHT,
  dx: PLATFORM-X-VELOCITY(5),
}

EGG = {
  x: BOTTOM-PLATFORM.x + (PLATFORM-WIDTH / 2),
  y: BOTTOM-PLATFORM-HEIGHT - EGG-RADIUS,
  dx: BOTTOM-PLATFORM.dx,
  dy: 0,
  ay: 0,
  is-airborne: false,
}

INIT-STATE = {
  game-status: ongoing,
  egg: EGG,
  top-platform: TOP-PLATFORM,
  middle-platform: MIDDLE-PLATFORM,
  bottom-platform: BOTTOM-PLATFORM,
  current-platform: bottom,
  other-platforms: [list: ],
  previous-top-dx: 0,
  score: 0,
  lives: 12,
}


### DRAWING ###

fun draw-top-platform(state :: State, img :: Image) -> Image:
  top-platform-img = rectangle(PLATFORM-WIDTH, PLATFORM-HEIGHT, 'solid', 'brown')

  place-image-align(top-platform-img, state.top-platform.x, state.top-platform.y, 'left', 'top', img)
end

fun draw-middle-platform(state :: State, img :: Image) -> Image:
  middle-platform-img = rectangle(PLATFORM-WIDTH, PLATFORM-HEIGHT, 'solid', 'brown')

  place-image-align(middle-platform-img, state.middle-platform.x, state.middle-platform.y, 'left', 'top', img)
end

fun draw-bottom-platform(state :: State, img :: Image) -> Image:
  bottom-platform-img = rectangle(PLATFORM-WIDTH, PLATFORM-HEIGHT, 'solid', 'brown')

  place-image-align(bottom-platform-img, state.bottom-platform.x, state.bottom-platform.y, 'left', 'top', img)
end

fun draw-new-middle-platform(state :: State, img :: Image) -> Image:
  new-middle-platform-img = rectangle(PLATFORM-WIDTH, PLATFORM-HEIGHT, 'solid', 'brown')

  place-image-align(new-middle-platform-img, state.other-platforms.get(0).x, state.other-platforms.get(0).y, 'left', 'top', img)
end

fun draw-new-top-platform(state :: State, img :: Image) -> Image:
  new-top-platform-img = rectangle(PLATFORM-WIDTH, PLATFORM-HEIGHT, 'solid', 'brown')

  place-image-align(new-top-platform-img, state.other-platforms.get(1).x, state.other-platforms.get(1).y, 'left', 'top', img)
end

fun draw-new-platforms(state :: State, img :: Image) -> Image:
  cases (GameStatus) state.game-status:
    | ongoing                   => img
    | transitioning(ticks-left) =>
      img
        ^ draw-new-middle-platform(state, _)
        ^ draw-new-top-platform(state, _)
    | game-over                 => img
  end
end

fun draw-platforms(state :: State, img :: Image) -> Image:
  img
    ^ draw-top-platform(state, _)
    ^ draw-middle-platform(state, _)
    ^ draw-bottom-platform(state, _)
    ^ draw-new-platforms(state, _)
end

fun draw-egg(state :: State, img :: Image) -> Image:
  egg-img = circle(EGG-RADIUS, "solid", "beige")

  place-image(egg-img, state.egg.x, state.egg.y, img)
end

fun draw-score(state :: State, img :: Image) -> Image:
  score-img = text(num-to-string(state.score), 24, "black")

  place-image(score-img, SCREEN-WIDTH / 2, SCREEN-HEIGHT / 8, img)
end

fun draw-lives(state :: State, img :: Image) -> Image:
  lives-img = text(" Lives: " + num-to-string(state.lives), 18, "black")

  place-image(lives-img, (SCREEN-WIDTH / 6) * 5, SCREEN-HEIGHT / 20, img)
end

fun draw-game-over(state :: State, img :: Image) -> Image:
  cases (GameStatus) state.game-status:
    | ongoing                   => img
    | transitioning(ticks-left) => img
    | game-over                 =>
      text-img = text("GAME OVER", 48, "red")

      place-image(text-img, SCREEN-WIDTH / 2, SCREEN-HEIGHT / 2, img)
  end
end

fun draw-handler(state :: State) -> Image:
  canvas = empty-color-scene(SCREEN-WIDTH, SCREEN-HEIGHT, "light-blue")

  canvas
    ^ draw-platforms(state, _)
    ^ draw-egg(state, _)
    ^ draw-score(state, _)
    ^ draw-lives(state, _)
    ^ draw-game-over(state, _)
end


### KEYBOARDS ###

fun key-handler(state :: State, key :: String) -> State:
  fun is-egg-on-top-of-platform(platform :: Platform) -> Boolean:
    egg-bottom = state.egg.y + EGG-RADIUS

    is-egg-on-platform = (egg-bottom >= platform.y) and (egg-bottom <= (platform.y + PLATFORM-HEIGHT))
    is-egg-center-point-within-platform = (state.egg.x >= platform.x) and (state.egg.x <= (platform.x + PLATFORM-WIDTH))

    is-egg-on-platform and is-egg-center-point-within-platform
  end

  cases (PlatformLevel) state.current-platform:
    | top    =>
      if key == ' ':
        if state.game-status == game-over:
          INIT-STATE
        else:
          if is-egg-on-top-of-platform(state.top-platform):
            state.{egg: state.egg.{is-airborne: true}}
          else:
            state
          end
        end
      else:
        state
      end
    | middle =>
      if key == ' ':
        if state.game-status == game-over:
          INIT-STATE
        else:
          if is-egg-on-top-of-platform(state.middle-platform):
            state.{egg: state.egg.{is-airborne: true}}
          else:
            state
          end
        end
      else:
        state
      end
    | bottom =>
      if key == ' ':
        if state.game-status == game-over:
          INIT-STATE
        else:
          if is-egg-on-top-of-platform(state.bottom-platform):
            state.{egg: state.egg.{is-airborne: true}}
          else:
            state
          end
        end
      else:
        state
      end
  end
end


### TICKS ###

fun update-y-velocity(state :: State) -> State:
  state.{egg: state.egg.{dy: state.egg.dy + state.egg.ay}}
end

fun update-y-coordinate(state :: State) -> State:
  state.{egg: state.egg.{y: state.egg.y + state.egg.dy}}
end

fun update-y-position(state :: State) -> State:
  state
    ^ update-y-velocity(_) 
    ^ update-y-coordinate(_)
end

fun update-top-platform-x-position(state :: State) -> State:
  state.{top-platform: state.top-platform.{x: state.top-platform.x + state.top-platform.dx}}
end

fun update-middle-platform-x-position(state :: State) -> State:
  state.{middle-platform: state.middle-platform.{x: state.middle-platform.x + state.middle-platform.dx}}
end

fun update-bottom-platform-x-position(state :: State) -> State:
  state.{bottom-platform: state.bottom-platform.{x: state.bottom-platform.x + state.bottom-platform.dx}}
end

fun update-egg-x-position(state :: State) -> State:
  state.{egg: state.egg.{x: state.egg.x + state.egg.dx}}
end

fun update-x-position(state :: State) -> State:
  state
    ^ update-top-platform-x-position(_)
    ^ update-middle-platform-x-position(_)
    ^ update-bottom-platform-x-position(_)
    ^ update-egg-x-position(_)
end

fun update-top-platform-direction(state :: State) -> State:
  is-top-hitting-left-wall = state.top-platform.x <= 0
  is-top-hitting-right-wall = (state.top-platform.x + PLATFORM-WIDTH) >= SCREEN-WIDTH

  if is-top-hitting-left-wall or is-top-hitting-right-wall:
    state.{top-platform: state.top-platform.{dx: state.top-platform.dx * -1}}
  else:
    state
  end
end

fun update-middle-platform-direction(state :: State) -> State:
  is-middle-hitting-left-wall = state.middle-platform.x <= 0
  is-middle-hitting-right-wall = (state.middle-platform.x + PLATFORM-WIDTH) >= SCREEN-WIDTH

  if is-middle-hitting-left-wall or is-middle-hitting-right-wall:
    state.{middle-platform: state.middle-platform.{dx: state.middle-platform.dx * -1}}
  else:
    state
  end
end

fun update-bottom-platform-direction(state :: State) -> State:
  is-bottom-hitting-left-wall = state.bottom-platform.x <= 0
  is-bottom-hitting-right-wall = (state.bottom-platform.x + PLATFORM-WIDTH) >= SCREEN-WIDTH

  if is-bottom-hitting-left-wall or is-bottom-hitting-right-wall:
    state.{bottom-platform: state.bottom-platform.{dx: state.bottom-platform.dx * -1}}
  else:
    state
  end
end

fun update-egg-direction(state :: State) -> State:
  cases (PlatformLevel) state.current-platform:
    | top    => 
      is-top-egg-hitting-left-wall = state.top-platform.x <= 0
      is-top-egg-hitting-right-wall = (state.top-platform.x + PLATFORM-WIDTH) >= SCREEN-WIDTH

      if is-top-egg-hitting-left-wall or is-top-egg-hitting-right-wall:
        state.{egg: state.egg.{dx: state.egg.dx * -1}}
      else:
        state
      end
    | middle =>
      is-middle-egg-hitting-left-wall = state.middle-platform.x <= 0
      is-middle-egg-hitting-right-wall = (state.middle-platform.x + PLATFORM-WIDTH) >= SCREEN-WIDTH

      if is-middle-egg-hitting-left-wall or is-middle-egg-hitting-right-wall:
        state.{egg: state.egg.{dx: state.egg.dx * -1}}
      else:
        state
      end
    | bottom => 
      is-bottom-egg-hitting-left-wall = state.bottom-platform.x <= 0
      is-bottom-egg-hitting-right-wall = (state.bottom-platform.x + PLATFORM-WIDTH) >= SCREEN-WIDTH

      if is-bottom-egg-hitting-left-wall or is-bottom-egg-hitting-right-wall:
        state.{egg: state.egg.{dx: state.egg.dx * -1}}
      else:
        state
      end
  end
end

fun update-direction(state :: State) -> State:
  state
    ^ update-top-platform-direction(_)
    ^ update-middle-platform-direction(_)
    ^ update-bottom-platform-direction(_)
    ^ update-egg-direction(_)
end

fun update-egg-jump(state :: State) -> State:
  if state.egg.is-airborne == true:
    state.{egg: state.egg.{dx: 0, dy: EGG-TOSS-HEIGHT, ay: 0.5, is-airborne: false}}
  else:
    state
  end
end

fun update-egg-collision(state :: State) -> State:
  fun is-egg-on-top-of-platform(platform :: Platform) -> Boolean:
    egg-bottom = state.egg.y + EGG-RADIUS

    is-egg-on-platform = (egg-bottom >= platform.y) and (egg-bottom <= (platform.y + PLATFORM-HEIGHT))
    is-egg-center-point-within-platform = (state.egg.x >= platform.x) and (state.egg.x <= (platform.x + PLATFORM-WIDTH))

    is-egg-on-platform and is-egg-center-point-within-platform
  end

  fun is-egg-falling(egg :: Egg) -> Boolean:
    egg.dy > 0
  end

  cases (PlatformLevel) state.current-platform:
    | top    => state.{game-status: transitioning(TRANSITION-TICKS), current-platform: bottom, previous-top-dx: state.top-platform.dx}
    | middle =>
      if is-egg-on-top-of-platform(state.top-platform) and is-egg-falling(state.egg):
        state.{egg: state.egg.{y: TOP-PLATFORM-HEIGHT - EGG-RADIUS, dx: state.top-platform.dx, dy: 0, ay: 0}, current-platform: top, score: state.score + 1}
      else:
        state
      end
    | bottom => 
      if is-egg-on-top-of-platform(state.middle-platform) and is-egg-falling(state.egg):
        state.{egg: state.egg.{y: MIDDLE-PLATFORM-HEIGHT - EGG-RADIUS, dx: state.middle-platform.dx, dy: 0, ay: 0}, current-platform: middle, score: state.score + 1}
      else:
        state
      end
  end
end

fun update-other-platforms(state :: State) -> State:
  fun generate-platforms(y-position :: Number) -> Platform: 
    {x: num-random((SCREEN-WIDTH - PLATFORM-WIDTH) - 1) + 1, y: y-position, dx: 0,}
  end

  cases (PlatformLevel) state.current-platform:
    | top    => 
      new-middle-platform = generate-platforms(0)
      new-top-platform = generate-platforms(0 - TOP-PLATFORM-HEIGHT)

      state.{other-platforms: [list: new-middle-platform, new-top-platform]}
    | middle => state
    | bottom => state
  end
end

fun update-transition(state :: State) -> State:
  cases (GameStatus) state.game-status:
    | ongoing                   => state
    | transitioning(ticks-left) =>
      if ticks-left <= 0:
        state.{
          game-status: ongoing,
          egg: {
              x: state.egg.x,
              y: state.egg.y,
              dx: state.previous-top-dx,
              dy: 0,
              ay: 0,
              is-airborne: false,
            },
          top-platform: {
              x: state.other-platforms.get(1).x,
              y: state.other-platforms.get(1).y,
              dx: PLATFORM-X-VELOCITY(5),
            },
          middle-platform: {
              x: state.other-platforms.get(0).x,
              y: state.other-platforms.get(0).y,
              dx: PLATFORM-X-VELOCITY(5),
            },
          bottom-platform: {
              x: state.top-platform.x,
              y: state.top-platform.y,
              dx: state.previous-top-dx,
            },
          other-platforms: [list: ]
        }
      else:
        state.{
          game-status: transitioning(state.game-status.ticks-left - 1),
          egg: {
              x: state.egg.x,
              y: state.egg.y + 2,
              dx: 0,
              dy: 0,
              ay: 0,
              is-airborne: false,
            },
          top-platform: {
              x: state.top-platform.x,
              y: state.top-platform.y + 2,
              dx: 0,
            },
          middle-platform: {
              x: state.middle-platform.x,
              y: state.middle-platform.y + 2,
              dx: 0,
            },
          bottom-platform: {
              x: state.bottom-platform.x,
              y: state.bottom-platform.y + 2,
              dx: 0,
            },
          other-platforms: [list: {
                x: state.other-platforms.get(0).x,
                y: state.other-platforms.get(0).y + 2,
                dx: 0,
              }, {
                x: state.other-platforms.get(1).x,
                y: state.other-platforms.get(1).y + 2,
                dx: 0,
              }]
        }
      end
    | game-over                 => state
  end
end

fun update-egg-offscreen(state :: State) -> State:
  egg-bottom = state.egg.y + EGG-RADIUS
  is-offscreen = egg-bottom >= SCREEN-HEIGHT

  if is-offscreen:
    cases (PlatformLevel) state.current-platform:
      | top    => state.{egg: 
            state.egg.{
              x: state.top-platform.x + (PLATFORM-WIDTH / 2),
              y: TOP-PLATFORM-HEIGHT - EGG-RADIUS,
              dx: state.top-platform.dx,
              dy: 0,
              ay: 0,
            },
          lives: state.lives - 1
        }
      | middle => state.{egg: 
            state.egg.{
              x: state.middle-platform.x + (PLATFORM-WIDTH / 2),
              y: MIDDLE-PLATFORM-HEIGHT - EGG-RADIUS,
              dx: state.middle-platform.dx,
              dy: 0,
              ay: 0,
            },
          lives: state.lives - 1
        }
      | bottom => state.{egg: 
            state.egg.{
              x: state.bottom-platform.x + (PLATFORM-WIDTH / 2),
              y: BOTTOM-PLATFORM-HEIGHT - EGG-RADIUS,
              dx: state.bottom-platform.dx,
              dy: 0,
              ay: 0,
            },
          lives: state.lives - 1
        }
    end
  else:
    state
  end
end

fun update-game-over(state :: State) -> State:
  if state.lives == 0:
    state.{game-status: game-over}
  else:
    state
  end
end

fun tick-handler(state :: State) -> State:
  if state.game-status == game-over:
    state
  else:
    state
      ^ update-y-position(_)
      ^ update-x-position(_)
      ^ update-direction(_)
      ^ update-egg-jump(_)
      ^ update-egg-collision(_)
      ^ update-other-platforms(_)
      ^ update-transition(_)
      ^ update-egg-offscreen(_)
      ^ update-game-over(_)
  end
end


### MAIN ###

world = reactor:
  title: 'CS 12 21.2 MP (Simple Egg Toss Clone)',
  init: INIT-STATE,
  to-draw: draw-handler,
  seconds-per-tick: 1 / FPS,
  on-tick: tick-handler,
  on-key: key-handler,
end

interact(world)