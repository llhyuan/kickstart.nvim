vim.loader.enable()

-- If Neovim was launched from a directory that no longer exists, `vim.uv.cwd()`
-- returns nil and pickers like Telescope's oldfiles crash. Fall back to home.
if not vim.uv.cwd() then
  vim.cmd.cd(vim.fn.expand '~')
end

-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Set to true if you have a Nerd Font installed and selected in the terminal
vim.g.have_nerd_font = true

-- [[ Setting options ]]
-- See `:help vim.opt`
-- NOTE: You can change these options as you wish!
--  For more options, you can see `:help option-list`

-- Make line numbers default
vim.opt.number = true
-- You can also add relative line numbers, to help with jumping.
--  Experiment for yourself to see if you like it!
vim.opt.relativenumber = true

-- break long sentence at appropriate place
vim.opt.linebreak = true

-- Enable mouse mode, can be useful for resizing splits for example!
vim.opt.mouse = 'a'

-- Don't show the mode, since it's already in the status line
vim.opt.showmode = false

-- Sync clipboard between OS and Neovim.
--  Schedule the setting after `UiEnter` because it can increase startup-time.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
vim.schedule(function()
  vim.opt.clipboard = 'unnamedplus'
end)

vim.opt.breakindent = true

-- Save undo history
vim.opt.undofile = true

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.showmatch = true
vim.opt.matchtime = 10

-- Keep signcolumn on by default
vim.opt.signcolumn = 'yes'

-- Decrease update time
vim.opt.updatetime = 250

-- Decrease mapped sequence wait time
-- Displays which-key popup sooner
vim.opt.timeoutlen = 300

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Sets how neovim will display certain whitespace characters in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
vim.opt.list = true
vim.opt.listchars = {
  tab = '▸ ',
  trail = '+',
  nbsp = '␣',
}

-- Preview substitutions live, as you type!
vim.opt.inccommand = 'split'

-- Show which line your cursor is on
vim.opt.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.opt.scrolloff = 10
-- Keep the cursor centred even at the end of the file (0.13+).
vim.opt.scrolloffpad = 1

-- search
vim.opt.hlsearch = true
vim.opt.incsearch = true

-- terminal
vim.opt.shell = '/bin/zsh'

-- tabs
vim.opt.autoindent = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true
vim.opt.cindent = true
vim.opt.smartindent = true

local icons = {
  dap = {
    Stopped = { ' ', 'DiagnosticWarn', 'DapStoppedLine' },
    Breakpoint = ' ',
    BreakpointCondition = ' ',
    BreakpointRejected = { ' ', 'DiagnosticError' },
    LogPoint = '> ',
  },
  diagnostics = {
    Error = 'E',
    Warn = 'W',
    Hint = 'H',
    Info = 'I',
  },
  git = {
    added = '+',
    modified = '~',
    removed = '-',
  },
  kinds = {
    Array = ' ',
    Boolean = ' ',
    Copilot = ' ',
    Key = ' ',
    Namespace = ' {}',
    Null = ' ∅',
    Number = ' №',
    Object = ' ',
    Package = ' ',
    String = ' 󰅳',
    Text = ' 󰦨',
    Method = ' m',
    Function = ' 󰊕', -- 
    Constructor = ' ',
    Field = ' ',
    Variable = ' 󰫧',
    Class = ' ',
    Interface = ' ',
    Module = ' ',
    Property = ' ',
    Unit = ' ',
    Value = ' v',
    Enum = ' ',
    Keyword = ' ',
    Snippet = ' ',
    Color = ' ',
    File = ' ',
    Reference = ' ',
    Folder = ' ',
    EnumMember = ' ',
    Constant = ' ',
    Struct = ' ',
    Event = ' ',
    TypeParameter = ' ',
    Operator = ' ',
  },
}

-- Disables automatic commenting on newline
vim.api.nvim_create_autocmd({ 'FileType' }, {
  pattern = { '*' },
  command = 'setlocal formatoptions-=c formatoptions-=r formatoptions-=o',
})

-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`
local map = vim.keymap.set
local options = { noremap = true, silent = true }

-- <Esc> in normal mode clears search highlights and multicursors.
-- 0.13's own multicursor clear is CTRL-L, but <C-l> is tmux pane navigation
-- here, so clear the cursor namespace instead. See `:help mcursor-clear`.
local mc_ns = vim.api.nvim_create_namespace 'nvim.multicursor'
map('n', '<Esc>', function()
  vim.cmd.nohlsearch()
  vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
end, { desc = 'Clear search highlight and multicursors' })

-- use jk to switch from i to n mode
map('i', 'jk', '<esc>', options)

-- Diagnostic keymaps
map('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Keybinds to make split navigation easier.
--  Use CTRL+<hjkl> to switch between windows
--
--  See `:help wincmd` for a list of all window commands
-- vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
-- vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
-- vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
-- vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })
-- Window Navigating: intergrated with tmux
map('n', '<C-h>', '<cmd> TmuxNavigateLeft<cr>', { desc = 'Go to left window' })
map('n', '<C-j>', '<cmd> TmuxNavigateDown<cr>', { desc = 'Go to lower window' })
map('n', '<C-k>', '<cmd> TmuxNavigateUp<cr>', { desc = 'Go to upper window' })
map('n', '<C-l>', '<cmd> TmuxNavigateRight<cr>', { desc = 'Go to right window' })
map('t', '<C-h>', '<cmd> TmuxNavigateLeft<cr>', { desc = 'Go to left window' })
map('t', '<C-j>', '<cmd> TmuxNavigateDown<cr>', { desc = 'Go to lower window' })
map('t', '<C-k>', '<cmd> TmuxNavigateUp<cr>', { desc = 'Go to upper window' })
map('t', '<C-l>', '<cmd> TmuxNavigateRight<cr>', { desc = 'Go to right window' })

-- jump to the begining and end of the line
map('v', 'H', '^', options)
map('n', 'H', '^', options)
map('v', 'L', '$', options)
map('n', 'L', '$', options)

-- delete the highlighted text
map('n', 'x', '"zx', options)
map('v', 'x', '"zx', options)
map('v', 'p', '"_dP', options)
-- paste without replacing the content in current register.
map('x', '<leader>p', '"_dp', options)

-- Resize window using the arrow keys (normal mode)
map('n', '<Up>', '<cmd>resize +2<cr>', { desc = 'Increase window height' })
map('n', '<Down>', '<cmd>resize -2<cr>', { desc = 'Decrease window height' })
map('n', '<Left>', '<cmd>vertical resize -2<cr>', { desc = 'Decrease window width' })
map('n', '<Right>', '<cmd>vertical resize +2<cr>', { desc = 'Increase window width' })

-- Move Lines with Option+j / Option+k.
-- Ghostty has macos-option-as-alt = true, so Option sends Meta (<M-j>), not ∆/˚.
map('n', '<M-j>', '<cmd>m .+1<cr>==', { desc = 'Move down' })
map('n', '<M-k>', '<cmd>m .-2<cr>==', { desc = 'Move up' })
map('i', '<M-j>', '<esc><cmd>m .+1<cr>==gi', { desc = 'Move down' })
map('i', '<M-k>', '<esc><cmd>m .-2<cr>==gi', { desc = 'Move up' })
map('v', '<M-j>', ":m '>+1<cr>gv=gv", { desc = 'Move down' })
map('v', '<M-k>', ":m '<-2<cr>gv=gv", { desc = 'Move up' })

-- buffers: [b / ]b (prev / next) are Neovim built-in defaults, so { and }
-- stay free for paragraph motions.
map('n', '<leader>nb', '<cmd>e #<cr>', { desc = 'Switch to Other Buffer' })

-- n always searches forward and N backward, whichever of / or ? started it.
-- https://github.com/mhinz/vim-galore#saner-behavior-of-n-and-n
map({ 'n', 'x', 'o' }, 'n', "'Nn'[v:searchforward]", { expr = true, desc = 'Next search result' })
map({ 'n', 'x', 'o' }, 'N', "'nN'[v:searchforward]", { expr = true, desc = 'Prev search result' })

-- save file
map({ 'i', 'v', 'n', 's' }, '<C-s>', '<cmd>w<cr><esc>', { desc = 'Save file' })

-- better indenting
map('v', '<', '<gv')
map('v', '>', '>gv')

-- Terminal Mappings
map('t', '<esc>', '<c-\\><c-n>', { desc = 'Enter Normal Mode' })

-- Tabs
-- New tab on <leader><tab>n, so `t{char}` (jump till char) keeps working.
-- Next / previous tab: built-in gt / gT ({N}gt = tab N, g<Tab> = last tab),
-- so + and _ keep their line motions. (]t / [t are tag jumps, not tabs.)
map('n', '<leader><tab>n', '<cmd>tabnew<cr>', { desc = 'New Tab' })
-- Alt+h / Alt+l: previous / next tab in one chord. Mirrors tmux, where
-- Alt+Shift+H / L moves between windows. (Ghostty sends Option as Alt.)
map('n', '<M-h>', '<cmd>tabprevious<cr>', { desc = 'Previous Tab' })
map('n', '<M-l>', '<cmd>tabnext<cr>', { desc = 'Next Tab' })

-- Diagnostics
-- map('n', '<leader>d', vim.diagnostic.open_float, options)
-- map('n', '[d', vim.diagnostic.goto_prev, options)
-- map('n', ']d', vim.diagnostic.goto_next, options)

-- telescope
-- local builtin = require 'telescope.builtin'
-- end, { desc = 'Search in open files' })

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Briefly highlight yanked and pasted text
--  Try it with `yap` / `p` in normal mode
--  See `:help vim.hl.hl_op()`
vim.api.nvim_create_autocmd({ 'TextYankPost', 'TextPutPost' }, {
  desc = 'Highlight yanked and pasted text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.hl_op()
  end,
})

-- Per-tmux-session RPC socket, so tmux scripts and lazygit can open files in
-- this nvim. See lua/custom/tmux_socket.lua.
require 'custom.tmux_socket'

--    See `:help lazy.nvim.txt` or https://github.com/folke/lazy.nvim for more info
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end ---@diagnostic disable-next-line: undefined-field
vim.opt.rtp:prepend(lazypath)

-- [[ Configure and install plugins ]]
--
--  To check the current status of your plugins, run
--    :Lazy
--
--  You can press `?` in this menu for help. Use `:q` to close the window
--
--  To update plugins you can run
--    :Lazy update
--
-- NOTE: Here is where you install your plugins.
require('lazy').setup({
  -- NOTE: Plugins can be added with a link (or for a github repo: 'owner/repo' link).
  'tpope/vim-sleuth', -- Detect tabstop and shiftwidth automatically

  -- NOTE: Plugins can also be added by using a table,
  -- with the first argument being the link and the following
  -- keys can be used to configure plugin behavior/loading/etc.
  --
  -- Use `opts = {}` to force a plugin to be loaded.
  --

  {
    'vhyrro/luarocks.nvim',
    enabled = false, -- disabled: takes ~63ms at startup and no installed plugins depend on it
    priority = 1000,
    config = true,
  },

  -- NOTE: Plugins can also be configured to run Lua code when they are loaded.
  --
  -- This is often very useful to both group configuration, as well as handle
  -- lazy loading plugins that don't need to be loaded immediately at startup.
  --
  -- For example, in the following configuration, we use:
  --  event = 'VimEnter'
  --
  -- which loads which-key before all the UI elements are loaded. Events can be
  -- normal autocommands events (`:help autocmd-events`).
  --
  -- Then, because we use the `opts` key (recommended), the configuration runs
  -- after the plugin has been loaded as `require(MODULE).setup(opts)`.

  { -- Useful plugin to show you pending keybinds.
    'folke/which-key.nvim',
    event = 'VimEnter', -- Sets the loading event to 'VimEnter'
    opts = {
      icons = {
        -- set icon mappings to true if you have a Nerd Font
        mappings = vim.g.have_nerd_font,
        -- If you are using a Nerd Font: set icons.keys to an empty table which will use the
        -- default which-key.nvim defined Nerd Font icons, otherwise define a string table
        keys = vim.g.have_nerd_font and {} or {
          Up = '<Up> ',
          Down = '<Down> ',
          Left = '<Left> ',
          Right = '<Right> ',
          C = '<C-…> ',
          M = '<M-…> ',
          D = '<D-…> ',
          S = '<S-…> ',
          CR = '<CR> ',
          Esc = '<Esc> ',
          ScrollWheelDown = '<ScrollWheelDown> ',
          ScrollWheelUp = '<ScrollWheelUp> ',
          NL = '<NL> ',
          BS = '<BS> ',
          Space = '<Space> ',
          Tab = '<Tab> ',
          F1 = '<F1>',
          F2 = '<F2>',
          F3 = '<F3>',
          F4 = '<F4>',
          F5 = '<F5>',
          F6 = '<F6>',
          F7 = '<F7>',
          F8 = '<F8>',
          F9 = '<F9>',
          F10 = '<F10>',
          F11 = '<F11>',
          F12 = '<F12>',
        },
      },

      -- Document existing key chains
      spec = {
        { '<leader>c', group = '[C]ode', mode = { 'n', 'x' } },
        --{ '<leader>d', group = '[D]ocument' },
        { '<leader>r', group = '[R]ename' },
        { '<leader>s', group = '[S]earch' },
        { '<leader>w', group = '[W]orkspace' },
        { '<leader>t', group = '[T]oggle' },
        { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
        { '<leader>g', group = '[G]it' },
      },
    },
  },

  -- NOTE: Plugins can specify dependencies.
  --
  -- The dependencies are proper plugin specifications as well - anything
  -- you do for a plugin at the top level, you can do for a dependency.
  --
  -- Use the `dependencies` key to specify the dependencies of a particular plugin

  { -- Fuzzy Finder (files, lsp, etc)
    'nvim-telescope/telescope.nvim',
    event = 'VimEnter',
    branch = 'master',
    dependencies = {
      'nvim-lua/plenary.nvim',
      { -- If encountering errors, see telescope-fzf-native README for installation instructions
        'nvim-telescope/telescope-fzf-native.nvim',

        -- `build` is used to run some command when the plugin is installed/updated.
        -- This is only run then, not every time Neovim starts up.
        build = 'make',

        -- `cond` is a condition used to determine whether this plugin should be
        -- installed and loaded.
        cond = function()
          return vim.fn.executable 'make' == 1
        end,
      },
      { 'nvim-telescope/telescope-ui-select.nvim' },

      -- Useful for getting pretty icons, but requires a Nerd Font.
      { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font },
    },
    config = function()
      -- Telescope is a fuzzy finder that comes with a lot of different things that
      -- it can fuzzy find! It's more than just a "file finder", it can search
      -- many different aspects of Neovim, your workspace, LSP, and more!
      --
      -- The easiest way to use Telescope, is to start by doing something like:
      --  :Telescope help_tags
      --
      -- After running this command, a window will open up and you're able to
      -- type in the prompt window. You'll see a list of `help_tags` options and
      -- a corresponding preview of the help.
      --
      -- Two important keymaps to use while in Telescope are:
      --  - Insert mode: <c-/>
      --  - Normal mode: ?
      --
      -- This opens a window that shows you all of the keymaps for the current
      -- Telescope picker. This is really useful to discover what Telescope can
      -- do as well as how to actually do it!

      -- Exclude binary files from preview
      local previewers = require 'telescope.previewers'
      local Job = require 'plenary.job'
      local new_maker = function(filepath, bufnr, opts)
        filepath = vim.fn.expand(filepath)
        ---@diagnostic disable-next-line: missing-fields
        Job:new({
          command = 'file',
          args = { '--mime-type', '-b', filepath },
          on_exit = function(j)
            local mime_type = vim.split(j:result()[1], '/')[1]
            if mime_type == 'text' then
              previewers.buffer_previewer_maker(filepath, bufnr, opts)
            else
              -- maybe we want to write something to the buffer here
              vim.schedule(function()
                vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, { 'BINARY' })
              end)
            end
          end,
        }):sync()
      end

      -- [[ Configure Telescope ]]
      -- See `:help telescope` and `:help telescope.setup()`
      require('telescope').setup {
        -- You can put your default mappings / updates / etc. in here
        --  All the info you're looking for is in `:help telescope.setup()`
        --
        -- defaults = {
        --   mappings = {
        --     i = { ['<c-enter>'] = 'to_fuzzy_refine' },
        --   },
        -- },
        defaults = {
          buffer_previewer_maker = new_maker,
          preview = {
            filesize_limit = 0.15, -- MB
          },
        },
        -- pickers = {}
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
        },
      }

      -- Enable Telescope extensions if they are installed
      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')

      -- See `:help telescope.builtin`
      local builtin = require 'telescope.builtin'
      vim.keymap.set('n', '<leader>fh', builtin.help_tags, { desc = '[S]earch [H]elp' })
      vim.keymap.set('n', '<leader>fk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
      vim.keymap.set('n', '<leader>ff', builtin.find_files, { desc = '[S]earch [F]iles' })
      vim.keymap.set('v', '<leader>fs', function()
        local lines = vim.fn.getregion(vim.fn.getpos '.', vim.fn.getpos 'v', { mode = vim.fn.mode() })
        builtin.live_grep { default_text = table.concat(lines) }
      end, { desc = '[S]earch [S]elected' })
      vim.keymap.set('n', '<leader>fw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
      vim.keymap.set('n', '<leader>fg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
      vim.keymap.set('n', '<leader>fd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
      vim.keymap.set('n', '<leader>fr', builtin.resume, { desc = '[S]earch [R]esume' })
      vim.keymap.set('n', '<leader>fc', function()
        builtin.colorscheme { enable_preview = true }
      end, { desc = '[S]earch [C]olorschemes (live preview)' })
      -- Recent files from the current repo only. The root is found from the
      -- current buffer (or cwd for an unnamed buffer); `.git` may be a file, so
      -- worktrees count as their own repo. Outside a repo, falls back to cwd.
      vim.keymap.set('n', '<leader>f.', function()
        builtin.oldfiles { cwd = vim.fs.root(0, '.git') or vim.uv.cwd() }
      end, { desc = '[S]earch Recent Files in repo ("." for repeat)' })
      vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })

      -- Slightly advanced example of overriding default behavior and theme
      vim.keymap.set('n', '<leader>/', function()
        -- You can pass additional configuration to Telescope to change the theme, layout, etc.
        builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
          winblend = 10,
          previewer = false,
        })
      end, { desc = '[/] Fuzzily search in current buffer' })

      -- It's also possible to pass additional configuration options.
      --  See `:help telescope.builtin.live_grep()` for information about particular keys
      vim.keymap.set('n', '<leader>f/', function()
        builtin.live_grep {
          grep_open_files = true,
          prompt_title = 'Live Grep in Open Files',
        }
      end, { desc = '[S]earch [/] in Open Files' })

      -- Shortcut for searching your Neovim configuration files
      vim.keymap.set('n', '<leader>fn', function()
        builtin.find_files { cwd = vim.fn.stdpath 'config' }
      end, { desc = '[S]earch [N]eovim files' })
    end,
  },

  -- LSP Plugins
  {
    -- `lazydev` configures Lua LSP for your Neovim config, runtime and plugins
    -- used for completion, annotations and signatures of Neovim apis
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        -- Load luvit types when the `vim.uv` word is found
        { path = 'luvit-meta/library', words = { 'vim%.uv' } },
      },
    },
  },
  { 'Bilal2453/luvit-meta', lazy = true },
  {
    'stevearc/conform.nvim',
    dependencies = { 'mason.nvim' },
    event = { 'BufWritePre' },
    lazy = true,
    cmd = 'ConformInfo',
    keys = {
      {
        '<leader><leader>f',
        function()
          require('conform').format { timeout_ms = 3000 }
        end,
        mode = { 'n', 'v' },
        desc = 'Format Injected Langs',
      },
    },
    opts = function()
      -- In oxfmt projects, let oxfmt (via LSP fallback) own these filetypes
      -- too, instead of prettier with the hardcoded style args below.
      local function prettier_unless_oxfmt(bufnr)
        if #vim.lsp.get_clients { name = 'oxfmt', bufnr = bufnr } > 0 then
          return {}
        end
        return { 'prettierd', 'prettier', stop_after_first = true }
      end
      local opts = {
        default_format_opts = {
          timeout_ms = 3000,
          async = false, -- not recommended to change
          quiet = false, -- not recommended to change
          lsp_format = 'fallback', -- not recommended to change
        },
        formatters_by_ft = {
          lua = { 'stylua' },
          fish = { 'fish_indent' },
          sh = { 'shfmt' },
          -- No CLI formatter for JS/TS on purpose: conform has no 'eslint'
          -- formatter, so these fall through to LSP formatting (vtsls + the
          -- eslint language server, or oxfmt where the project configures it)
          -- via lsp_format = 'fallback'.
          html = prettier_unless_oxfmt,
          css = prettier_unless_oxfmt,
          json = prettier_unless_oxfmt,
        },
        -- The options you set here will be merged with the builtin formatters.
        -- You can also define any custom formatters here.
        --@type table<string, conform.FormatterConfigOverride|fun(bufnr: integer): nil|conform.FormatterConfigOverride>
        formatters = {
          injected = { options = { ignore_errors = true } },
          prettierd = {
            require_cwd = true,
            prepend_args = { '--bracket-same-line', '--single-quote', '--trailing-comma=none' },
          },
          prettier = {
            require_cwd = true,
            prepend_args = { '--bracket-same-line', '--single-quote', '--trailing-comma=none' },
          },
          -- # Example of using dprint only when a dprint.json file is present
          -- dprint = {
          --   condition = function(ctx)
          --     return vim.fs.find({ "dprint.json" }, { path = ctx.filename, upward = true })[1]
          --   end,
          -- },
          --
          -- # Example of using shfmt with extra args
          -- shfmt = {
          --   prepend_args = { "-i", "2", "-ci" },
          -- },
        },
      }
      return opts
    end,
  },
  {
    -- Main LSP Configuration
    'neovim/nvim-lspconfig',
    event = { 'BufReadPre', 'BufNewFile' },
    dependencies = {
      -- Automatically install LSPs and related tools to stdpath for Neovim
      { 'williamboman/mason.nvim', config = true }, -- NOTE: Must be loaded before dependants
      'williamboman/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',

      -- Useful status updates for LSP.
      -- NOTE: `opts = {}` is the same as calling `require('fidget').setup({})`
      { 'j-hui/fidget.nvim', opts = {} },

      'saghen/blink.cmp',
    },
    config = function(_, opts)
      -- Brief aside: **What is LSP?**
      --
      -- LSP is an initialism you've probably heard, but might not understand what it is.
      --
      -- LSP stands for Language Server Protocol. It's a protocol that helps editors
      -- and language tooling communicate in a standardized fashion.
      --
      -- In general, you have a "server" which is some tool built to understand a particular
      -- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.). These Language Servers
      -- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
      -- processes that communicate with some "client" - in this case, Neovim!
      --
      -- LSP provides Neovim with features like:
      --  - Go to definition
      --  - Find references
      --  - Autocompletion
      --  - Symbol Search
      --  - and more!
      --
      -- Thus, Language Servers are external tools that must be installed separately from
      -- Neovim. This is where `mason` and related plugins come into play.
      --
      -- If you're wondering about lsp vs :treesitter, you can check out the wonderfully
      -- and elegantly composed help section, `:help lsp-vs-treesitter`

      --  This function gets run when an LSP attaches to a particular buffer.
      --    That is to say, every time a new file is opened that is associated with
      --    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
      --    function will be executed to configure the current buffer
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          -- NOTE: Remember that Lua is a real programming language, and as such it is possible
          -- to define small helper and utility functions so you don't have to repeat yourself.
          --
          -- In this case, we create a function that lets us more easily define mappings specific
          -- for LSP related items. It sets the mode, buffer and description for us each time.
          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buf = event.buf, desc = 'LSP: ' .. desc })
          end

          -- Jump to the definition of the word under your cursor.
          --  This is where a variable was first declared, or where a function is defined, etc.
          --  To jump back, press <C-t>.
          map('gd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')

          -- Find references for the word under your cursor.
          -- Bound to `grr` to replace the built-in one: a bare `gr` is a prefix of the
          -- default gr* LSP maps (grn, gra, gri, grt, grx), so it would wait out 'timeoutlen'.
          map('grr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')

          -- Jump to the implementation of the word under your cursor.
          --  Useful when your language has ways of declaring types without an actual implementation.
          map('gI', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')

          -- Jump to the type of the word under your cursor.
          --  Useful when you're not sure what type a variable is and you want to see
          --  the definition of its *type*, not where it was *defined*.
          map('<leader>gt', require('telescope.builtin').lsp_type_definitions, 'Type [D]efinition')

          -- Fuzzy find all the symbols in your current document.
          --  Symbols are things like variables, functions, types, etc.
          map('<leader>ds', require('telescope.builtin').lsp_document_symbols, '[D]ocument [S]ymbols')

          -- Fuzzy find all the symbols in your current workspace.
          --  Similar to document symbols, except searches over your entire project.
          map('<leader>ws', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[W]orkspace [S]ymbols')

          -- Rename the variable under your cursor.
          --  Most Language Servers support renaming across files, etc.
          map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')

          -- Execute a code action, usually your cursor needs to be on top of an error
          -- or a suggestion from your LSP for this to activate.
          map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'x' })

          -- Open hover documentation with padding
          map('K', function()
            vim.lsp.buf.hover { border = 'single', padding = { 1, 2 } }
          end, '[K] Hover Documentation')

          -- WARN: This is not Goto Definition, this is Goto Declaration.
          --  For example, in C this would take you to the header.
          map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

          -- The following two autocommands are used to highlight references of the
          -- word under your cursor when your cursor rests there for a little while.
          --    See `:help CursorHold` for information about when this is executed
          --
          -- When you move your cursor, the highlights will be cleared (the second autocommand).
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_documentHighlight) then
            local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buf = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buf = event.buf,
              group = highlight_augroup,
              callback = vim.lsp.buf.clear_references,
            })

            vim.api.nvim_create_autocmd('LspDetach', {
              group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
              callback = function(event2)
                vim.lsp.buf.clear_references()
                vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buf = event2.buf }
              end,
            })
          end

          -- The following code creates a keymap to toggle inlay hints in your
          -- code, if the language server you are using supports them
          --
          -- This may be unwanted, since they displace some of your code
          if client and client:supports_method(vim.lsp.protocol.Methods.textDocument_inlayHint) then
            map('<leader>uh', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
            end, 'Toggle Inlay [H]ints')
          end
        end,
      })

      -- Completion capabilities need no wiring here: blink.cmp's plugin/ file
      -- already applies them to every server via vim.lsp.config('*', ...).

      -- Enable the following language servers
      --  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
      --
      --  Add any additional override configuration in the following tables. Available keys are:
      --  - cmd (table): Override the default command used to start the server
      --  - filetypes (table): Override the default list of associated filetypes for the server
      --  - capabilities (table): Override fields in capabilities. Can be used to disable certain LSP features.
      --  - settings (table): Override the default settings passed when initializing the server.
      --        For example, to see the options for `lua_ls`, you could go to: https://luals.github.io/wiki/settings/
      local servers = {
        -- clangd = {},
        -- gopls = {},
        -- pyright = {},
        rust_analyzer = {},
        vtsls = {},
        -- ... etc. See `:help lspconfig-all` for a list of all the pre-configured LSPs
        --
        -- Some languages (like typescript) have entire language plugins that can be useful:
        --    https://github.com/pmizio/typescript-tools.nvim
        --
        -- But for many setups, the LSP (`ts_ls`) will work just fine

        lua_ls = {
          -- cmd = { ... },
          -- filetypes = { ... },
          -- capabilities = {},
          settings = {
            Lua = {
              completion = {
                callSnippet = 'Replace',
              },
              -- You can toggle below to ignore Lua_LS's noisy `missing-fields` warnings
              -- diagnostics = { disable = { 'missing-fields' } },
            },
          },
        },
      }

      for server, config in pairs(servers) do
        vim.lsp.config(server, config)
      end

      -- Ensure the servers and tools above are installed
      --  To check the current status of installed tools and/or manually install
      --  other tools, you can run
      --    :Mason
      --
      --  You can press `g?` for help in this menu.
      require('mason').setup()

      -- You can add other tools here that you want Mason to install
      -- for you, so that they are available from within Neovim.
      local ensure_installed = vim.tbl_keys(servers or {})
      vim.list_extend(ensure_installed, {
        'stylua',
        'eslint',
        'jsonlint',
        'oxlint',
        'oxfmt',
      })
      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      -- mason-lspconfig v2: calls vim.lsp.enable() for every Mason-installed
      -- server; per-server settings come from the vim.lsp.config() calls above.
      require('mason-lspconfig').setup {
        ensure_installed = { 'eslint', 'lua_ls', 'rust_analyzer', 'vtsls' },
        automatic_enable = true,
      }

      -- lspconfig's oxlint/oxfmt root_dir calls on_dir(nil) when no config is
      -- found, which still starts the server in single-file mode with default
      -- settings (oxfmt then reformats with double quotes, ignoring the
      -- project's .prettierrc). Wrap root_dir so these servers only attach
      -- where the project configures them, and only when the project's own
      -- binary (node_modules/.bin, which lspconfig prefers over Mason's copy)
      -- supports `--lsp`: old pins like oxlint 0.3.x lack it and
      -- the client dies on start.
      local function lsp_capable(root, cmd)
        local local_cmd = vim.fs.joinpath(root, 'node_modules/.bin', cmd)
        if vim.fn.executable(local_cmd) == 0 then
          return true -- lspconfig falls back to the Mason binary
        end
        return vim.fn.system({ local_cmd, '--help' }):find('--lsp', 1, true) ~= nil
      end
      local lsp_capable_cache = {}
      for _, name in ipairs { 'oxlint', 'oxfmt' } do
        local default_root_dir = vim.lsp.config[name].root_dir
        vim.lsp.config(name, {
          root_dir =function(bufnr, on_dir)
            default_root_dir(bufnr, function(root)
              if not root then
                return
              end
              local key = name .. ':' .. root
              if lsp_capable_cache[key] == nil then
                lsp_capable_cache[key] = lsp_capable(root, name)
              end
              if lsp_capable_cache[key] then
                on_dir(root)
              end
            end)
          end,
        })
      end
      -- Enabled explicitly rather than relying on mason-lspconfig's
      -- automatic_enable, which only covers servers Mason has installed.
      vim.lsp.enable { 'oxlint', 'oxfmt' }
    end,
  },
  {
    'saghen/blink.cmp',
    lazy = true,

    -- use a release tag to download pre-built binaries
    version = '1.*',
    -- AND/OR build from source, requires nightly: https://rust-lang.github.io/rustup/concepts/channels.html#working-with-nightly-rust
    -- build = 'cargo build --release',
    -- If you use nix, you can build from source using latest nightly rust with:
    -- build = 'nix run .#build-plugin',

    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    opts = {
      -- 'default' for mappings similar to built-in completion
      -- 'super-tab' for mappings similar to vscode (tab to accept, arrow keys to navigate)
      -- 'enter' for mappings similar to 'super-tab' but with 'enter' to accept
      -- see the "default configuration" section below for full documentation on how to define
      -- your own keymap.
      enabled = function()
        return vim.bo.buftype ~= 'prompt' and vim.b.completion ~= false
      end,
      keymap = {
        ['<C-space>'] = { 'show', 'show_documentation', 'hide_documentation' },
        ['<C-e>'] = { 'hide', 'fallback' },
        ['<CR>'] = { 'accept', 'fallback' },

        ['<Tab>'] = { 'snippet_forward', 'fallback' },
        ['<S-Tab>'] = { 'snippet_backward', 'fallback' },

        ['<Up>'] = { 'select_prev', 'fallback' },
        ['<Down>'] = { 'select_next', 'fallback' },
        ['<C-p>'] = { 'select_prev', 'fallback' },
        ['<C-n>'] = { 'select_next', 'fallback' },

        ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
        ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },
      },
      completion = {
        list = {
          max_items = 20,
          selection = {
            preselect = function(ctx)
              return ctx.mode ~= 'cmdline' and not require('blink.cmp').snippet_active { direction = 1 }
            end,
            auto_insert = true,
          },
        },
        menu = {
          draw = {
            columns = { { 'label', gap = 2, 'kind' }, { 'label_description' } },
          },
          auto_show = function(ctx)
            if vim.bo.buftype ~= nil and vim.bo.buftype ~= '' then
              return false
            end
            return ctx.mode ~= 'cmdline' or not vim.tbl_contains({ '/', '?', ':' }, vim.fn.getcmdtype())
          end,
        },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 500,
          treesitter_highlighting = true,
        },
      },

      appearance = {
        -- Set to 'mono' for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
        -- Adjusts spacing to ensure icons are aligned
        nerd_font_variant = 'mono',
      },
      snippets = {
        expand = function(snippet)
          require('luasnip').lsp_expand(snippet)
        end,
        active = function(filter)
          if filter and filter.direction then
            return require('luasnip').jumpable(filter.direction)
          end
          return require('luasnip').in_snippet()
        end,
        jump = function(direction)
          require('luasnip').jump(direction)
        end,
      },

      -- default list of enabled providers defined so that you can extend it
      -- elsewhere in your config, without redefining it, due to `opts_extend`
      sources = {
        default = { 'lsp', 'path', 'snippets', 'buffer' },
        -- optionally disable cmdline completions
        -- cmdline = {},
      },

      -- experimental signature help support
      -- signature = { enabled = true }
    },
    -- allows extending the providers array elsewhere in your config
    -- without having to redefine it
    opts_extend = { 'sources.default' },
  },
  {
    'L3MON4D3/LuaSnip',
    version = 'v2.*',
    event = 'InsertEnter',
    keys = function()
      return {}
    end,
    opts = {
      history = true,
      delete_check_events = 'TextChanged',
    },
    config = function(_, opts)
      require('luasnip').setup(opts)
      require('luasnip.loaders.from_vscode').lazy_load()
    end,
  },
  { 'JoosepAlviste/nvim-ts-context-commentstring', lazy = true },
  { -- Color Scheme
    -- You can easily change to a different colorscheme.
    -- Change the name of the colorscheme plugin below, and then
    -- change the command in the config to whatever the name of that colorscheme is.
    --
    -- If you want to see what colorschemes are already installed, you can use `:Telescope colorscheme`.
    'ellisonleao/gruvbox.nvim',
    lazy = true,
  },
  {
    -- On standby: `:colorscheme gruvbox-material` loads it (pairs with Ghostty's
    -- "Gruvbox Material" and tmux/themes/gruvbox-material.conf). To make it the
    -- startup theme again: lazy = false, priority = 1000, and a `config` that
    -- runs the colorscheme command; `init` sets its options before that.
    'sainnhe/gruvbox-material',
    lazy = true,
    init = function()
      vim.g.gruvbox_material_foreground = 'original'
      vim.g.gruvbox_material_background = 'hard'
      vim.g.gruvbox_material_enable_bold = true
      vim.g.gruvbox_material_enable_italic = true

      vim.api.nvim_create_autocmd('ColorScheme', {
        pattern = 'gruvbox-material',
        callback = function()
          vim.api.nvim_set_hl(0, 'LspReferenceText', { sp = '#928374', underline = true })
          vim.api.nvim_set_hl(0, 'LspReferenceRead', { sp = '#928374', underline = true })
          vim.api.nvim_set_hl(0, 'LspReferenceWrite', { sp = '#928374', underline = true })
        end,
      })
    end,
  },
  {
    -- On standby: `:colorscheme kanagawa-wave` (or -dragon) loads it. Each
    -- variant pairs with the Ghostty theme and tmux palette of the same name,
    -- plus Ghostty's `foreground` (see ghostty/config).
    'rebelot/kanagawa.nvim',
    lazy = true,
    opts = {
      theme = 'wave',
      background = { -- map the value of 'background' option to a theme
        dark = 'wave',
        light = 'lotus',
      },
      -- Softer text at ~9:1 contrast (Gruvbox Material's level); the stock text
      -- is ~11:1 and reads edgy. Ghostty's `foreground` and tmux's @thm_fg use
      -- the same value per variant. fg_dim stays below it.
      --   wave:   fujiWhite #dcd7ba (11.3:1 on #1f1f28) -> #c6c2a9 (9.1:1)
      --   dragon: dragonWhite #c5c9c5 (10.8:1 on #181616) -> #b5b9b5 (9.1:1)
      colors = {
        theme = {
          wave = {
            ui = { fg = '#c6c2a9', fg_dim = '#b7af88', float = { fg = '#c6c2a9' } },
          },
          dragon = {
            ui = { fg = '#b5b9b5', fg_dim = '#a6a69c', float = { fg = '#b5b9b5' } },
          },
        },
      },
    },
  },
  {
    -- Active colorscheme: Nightfox, matching Ghostty's "Nightfox" plus
    -- `foreground = #c2c4c5`, and tmux/themes/nightfox.conf. Duskfox pairs
    -- with Ghostty's "Duskfox" plus `foreground = #bab5e6` /
    -- `background = #1c1a2b`, and tmux/themes/duskfox.conf. The other foxes (`:colorscheme terafox`,
    -- nordfox, carbonfox) load from the same plugin; Ghostty has each built
    -- in, tmux has only the Nightfox and Duskfox palettes.
    'EdenEast/nightfox.nvim',
    lazy = false,
    priority = 1000,
    config = function(_, opts)
      require('nightfox').setup(opts)
      vim.cmd.colorscheme 'nightfox'
    end,
    opts = {
      -- Softer text at ~9:1 contrast instead of 10.1:1 (fg1 #cdcecf on
      -- #192330); fg2 #aeafb0 stays below it as secondary text.
      palettes = {
        nightfox = { fg1 = '#c2c4c5' },
        -- Duskfox, darker and dimmer: every bg is one step (3.5% lightness)
        -- darker than stock (bg1 #232136 -> #1c1a2b). fg1 #e0def4 drops to
        -- #bab5e6 (~8.8:1 on the new bg1) and fg2 to #a29ec5 (~6.7:1), so
        -- fg2 stays below fg1.
        duskfox = {
          bg0 = '#12101b', bg1 = '#1c1a2b', bg2 = '#26233a', bg3 = '#302c49',
          fg1 = '#bab5e6', fg2 = '#a29ec5',
        },
      },
      specs = {
        -- Duskfox draws variables (most of the text in code) in white.base
        -- #e0def4 (~11.9:1) rather than fg1, so they skip the dimming above.
        -- Point them at fg1 so they match Normal, Ghostty and tmux.
        duskfox = { syntax = { variable = 'fg1' } },
      },
    },
  },
  {
    -- On standby: `:colorscheme catppuccin-mocha` (or -macchiato) loads it.
    -- Mocha pairs with Ghostty's "Catppuccin Mocha" plus
    -- `foreground = #b8c0dc`, and tmux/themes/catppuccin-mocha.conf.
    -- Macchiato pairs with its own Ghostty theme and
    -- tmux/themes/catppuccin-macchiato.conf. To make it the startup theme
    -- again: lazy = false, priority = 1000, and a `config` that runs
    -- setup(opts) then the colorscheme command.
    'catppuccin/nvim',
    name = 'catppuccin',
    lazy = true,
    opts = {
      flavour = 'mocha',
      -- Softer Mocha text at ~9:1 contrast instead of 11.3:1 (edgy); subtext1
      -- lowered too so secondary text stays dimmer than body text.
      color_overrides = {
        mocha = { text = '#b8c0dc', subtext1 = '#afb7d2' },
      },
      integrations = {
        gitsigns = true,
        indent_blankline = { enabled = true },
        lsp_trouble = true,
        mason = true,
        mini = true,
        native_lsp = {
          enabled = true,
          underlines = {
            errors = { 'undercurl' },
            hints = { 'undercurl' },
            warnings = { 'undercurl' },
            information = { 'undercurl' },
          },
        },
        neotree = true,
        semantic_tokens = true,
        telescope = true,
        treesitter = true,
        which_key = true,
      },
    },
  },

  {
    'nvim-lualine/lualine.nvim',
    opts = function()
      return {
        options = {
          theme = 'auto',
          globalstatus = true,
          disabled_filetypes = { statusline = { 'dashboard', 'alpha' } },
          section_separators = { left = '', right = '' },
          component_separators = { left = '', right = '' },
        },
        sections = {
          lualine_a = { 'mode' },
          lualine_b = { 'branch' },
          lualine_c = {
            {
              'diagnostics',
              symbols = {
                error = icons.diagnostics.Error,
                warn = icons.diagnostics.Warn,
                info = icons.diagnostics.Info,
                hint = icons.diagnostics.Hint,
              },
            },
            { 'filetype', icon_only = true, separator = '', padding = { left = 1, right = 0 } },
            { 'filename', path = 1, symbols = { modified = '  ', readonly = '', unnamed = '' } },
          },
          lualine_x = {
            -- stylua: ignore
            {
              function() return "  " .. require("dap").status() end,
              cond = function() return package.loaded["dap"] and require("dap").status() ~= "" end,
            },
            { require('lazy.status').updates, cond = require('lazy.status').has_updates },
            {
              'diff',
              symbols = {
                added = icons.git.added,
                modified = icons.git.modified,
                removed = icons.git.removed,
              },
            },
          },
          lualine_y = {
            { 'progress', separator = ' ', padding = { left = 1, right = 1 } },
          },
          lualine_z = {
            'location',
          },
        },
        extensions = { 'neo-tree', 'lazy' },
      }
    end,
  },
  {
    'echasnovski/mini.starter',
    event = 'VimEnter',
    opts = function()
      local logo = table.concat({
        '                                               ',
        '               hello world                      ',
        '                                              ',
      }, '\n')

      local pad = string.rep(' ', 18)
      local new_section = function(name, action, section)
        return { name = name, action = action, section = pad .. section }
      end

      local starter = require 'mini.starter'
      --stylua: ignore
      local config = {
        evaluate_single = true,
        header = logo,
        items = {
          new_section("File", "Telescope find_files", ""),
          new_section("Grep", "Telescope live_grep", ""),
        },
        content_hooks = {
          starter.gen_hook.adding_bullet(pad .. "░ ", false),
          starter.gen_hook.aligning("center", "center"),
        },
        footer = '',
      }
      return config
    end,
  },
  {
    'echasnovski/mini.surround',
    opts = {
      mappings = {
        add = 'gsa',
        delete = 'gsd',
        find = 'gsf',
        find_left = 'gsF',
        highlight = 'gsh',
        replace = 'gsr',
        update_n_lines = 'gsn',
      },
    },
  },
  {
    'echasnovski/mini.hipatterns',
    event = 'BufReadPre',
    opts = function()
      local hi = require 'mini.hipatterns'
      return {
        highlighters = {
          hex_color = hi.gen_highlighter.hex_color { priority = 2000 },
        },
      }
    end,
  },
  {
    'stevearc/oil.nvim',
    lazy = false, -- needed so oil takes over `nvim .` / `:e dir/`
    keys = {
      { '<leader>-', '<cmd>Oil<cr>', desc = 'Oil: parent dir of current file' },
    },
    opts = {
      columns = {
        'icon',
        'size',
        -- 'permissions', -- editable: change rwx and save to chmod (with a confirm)
        --"mtime",
      },
      delete_to_trash = true, -- deletes go to the macOS Trash instead of being permanent
      watch_for_changes = true, -- refresh when git or other tools change files
      lsp_file_methods = {
        -- renames/moves send willRenameFiles, so vtsls rewrites imports;
        -- save the files it touched unless they had unsaved edits already
        autosave_changes = 'unmodified',
      },
      keymaps = {
        -- oil's defaults shadow tmux pane navigation and the global save
        ['<C-h>'] = false,
        ['<C-l>'] = false,
        ['<C-s>'] = false,
        ['<C-v>'] = { 'actions.select', opts = { vertical = true } },
        ['<C-x>'] = { 'actions.select', opts = { horizontal = true } },
        -- q closes oil (back to the previous file), like help/diffview/Trouble.
        -- Only inside oil buffers; macro recording elsewhere is untouched.
        ['q'] = { 'actions.close', mode = 'n' },
      },
    },
    dependencies = { 'nvim-tree/nvim-web-devicons' },
  },

  { 'christoomey/vim-tmux-navigator', event = 'VeryLazy' },
  {
    'folke/trouble.nvim',
    cmd = { 'Trouble' },
    opts = {
      modes = {
        lsp = {
          win = { position = 'right' },
        },
      },
    },
    keys = {
      { '<leader>xx', '<cmd>Trouble diagnostics toggle<cr>', desc = 'Diagnostics (Trouble)' },
      { '<leader>xX', '<cmd>Trouble diagnostics toggle filter.buf=0<cr>', desc = 'Buffer Diagnostics (Trouble)' },
      { '<leader>cs', '<cmd>Trouble symbols toggle<cr>', desc = 'Symbols (Trouble)' },
      { '<leader>cS', '<cmd>Trouble lsp toggle<cr>', desc = 'LSP references/definitions/... (Trouble)' },
      { '<leader>xL', '<cmd>Trouble loclist toggle<cr>', desc = 'Location List (Trouble)' },
      { '<leader>xQ', '<cmd>Trouble qflist toggle<cr>', desc = 'Quickfix List (Trouble)' },
      {
        '[q',
        function()
          if require('trouble').is_open() then
            require('trouble').prev { skip_groups = true, jump = true }
          else
            local ok, err = pcall(vim.cmd.cprev)
            if not ok then
              vim.notify(err, vim.log.levels.ERROR)
            end
          end
        end,
        desc = 'Previous Trouble/Quickfix Item',
      },
      {
        ']q',
        function()
          if require('trouble').is_open() then
            require('trouble').next { skip_groups = true, jump = true }
          else
            local ok, err = pcall(vim.cmd.cnext)
            if not ok then
              vim.notify(err, vim.log.levels.ERROR)
            end
          end
        end,
        desc = 'Next Trouble/Quickfix Item',
      },
    },
  },
  {
    'HiPhish/rainbow-delimiters.nvim',
    enabled = true,
    event = 'BufReadPost',
  },
  {
    'folke/flash.nvim',
    event = 'VeryLazy',
    --@type Flash.Config
    opts = {},
    -- stylua: ignore
    keys = {
      { "s",     mode = { "n", "x", "o" }, function() require("flash").jump() end,              desc = "Flash" },
      { "S",     mode = { "n", "x", "o" }, function() require("flash").treesitter() end,        desc = "Flash Treesitter" },
      { "r",     mode = "o",               function() require("flash").remote() end,            desc = "Remote Flash" },
      { "R",     mode = { "o", "x" },      function() require("flash").treesitter_search() end, desc = "Treesitter Search" },
      { "<c-s>", mode = { "c" },           function() require("flash").toggle() end,            desc = "Toggle Flash Search" },
    },
  },

  -- Highlight todo, notes, etc in comments
  {
    'folke/todo-comments.nvim',
    event = 'VimEnter',
    dependencies = { 'nvim-lua/plenary.nvim' },
    opts = { signs = false },
  },
  { -- Highlight, edit, and navigate code
    'nvim-treesitter/nvim-treesitter',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      require('nvim-treesitter').install {
        'bash',
        'c',
        'diff',
        'html',
        'javascript',
        'jsdoc',
        'lua',
        'luadoc',
        'markdown',
        'markdown_inline',
        'query',
        'tsx',
        'typescript',
        'vim',
        'vimdoc',
      }

      -- nvim-treesitter (main branch) no longer starts highlighting by itself.
      -- Start it for any buffer whose filetype has an installed parser;
      -- pcall lets other filetypes silently fall back to regex syntax.
      vim.api.nvim_create_autocmd('FileType', {
        group = vim.api.nvim_create_augroup('treesitter-start', { clear = true }),
        callback = function(ev)
          local ok = pcall(vim.treesitter.start, ev.buf)
          if ok then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
    -- [[ Configure Treesitter ]] See `:help nvim-treesitter`
    -- There are additional nvim-treesitter modules that you can use to interact
    -- with nvim-treesitter. You should go explore a few and see what interests you:
    --
    --    - Incremental selection: Included, see `:help nvim-treesitter-incremental-selection-mod`
    --    - Show your current context: https://github.com/nvim-treesitter/nvim-treesitter-context
    --    - Treesitter + textobjects: https://github.com/nvim-treesitter/nvim-treesitter-textobjects
  },
  {
    'nvim-treesitter/nvim-treesitter-textobjects',
    dependencies = { 'nvim-treesitter/nvim-treesitter' },
    config = function()
      -- On the main branch, setup() only takes behaviour options. Keymaps
      -- (and the old swap/lsp_interop modules) are no longer configured here,
      -- so they are defined explicitly below.
      require('nvim-treesitter-textobjects').setup {
        select = {
          -- Automatically jump forward to textobj, similar to targets.vim
          lookahead = true,
          selection_modes = {
            ['@function.outer'] = 'V', -- linewise
            ['@class.outer'] = '<c-v>', -- blockwise
          },
          -- Extend the selection to include surrounding whitespace, like `ap`
          include_surrounding_whitespace = true,
        },
        move = {
          set_jumps = true, -- whether to set jumps in the jumplist
        },
      }

      local select = require 'nvim-treesitter-textobjects.select'
      local move = require 'nvim-treesitter-textobjects.move'

      -- Text objects for visual and operator-pending mode, e.g. `vaf`, `dif`, `yac`
      local function sel(keys, query, desc, group)
        vim.keymap.set({ 'x', 'o' }, keys, function()
          select.select_textobject(query, group or 'textobjects')
        end, { desc = desc })
      end
      sel('af', '@function.outer', 'Select around function')
      sel('if', '@function.inner', 'Select inside function')
      sel('ac', '@class.outer', 'Select around class')
      sel('ic', '@class.inner', 'Select inside class')
      sel('as', '@local.scope', 'Select language scope', 'locals')

      -- Motions. These shadow a few rarely used built-ins:
      -- ]f/[f (same as `gf`) and ]i/[i (show first include-search match).
      local function mv(keys, fn, query, desc)
        vim.keymap.set({ 'n', 'x', 'o' }, keys, function()
          move[fn](query, 'textobjects')
        end, { desc = desc })
      end
      mv(']f', 'goto_next_start', '@function.outer', 'Next function start')
      mv('[f', 'goto_previous_start', '@function.outer', 'Previous function start')
      mv(']F', 'goto_next_end', '@function.outer', 'Next function end')
      mv('[F', 'goto_previous_end', '@function.outer', 'Previous function end')
      mv(']k', 'goto_next_start', '@class.outer', 'Next class start')
      mv('[k', 'goto_previous_start', '@class.outer', 'Previous class start')
      -- goto_next/goto_previous jump to whichever of start or end is closer
      mv(']i', 'goto_next', '@conditional.outer', 'Next conditional')
      mv('[i', 'goto_previous', '@conditional.outer', 'Previous conditional')
    end,
  },
  {
    'windwp/nvim-ts-autotag',
    event = 'BufReadPost',
    opts = {},
  },
  {
    'akinsho/bufferline.nvim',
    event = 'VeryLazy',
    opts = {
      options = {
        mode = 'tabs',
        always_show_bufferline = true,
        show_buffer_close_icons = false,
        show_close_icon = false,
        color_icons = true,
        left_trunc_marker = ' ',
        right_trunc_marker = '',
        max_name_length = 14,
        max_prefix_length = 13,
        tab_size = 15,
        show_buffer_icons = true,
        show_tab_indicators = true,
        separator_style = 'thick',
        diagnostics = 'nvim_lsp',
        offsets = {
          {
            filetype = 'neo-tree',
            text = 'Neo-tree',
            highlight = 'Directory',
            text_align = 'left',
          },
        },
      },
    },
  },
  {
    'ThePrimeagen/harpoon',
    branch = 'harpoon2',
    opts = {
      menu = {
        width = vim.api.nvim_win_get_width(0) - 4,
      },
      settings = {
        save_on_toggle = true,
      },
    },
    keys = function()
      -- local conf = require("telescope.config").values
      -- local function toggle_telescope(harpoon_files)
      --   local file_paths = {}
      --   for _, item in ipairs(harpoon_files.items) do
      --     table.insert(file_paths, item.value)
      --   end
      --
      --   require("telescope.pickers").new({}, {
      --     prompt_title = "Harpoon",
      --     finder = require("telescope.finders").new_table({
      --       results = file_paths,
      --     }),
      --     previewer = conf.file_previewer({}),
      --     sorter = conf.generic_sorter({}),
      --   }):find()
      -- end
      local keys = {
        {
          '<leader>a',
          function()
            require('harpoon'):list():add()
          end,
          desc = 'Harpoon Add File',
        },
        -- {
        --   "<leader>m",
        --   function()
        --     local harpoon_list = require("harpoon"):list()
        --     toggle_telescope(harpoon_list)
        --   end,
        --   desc = "Harpoon Quick Menu",
        -- },
        {
          '<leader>m',
          function()
            local harpoon = require 'harpoon'
            harpoon.ui:toggle_quick_menu(harpoon:list())
          end,
          desc = 'Harpoon Quick Menu',
        },
      }

      for i = 1, 5 do
        table.insert(keys, {
          '<leader>' .. i,
          function()
            require('harpoon'):list():select(i)
          end,
          desc = 'Harpoon to File ' .. i,
        })
      end
      return keys
    end,
  },
  -- The following comments only work if you have downloaded the kickstart repo, not just copy pasted the
  -- init.lua. If you want these files, they are in the repository, so you can just download them and
  -- place them in the correct locations.

  -- NOTE: Next step on your Neovim journey: Add/Configure additional plugins for Kickstart
  --
  --  Here are some example plugins that I've included in the Kickstart repository.
  --  Uncomment any of the lines below to enable them (you will need to restart nvim).
  require 'kickstart.plugins.debug',
  require 'kickstart.plugins.indent_line',
  require 'kickstart.plugins.lint',
  require 'kickstart.plugins.autopairs',
  require 'kickstart.plugins.neo-tree',
  require 'kickstart.plugins.gitsigns', -- adds gitsigns recommend keymaps

  -- NOTE: The import below can automatically add your own plugins, configuration, etc from `lua/custom/plugins/*.lua`
  --    This is the easiest way to modularize your config.
  --
  --  Uncomment the following line and add your plugins to `lua/custom/plugins/*.lua` to get going.
  { import = 'custom.plugins' },
  --
  -- For additional information with loading, sourcing and examples see `:help lazy.nvim-🔌-plugin-spec`
  -- Or use telescope!
  -- In normal mode type `<space>sh` then write `lazy.nvim-plugin`
  -- you can continue same window with `<space>sr` which resumes last telescope search
}, {
  performance = {
    rtp = {
      disabled_plugins = {
        'gzip',
        'netrwPlugin',
        'tarPlugin',
        'tutor',
        'zip', -- 0.13 renamed zipPlugin to zip
      },
    },
  },
  ui = {
    -- If you are using a Nerd Font: set icons to an empty table which will use the
    -- default lazy.nvim defined Nerd Font icons, otherwise define a unicode icons table
    icons = {},
    --       vim.g.have_nerd_font and {} or {
    --     cmd = '⌘',
    --     config = '🛠',
    --     event = '📅',
    --     ft = '📂',
    --     init = '⚙',
    --     keys = '🗝',
    --     plugin = '🔌',
    --     runtime = '💻',
    --     require = '🌙',
    --     source = '📄',
    --     start = '🚀',
    --     task = '📌',
    --     lazy = '💤 ',
    --   },
    -- },
  },
})

-- override the diagnostic signs next the line number
vim.diagnostic.config {
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = 'E',
      [vim.diagnostic.severity.WARN] = 'W',
      [vim.diagnostic.severity.HINT] = 'H',
      [vim.diagnostic.severity.INFO] = 'I',
    },
  },
  virtual_text = {
    current_line = true,
  },
}

-- auto commands that rely on plugins
vim.api.nvim_create_autocmd('BufWritePre', {
  desc = 'Format before save',
  pattern = '*',
  group = vim.api.nvim_create_augroup('FormatConfig', { clear = true }),
  callback = function(ev)
    local bufnr = ev.buf
    -- Disable autoformat on certain filetypes
    local ignore_filetypes = { 'c', 'cpp' }
    if vim.tbl_contains(ignore_filetypes, vim.bo[bufnr].filetype) then
      return
    end
    -- Disable with a global or buffer-local variable
    if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
      return
    end
    -- Disable autoformat for files in a certain path
    local bufname = vim.api.nvim_buf_get_name(bufnr)
    if bufname:match '/node_modules/' then
      return
    end

    -- oxlint's server doesn't fix via formatting the way eslint's does, so
    -- apply its auto-fixes explicitly first. Synchronous so the fixes land
    -- before the buffer is written.
    local oxlint = vim.lsp.get_clients({ name = 'oxlint', bufnr = bufnr })[1]
    if oxlint then
      oxlint:request_sync('workspace/executeCommand', {
        command = 'oxc.fixAll',
        arguments = { { uri = vim.uri.from_buf(bufnr) } },
      }, 2000, bufnr)
    end

    -- No CLI formatter is configured for JS/TS, so conform falls back to LSP
    -- formatting there: vtsls (tsserver formatting) + the eslint language
    -- server (applies all auto-fixes). Measured at ~40ms on a 340-line TSX file.
    -- Where oxfmt is attached it owns formatting, so skip vtsls: both would
    -- otherwise run in sequence and fight over the style.
    local has_oxfmt = #vim.lsp.get_clients { name = 'oxfmt', bufnr = bufnr } > 0
    require('conform').format {
      bufnr = bufnr,
      lsp_format = 'fallback',
      timeout_ms = 2000,
      filter = function(client)
        return not (has_oxfmt and client.name == 'vtsls')
      end,
    }
  end,
})

-- Organize imports on demand via :OrganizeImports. This used to run
-- synchronously on every save, and vtsls needs ~0.8s for it on a large
-- project, which froze the editor on each :w. The request below is async, so
-- it never blocks. (Not bound to a key: <leader>o is taken by another mapping,
-- which swallowed the <leader>oi combo.)
vim.api.nvim_create_user_command('OrganizeImports', function()
  local bufnr = vim.api.nvim_get_current_buf()
  local client = vim.lsp.get_clients({ name = 'vtsls', bufnr = bufnr })[1]
  if not client then
    vim.notify('vtsls is not attached to this buffer', vim.log.levels.WARN)
    return
  end
  local ft = vim.bo[bufnr].filetype:gsub('react$', '')
  client:request('workspace/executeCommand', {
    command = ft .. '.organizeImports',
    arguments = { vim.api.nvim_buf_get_name(bufnr) },
  }, function(err)
    if err then
      vim.notify(err.message, vim.log.levels.ERROR)
    end
  end, bufnr)
end, { desc = 'Organize imports (vtsls)' })

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
