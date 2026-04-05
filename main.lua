require("format")

local function ppmLoad(ev)
  local file = ev.file
  local magic = file:read(2)

  if magic == 'P3' then
    local width, height, image, palette = LoadP3(file)
    local imageSpec = ImageSpec{
      width=width, 
      height=height,
      colorMode=ColorMode.INDEXED,
      transparentColor=0
    }
    local sprite = Sprite(imageSpec)
    sprite:setPalette(palette)
    sprite.cels[1].image = image
    return sprite
  end

  return false
end

local function ppmSave(ev)
  local file = ev.file
  local sprite = ev.sprite
  local palette = sprite.palettes[1]
  local image = sprite.cels[1].image

  file:write("P3\n")
  file:write(image.width, " ", image.height, "\n")
  file:write(255, "\n")

  for it in image:pixels() do
    local index = it()
    local color = palette:getColor(index)
    file:write(color.red, "\n")
    file:write(color.green, "\n")
    file:write(color.blue, "\n")
  end

  file:close()
  return true
end

function init(plugin)
  plugin:newFileFormat{
    name="Portable Pixmap Format",
    supports=FormatSupport.INDEXED,
    onload=ppmLoad,
    onsave=ppmSave,
    extensions={"ppm"}
  }
end