--- @module utils
--- Shared helpers for parsing, coercion, escaping, and content conversion.

local M = {}

--- Check if a value is empty after string conversion.
--- @param value any
--- @return boolean
function M.is_empty(value)
  return value == nil or pandoc.utils.stringify(value) == ""
end

--- Strip one pair of surrounding single or double quotes.
--- @param s string|nil
--- @return string|nil
function M.strip_surrounding_quotes(s)
  if s == nil or #s < 2 then return s end

  local first = s:sub(1, 1)
  local last = s:sub(-1)
  if (first == '"' and last == '"') or (first == "'" and last == "'") then
    return s:sub(2, -2)
  end

  return s
end

--- Read a shortcode kwarg as an unquoted string.
--- @param kwargs table
--- @param key string
--- @return string
function M.get_kwarg(kwargs, key)
  if kwargs[key] == nil then return "" end
  return M.strip_surrounding_quotes(pandoc.utils.stringify(kwargs[key])) or ""
end

--- Validate shortcode labels.
--- @param label string
--- @return boolean
function M.is_valid_label(label)
  return label:find("^[%w%-_]+$") ~= nil
end

--- Produce a short deterministic hex string from content for auto-labelling.
--- Uses djb2 algorithm. Output is always 8 hex characters.
--- @param s string
--- @return string
function M.hash_string(s)
  local hash = 5381
  for i = 1, #s do
    hash = (hash * 33 + string.byte(s, i)) % 0x100000000
  end
  return string.format("%08x", hash)
end

--- Escape text for safe use in HTML attributes.
--- @param s string
--- @return string
function M.escape_html_attr(s)
  local out = s
  out = out:gsub("&", "&amp;")
  out = out:gsub('"', "&quot;")
  out = out:gsub("'", "&#39;")
  out = out:gsub("<", "&lt;")
  out = out:gsub(">", "&gt;")
  return out
end

--- Convert a value into Pandoc Blocks.
--- Strings are parsed as markdown so inline markdown and raw HTML are preserved.
--- @param value any
--- @return pandoc.Blocks
function M.content_to_blocks(value)
  if value == nil then
    return pandoc.Blocks({})
  end

  local value_type = pandoc.utils.type(value)
  if value_type == "Inlines" or value_type == "MetaInlines" then
    return pandoc.Blocks({ pandoc.Plain(value) })
  end
  if value_type == "Blocks" or value_type == "MetaBlocks" then
    return pandoc.Blocks(value)
  end
  if type(value) == "string" then
    local doc = pandoc.read(value, "markdown")
    if #doc.blocks == 1 and doc.blocks[1].t == "Para" then
      return pandoc.Blocks({ pandoc.Plain(doc.blocks[1].content) })
    end
    return doc.blocks
  end

  return pandoc.Blocks({
    pandoc.Plain({ pandoc.Str(pandoc.utils.stringify(value)) }),
  })
end

--- Convert a value into Pandoc Inlines.
--- @param value any
--- @return pandoc.Inlines
function M.content_to_inlines(value)
  if value == nil then
    return pandoc.Inlines({})
  end

  local value_type = pandoc.utils.type(value)
  if value_type == "Inlines" or value_type == "MetaInlines" then
    return pandoc.Inlines(value)
  end
  if value_type == "Blocks" or value_type == "MetaBlocks" then
    for _, block in ipairs(value) do
      if block.t == "Plain" or block.t == "Para" then
        return pandoc.Inlines(block.content)
      end
    end
    return pandoc.Inlines({ pandoc.Str(pandoc.utils.stringify(value)) })
  end
  if type(value) == "string" then
    local blocks = M.content_to_blocks(value)
    if #blocks > 0 and (blocks[1].t == "Plain" or blocks[1].t == "Para") then
      return pandoc.Inlines(blocks[1].content)
    end
    return pandoc.Inlines({ pandoc.Str(pandoc.utils.stringify(value)) })
  end

  return pandoc.Inlines({ pandoc.Str(pandoc.utils.stringify(value)) })
end

local length_units = {
  px = true, em = true, rem = true, ex = true, ch = true,
  vw = true, vh = true, vmin = true, vmax = true,
  cm = true, mm = true, ["in"] = true, pt = true, pc = true,
}

--- Read a non-negative CSS length. A number without a unit is taken as pixels.
--- @param value any
--- @param allow_percent boolean
--- @return string|nil
function M.css_length(value, allow_percent)
  local text = pandoc.utils.stringify(value):match("^%s*(.-)%s*$")
  local number, unit = text:match("^([%d%.]+)([%a%%]*)$")
  if number == nil or tonumber(number) == nil then return nil end

  if unit == "" then return number .. "px" end
  if unit == "%" then return allow_percent and text or nil end
  return length_units[unit:lower()] and text or nil
end

--- Read the image size and corner radius from shortcode kwargs or a team item.
--- @param source table
--- @return table|nil, string|nil
function M.image_style(source)
  local style = {}

  if not M.is_empty(source.image_size) then
    style.size = M.css_length(M.get_kwarg(source, "image_size"), false)
    if style.size == nil or tonumber(style.size:match("^[%d%.]+")) == 0 then
      return nil, "'image_size' must be a CSS length above zero, such as 120px or 8em."
    end
  end

  if not M.is_empty(source.image_radius) then
    style.radius = M.css_length(M.get_kwarg(source, "image_radius"), true)
    if style.radius == nil then
      return nil, "'image_radius' must be a CSS length or percentage, such as 10px or 50%."
    end
  end

  return style, nil
end

--- Read the image style, spacing, alignment and columns for a whole team from shortcode kwargs.
--- @param kwargs table
--- @return table|nil, string|nil
function M.team_style(kwargs)
  local style, style_error = M.image_style(kwargs)
  if style == nil then return nil, style_error end

  if not M.is_empty(kwargs.gap) then
    style.gap = M.css_length(M.get_kwarg(kwargs, "gap"), false)
    if style.gap == nil then
      return nil, "'gap' must be a CSS length, such as 30px or 2em."
    end
  end

  local align = M.get_kwarg(kwargs, "align")
  if align ~= "" then
    if align ~= "left" and align ~= "center" and align ~= "right" then
      return nil, "'align' must be left, center or right."
    end
    style.align = align
  end

  local columns = M.get_kwarg(kwargs, "columns")
  if columns ~= "" then
    if not columns:match("^[1-9]%d*$") then
      return nil, "'columns' must be a whole number above zero."
    end
    style.columns = columns
  end

  return style, nil
end

--- Build a style attribute from the values that are set as CSS variables.
--- @param style table
--- @return string
function M.style_attr(style)
  local css = {}
  if style.size then table.insert(css, "--team-dim: " .. style.size .. ";") end
  if style.radius then table.insert(css, "--team-radius: " .. style.radius .. ";") end
  if style.columns then table.insert(css, "--team-columns: " .. style.columns .. ";") end
  if style.gap then table.insert(css, "--team-gap: " .. style.gap .. ";") end
  if #css == 0 then return "" end
  return ' style="' .. table.concat(css, " ") .. '"'
end

--- Build a stable DOM id for one team item.
--- If an explicit id is provided, that value is used as-is after string conversion.
--- @param team_id string
--- @param item table
--- @param index integer
--- @return string
function M.build_item_id(team_id, item, index)
  if item.id ~= nil then
    local explicit = pandoc.utils.stringify(item.id)
    if explicit ~= "" then
      return team_id .. "-" .. explicit
    end
  end

  local name = pandoc.utils.stringify(item.name or "")
  local description = pandoc.utils.stringify(item.description or "")
  local tail = (name .. description):lower():gsub("[^%w]", "")

  if tail == "" then
    tail = "member"
  else
    tail = tail:sub(1, 20)
  end

  return string.format("%s-%s-%d-%s", team_id, tail, index, M.hash_string(name .. description):sub(1, 6))
end

return M