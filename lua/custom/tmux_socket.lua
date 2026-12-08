-- Give the first interactive nvim in each tmux session a predictable RPC socket
--
--   /tmp/nvim-tmux-$USER/<session>.sock
--
-- so tmux scripts and other tools can find "this session's editor" without
-- walking process trees:
--   ~/.config/tmux/scripts/nvim-open.sh   opens files here (lazygit's editor)
--   ~/.config/tmux/scripts/difft-popup.sh preselects the file shown here
--
-- Only one nvim per session can own the name; later ones keep their default
-- socket. A socket left behind by a crashed nvim is detected and replaced.
-- The name is taken when nvim starts, so renaming the session later leaves
-- the old name in place until nvim restarts.
--
-- Security: /tmp is shared by every account on the machine, so another user
-- could create /tmp/nvim-tmux-<you> first and plant or read sockets in it.
-- The folder is only used if it is a real directory (not a symlink) owned by
-- you; if it's yours but too open it's tightened to 0700. Otherwise this nvim
-- keeps its default, private socket. The tmux scripts do the same checks
-- before connecting.

local M = {}

local uv = vim.uv

-- True if `dir` is a real directory owned by us with no group/other access
-- (fixing the permissions first when the directory is ours).
function M.dir_ok(dir)
  local st = uv.fs_lstat(dir)
  if not st or st.type ~= 'directory' or st.uid ~= uv.getuid() then
    return false
  end
  if bit.band(st.mode, 63) ~= 0 then -- 63 = 0o077, any group/other bit
    if not uv.fs_chmod(dir, 448) then -- 448 = 0o700
      return false
    end
  end
  return true
end

local function session_name()
  local pane = vim.env.TMUX_PANE
  if not (vim.env.TMUX and pane) then
    return nil
  end
  local out = vim.system({ 'tmux', 'display-message', '-p', '-t', pane, '#S' }, { text = true }):wait()
  local name = out.code == 0 and vim.trim(out.stdout or '') or ''
  return name ~= '' and name or nil
end

local function is_live(sock)
  local ok, chan = pcall(vim.fn.sockconnect, 'pipe', sock, { rpc = true })
  if ok and chan > 0 then
    vim.fn.chanclose(chan)
    return true
  end
  return false
end

local function start()
  local session = session_name()
  if not session then
    return
  end
  local dir = '/tmp/nvim-tmux-' .. (vim.env.USER or 'user')
  uv.fs_mkdir(dir, 448) -- 448 = 0o700; fails harmlessly (EEXIST) if it exists
  if not M.dir_ok(dir) then
    vim.notify(
      ('tmux_socket: %s is not a private directory owned by you; not creating the session socket'):format(dir),
      vim.log.levels.WARN
    )
    return
  end
  -- Same sanitising as the shell scripts: tr -c 'A-Za-z0-9._-' '_'
  local sock = dir .. '/' .. (session:gsub('[^%w._-]', '_')) .. '.sock'
  local st = uv.fs_lstat(sock)
  if st then
    if st.type == 'socket' and st.uid == uv.getuid() and is_live(sock) then
      return -- another nvim of ours in this session already owns it
    end
    os.remove(sock) -- stale, or not ours: our private dir, so we may remove it
  end
  if pcall(vim.fn.serverstart, sock) then
    vim.g.tmux_session_socket = sock
  end
end

-- UIEnter only fires for nvims with a real UI, so headless helpers
-- (`nvim --headless`, `--remote-expr` clients) never claim the socket.
vim.api.nvim_create_autocmd('UIEnter', {
  group = vim.api.nvim_create_augroup('custom-tmux-socket', { clear = true }),
  once = true,
  callback = function()
    vim.schedule(start)
  end,
})

return M
