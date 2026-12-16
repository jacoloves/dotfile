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

-- ここからビルド&実行(キーは C++ と揃える)

--- ファイルから親ディレクトリをたどり、使うビルドツールとプロジェクトの場所を返す
--- どちらも見つからなければ nil(単一ファイルとして扱う)
---@param src string 現在のファイルの絶対パス
---@return string? tool "stack" か "cabal"
---@return string? root プロジェクトのルート
local function find_project(src)
  -- stack のプロジェクトには *.cabal もあることが多いので、stack を先に調べる
  local root = vim.fs.root(src, "stack.yaml")
  if root then
    return "stack", root
  end
  root = vim.fs.root(src, function(name)
    return name == "cabal.project" or name:match("%.cabal$") ~= nil
  end)
  if root then
    return "cabal", root
  end
end

--- 実行するシェルコマンドを組み立てる
---@param src string 現在のファイルの絶対パス
---@param run boolean true ならビルドに続けて実行する
---@return string
local function build_command(src, run)
  local tool, root = find_project(src)
  if tool then
    local commands = {
      stack = { build = "stack build", run = "stack build && stack run" },
      cabal = { build = "cabal build all", run = "cabal run" }, -- cabal run は必要ならビルドもする
    }
    return string.format("cd %s && %s", vim.fn.shellescape(root), commands[tool][run and "run" or "build"])
  end

  -- 単一ファイル: 生成物(.o / .hi / 実行ファイル)はソースの隣ではなくキャッシュに置く
  local cache = vim.fn.stdpath("cache")
  local out = vim.fn.shellescape(cache .. "/haskell_out")
  -- rm -f: main の無いモジュールで、前回の実行ファイルが動いてしまうのを防ぐ
  -- -fforce-recomp: 別ファイルの Main のオブジェクトが再利用されるのを防ぐ
  -- -i: 同じディレクトリにある自作モジュールを import できるようにする
  local cmd = string.format(
    "rm -f %s && ghc -Wall -fforce-recomp -i%s -outputdir %s -o %s %s",
    out,
    vim.fn.shellescape(vim.fn.fnamemodify(src, ":h")),
    vim.fn.shellescape(cache .. "/haskell_build"),
    out,
    vim.fn.shellescape(src)
  )
  if run then
    cmd = cmd .. " && " .. out
  end
  return cmd
end

--- 現在のファイル(またはプロジェクト)をビルドし、run が true なら続けて実行する
--- 出力は下部の分割ターミナルに表示される(標準入力もそのまま打てる)
---@param run boolean
local function build(run)
  vim.cmd("write") -- 未保存のままビルドしないよう先に保存する
  local cmd = build_command(vim.api.nvim_buf_get_name(bufnr), run)
  vim.cmd("botright 15split | terminal " .. cmd)
  vim.cmd("startinsert") -- すぐ標準入力を打てるようにする
end

map("<leader>rb", function()
  build(false)
end, "Haskell ビルド")

map("<leader>rr", function()
  build(true)
end, "Haskell ビルド&実行")
