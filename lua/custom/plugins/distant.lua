return {
  'chipsenkbeil/distant.nvim',
  branch = 'v0.3',
  config = function()
    require('distant'):setup {
      servers = {
        ['ubuntu'] = {
          cwd = '/home/shodon2007',
        },
      },
    }
  end,
}
