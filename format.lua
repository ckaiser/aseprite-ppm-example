-- Splits the given string into a table by the delimeter
local function split(str, delimiter)
    local returnTable = {}
    for k, v in string.gmatch(str, "([^" .. delimiter .. "]+)") 
    do
        returnTable[#returnTable+1] = k
    end
    return returnTable
end

local function checkLine(line)
  if not line then
    return false
  elseif string.len(line) == 0 then
    return false
  elseif string.sub(line, 0, 1) == "#" then
    return false
  end

  return true
end

-- Returns the index of the color in the given palette, or false when it should be added.
local function checkPalette(color, palette)
  for i,c in ipairs(palette) do
    if i > 1 and c.red == color.red and c.green == color.green and c.blue == color.blue then
      return i
    end
  end

  return false
end

function LoadP3(file)
  local image
  local width, height, maxval = nil, nil, nil
  local pixelPart = 1
  local currentRed, currentGreen, currentBlue = nil, nil, nil
  local x, y = 0, 0
  local colors = { Color(0, 0, 0) }

  while true do
    local line = file:read("*l")
    if line == nil then
      break
    end

    if checkLine(line) then
      if image == nil then
        -- First line 
        local wh = split(line, " ")
        width = tonumber(wh[1])
        height = tonumber(wh[2])
        if wh[3] then
          maxval = tonumber(wh[3])
        end
        
        if width == nil or height == nil then
          error("Invalid file width or height")
        end

        image = Image(width, height, ColorMode.INDEXED)
      elseif maxval == nil then
        maxval = tonumber(line)
        if maxval == nil then
          error("Invalid maxval")
        end
      else
        local part = tonumber(line)
        if part == nil or part > maxval then
          error("Invalid pixel part")
        end

        if pixelPart == 1 then
          currentRed = part
          pixelPart = pixelPart + 1
        elseif pixelPart == 2 then
          currentGreen = part
          pixelPart = pixelPart + 1
        elseif pixelPart == 3 then
          currentBlue = part

          local color = Color(currentRed, currentGreen, currentBlue)
          local i = checkPalette(color, colors)

          if (i == false) then
            table.insert(colors, color)
            i = #colors
          end
          image:drawPixel(x, y, i - 1)

          pixelPart = 1
          x = x + 1
          if (x == width) then
            x = 0
            y = y + 1
          end
        end
      end
    end
  end

  local palette = Palette(#colors)
  for i, c in ipairs(colors) do
    palette:setColor(i - 1, c)
  end

  return width, height, image, palette
end