-- Haskell 言語サポート
-- haskell-tools.nvim 経由で HLS(haskell-language-server) が attach する
-- キーマップは after/ftplugin/haskell.lua に定義している
return {
  { import = "lazyvim.plugins.extras.lang.haskell" },

  {
    "mrcjkb/haskell-tools.nvim",
    -- プラグインが読み込まれる前に設定を渡す必要があるため init を使う
    init = function()
      vim.g.haskell_tools = {
        hls = {
          default_settings = {
            haskell = {
              -- プラグインの既定値と同じだが、意図を明示して固定する
              formattingProvider = "fourmolu",
            },
          },
        },
      }
    end,
  },
}
