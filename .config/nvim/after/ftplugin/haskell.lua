-- Haskell バッファ専用の設定
-- after/ftplugin 配下は、Haskell ファイルを開くたびに Neovim が自動で読み込む

local bufnr = vim.api.nvim_get_current_buf()

-- options.lua の「' を打つと '' になる」設定を、このバッファだけ打ち消す
-- Haskell では foldl' や x' のように ' を識別子に使うため
vim.keymap.set("i", "'", "'", { buffer = bufnr, desc = "' をそのまま入力" })

--- このバッファ専用のノーマルモードのキーマップを登録する
---@param lhs string 押すキー
---@param rhs function 実行する処理
---@param desc string which-key に表示する説明
local function map(lhs, rhs, desc)
  vim.keymap.set("n", lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
end

-- haskell-tools はキーを押した時点で require する(読み込み順に依存しないため)
map("<localleader>h", function()
  require("haskell-tools").hoogle.hoogle_signature()
end, "Hoogle で型を検索")

map("<localleader>e", function()
  require("haskell-tools").lsp.buf_eval_all()
end, "コメント内の式 (>>>) を評価")

map("<localleader>r", function()
  -- 現在のファイルを読み込んだ状態で GHCi を開閉する
  require("haskell-tools").repl.toggle(vim.api.nvim_buf_get_name(bufnr))
end, "REPL 開閉")

map("<localleader>l", function()
  require("haskell-tools").repl.reload()
end, "REPL 再読込")

map("<localleader>q", function()
  require("haskell-tools").repl.quit()
end, "REPL 終了")
