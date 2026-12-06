-- C++ バッファ専用の設定
-- after/ftplugin 配下は、C++ ファイルを開くたびに Neovim が自動で読み込む

-- ビルドに使うフラグ(algo-and-ds の .clangd と揃えること)
local flags = "-std=c++20 -Wall -Wextra -g"

--- 現在のファイルをビルドし、run が true なら続けて実行する
--- 出力は下部の分割ターミナルに表示される(標準入力もそのまま打てる)
local function build(run)
  vim.cmd("write") -- 未保存のままビルドしないよう先に保存する
  local src = vim.fn.expand("%:p")
  local out = vim.fn.stdpath("cache") .. "/cpp_out"
  local cmd = string.format("g++ %s %s -o %s", flags, vim.fn.shellescape(src), vim.fn.shellescape(out))
  if run then
    cmd = cmd .. " && " .. vim.fn.shellescape(out)
  end
  vim.cmd("botright 15split | terminal " .. cmd)
  vim.cmd("startinsert") -- すぐ標準入力を打てるようにする
end

vim.keymap.set("n", "<leader>rb", function() build(false) end, { buffer = 0, desc = "C++ ビルド" })
vim.keymap.set("n", "<leader>rr", function() build(true) end, { buffer = 0, desc = "C++ ビルド&実行" })
