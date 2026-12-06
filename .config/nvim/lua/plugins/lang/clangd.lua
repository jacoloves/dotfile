-- C/C++ サポート（clangd, clangd_extensions.nvim）
return {
  { import = "lazyvim.plugins.extras.lang.clangd" },

  -- clangd にシステムヘッダの場所を問い合わせさせる
  -- (Mason 版 clangd は Apple の clang と別物のため、<iostream> 等を見失うことがある)
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      local cmd = opts.servers.clangd.cmd
      table.insert(cmd, "--query-driver=/usr/bin/clang++,/usr/bin/g++")
    end,
  },

  -- clang-format を Mason で自動インストールする
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      vim.list_extend(opts.ensure_installed, { "clang-format" })
    end,
  },

  -- 保存時の整形に clang-format を使う
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        c = { "clang-format" },
        cpp = { "clang-format" },
      },
    },
  },
}
