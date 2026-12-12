local api = vim.api
local lpeg = vim.lpeg
local P, S = lpeg.P, lpeg.S
local prefix = [[\List.Heterogeneous]]
local group = "rocqHeterogeneousList"
local ns = api.nvim_create_namespace(group)
local buffers = {}
local views = {}
local product = { { " " .. vim.fn.nr2char(0x00D7) .. " ", "Conceal" } }

-- Scan delimiter tokens once, including while a list is incomplete in insert
-- mode. A frame owns its commas and publishes marks only at its matching ].
local opening = prefix .. "["
local closes = { ["("] = ")", ["["] = "]", ["{"] = "}" }
local token = P(opening) + P("(*") + P("*)") + P('""') + S('[](){}",')
local next_token = (1 - token)^0 * lpeg.Cp() * lpeg.C(token) * lpeg.Cp()

local function display_ranges(buf)
  local spans = {}
  if #vim.fn.matchbufline(buf, [[\\List\.Heterogeneous\[]], 1, "$") == 0 then
    return spans
  end
  local frame, comment, quoted
  for lnum, line in ipairs(api.nvim_buf_get_lines(buf, 0, -1, false)) do
    local offset = 1
    while true do
      local first, symbol, after = next_token:match(line, offset)
      if not first then break end
      offset = after
      if quoted then
        if symbol == '"' then quoted = false end
      elseif symbol == "(*" then
        comment = { parent = frame, outer_comment = comment }
        frame = comment
      elseif symbol == "*)" and comment then
        frame, comment = comment.parent, comment.outer_comment
      elseif symbol == opening then
        frame = {
          parent = frame, close = "]",
          marks = { { row = lnum - 1, col = first - 1, end_col = after - 2 } },
        }
      elseif symbol == '"' and (not comment or frame ~= comment) then
        -- A doubled quote is a separate token and keeps the string open.
        quoted = true
      elseif frame and frame ~= comment then
        if symbol == frame.close then
          if frame.marks then vim.list_extend(spans, frame.marks) end
          frame = frame.parent
        elseif closes[symbol] then
          frame = { parent = frame, close = closes[symbol] }
        elseif symbol == "," and frame.marks then
          while first > 1 and line:sub(first - 1, first - 1):match("[ \t]") do
            first = first - 1
          end
          offset = line:match("^[ \t]*()", after)
          table.insert(frame.marks, {
            row = lnum - 1, col = first - 1, end_col = offset - 1, virt_text = product,
          })
        elseif symbol == "]" or symbol == ")" or symbol == "}" then
          frame = comment
        end
      end
    end
  end
  return spans
end

local function revealed_rows(win)
  if win ~= api.nvim_get_current_win() then
    return -1, -1
  end
  local mode = vim.fn.mode():sub(1, 1)
  local visual = mode:match("[vVsS\22\19]") ~= nil
  local key = visual and "v" or (mode == "R" and "i" or mode)
  if vim.wo[win].concealcursor:find(key, 1, true) then
    return -1, -1
  end
  local cursor = api.nvim_win_get_cursor(win)[1] - 1
  local anchor = visual and vim.fn.line("v") - 1 or cursor
  return math.min(anchor, cursor), math.max(anchor, cursor)
end

local function clear_view(win)
  local view = views[win]
  if view and api.nvim_buf_is_loaded(view.buf) then
    api.nvim_buf_clear_namespace(view.buf, view.ns, 0, -1)
  end
  views[win] = nil
end

api.nvim_create_autocmd("WinClosed", {
  callback = function(event) clear_view(tonumber(event.match)) end,
})

-- A syntax conceal can supply one character. Inline text supplies the spaces
-- around the product even for A,B. Draw it per window so editing, selecting,
-- and :RocqUnconceal reveal the same source columns as the other symbols.
api.nvim_set_decoration_provider(ns, {
  on_win = function(_, win, buf)
    local cache = buffers[buf]
    local view = views[win]
    if not cache or vim.wo[win].conceallevel ~= 2 or cache.syntax ~= vim.b[buf].current_syntax then
      if view then clear_view(win) end
      return false
    end
    local tick = api.nvim_buf_get_changedtick(buf)
    if cache.tick ~= tick then
      cache.spans = display_ranges(buf)
      cache.tick = tick
    end
    if #cache.spans == 0 then
      if view then clear_view(win) end
      return false
    end
    local first, last = revealed_rows(win)
    if view and view.spans == cache.spans and view.first == first and view.last == last then
      return false
    end
    if view then clear_view(win) end
    -- Inline text needs persistent marks to participate in window layout.
    local window_ns = api.nvim_create_namespace(group .. win)
    api.nvim__ns_set(window_ns, { wins = { win } })
    views[win] = { buf = buf, ns = window_ns, spans = cache.spans, first = first, last = last }
    for _, span in ipairs(cache.spans) do
      if span.row < first or span.row > last then
        api.nvim_buf_set_extmark(buf, window_ns, span.row, span.col, {
          end_col = span.end_col, conceal = "", virt_text = span.virt_text, virt_text_pos = "inline",
        })
      end
    end
    return false
  end,
})

local M = {}

function M.apply()
  local buf = api.nvim_get_current_buf()
  if not buffers[buf] then
    api.nvim_buf_attach(buf, false, {
      on_detach = function() buffers[buf] = nil end,
    })
  end
  buffers[buf] = { syntax = vim.b.current_syntax }
end

return M
