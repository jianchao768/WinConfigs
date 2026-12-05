return {
  -----------------------------------------------
  --- Neovim Git集成插件，在nvim中提供git状态 ---
  -----------------------------------------------
  "lewis6991/gitsigns.nvim",
  --event = {"BufReadPre", "BufNewFile" },
  event = {"VeryLazy"},
  dependencies = { "nvim-lua/plenary.nvim" },
  opts = {
    --icons eg: '❚' ,
    signs = {
      add          = { text = '┃' },
      change       = { text = '┃' },
      delete       = { text = '_' },
      topdelete    = { text = '‾' },
      changedelete = { text = '~' },
      untracked    = { text = '┆' },
    },
    signs_staged = {
      add          = { text = '┃' },
      change       = { text = '┃' },
      delete       = { text = '_' },
      topdelete    = { text = '‾' },
      changedelete = { text = '~' },
      untracked    = { text = '┆' },
    },
    signcolumn = true,  -- 始终显示标记列
    numhl      = false, -- 不要用行号高亮
    linehl     = false, -- 不要用行高亮
    watch_gitdir = {
      enable = true,
      follow_files = true,
    },

    attach_to_untracked = false, -- 显示未跟踪文件的标记
    current_line_blame  = true,  -- 默认关闭当前行 blame
    current_line_blame_opts = {
      virt_text = true, -- 虚拟文本显示
      virt_text_pos = "eol",
      delay = 100, -- 延迟显示（ms）默认1000ms
      ignore_whitespace = false,    -- 是否忽略空白修改
      virt_text_priority = 100,
      use_focus = true,
    },
    current_line_blame_formatter = ' >>> <author>, <author_time:%R> - <summary> <abbrev_sha>',

    update_debounce = 200, -- 降低标记列更新频率（默认 100ms）
    --excluded_filetypes = { "alpha", "dashboard", "NvimTree" },
  },
  config = function(_, opts)
    local gitsigns = require("gitsigns")
    gitsigns.setup(opts)

    vim.api.nvim_set_hl(0, "GitSignsCurrentLineBlame", {
      fg = "#777777",
      italic = true,
    })

    -- 折叠函数（你需要定义一次即可）
    _G.GitFoldExpr = function(lnum)
      local line = vim.fn.getline(lnum)
      if line:match("^diff %-%-git ") then
        return ">1"
      end
      return "="
    end
    _G.GitFoldText = function()
      local first = vim.fn.getline(vim.v.foldstart)
      local fname = first:match("^diff %-%-git%s+a/(.-)%s+b/")
      if fname then
        return "+-- " .. fname .. " | " .. (vim.v.foldend - vim.v.foldstart + 1) .. " "
      end
      return vim.fn.getline(vim.v.foldstart)
    end

    local function configure_commit_view(bufnr)
      for _, win in ipairs(vim.fn.win_findbuf(bufnr)) do
        vim.wo[win].foldmethod = "expr"
        vim.wo[win].foldexpr = "v:lua.GitFoldExpr(v:lnum)"
        vim.wo[win].foldtext = "v:lua.GitFoldText()"
        vim.wo[win].foldenable = true
      end

      vim.schedule(function()
        if vim.api.nvim_get_current_buf() == bufnr then
          vim.cmd("silent! normal! zM")
        end
      end)
    end

    -- 使用 gitsigns 最新公开 API 展示当前行的 commit。
    local function show_current_commit()
      local blame = vim.b.gitsigns_blame_line_dict
      if not blame or not blame.abbrev_sha then
        vim.notify("No blame info for current line", vim.log.levels.WARN)
        return
      end

      local group = vim.api.nvim_create_augroup("UserGitsignsCommitView", { clear = true })
      vim.api.nvim_create_autocmd("FileType", {
        group = group,
        pattern = "git",
        once = true,
        callback = function(args)
          configure_commit_view(args.buf)
        end,
      })

      gitsigns.show(blame.abbrev_sha, { open = "vsplit" })
    end

    vim.keymap.set("n", "[g", gitsigns.prev_hunk, { desc = "Previous git hunk" })
    vim.keymap.set("n", "]g", gitsigns.next_hunk, { desc = "Next git hunk" })
    vim.keymap.set("n", "<leader>gb", gitsigns.blame_line, { desc = "Show line blame" })
    vim.keymap.set("n", "<leader>gr", gitsigns.reset_hunk, { desc = "Reset git hunk" })
    vim.keymap.set("n", "<leader>gs", gitsigns.preview_hunk, { desc = "Preview git hunk" })
    vim.keymap.set("n", "<leader>ga", gitsigns.stage_hunk, { desc = "Stage git hunk" })
    vim.keymap.set("n", "<leader>gc", show_current_commit, { desc = "Show commit in vsplit" })
  end
}
