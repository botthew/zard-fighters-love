-- Bootstrap: set love.filesystem source before anything else
local function boot()
  -- Global game state
  G = G or {}
  G.chaseEffects = {}

  local Graphics = require("src.systems.graphics")
  local SceneManager = require("src.systems.scene_manager")
  local Save = require("src.systems.save")
  local Assets = require("src.systems.assets")

  function love.load()
    Graphics.setup()
    love.graphics.setBackgroundColor(0.1, 0.12, 0.08)

  -- Try to load a pixel font; fall back to default
    local fontPaths = {
      "assets/fonts/press_start_2p.ttf",
      "assets/fonts/PixelOperator.ttf",
    }
    for _, path in ipairs(fontPaths) do
      if love.filesystem.getInfo(path) then
        Graphics.font = love.graphics.newFont(path, 8)
        love.graphics.setFont(Graphics.font)
        break
      end
    end
    if not Graphics.font then
      Graphics.font = love.graphics.newFont(12)
      love.graphics.setFont(Graphics.font)
    end

    -- Generate sprites if missing
    if not love.filesystem.getInfo("assets/sprites/mudbelly_idle.png") then
      local ok, Generator = pcall(require, "tools.generate_sprites")
      if ok then
        Generator.generateAll()
      end
    end

    Assets.load()
    Save.load()

    G.sceneManager = SceneManager.new()
    G.sceneManager:register("title", require("src.scenes.title"))
    G.sceneManager:register("wizard_create", require("src.scenes.wizard_create"))
    G.sceneManager:register("hub", require("src.scenes.hub"))
    G.sceneManager:register("loadout", require("src.scenes.loadout"))
    G.sceneManager:register("mission_board", require("src.scenes.mission_board"))
    G.sceneManager:register("combat", require("src.scenes.combat"))
    G.sceneManager:register("chase", require("src.scenes.chase"))
    G.sceneManager:register("rewards", require("src.scenes.rewards"))
    G.sceneManager:register("bestiary", require("src.scenes.bestiary"))
    G.sceneManager:register("sprite_viewer", require("src.scenes.sprite_viewer"))

    -- Launch args: love . sprite_viewer → open viewer directly
    local args = {}
    if love.arg and love.arg.parseGameArguments then
      args = love.arg.parseGameArguments(arg) or {}
    end
    if args[1] == "sprite_viewer" then
      G.sceneManager:switch("sprite_viewer")
    else
      G.sceneManager:switch("title")
    end
  end

  function love.update(dt)
    if G.sceneManager then
      G.sceneManager:update(dt)
    end
  end

  function love.draw()
    if G.sceneManager then
      G.sceneManager:draw()
    end
  end

  function love.keypressed(key)
    if G.sceneManager then G.sceneManager:keypressed(key) end
  end

  function love.keyreleased(key)
    if G.sceneManager then G.sceneManager:keyreleased(key) end
  end

  function love.mousepressed(x, y, button)
    if G.sceneManager then G.sceneManager:mousepressed(x, y, button) end
  end

  function love.mousereleased(x, y, button)
    if G.sceneManager then G.sceneManager:mousereleased(x, y, button) end
  end

  function love.textinput(text)
    if G.sceneManager then G.sceneManager:textinput(text) end
  end

  function love.resize(w, h)
    -- handled by Graphics.begin()
  end
end

boot()
