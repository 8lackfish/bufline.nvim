local lum = {}
lum.color = require('lum.color')

local PH = '`'

local defaults = {
  separator = { {} },

  section_separator = {
    empty_left = { {} },
    empty_focused = { {} },
    left_focused = { {} },
    focused_right = { {} },
    right_empty = { {} },
    focused_empty = { {} },
  },

  modified_indicator = '[M]',

  highlights = {
    normal = 'TabLine',
    focused = 'TabLineSel',
    fill = 'TabLineFill',
  },

  keymaps = {
    focus_next = ']b',
    focus_prev = '[b',
    swap_label_next = '<Leader>]',
    swap_label_prev = '<Leader>[',
  },
}

local buffer_order = {}

local function get_bufs()
  local bufls = vim.api.nvim_list_bufs()
  local valid = {}

  for _, buf in ipairs(bufls) do
    if vim.bo[buf].buflisted then
      valid[buf] = true
    end
  end

  for i = #buffer_order, 1, -1 do
    local buf = buffer_order[i]
    if not valid[buf] then
      table.remove(buffer_order, i)
    else
      valid[buf] = nil
    end
  end

  for _, buf in ipairs(bufls) do
    if valid[buf] then
      buffer_order[#buffer_order + 1] = buf
    end
  end

  return buffer_order
end

---Build a label from pieces
---@param pieces BufLinePieces
---@param default_hl string|table Default highlight group name or default highlight spec for pieces without `hl`
---@param default_text string Text used for pieces without `text`
---@param name string Prefix used to generate highlight group names when `hl` fields in `pieces` are not group names
local function build_label(pieces, default_hl, default_text, name)
  if type(default_hl) == 'string' then
    default_hl = vim.api.nvim_get_hl(0, { name = default_hl, link = false })
  end

  local parts = {}

  for i, p in ipairs(pieces) do
    local text = (p.text or default_text):gsub('%%', PH)
    local group_name = p.hl
    if type(p.hl) ~= 'string' then
      group_name = name .. '_' .. i
      vim.api.nvim_set_hl(0, group_name, vim.tbl_extend('force', default_hl, type(p.hl) == 'table' and p.hl or {}))
    end
    parts[#parts + 1] = '%#' .. group_name .. '#' .. text
  end

  return table.concat(parts)
end

local function display_width(s)
  return vim.api.nvim_eval_statusline(s, { use_tabline = true }).width
end

---@param opts? BufLineOpts Options table
---@return string
local function build(opts)
  local strchars = vim.fn.strchars
  local strcharpart = vim.fn.strcharpart
  local strdisplaywidth = vim.fn.strdisplaywidth

  opts = vim.tbl_deep_extend('force', defaults, opts or {})

  local sep = opts.separator
  local sec_sep = opts.section_separator
  local mod_ind = opts.modified_indicator:gsub('%%', PH)
  local hl_normal = opts.highlights.normal
  local hl_focused = opts.highlights.focused
  local hl_fill = opts.highlights.fill

  if type(hl_normal) == 'string' then
    hl_normal = vim.fn.hlexists(hl_normal) == 1 and hl_normal or defaults.highlights.normal
  elseif type(hl_normal) == 'table' then
    vim.api.nvim_set_hl(0, 'BufLine', hl_normal)
    hl_normal = 'BufLine'
  end

  if type(hl_focused) == 'string' then
    hl_focused = vim.fn.hlexists(hl_focused) == 1 and hl_focused or defaults.highlights.focused
  elseif type(hl_focused) == 'table' then
    vim.api.nvim_set_hl(0, 'BufLineSel', hl_focused)
    hl_focused = 'BufLineSel'
  end

  if type(hl_fill) == 'string' then
    hl_fill = vim.fn.hlexists(hl_fill) == 1 and hl_fill or defaults.highlights.fill
  elseif type(hl_fill) == 'table' then
    vim.api.nvim_set_hl(0, 'BufLineFill', hl_fill)
    hl_fill = 'BufLineFill'
  end

  local current_buf = vim.api.nvim_get_current_buf()

  local bufls = get_bufs()

  local left = ''
  local right = ''
  local focused = ''
  local finished_left = false

  local sep_label = build_label(sep, hl_normal, '', 'bufline_sep')

  -- a section always starts and ends with one space
  for _, buf_id in ipairs(bufls) do
    local buf_name = vim.api.nvim_buf_get_name(buf_id)
    buf_name = vim.fn.fnamemodify(buf_name, ':t')

    if buf_name == '' then
      buf_name = '[No Name]'
    end

    buf_name = buf_name:gsub('%%', PH)
    local label_text = ' ' .. buf_name .. ' ' .. (vim.bo[buf_id].modified and mod_ind .. ' ' or '')
    local normal_label = '%#' .. hl_normal .. '#' .. label_text

    if finished_left then
      right = right .. (right ~= '' and sep_label or '') .. normal_label
    else
      if buf_id == current_buf then
        focused = '%#' .. hl_focused .. '#' .. label_text
        finished_left = true
      else
        left = left .. (left ~= '' and sep_label or '') .. normal_label
      end
    end
  end

  local left_width = display_width(left)
  local focused_width = display_width(focused)
  local right_width = display_width(right)

  -- sec_sep labels
  local normal_bg = lum.color.hlcolor(hl_normal, 'bg')
  local focused_bg = lum.color.hlcolor(hl_focused, 'bg')
  local fill_bg = lum.color.hlcolor(hl_fill, 'bg')

  local el_label = build_label(sec_sep.empty_left, { fg = normal_bg, bg = fill_bg }, '', 'bufline_empty_-_left_ss')

  local ef_label =
    build_label(sec_sep.empty_focused, { fg = focused_bg, bg = fill_bg }, '', 'bufline_empty_-_focused_ss')

  local lf_label =
    build_label(sec_sep.left_focused, { fg = normal_bg, bg = focused_bg }, '', 'bufline_left_-_focused_ss')

  local fr_label =
    build_label(sec_sep.focused_right, { fg = focused_bg, bg = normal_bg }, '', 'bufline_focused_-_right_ss')

  local re_label = build_label(sec_sep.right_empty, { fg = normal_bg, bg = fill_bg }, '', 'bufline_right_-_empty_ss')

  local fe_label =
    build_label(sec_sep.focused_empty, { fg = focused_bg, bg = fill_bg }, '', 'bufline_focused_-_empty_ss')

  local ss_el_width = display_width(el_label)
  local ss_ef_width = display_width(ef_label)

  local ss_lf_width = display_width(lf_label)
  local ss_fr_width = display_width(fr_label)

  local ss_re_width = display_width(re_label)
  local ss_fe_width = display_width(fe_label)

  local ss_line_start, ss_after_left, ss_after_focused, ss_after_right = '', '', '', ''

  if left_width ~= 0 then
    ss_line_start = el_label
    left_width = left_width + ss_el_width

    if focused_width ~= 0 then
      left_width = left_width + ss_lf_width
      ss_after_left = lf_label
    else
      left_width = left_width + ss_re_width
      ss_after_left = re_label
    end
  end

  if focused_width ~= 0 then
    if left_width == 0 then
      focused_width = focused_width + ss_ef_width
      ss_line_start = ef_label
    end

    if right_width ~= 0 then
      focused_width = focused_width + ss_fr_width
      ss_after_focused = fr_label
    else
      focused_width = focused_width + ss_fe_width
      ss_after_focused = fe_label
    end
  end

  if right_width ~= 0 then
    right_width = right_width + ss_re_width
    ss_after_right = re_label
  end

  local function line()
    local l = ss_line_start
      .. left
      .. ss_after_left
      .. focused
      .. ss_after_focused
      .. right
      .. ss_after_right
      .. '%#'
      .. hl_fill
      .. '#'

    return (l:gsub(PH, '%%%%'))
  end

  -- The basic case
  local nvim_win_width = vim.o.columns

  if (left_width + focused_width + right_width) <= nvim_win_width then
    return line()
  end

  -- The overflow case
  local planned_left_width = math.floor((nvim_win_width - focused_width) / 2)

  planned_left_width = math.min(left_width, planned_left_width)

  local expected_right_width = nvim_win_width - planned_left_width - focused_width

  if planned_left_width + focused_width + right_width > nvim_win_width then
    local right_length = strchars(right)
    local chars = {}
    local right_arrow = '>>'
    local arrow_width = strdisplaywidth(right_arrow)

    local i = 0
    while i < right_length do
      local code = strcharpart(right, i):match('^%%#[^#]*#')
      if code then
        i = i + strchars(code)
      else
        chars[#chars + 1] = strcharpart(right, i, 1)
        local kept = table.concat(chars)
        if strdisplaywidth(kept) > expected_right_width - arrow_width then
          local n_space = (expected_right_width - arrow_width)
            - (strdisplaywidth(kept) - strdisplaywidth(chars[#chars]))
          right = strcharpart(right, 0, i) .. '%#' .. hl_normal .. '#' .. string.rep(' ', n_space) .. right_arrow
          ss_after_right = ''

          break
        end
        i = i + 1
      end
    end
    right_width = expected_right_width
  end

  -- equals planned_left_width when right was truncated, larger when right fits
  local max_left_width = nvim_win_width - focused_width - right_width

  if left_width > max_left_width then
    local j = strchars(left)
    local chars = {}
    local left_arrow = '<<'
    local arrow_width = strdisplaywidth(left_arrow)

    while j > 0 do
      local code = strcharpart(left, 0, j):match('%%#[^#]*#$')
      if code then
        j = j - strchars(code)
      else
        chars[#chars + 1] = strcharpart(left, j - 1, 1)
        local kept = table.concat(chars)
        if strdisplaywidth(kept) > (max_left_width - ss_lf_width) - arrow_width then
          local n_space = (max_left_width - ss_lf_width - arrow_width)
            - (strdisplaywidth(kept) - strdisplaywidth(chars[#chars]))
          left = '%#' .. hl_normal .. '#' .. left_arrow .. string.rep(' ', n_space) .. strcharpart(left, j)
          ss_line_start = ''

          break
        end
        j = j - 1
      end
    end
  end

  -- _G._dbg = vim.api.nvim_eval_statusline(line(), { use_tabline = true }).width .. '|' .. nvim_win_width
  return line()
end

local M = {}

---Switch to another buffer in label order, wrapping around at both ends.
---@param direction integer Number of positions relative to the current buffer label (positive: forward, negative: backward)
function M.switch(direction)
  assert(type(direction) == 'number' and direction % 1 == 0, '`direction` must be an integer')

  local count = #buffer_order
  if count == 0 then
    return
  end

  local current_buf = vim.api.nvim_get_current_buf()

  for i, buf in ipairs(buffer_order) do
    if buf == current_buf then
      local target = ((i - 1 + direction) % count) + 1
      vim.api.nvim_set_current_buf(buffer_order[target])
      return
    end
  end
end

---Swap the current buffer label with another one, wrapping around at both ends.
---@param direction integer Number of positions relative to the current buffer label (positive: forward, negative: backward)
function M.swap(direction)
  assert(type(direction) == 'number' and direction % 1 == 0, '`direction` must be an integer')

  local current_buf = vim.api.nvim_get_current_buf()

  for i, buf in ipairs(buffer_order) do
    if buf == current_buf then
      local target = ((i - 1 + direction) % #buffer_order) + 1
      buffer_order[i], buffer_order[target] = buffer_order[target], buffer_order[i]
      vim.cmd.redrawtabline()
      break
    end
  end
end

---@param opts? BufLineOpts Options table
function M.setup(opts)
  opts = vim.tbl_deep_extend('force', defaults, opts or {})

  ---@private
  function _G._bufline_nvim_lua_bufline_build_entry_point()
    return build(opts)
  end

  vim.o.tabline = '%!v:lua._bufline_nvim_lua_bufline_build_entry_point()'
  vim.o.showtabline = 2

  require('bufline.keymaps').setup(opts.keymaps)
end

return M
