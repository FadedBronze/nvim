-- colorscheme
require("catppuccin").setup({
    flavour = "mocha",
    transparent_background = true,
    integrations = {
        treesitter = true,
    },
});

vim.cmd.colorscheme "catppuccin";

-- disable netrw banner
vim.cmd.let "g:netrw_banner = 0";

local tabwidth = 4

-- tabs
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

-- lsp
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

-- glsl - hack but nessisary rn
--vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
--    pattern = { "*.frag", "*.glsl", "*.vert", "*.geom", "*.comp", "*.tese", "*.tesc" },
--    callback = function()
--        vim.cmd("set filetype=glsl")
--        vim.cmd("TSEnable highlight")
--    end,
--})

local blink = require("blink.cmp");

-- cmp
blink.setup{
    build = "cargo build --release",
    fuzzy = {
        implementation = 'prefer_rust',
        prebuilt_binaries = {
            --download = true,
        },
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

-- telescope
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

-- markdown
require("render-markdown").setup({});

function get_real_buffers()
    local real_bufs = {}
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_loaded(buf)
            and vim.bo[buf].buftype == ""
            and vim.fn.bufname(buf) ~= "" then
            table.insert(real_bufs, buf)
        end
    end
    return real_bufs
end

function SelectRealBuffer(n)
    local bufs = get_real_buffers()
    n = tonumber(n)
    if bufs[n] then
        vim.api.nvim_set_current_buf(bufs[n])
    else
        print("no buffer at index " .. n)
    end
end

vim.keymap.set('n', '<Leader>1', function () SelectRealBuffer(1) end);
vim.keymap.set('n', '<Leader>2', function () SelectRealBuffer(2) end);
vim.keymap.set('n', '<Leader>3', function () SelectRealBuffer(3) end);
vim.keymap.set('n', '<Leader>4', function () SelectRealBuffer(4) end);
vim.keymap.set('n', '<Leader>5', function () SelectRealBuffer(5) end);
vim.keymap.set('n', '<Leader>x', ":w<CR>:bd<CR>");

vim.keymap.set('n', '<Leader>mav', function () require("supermaven-nvim").setup({}) end);

local neoscroll = require("neoscroll")

neoscroll.setup({
    mappings = { "<C-u>", "<C-d>", "zz" },
    easing_function = "quartic",
});

vim.keymap.set('n', 'L', "L:lua require('neoscroll').zz({ half_win_duration = 250 })<CR>");
vim.keymap.set('n', 'H', "H:lua require('neoscroll').zz({ half_win_duration = 250 })<CR>");

vim.o.statusline = "%f:%{FugitiveHead()} %m %= %l:%c"


require("ibl").setup({
    scope = {
        enabled = false,
        show_end = false,
        show_start = false,
        show_exact_scope = false,
    },
})

require("aerial").setup({
    -- optionally use on_attach to set keymaps when aerial has attached to a buffer
    on_attach = function(bufnr)
        -- Jump forwards/backwards with '{' and '}'
        vim.keymap.set("n", "{", "<cmd>AerialPrev<CR>", { buffer = bufnr })
        vim.keymap.set("n", "}", "<cmd>AerialNext<CR>", { buffer = bufnr })
    end,
})

-- You probably also want to set a keymap to toggle aerial
vim.keymap.set("n", "<leader>a", "<cmd>AerialToggle!<CR>")

-- copy line number
vim.keymap.set("n", "<leader>cl", function()
    local path = vim.fn.expand("%:p")
    local root = vim.g.cl_dir

    if root then
        print(root)
        local rel = vim.fs.relpath(root, path) or path
        path = rel
    end

    local text = ("%s:%d"):format(path, vim.fn.line("."))
    vim.fn.setreg("+", text)
end)

vim.api.nvim_create_user_command("SetClDir", function()
    if vim.b.netrw_curdir then
        vim.g.cl_dir = vim.b.netrw_curdir
        print("cl_dir = " .. vim.g.cl_dir)
    else
        print("Not in a netrw buffer")
    end
end, {})

vim.treesitter.language.add("odin", {})

require("wakatime")
