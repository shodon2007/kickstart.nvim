return {
  'mhinz/vim-startify',
  version = '*',
  config = function()
    vim.g.startify_lists = {
      { type = 'sessions', header = { '   Список сессий' } },
    }
    vim.g.startify_session_dir = vim.fn.stdpath 'data' .. '/sessions'

    vim.g.startify_custom_header = {
      '  ██╗  ██╗███████╗██╗     ██╗      ██████╗     ██████╗  █████╗ ██████╗ ██╗   ██╗',
      '  ██║  ██║██╔════╝██║     ██║     ██╔═══██╗    ██╔══██╗██╔══██╗██╔══██╗╚██╗ ██╔╝',
      '  ███████║█████╗  ██║     ██║     ██║   ██║    ██████╔╝███████║██████╔╝ ╚████╔╝ ',
      '  ██╔══██║██╔══╝  ██║     ██║     ██║   ██║    ██╔══██╗██╔══██║██╔══██╗  ╚██╔╝  ',
      '  ██║  ██║███████╗███████╗███████╗╚██████╔╝    ██████╔╝██║  ██║██████╔╝   ██║   ',
      '  ╚═╝  ╚═╝╚══════╝╚══════╝╚══════╝ ╚═════╝     ╚═════╝ ╚═╝  ╚═╝╚═════╝    ╚═╝   ',
      'omg bro... select project...',
    }

    vim.g.startify_enable_special = 0
  end,
}
