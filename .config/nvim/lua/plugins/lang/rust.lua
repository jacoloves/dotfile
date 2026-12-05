-- Rust サポート（rust-analyzer, crates.nvim 等）
return {
  { import = "lazyvim.plugins.extras.lang.rust" },

  -- 未保存の新規ファイルでも rust-analyzer が起動するようにする
  {
    "mrcjkb/rustaceanvim",
    opts = {
      server = {
        root_dir = function(file_name, default)
          local path = file_name
          -- 実在するパスに当たるまで親ディレクトリへさかのぼる
          while not vim.uv.fs_stat(path) and vim.fs.dirname(path) ~= path do
            path = vim.fs.dirname(path)
          end
          -- ルート判定そのものは rustaceanvim 標準の処理に任せる
          return default(path)
        end,
      },
    },
  },

  -- 保存時の整形は、LSP の状態に関係なく rustfmt を直接実行する
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = { rust = { "rustfmt" } },
    },
  },
}
