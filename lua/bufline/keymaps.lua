local M = {}

function M.setup(opts)
  if opts.focus_next then
    vim.keymap.set('n', opts.focus_next, function()
      require('bufline').switch(1)
    end)
  end

  if opts.focus_prev then
    vim.keymap.set('n', opts.focus_prev, function()
      require('bufline').switch(-1)
    end)
  end

  if opts.swap_label_next then
    vim.keymap.set('n', opts.swap_label_next, function()
      require('bufline').swap(1)
    end)
  end

  if opts.swap_label_prev then
    vim.keymap.set('n', opts.swap_label_prev, function()
      require('bufline').swap(-1)
    end)
  end
end

return M
