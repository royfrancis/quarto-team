--- @module links
--- Profile links shown as icons below a team member.
--- Icons are from Tabler Icons (MIT), except ORCID, which is drawn in the same style.

local function load_module(path)
  return require(quarto.utils.resolve_path(path):gsub("%.lua$", ""))
end

local utils = load_module("_modules/utils.lua")

local M = {}

local circle = '<path d="M3 12a9 9 0 1 0 18 0a9 9 0 0 0 -18 0"/>'

--- Supported links, in the order they are shown.
--- `prefix` is added to values that are not already a full URL.
local link_types = {
  {
    key = "email", title = "Email", prefix = "mailto:",
    icon = '<path d="M3 7a2 2 0 0 1 2 -2h14a2 2 0 0 1 2 2v10a2 2 0 0 1 -2 2h-14a2 2 0 0 1 -2 -2v-10z"/><path d="M3 7l9 6l9 -6"/>',
  },
  {
    key = "website", title = "Website", prefix = "",
    icon = circle .. '<path d="M3.6 9h16.8"/><path d="M3.6 15h16.8"/><path d="M11.5 3a17 17 0 0 0 0 18"/><path d="M12.5 3a17 17 0 0 1 0 18"/>',
  },
  {
    key = "github", title = "GitHub", prefix = "https://github.com/",
    icon = '<path d="M9 19c-4.3 1.4 -4.3 -2.5 -6 -3m12 5v-3.5c0 -1 .1 -1.4 -.5 -2c2.8 -.3 5.5 -1.4 5.5 -6a4.6 4.6 0 0 0 -1.3 -3.2a4.2 4.2 0 0 0 -.1 -3.2s-1.1 -.3 -3.5 1.3a12.3 12.3 0 0 0 -6.2 0c-2.4 -1.6 -3.5 -1.3 -3.5 -1.3a4.2 4.2 0 0 0 -.1 3.2a4.6 4.6 0 0 0 -1.3 3.2c0 4.6 2.7 5.7 5.5 6c-.6 .6 -.6 1.2 -.5 2v3.5"/>',
  },
  {
    key = "linkedin", title = "LinkedIn", prefix = "https://www.linkedin.com/in/",
    icon = '<path d="M8 11v5"/><path d="M8 8v.01"/><path d="M12 16v-5"/><path d="M16 16v-3a2 2 0 1 0 -4 0"/><path d="M3 7a4 4 0 0 1 4 -4h10a4 4 0 0 1 4 4v10a4 4 0 0 1 -4 4h-10a4 4 0 0 1 -4 -4z"/>',
  },
  {
    key = "orcid", title = "ORCID", prefix = "https://orcid.org/",
    icon = circle .. '<path d="M8.5 11v4.5"/><path d="M8.5 8.2v.01"/><path d="M12 8.2v7.3h1.2a3.65 3.65 0 0 0 0 -7.3z"/>',
  },
}

local supported, known = {}, {}
for _, link_type in ipairs(link_types) do
  table.insert(supported, link_type.key)
  known[link_type.key] = true
end

--- Validate the links of one team item.
--- @param links any
--- @return string|nil
function M.validate(links)
  if links == nil then return nil end

  if type(links) ~= "table" or #links > 0 then
    return "'links' must be a set of names and values, such as github: octocat."
  end

  for key, _ in pairs(links) do
    if not known[key] then
      return string.format("Unknown link '%s'. Use %s.", tostring(key), table.concat(supported, ", "))
    end
  end

  return nil
end

--- Render the links of one team item. Returns an empty string without links.
--- @param links table|nil
--- @param name string
--- @return string
function M.html(links, name)
  if links == nil then return "" end

  local parts = {}
  for _, link_type in ipairs(link_types) do
    local value = links[link_type.key]
    if not utils.is_empty(value) then
      local url = pandoc.utils.stringify(value)
      if not url:match("^%a[%w+.-]*:") then url = link_type.prefix .. url end
      table.insert(parts, string.format(
        '<a class="team-link" href="%s" title="%s" aria-label="%s"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">%s</svg></a>',
        utils.escape_html_attr(url),
        link_type.title,
        utils.escape_html_attr(link_type.title .. ": " .. name),
        link_type.icon
      ))
    end
  end

  if #parts == 0 then return "" end
  return '<div class="team-links">' .. table.concat(parts) .. "</div>"
end

return M
