local default_parsers = { "c", "cpp", "cmake", "lua" }

local function to_set(values)
  local result = {}
  for _, value in ipairs(values) do
    result[value] = true
  end
  return result
end

return {
  {
    --------------------
    --- 语义解析插件 ---
    --------------------
    "nvim-treesitter/nvim-treesitter",
    enabled = not require("configs.utils").is_diff_mode(),
    lazy = false, -- 新版 nvim-treesitter 不支持懒加载
    build = ":TSUpdate", -- 更新解析器和查询
    config = function()
      local treesitter = require("nvim-treesitter")

      treesitter.setup({
        install_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "site"),
      })

      -- 保持原来 ensure_installed 的默认语言。
      treesitter.install(default_parsers)

      local available = to_set(treesitter.get_available())
      local group = vim.api.nvim_create_augroup("UserNvimTreesitter", { clear = true })

      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        callback = function(args)
          local filetype = vim.bo[args.buf].filetype
          if not available[filetype] then
            return
          end

          -- 保持原来的 auto_install：遇到支持的缺失解析器时异步安装。
          if not to_set(treesitter.get_installed())[filetype] then
            treesitter.install({ filetype })
            return
          end

          -- 不主动调用 vim.treesitter.start()：保持原来的 highlight.enable = false。
          -- 创建 parser 供 incremental selection 和 nvim-treesitter-context 使用。
          local ok = pcall(vim.treesitter.get_parser, args.buf, filetype)
          if not ok then
            return
          end

          -- 保留原来的 init_selection / node_incremental /
          -- node_decremental / scope_incremental 按键。
          vim.keymap.set("n", "<CR>", function()
            vim.cmd("normal! v")
            vim.cmd("normal! an")
          end, { buffer = args.buf, desc = "Treesitter: init selection" })

          vim.keymap.set("x", "<CR>", "an", {
            buffer = args.buf,
            desc = "Treesitter: expand selection",
          })
          vim.keymap.set("x", "<BS>", "in", {
            buffer = args.buf,
            desc = "Treesitter: shrink selection",
          })
          vim.keymap.set("x", "<TAB>", "an", {
            buffer = args.buf,
            desc = "Treesitter: expand scope",
          })
        end,
      })
    end,
  },
  {
    ------------------------
    --- 折叠函数头部信息 ---
    ------------------------
    "nvim-treesitter/nvim-treesitter-context",
    event = "VeryLazy",
    config = function()
      require("treesitter-context").setup({
        enable = true,            -- 启用插件
        max_lines = 3,            -- 最多显示几行上下文
        min_window_height = 0,    -- 窗口太小时自动隐藏（0=总显示）
        line_numbers = true,      -- 在 context 中显示行号
        multiline_threshold = 20, -- 超过 N 行的节点只显示第一行
        trim_scope = "outer",     -- 哪一层范围被裁剪（'inner' 或 'outer'）
        mode = "cursor",          -- 'cursor' | 'topline'
        --separator = "―",          -- 分隔线字符，可设为 nil 不显示
        zindex = 20,              -- 叠放层级
        on_attach = nil,          -- 可选回调（缓冲区 attach 时触发）
      })
    end,
  },
}
