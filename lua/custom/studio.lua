-- Tokyo Night workspace home. Startify remains the session backend only.
local M = { state = { compact = false, pins = {} }, entries = {}, column = 1, index = 1, query = '' }
local api, fn, uv = vim.api, vim.fn, vim.uv
local home = vim.env.HOME
local remote = 'distant://ssh://ubuntu/home/shodon2007/Desktop/course_ulbi'
local ns = api.nvim_create_namespace('studio-home')
local opts, dashboard, win, rows, columns = {}, nil, nil, {}, {}
local requests = {}
local render
local function clean(s) return tostring(s or ''):gsub('[%z\1-\31\127]', ' ') end
local function short(s) return (clean(s):gsub('^' .. vim.pesc(home), '~')) end
local function fit(s, width)
  s = clean(s)
  if fn.strdisplaywidth(s) <= width then return s end
  while fn.strdisplaywidth(s .. '…') > width and #s > 0 do s = fn.strcharpart(s, 0, fn.strchars(s)-1) end
  return s .. '…'
end
local function pad(s, width) s = fit(s,width); return s .. string.rep(' ',math.max(0,width-fn.strdisplaywidth(s))) end
local function save()
  fn.mkdir(fn.fnamemodify(opts.state_file, ':h'), 'p')
  local tmp = opts.state_file .. '.tmp'
  local ok = pcall(fn.writefile, { vim.json.encode(M.state) }, tmp)
  if ok then uv.fs_rename(tmp, opts.state_file) end
end
local function exists(path) return path == remote or uv.fs_stat(path) ~= nil end
local function remote_ready()
  local ok, distant = pcall(require, 'distant')
  if not ok then return false end
  local available, destination = pcall(function() return distant:client_destination() end)
  return available and destination and destination.host=='ubuntu' or false
end
local function entry(path)
  local st = path ~= remote and uv.fs_stat(path) or nil
  return {path=path, name=path==remote and 'course_ulbi' or fn.fnamemodify(path, ':t'),
    kind=path==remote and 'remote' or st and st.type=='directory' and 'project' or 'file', stat=st}
end
local function projects()
  local list = {}
  local scan=uv.fs_scandir(home .. '/Projects')
  if scan then while true do
    local name,kind=uv.fs_scandir_next(scan); if not name then break end
    if kind=='directory' and name:sub(1,1)~='.' then list[#list+1]=entry(home .. '/Projects/' .. name) end
  end end
  table.sort(list,function(a,b) return a.name:lower()<b.name:lower() end)
  return list
end
function M.collect()
  local list, seen = {}, {}
  for _,path in ipairs(M.state.pins) do if exists(path) and not seen[path] then
    local e=entry(path); e.pin=true; list[#list+1]=e; seen[path]=true
  end end
  local recent={}
  for _,path in ipairs(vim.v.oldfiles or {}) do
    if not seen[path] and not path:match('^%w+://') and fn.filereadable(path)==1 then
      seen[path]=true; recent[#recent+1]=entry(path)
    end
    if #recent>=20 then break end
  end
  table.sort(recent,function(a,b) return (a.stat.mtime.sec or 0)>(b.stat.mtime.sec or 0) end)
  vim.list_extend(list,recent)
  M.entries=list
  return list
end
local function tasks(e)
  if e.kind=='remote' then return '—' end
  local paths=e.kind=='project' and {e.path..'/todo.md',e.path..'/TODO.md',e.path..'/tasks.md'} or {e.path}
  local count, found, seen = 0, false, {}
  for _,p in ipairs(paths) do
    local st=uv.fs_stat(p)
    if st and st.type=='file' and (fn.fnamemodify(p,':t'):lower()=='todo.md' or fn.fnamemodify(p,':t'):lower()=='tasks.md') then
      if st.size>262144 then return '—' end
      local real=uv.fs_realpath(p) or p
      if not seen[real] then
        seen[real]=true
        local ok,lines=pcall(fn.readfile,p)
        if not ok then return '—' end
        found=true
        for _,line in ipairs(lines) do if line:match('^%s*[-*+]%s+%[ %]') then count=count+1 end end
      end
    end
  end
  return found and tostring(count) or '—'
end
local function modified(e)
  if not e.stat then return '—' end
  local delta=math.max(0,os.time()-e.stat.mtime.sec)
  if delta<60 then return 'now' elseif delta<3600 then return math.floor(delta/60)..'m ago'
  elseif delta<86400 then return math.floor(delta/3600)..'h ago' else return math.floor(delta/86400)..'d ago' end
end
local function github(e, force)
  if e.kind=='remote' or opts.no_network then return end
  local key=e.path
  local prior=requests[key]
  if prior and not force and (prior.status=='loading' or os.time()-(prior.received or 0)<300) then e.github=prior; return end
  requests[key]={status='loading'}; e.github=requests[key]
  local ok,provider=pcall(require,'custom.studio_github')
  if not ok then requests[key]={status='error',message='GitHub provider unavailable',received=os.time()}; e.github=requests[key]; return end
  provider.repo(e.path,function(repo,reason)
    if not repo then requests[key]={status='error',message=reason or 'No GitHub repository linked',received=os.time()}
      if render then render() end; return end
    provider.fetch(repo,function(result)
      result.received=os.time(); requests[key]=result
      if render then render() end
    end,force)
  end)
end
local function current() return columns[M.column] and columns[M.column][M.index] end
local function colors()
  for name,value in pairs({
    StudioText={fg='#c0caf5',bg='#1a1b26'}, StudioMuted={fg='#828bb8'}, StudioRule={fg='#343b58'},
    StudioAccent={fg='#bb9af7',bold=true}, StudioKey={fg='#7dcfff',bold=true}, StudioTitle={fg='#7aa2f7',bold=true},
    StudioSelected={fg='#c0caf5',bg='#283457',bold=true}, StudioIssue={fg='#f7768e'}, StudioGood={fg='#9ece6a'},
  }) do api.nvim_set_hl(0,name,value) end
end
render=function()
  if not dashboard or not api.nvim_buf_is_valid(dashboard) or not win or not api.nvim_win_is_valid(win) or api.nvim_win_get_buf(win)~=dashboard then return end
  local width=api.nvim_win_get_width(win)
  local full=math.max(10,math.min(124,width-4)); local left=math.max(0,math.floor((width-full)/2))
  local dual=width>=100; local gap=4; local cell=dual and math.floor((full-gap)/2) or full
  columns={{},{}}; rows={}
  for _,e in ipairs(M.entries) do
    e.github=requests[e.path]
    if M.query=='' or (e.name..' '..e.path):lower():find(M.query:lower(),1,true) then
      local col=e.pin and 1 or 2; columns[col][#columns[col]+1]=e
    end
  end
  M.column=math.max(1,math.min(2,M.column))
  if #columns[M.column]==0 and #columns[3-M.column]>0 then M.column=3-M.column end
  M.index=math.max(1,math.min(M.index,#columns[M.column]))
  local output,marks={},{}
  local function add(text,hl)
    output[#output+1]=string.rep(' ',left)..fit(text,full)
    marks[#marks+1]={#output, left, #output[#output],hl or 'StudioText'}
  end
  add(''); add('NEOVIM_                                             WORKSPACE / HOME','StudioTitle')
  add('Your workspace. Right where you left off.','StudioMuted'); add('')
  add('[n] New file   [f] Find files   [o] Projects   [s] Sessions   [c] Config','StudioKey')
  add('v [view: '..(M.state.compact and 'compact' or 'comfortable')..']   w [workspaces]   / [filter]','StudioKey')
  add(string.rep('─',full),'StudioRule')
  add(M.query~='' and ('Filter: '..M.query) or 'modified · active tasks · GitHub issues','StudioMuted'); add('')
  local height=M.state.compact and 2 or 4
  local capacity=dual and math.max(1,math.floor((api.nvim_win_get_height(win)-18)/height)) or 20
  M.offsets=M.offsets or {0,0}
  M.offsets[M.column]=math.floor((M.index-1)/capacity)*capacity
  for col=1,2 do M.offsets[col]=math.max(0,math.min(M.offsets[col],math.max(0,#columns[col]-1))) end
  local function title(col)
    local n=#columns[col]; local extra=n>capacity and ('  ['..(M.offsets[col]+1)..'–'..math.min(n,M.offsets[col]+capacity)..' · j/k]') or ''
    return (col==1 and 'PINNED' or 'RECENT')..' / '..n..extra
  end
  local function rowtext(e,part)
    if not e then return '' end
    local name=(e.kind=='remote' and '↗ ' or e.kind=='project' and '▸ ' or '· ')..e.name
    if e.kind=='remote' and not remote_ready() then name=name..' [offline]' end
    local g=e.github
    local count=g and g.status=='ok' and #g.items or g and g.status=='loading' and '…' or '—'
    local metrics=modified(e)..' · tasks '..tasks(e)..' · issues '..count
    if part==1 then
      if M.state.compact then
        local room=math.max(8,cell-fn.strdisplaywidth(metrics)-4)
        return pad(name,room)..'  '..metrics
      end
      return name
    end
    if part==2 then return short(e.path) end
    return metrics
  end
  local function section(lcol,rcol)
    add(rcol and (pad(title(lcol),cell)..string.rep(' ',gap)..title(rcol)) or title(lcol),'StudioAccent')
    add(rcol and (pad('Always within reach',cell)..string.rep(' ',gap)..'Files · latest modification') or (lcol==1 and 'Always within reach' or 'Files · latest modification'),'StudioMuted')
    add('')
    local n=math.min(capacity,math.max(#columns[lcol]-M.offsets[lcol],rcol and (#columns[rcol]-M.offsets[rcol]) or 0))
    if n==0 then add('No entries','StudioMuted') end
    for i=1,n do
      local ai=i+M.offsets[lcol]; local bi=rcol and i+M.offsets[rcol] or nil
      local a=columns[lcol][ai]; local b=rcol and columns[rcol][bi] or nil
      for part=1,height-1 do
        local at=rowtext(a,part); local bt=rowtext(b,part)
        if part==1 then
          at=(M.column==lcol and M.index==ai and '› ' or '  ')..at
          if rcol then bt=(M.column==rcol and M.index==bi and '› ' or '  ')..bt end
        else at='  '..at; bt='  '..bt end
        add(rcol and (pad(at,cell)..string.rep(' ',gap)..fit(bt,cell)) or at,part==1 and 'StudioText' or 'StudioMuted')
        if part==1 then
          if a then rows[lcol..':'..ai]=#output end
          if b then rows[rcol..':'..bi]=#output end
        end
        local selected=(M.column==lcol and M.index==ai) or (rcol and M.column==rcol and M.index==bi)
        if selected then
          local start=left+((rcol and M.column==rcol) and (cell+gap) or 0)
          local startbyte=fn.byteidx(output[#output],start)
          local endbyte=fn.byteidx(output[#output],start+cell)
          marks[#marks+1]={#output,math.max(0,startbyte),endbyte<0 and #output[#output] or endbyte,'StudioSelected'}
        end
      end
      add('')
    end
  end
  if dual then section(1,2) else section(1); add(''); section(2) end
  add(string.rep('─',full),'StudioRule')
  local e=current()
  add(e and short(e.path) or 'No matching entries','StudioMuted')
  add('j/k move  h/l column  Enter open  p pin  e issues  R refresh','StudioKey')
  add('w workspaces  / filter  Esc clear  S save session  q close','StudioMuted')
  api.nvim_set_option_value('modifiable',true,{buf=dashboard})
  api.nvim_buf_set_lines(dashboard,0,-1,false,output)
  api.nvim_set_option_value('modifiable',false,{buf=dashboard})
  api.nvim_buf_clear_namespace(dashboard,ns,0,-1)
  for _,m in ipairs(marks) do if m[3]>=m[2] then api.nvim_buf_set_extmark(dashboard,ns,m[1]-1,m[2],{end_col=m[3],hl_group=m[4],priority=m[4]=='StudioSelected' and 120 or 100}) end end
  local row=rows[M.column..':'..M.index]
  if row then
    local col=left+(dual and M.column==2 and cell+gap or 0)
    api.nvim_win_set_cursor(win,{row,math.max(0,fn.byteidx(output[row],col))})
  end
end
M.render=function() render() end
function M.toggle_view() M.state.compact=not M.state.compact; save(); render() end
local function find_files(path)
  local ok,t=pcall(require,'telescope.builtin')
  if ok then t.find_files({cwd=path}) else vim.cmd.edit(fn.fnameescape(path or fn.getcwd())) end
end
function M.activate(e)
  if not e then return end
  if e.kind=='session' then vim.cmd('SLoad '..fn.fnameescape(e.name)); return end
  if e.kind=='remote' then
    if not remote_ready() then
      vim.notify('Remote is offline. Connect to ubuntu with :DistantConnect ssh://ubuntu, then retry.',vim.log.levels.WARN)
      return
    end
    local path=e.path:match('^distant://ssh://ubuntu(/.*)$')
    if not path then vim.notify('Unsupported remote bookmark format',vim.log.levels.WARN); return end
    local distant=require('distant')
    local ok,err=pcall(distant.editor.open,{path=path,client_id=distant:active_client_id()})
    if not ok then vim.notify('Remote open failed: '..clean(err),vim.log.levels.ERROR) end
    return
  end
  if e.kind=='project' then vim.cmd.cd(fn.fnameescape(e.path)); find_files(e.path)
  else vim.cmd.edit(fn.fnameescape(e.path)) end
end
function M.toggle_pin()
  local e=current(); if not e then return end
  local pins= M.state.pins
  if e.pin then for i,path in ipairs(pins) do if path==e.path then table.remove(pins,i); break end end
  else pins[#pins+1]=e.path end
  save(); M.collect(); M.index=1; render()
end
-- Keyboard-first searchable floating lists; never source a session just to preview it.
local function popup(title,items,action,detail)
  local buf=api.nvim_create_buf(false,true)
  vim.bo[buf].bufhidden='wipe'; vim.bo[buf].filetype='studio_picker'
  local width=math.max(20,math.min(96,vim.o.columns-6))
  local height=math.max(4,math.min(22,vim.o.lines-6))
  local pw=api.nvim_open_win(buf,true,{relative='editor',row=math.max(0,math.floor((vim.o.lines-height)/2)-1),col=math.max(0,math.floor((vim.o.columns-width)/2)),width=width,height=height,style='minimal',border='rounded',title=' '..title..' ',title_pos='left'})
  vim.wo[pw].winhighlight='Normal:StudioText,FloatBorder:StudioRule,CursorLine:StudioSelected'
  local query, selected, filtered, tab='',1,{},'all'
  local function draw()
    filtered={}
    for _,item in ipairs(items) do
      if (tab=='all' or tab==item.kind) and (item.name..' '..(item.path or '')):lower():find(query:lower(),1,true) then filtered[#filtered+1]=item end
    end
    selected=math.max(1,math.min(selected,#filtered))
    local hint=detail and ' / search   Enter open   Esc close' or ' / search   Tab category   Enter open   Esc close'
    local lines={fit(hint,width),fit(' ['..tab..']  '..query..'   '..#filtered..' results',width),''}
    for i,item in ipairs(filtered) do
      lines[#lines+1]=fit((i==selected and '› ' or '  ')..(item.kind or '')..' / '..item.name,width)
    end
    if #filtered==0 then lines[#lines+1]='  No results' end
    lines[#lines+1]=''; lines[#lines+1]=fit(detail or (filtered[selected] and short(filtered[selected].path or '') or ''),width)
    vim.bo[buf].modifiable=true; api.nvim_buf_set_lines(buf,0,-1,false,lines); vim.bo[buf].modifiable=false
    api.nvim_win_set_cursor(pw,{math.min(selected+3,#lines),0})
    vim.wo[pw].cursorline=true
  end
  local function close() if api.nvim_win_is_valid(pw) then api.nvim_win_close(pw,true) end end
  local function map(key,cb) vim.keymap.set('n',key,cb,{buffer=buf,nowait=true,silent=true}) end
  for _,key in ipairs({'j','<Down>'}) do map(key,function() selected=math.min(#filtered,selected+1); draw() end) end
  for _,key in ipairs({'k','<Up>'}) do map(key,function() selected=math.max(1,selected-1); draw() end) end
  map('<Esc>',close); map('q',close)
  map('<CR>',function() local item=filtered[selected]; if item then close(); action(item) end end)
  map('/',function() vim.ui.input({prompt='Filter: ',default=query},function(value) if value~=nil and api.nvim_win_is_valid(pw) then query=value; selected=1; draw() end end) end)
  map('<Tab>',function() if detail then return end; tab=tab=='all' and 'project' or tab=='project' and 'session' or 'all'; selected=1; draw() end)
  draw()
  return pw,buf
end
function M.workspaces(kind)
  local items=projects()
  for _,e in ipairs(items) do e.kind='project' end
  if kind~='project' then
    for _,path in ipairs(fn.globpath(vim.g.startify_session_dir or fn.stdpath('data')..'/sessions','*',false,true)) do
      if fn.filereadable(path)==1 and fn.fnamemodify(path,':t')~='__LAST__' then items[#items+1]={kind='session',name=fn.fnamemodify(path,':t'),path=path} end
    end
  end
  if kind=='session' then items=vim.tbl_filter(function(e) return e.kind=='session' end,items) end
  if kind~='session' then items[#items+1]=entry(remote) end
  return popup('WORKSPACES / projects + sessions',items,M.activate)
end
function M.issues()
  local e=current(); if not e then return end
  local g=requests[e.path]
  if not g or g.status~='ok' then
    vim.notify(g and (g.message or 'GitHub issues are loading. Press e again shortly.') or 'No linked GitHub repository',vim.log.levels.INFO); return
  end
  local items={}
  for _,issue in ipairs(g.items) do
    local item={name='#'..issue.number..' '..clean(issue.title)..'  ['..table.concat(issue.labels or {},', ')..']',path=issue.url,kind='issue'}
    items[#items+1]=item
  end
  return popup('GITHUB ISSUES / '..g.repo,items,function(item)
    if item.path and item.path:match('^https://github%.com/') then vim.ui.open(item.path) end
  end,#items==0 and 'No open GitHub issues. Pull requests excluded.' or 'Repository-wide · open issues · no pull requests · Enter opens browser')
end
function M.open()
  if dashboard and api.nvim_buf_is_valid(dashboard) and vim.bo.filetype=='studio' then render(); return end
  local previous={}
  win=api.nvim_get_current_win()
  for _,option in ipairs({'number','relativenumber','signcolumn','foldcolumn','wrap','spell','list','cursorline','colorcolumn','statusline','winhighlight'}) do previous[option]=api.nvim_get_option_value(option,{win=win}) end
  dashboard=api.nvim_create_buf(false,true)
  api.nvim_win_set_buf(win,dashboard)
  vim.bo[dashboard].filetype='studio'; vim.bo[dashboard].bufhidden='wipe'; vim.b[dashboard].ministatusline_disable=true
  for option,value in pairs({number=false,relativenumber=false,signcolumn='no',foldcolumn='0',wrap=false,spell=false,list=false,cursorline=false,colorcolumn='',statusline=' ',winhighlight='Normal:StudioText,EndOfBuffer:StudioText'}) do api.nvim_set_option_value(option,value,{win=win,scope='local'}) end
  local thiswin=win
  api.nvim_create_autocmd('BufWinLeave',{buffer=dashboard,once=true,callback=function()
    if api.nvim_win_is_valid(thiswin) then for option,value in pairs(previous) do api.nvim_set_option_value(option,value,{win=thiswin,scope='local'}) end end
  end})
  local function map(key,cb) vim.keymap.set('n',key,cb,{buffer=dashboard,silent=true,nowait=true}) end
  for _,key in ipairs({'j','<Down>'}) do map(key,function() M.index=math.min(#columns[M.column],M.index+1);render() end) end
  for _,key in ipairs({'k','<Up>'}) do map(key,function() M.index=math.max(1,M.index-1);render() end) end
  for _,key in ipairs({'h','<Left>'}) do map(key,function() M.column=1;render() end) end
  for _,key in ipairs({'l','<Right>'}) do map(key,function() M.column=2;render() end) end
  map('<CR>',function() M.activate(current()) end); map('v',M.toggle_view); map('p',M.toggle_pin)
  map('w',M.workspaces); map('o',function() M.workspaces('project') end); map('s',function() M.workspaces('session') end)
  map('e',M.issues); map('n',function() vim.cmd.enew() end); map('q',function() vim.cmd.enew() end)
  map('c',function() vim.cmd.edit(fn.fnameescape(fn.stdpath('config')..'/init.lua')) end)
  map('f',function() find_files(fn.getcwd()) end); map('S',function() vim.cmd('SSave') end)
  map('/',function() vim.ui.input({prompt='Filter entries: ',default=M.query},function(value) if value~=nil then M.query=value; M.index=1; render() end end) end)
  map('<Esc>',function() M.query='';render() end)
  map('R',function() M.collect();for _,e in ipairs(M.entries) do github(e,true) end;render() end)
  M.collect();render()
  for _,e in ipairs(M.entries) do github(e) end
  render()
end
function M.setup(config)
  opts=vim.tbl_extend('force',{state_file=fn.stdpath('data')..'/studio-home.json'},config or {})
  local ok,data=pcall(function() return vim.json.decode(table.concat(fn.readfile(opts.state_file),'\n')) end)
  if ok and type(data)=='table' and type(data.pins)=='table' then
    M.state={compact=data.compact==true,pins=vim.tbl_filter(function(p) return type(p)=='string' end,data.pins)}
  else
    M.state={compact=false,pins={}}
    for _,name in ipairs({'localdemy-app','localdemy','MSI-Display-Switch'}) do local path=home..'/Projects/'..name; if fn.isdirectory(path)==1 then M.state.pins[#M.state.pins+1]=path end end
    M.state.pins[#M.state.pins+1]=remote
  end
  colors()
  local group=api.nvim_create_augroup('StudioHome',{clear=true})
  api.nvim_create_autocmd('ColorScheme',{group=group,callback=function() colors();render() end})
  api.nvim_create_autocmd('VimResized',{group=group,callback=function() render() end})
  api.nvim_create_user_command('Startify',M.open,{force=true})
  api.nvim_create_user_command('Studio',M.open,{force=true})
  api.nvim_create_user_command('Workspaces',function() M.workspaces() end,{force=true})
  vim.keymap.set('n','<leader>h',M.open,{desc='Home / workspace dashboard'})
  vim.keymap.set('n','<leader>W',function() M.workspaces() end,{desc='Workspaces / projects + sessions'})
  if not opts.no_autostart then
    api.nvim_create_autocmd('VimEnter',{group=group,once=true,callback=function()
      if fn.argc()==0 and vim.bo.buftype=='' and vim.api.nvim_buf_get_name(0)=='' and not vim.bo.modified then M.open() end
    end})
  end
end
return M
