
require("configs.options")
require("configs.keymaps")
require("configs.autocmd")

local lazypath = vim.fn.stdpath("config") .. "/lazy.nvim-11.17.5"
vim.opt.rtp:prepend(lazypath)
local lazy_config = require "configs.lazy"

require("lazy").setup({
  { import = "plugins" },
  --{ import = "lsp" },
}, lazy_config)

