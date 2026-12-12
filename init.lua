----------------------------------------------------------------
--    _   ___     _____ __  __    ____ ___  _   _ _____ ___ ____ 
--   | \ | \ \   / /_ _|  \/  |  / ___/ _ \| \ | |  ___|_ _/ ___|
--   |  \| |\ \ / / | || |\/| | | |  | | | |  \| | |_   | | |  _ 
--   | |\  | \ V /  | || |  | | | |__| |_| | |\  |  _|  | | |_| |
--   |_| \_|  \_/  |___|_|  |_|  \____\___/|_| \_|_|   |___\____|
--   yay! 
--------------------------- PACKAGES ---------------------------

vim.pack.add({
    { src = "https://github.com/tpope/vim-fugitive" },
    { src = "https://github.com/catppuccin/nvim.git" },
    { src = "https://github.com/nvim-treesitter/nvim-treesitter.git" },
    { src = "https://github.com/rebelot/kanagawa.nvim.git" },
    { src = "https://github.com/williamboman/mason.nvim" },
    { src = "https://github.com/neovim/nvim-lspconfig" },
    { src = "https://github.com/williamboman/mason-lspconfig.nvim" },
    { src = "https://github.com/folke/lazydev.nvim" },
    {
        src = "https://github.com/Saghen/blink.cmp",
        version = vim.version.range("*"),
    },
    { src = "https://github.com/nvim-telescope/telescope.nvim" },
    { src = "https://github.com/MeanderingProgrammer/render-markdown.nvim" },
    { src = "https://github.com/supermaven-inc/supermaven-nvim.git" },
    { src = "https://github.com/karb94/neoscroll.nvim.git" },
    { src = "https://github.com/stevearc/aerial.nvim.git" },
    { src = "https://github.com/nvim-lua/plenary.nvim.git" },
    { src = "https://github.com/wakatime/vim-wakatime.git" },
    { src = "https://github.com/saghen/blink.lib.git" },
    { src = "https://github.com/folke/flash.nvim" },
    { src = "https://github.com/ellisonleao/gruvbox.nvim" },
    { src = "https://github.com/kyza-builds/xeno.nvim" },
    { src = "https://github.com/jpwol/thorn.nvim" },
    { src = 'https://github.com/lukas-reineke/indent-blankline.nvim' },
})

--------------------------- NATIVE VIM CONFIG ---------------------------

-- disable netrw banner
vim.cmd.let "g:netrw_banner = 0";

-- tabs
local tabwidth = 4
vim.opt.tabstop = tabwidth;
vim.opt.softtabstop = tabwidth;
vim.opt.shiftwidth = tabwidth;
vim.opt.expandtab = true;
vim.opt.autoindent = true;
vim.opt.smartindent = true;

vim.opt.number = true;
vim.opt.relativenumber = true;


-- leader key
vim.g.mapleader = " ";

-- copy paste
vim.keymap.set('n', '<leader>y', ':let @+ = @"<CR>', { noremap = true });

-- status line
vim.o.statusline = "%f:%{FugitiveHead()} %m %= %l:%c"

--------------------------- LSP AND COMPLETION CONFIG ---------------------------

require("mason").setup();
require("mason-lspconfig").setup();

vim.lsp.config('lua_ls', {
    settings = {
        Lua = {
            workspace = {
                library = {
                    vim.fn.expand("/usr/share/hypr/stubs"),
                },
            },
            diagnostics = {
                globals = { "hl" },
            },
        },
    }
});

-- initialize lsps
vim.lsp.config('zls', {});
vim.lsp.config('glsl_analyzer', {});
vim.lsp.config('gopls', {});
vim.lsp.config('ols', {});
--vim.lsp.config('rust_analyzer', {});
vim.lsp.config('clangd', {});
vim.lsp.config('roslyn', {
    on_attach = function()
        print("This will run when the server attaches!")
    end,
    settings = {
        ["csharp|inlay_hints"] = {
            csharp_enable_inlay_hints_for_implicit_object_creation = true,
            csharp_enable_inlay_hints_for_implicit_variable_types = true,
        },
        ["csharp|code_lens"] = {
            dotnet_enable_references_code_lens = true,
        },
    },
    cmd = {
        "roslyn-language-server",
        "--stdio",
        "--extension=/path/to/Roslynator.dll",
    },
    broad_search = true,
});

-- lua
---@diagnostic disable-next-line: missing-fields
require("lazydev").setup{
    ft = "lua",
    opts = {
        library = {
            { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        }
    },
};

vim.api.nvim_set_keymap("n", "gd", "<cmd>lua vim.lsp.buf.definition()<CR>", { noremap = true, silent = true })

-- glsl - hack
vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
    pattern = { "*.frag", "*.glsl", "*.vert", "*.geom", "*.comp", "*.tese", "*.tesc" },
    callback = function()
        vim.cmd("set filetype=glsl")
        vim.cmd("TSEnable highlight")
    end,
})

local blink = require("blink.cmp");

blink.build()
blink.setup()

-- cmp
blink.setup{
    fuzzy = {
        implementation = "prefer_rust_with_warning",
    },
    sources = {
        default = { "lazydev", "lsp", "path", "snippets", "buffer" },
        providers = {
            lazydev = {
                name = "lazydev",
                module = "lazydev.integrations.blink",
                score_offset = 100,
            },
        },
    }
}

--------------------------- NAVIGATION CONFIG ---------------------------

---- telescope

require('telescope').setup{};

local builtin = require 'telescope.builtin'

vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
vim.keymap.set('n', '<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
vim.keymap.set('n', '<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })
vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })
vim.keymap.set('n', '<leader>ss', builtin.git_status, { desc = '[ ] Find existing buffers' })
vim.keymap.set('n', '<leader>sb', builtin.git_branches, { desc = '[ ] Find existing buffers' })
vim.keymap.set('n', '<leader>sc', builtin.git_commits, { desc = '[ ] Find existing buffers' })

require("aerial").setup({
    -- optionally use on_attach to set keymaps when aerial has attached to a buffer
    on_attach = function(bufnr)
        -- Jump forwards/backwards with '{' and '}'
        vim.keymap.set("n", "{", "<cmd>AerialPrev<CR>", { buffer = bufnr })
        vim.keymap.set("n", "}", "<cmd>AerialNext<CR>", { buffer = bufnr })
    end,
})

vim.keymap.set("n", "<leader>a", "<cmd>AerialToggle!<CR>")

---- smooth scrolling

local neoscroll = require("neoscroll")

neoscroll.setup({
    mappings = { "<C-u>", "<C-d>", "zz" },
    easing_function = "quartic",
});

vim.keymap.set('n', 'L', "L:lua require('neoscroll').zz({ half_win_duration = 250 })<CR>");
vim.keymap.set('n', 'H', "H:lua require('neoscroll').zz({ half_win_duration = 250 })<CR>");

---- flash 

require("flash").setup()

vim.keymap.set("n", "gw", function ()
    local flash = require("flash")

    ---@param opts flash.Format
    local function format(opts)
      -- always show first and second label
      return {
        { opts.match.label1, "FlashMatch" },
        { opts.match.label2, "FlashLabel" },
      }
    end

    flash.jump({
      search = { mode = "search" },
      label = { after = false, before = { 0, 0 }, uppercase = false, format = format },
      pattern = [[\<]],
      action = function(match, state)
        state:hide()
        flash.jump({
          search = { max_length = 0 },
          highlight = { matches = false },
          label = { format = format },
          matcher = function(win)
            -- limit matches to the current label
            return vim.tbl_filter(function(m)
              return m.label == match.label and m.win == win
            end, state.results)
          end,
          labeler = function(matches)
            for _, m in ipairs(matches) do
              m.label = m.label2 -- use the second label
            end
          end,
        })
      end,
      labeler = function(matches, state)
        local labels = state:labels()
        for m, match in ipairs(matches) do
          match.label1 = labels[math.floor((m - 1) / #labels) + 1]
          match.label2 = labels[(m - 1) % #labels + 1]
          match.label = match.label1
        end
      end,
    })

    require("neoscroll").zz({ half_win_duration = 250 })
end)

--------------------------- MISCELLANEOUS CONFIG ---------------------------

-- markdown rendering
require("render-markdown").setup({});

-- time tracking
require("wakatime")

vim.treesitter.language.add("odin", {})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "odin",
    callback = function()
        vim.treesitter.start()
    end,
})

--------------------------- THEME CONFIG ---------------------------

-- vertical lines defining scopes
require("ibl").setup({
    scope = {
        enabled = false,
    }
})

--- colorschemes

require("thorn").setup({
    theme = nil, -- 'forest' or 'field' - defaults to vim.o.background if unset

    transparent = true, -- transparent background
    terminal = true, -- terminal colors

    styles = {
        keywords = { italic = true, bold = false },
        comments = { italic = true, bold = false },
        strings  = { italic = true, bold = false },

        diagnostic = {
            underline = true,

            error = { highlight = true, },
            hint  = { highlight = false, },
            info  = { highlight = false, },
            warn  = { highlight = false, },
        },
    },

    on_highlights = function(hl, palette)
        hl.IblIndent = {
            fg = palette.bg_visual,
        }

        hl.IblScope = {
            fg = palette.bg_visual,
        }
    end,
})

-- colorscheme
require("catppuccin").setup({
    flavour = "mocha",
    transparent_background = true,
    integrations = {
        treesitter = true,
    },
});

require("kanagawa").setup({
    transparent = true,
    colors = {
        theme = {
            all = {
                ui = {
                    bg_gutter = "none"
                }
            }
        }
    }
})

require("gruvbox").setup({
    transparent_mode = true,
})

--- wallpaper theme updates

local socket = vim.uv.new_pipe(false)

assert(socket ~= nil, "socket did not connect")

local wallpaper_sock_drawer = {
    "/tmp/wallpaper.sock",
    "/tmp/wallpaper1.sock",
    "/tmp/wallpaper2.sock",
    "/tmp/wallpaper3.sock",
    "/tmp/wallpaper4.sock",
    "/tmp/wallpaper5.sock",
    "/tmp/wallpaper6.sock",
    "/tmp/wallpaper7.sock",
    "/tmp/wallpaper8.sock",
    "/tmp/wallpaper9.sock",
}

local function put_on_one_of_these(socks, pairing_socket)
    for i = 1, #socks, 1 do
        local sock = socks[i]
        local success, _ = pairing_socket:bind(sock)

        if success then
            return sock
        end
    end
    assert(false, "no success all socks used")
end

local function get_current_wallpaper_path()
    local file, err = io.open("/home/fadedbronze/.config/hypr/activewallpaper", "r")
    assert(not err, err)

    if file then
        --- @type string
        local text = vim.trim(file:read("*a"))
        file:close()

        return text
    end

    assert(false, "couldn't get wallpaper path")
end

local function get_all_wallpaper_info()
    local file, err3 = io.open("/home/fadedbronze/.config/hypr/wallpaperscheme.txt", "r")

    assert(not err3, err3)

    local info = {}

    if file then
        --- @type string
        local text = file:read("*a")
        file:close()

        local lines = vim.split(text, "\n", { trimempty = true })

        local i = 1
        while i <= #lines do
            local line = lines[i]

            local linetext = vim.split(line, " ", { trimempty = true })
            local wallpaper_path = linetext[1]
            local theme_color = linetext[2]
            local theme_name = "xeno-theme"

            if #linetext >= 3 then
                theme_name = linetext[3]
            end

            info[wallpaper_path] = {
                wallpaper = wallpaper_path,
                theme_color = theme_color,
                theme_name = theme_name,
            }

            i=i+1
        end
    end

    return info
end

local function update_wallpaper()
    local current_wallpaper = get_current_wallpaper_path()
    local wallpaper_info = get_all_wallpaper_info()
    -- print(vim.inspect(wallpaper_info))
    local current_theme = wallpaper_info[current_wallpaper]

    if current_theme.theme_name == "xeno-theme" then
        local xeno = require("xeno")

        xeno.theme('xeno-theme', {
            accent = current_theme.theme_color,
            transparent = true,
        })
    end

    vim.cmd.colorscheme(current_theme.theme_name)
end

put_on_one_of_these(wallpaper_sock_drawer, socket)

socket:listen(128, function(err)
    assert(not err, err)

    ---@type uv.uv_pipe_t?
    local client = vim.uv.new_pipe(false)

    assert(client ~= nil, "client is nil")

    socket:accept(client)

    client:read_start(function(err2, data)
        assert(not err2, err2)

        client:read_stop()
        client:close()

        if data then
            -- allow the file with the wallpaper to be updated
            vim.defer_fn(function()
                if data:match("wallpaper_changed") then
                    update_wallpaper()
                end
            end, 50)
        end
    end)
end)

update_wallpaper()
