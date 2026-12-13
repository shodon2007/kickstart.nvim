return {
  'chipsenkbeil/distant.nvim',
  branch = 'v0.3',
  config = function()
    require('distant'):setup {
      servers = {
        ['*'] = {
          lsp = {
            ['ulbi_c'] = {
              cmd = '/home/shodon2007/.local/share/nvim/lazy/nvim-lspconfig/lsp/ts_ls.lua',
              root_dir = '/home/shodon2007/Desktop/course_ulbi',
            },
          },
        },
      },
    }
  end,
}
