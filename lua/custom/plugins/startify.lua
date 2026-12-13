return {
  'mhinz/vim-startify',
  version = '*',
  lazy = false,
  init = function()
    -- Retain Startify's existing SSave/SLoad session backend, not its old renderer.
    vim.g.startify_disable_at_vimenter = 1
    vim.g.startify_session_autoload = 0
    vim.g.startify_session_dir = vim.fn.stdpath('data') .. '/sessions'
  end,
  config = function()
    require('custom.studio').setup()
  end,
}
