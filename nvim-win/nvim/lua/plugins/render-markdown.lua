return {
  "MeanderingProgrammer/render-markdown.nvim",

  ft = { "markdown" },

  dependencies = {
    "nvim-treesitter/nvim-treesitter",
  },

  opts = {
    -- 默认开启渲染
    enabled = true,

    -- 普通模式和命令行模式显示渲染效果；插入模式显示原始 Markdown。
    render_modes = { "n", "c" },

    -- 光标所在行显示原始文本，方便修改 Markdown 标记。
    anti_conceal = {
      enabled = true,
    },

    heading = {
      enabled = true,
    },

    code = {
      enabled = true,
      -- 代码块背景只覆盖内容宽度
      width = "block",
      -- 左右内边距
      left_pad = 1,
      right_pad = 1,
    },

    pipe_table = {
      enabled = true,
      style = "full",
    },

    checkbox = {
      enabled = true,
    },
  },

  keys = {
    {
      "<leader>um",
      "<cmd>RenderMarkdown toggle<CR>",
      desc = "切换 Markdown 渲染",
    },
  },
}
