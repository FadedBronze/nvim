require("xeno").setup({
  background = "#030303",
  accent = "#ff7878",
  properties = {
    contrast = 0.0,
    variation = 0.0,
    chroma = 0.0,
    lightness = 0.0,
  },
  transparent = true,
  decorations = {
    borders = true
  },
  highlights = {
    syntax = {},
    plugins = {
      ["ibhagwan/fzf-lua"] = {}
    },
    editor = {}
  },
  integrations = {
    ghostty = {
      enabled = true,
      update_config = true
    }
  },
})
vim.g.colors_name = "xeno-theme"
