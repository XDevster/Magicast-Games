local cardregion = "Ekstroyan" -- region identifier

local c, comp = component, computer
local g = c.proxy(next(c.list("gpu")))
local s = next(c.list("screen"))
g.bind(s)

-- === Settings ===
local W, H = 50, 25
g.setResolution(W, H)

local floor_y = H - 2
local cube_w = 10
local cube_h = 2
local base_x = math.floor(W/2 - cube_w/2)
local tower = {{x = base_x, y = floor_y, w = cube_w}}
local cube = {x = 1, y = 3, w = cube_w, dir = 1}
local speed = 1
local score = 0
local record = 0
local running = true
local dropping = false

math.randomseed(os.time())

local function cls()
  g.setBackground(0x000000)
  g.fill(1, 1, W, H, " ")
end

local function drawCube(x, y, w, color)
  g.setBackground(color)
  g.fill(x, y, w, cube_h, " ")
end

local function drawText(x, y, text, color)
  g.setForeground(color or 0xFFFFFF)
  g.setBackground(0x000000)
  g.set(x, y, text)
end

local function intersects(a, b)
  return not (a.x + a.w <= b.x or b.x + b.w <= a.x)
end

local function resetGame()
  tower = {{x = base_x, y = floor_y, w = cube_w}}
  cube = {x = 1, y = 3, w = cube_w, dir = 1}
  score = 0
  speed = 1
  dropping = false
  running = true
end

local function gameOver()
  if score > record then record = score end
  drawText(18, 12, "=== GAME OVER ===", 0xFF0000)
  drawText(20, 14, "Score: "..score, 0xFFFFFF)
  drawText(20, 15, "Record: "..record, 0xFFFF00)
  drawText(12, 17, "Press any key to restart", 0xAAAAAA)
  computer.pullSignal("key_down")
  resetGame()
end

-- === Main loop ===
while true do
  cls()

  -- cube horizontal movement
  if running and not dropping then
    cube.x = cube.x + cube.dir * speed
    if cube.x <= 1 then cube.x = 1; cube.dir = 1 end
    if cube.x + cube.w >= W then cube.x = W - cube.w; cube.dir = -1 end
  end

  -- cube falling
  if dropping then
    cube.y = cube.y + 1
    local last = tower[#tower]

    if cube.y + cube_h >= last.y and intersects(cube, last) then
      cube.y = last.y - cube_h
      -- new cube does NOT shrink
      table.insert(tower, {x = cube.x, y = cube.y, w = cube_w})
      cube.y = 3
      cube.dir = (math.random() > 0.5) and 1 or -1
      score = score + 1
      speed = speed + 0.05
      dropping = false

    elseif cube.y + cube_h >= floor_y then
      gameOver()
    end
  end

  -- draw tower
  for i=1, #tower do
    local t = tower[i]
    drawCube(t.x, t.y, t.w, 0x00AAFF)
  end

  -- draw moving cube
  drawCube(cube.x, cube.y, cube.w, 0xFF8800)

  -- UI
  drawText(2, 1, "Score: "..score)
  drawText(20, 1, "Record: "..record)
  drawText(40, 1, "[Space] Drop", 0xAAAAAA)
  drawText(2, H, "Region: "..cardregion, 0x5555FF)

  -- input
  local e, _, ch = computer.pullSignal(0.05)
  if e == "key_down" then
    local key = string.char(ch)
    if key == " " and not dropping then
      dropping = true
    elseif key == "q" then
      break
    end
  end
end
