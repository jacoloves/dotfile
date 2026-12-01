-- 言語非依存のコーディング支援ツール設定
-- 補完は LazyVim 標準の blink.cmp を使うため、ここでは設定しない
return {
  -- ▼ mason: 汎用ツールのみ導入（tflint/flake8 は各 lang extra/ruff に任せて除外）
  {
    "williamboman/mason.nvim",
    opts = {
      ensure_installed = {
        "stylua", -- Lua フォーマッタ
        "shellcheck", -- シェル静的解析
        "shfmt", -- シェルフォーマッタ
      },
    },
  },
}
