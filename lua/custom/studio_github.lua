local M = {}

local function valid_repo(repo)
  if type(repo) ~= 'string' then return false end
  local owner, name = repo:match('^([%w_.-]+)/([%w_.-]+)$')
  return owner ~= nil and owner ~= '.' and owner ~= '..' and name ~= '.' and name ~= '..'
end

-- All process completions, including spawn failures, re-enter the main loop.
local function run(argv, timeout, callback)
  local ok, err = pcall(vim.system, argv, { text = true, timeout = timeout }, function(result)
    vim.schedule(function()
      if result.code == 124 then callback(nil, 'Command timeout')
      elseif result.code ~= 0 then
        callback(nil, vim.trim(result.stderr or '') ~= '' and vim.trim(result.stderr) or ('Command failed (exit ' .. tostring(result.code) .. ')'))
      else callback(result.stdout or '') end
    end)
  end)
  if not ok then vim.schedule(function() callback(nil, tostring(err)) end) end
end

local function parse_remote(remote)
  local repo = remote:match('^https://github%.com/(.+)$')
    or remote:match('^git@github%.com:(.+)$')
    or remote:match('^ssh://git@github%.com/(.+)$')
  if repo then repo = repo:gsub('%.git$', '') end
  if valid_repo(repo) then return repo end
end

local repo_cache, repo_pending = {}, {}
local TTL = 300

function M.repo(path, callback)
  path = vim.fn.fnamemodify(path, ':p'):gsub('/$', '')
  if path == '' then path = '/' end
  local stat = vim.uv.fs_stat(path)
  if stat and stat.type ~= 'directory' then path = vim.fs.dirname(path) end
  local cached = repo_cache[path]
  if cached and os.time() - cached.updated < TTL then
    vim.schedule(function() callback(cached.repo, cached.reason) end)
    return
  end
  if repo_pending[path] then
    table.insert(repo_pending[path], callback)
    return
  end
  repo_pending[path] = { callback }
  local function finish(repo, reason)
    repo_cache[path] = { repo = repo, reason = reason, updated = os.time() }
    local callbacks = repo_pending[path]
    repo_pending[path] = nil
    for _, cb in ipairs(callbacks) do vim.schedule(function() cb(repo, reason) end) end
  end
  run({ 'git', '-C', path, 'rev-parse', '--show-toplevel' }, 5000, function(root, err)
    if not root then finish(nil, err); return end
    run({ 'git', '-C', vim.trim(root), 'remote', 'get-url', 'origin' }, 5000, function(origin, reason)
      if not origin then finish(nil, reason); return end
      local repo = parse_remote(vim.trim(origin))
      finish(repo, not repo and 'Origin is not a supported github.com repository' or nil)
    end)
  end)
end

-- Strip complete terminal sequences first, then remaining C0/C1 controls.
-- Match UTF-8 encoded C1 rather than continuation bytes in ordinary Unicode.
local function sanitize(text)
  return (text:gsub('\194\155', '\27['):gsub('\194\157', '\27]'):gsub('\194\156', '\27\\')
    :gsub('\27%][^\7\27]*\7', ''):gsub('\27%].-\27\\', '')
    :gsub('\27[P^_].-\27\\', ''):gsub('\27%[[0-?]*[ -/]*[@-~]', '')
    :gsub('\27[@-_]', ''):gsub('[\r\n\t]', ' '):gsub('[%z\1-\31\127]', '')
    :gsub('\194[\128-\159]', ''))
end

local function parse_issues(stdout)
  local pages = vim.json.decode(stdout)
  assert(type(pages) == 'table' and vim.islist(pages) and #pages > 0, 'expected paginated arrays')
  local items = {}
  for _, page in ipairs(pages) do
    assert(type(page) == 'table' and vim.islist(page), 'expected an issue page array')
    for _, issue in ipairs(page) do
      assert(type(issue) == 'table', 'expected an issue object')
      if issue.pull_request == nil then
        assert(type(issue.number) == 'number' and issue.number > 0 and issue.number % 1 == 0
          and type(issue.title) == 'string' and type(issue.html_url) == 'string'
          and type(issue.labels) == 'table' and vim.islist(issue.labels), 'malformed issue')
        local labels = {}
        for _, label in ipairs(issue.labels) do
          local name = type(label) == 'string' and label or type(label) == 'table' and label.name
          assert(type(name) == 'string', 'malformed issue label')
          labels[#labels + 1] = sanitize(name)
        end
        items[#items + 1] = { number = issue.number, title = sanitize(issue.title), url = issue.html_url, labels = labels }
      end
    end
  end
  return items
end

local issue_cache, issue_pending = {}, {}

-- Both successes and errors are retained for five minutes to avoid redraw storms.
-- force bypasses completed results, but always joins an already running request.
function M.fetch(repo, callback, force)
  if not valid_repo(repo) then
    vim.schedule(function()
      callback({ status = 'error', items = nil, repo = repo, message = 'Invalid GitHub repository; expected owner/name' })
    end)
    return
  end
  if issue_pending[repo] then
    table.insert(issue_pending[repo], callback)
    return
  end
  local cached = issue_cache[repo]
  if not force and cached and os.time() - cached.saved < TTL then
    vim.schedule(function() callback(vim.deepcopy(cached.result)) end)
    return
  end
  issue_pending[repo] = { callback }
  local function finish(result)
    issue_cache[repo] = { result = result, saved = os.time() }
    local callbacks = issue_pending[repo]
    issue_pending[repo] = nil
    for _, cb in ipairs(callbacks) do vim.schedule(function() cb(vim.deepcopy(result)) end) end
  end
  local function failure(message)
    finish({ status = 'error', items = nil, repo = repo, message = message })
  end
  run({ 'gh', 'api', '--hostname', 'github.com', '--method', 'GET', '--paginate', '--slurp',
    'repos/' .. repo .. '/issues?state=open&per_page=100' }, 30000, function(stdout, err)
    if not stdout then failure(err); return end
    local ok, items = pcall(parse_issues, stdout)
    if not ok then failure('Failed to parse GitHub issues: ' .. tostring(items)); return end
    finish({ status = 'ok', items = items, repo = repo, updated = os.time() })
  end)
end

return M
