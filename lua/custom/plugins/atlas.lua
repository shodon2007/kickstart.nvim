return {
  'emrearmagan/atlas.nvim',
  dependencies = {
    'MeanderingProgrammer/render-markdown.nvim', -- optional but recommended
    'esmuellert/codediff.nvim', -- optional (PullRequest diff)
    'sindrets/diffview.nvim', -- optional (PullRequest diff - alternative)
  },
  opts = {
    pulls = {
      diff = {
        open_cmd = 'DiffviewOpen',
      },
      providers = {
        github = {
          cache_ttl = 300,
          views = {
            {
              name = 'My PRs',
              key = '1',
              layout = 'plain',
              search = 'author:@me sort:updated-desc',
            },
          },
        },
      },
      issues = {
        providers = {
          github = {}, -- See configuration below
          gitlab = {}, -- See configuration below
        },
      },
    },
  },
}
