-- Haskell 用設定のテスト
-- 実行方法(.config/nvim で): nvim --headless -u NONE -i NONE -l tests/haskell_spec.lua
-- プラグインを読み込まないため、ネットワーク接続や HLS がなくても実行できる

-- このテストファイルの位置から設定ディレクトリを求める
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
local failures = 0

--- テストを1件実行し、結果を表示する
local function it(name, fn)
  local ok, err = pcall(fn)
  if not ok then
    failures = failures + 1
  end
  io.write((ok and "OK   " or "NG   ") .. name .. (ok and "" or ("\n     原因: " .. tostring(err))) .. "\n")
end

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

it("options.lua がエラーなく読み込める", function()
  dofile(root .. "/lua/config/options.lua")
end)

-- Haskell のバッファを用意して ftplugin を適用する
vim.cmd("enew")
vim.bo.filetype = "haskell"
local ftplugin = root .. "/after/ftplugin/haskell.lua"

it("after/ftplugin/haskell.lua がエラーなく読み込める", function()
  dofile(ftplugin)
end)

it("' を入力しても '' に補完されない", function()
  local keys = vim.api.nvim_replace_termcodes("ifoldl'<Esc>", true, false, true)
  vim.api.nvim_feedkeys(keys, "xt", false)
  local line = vim.api.nvim_get_current_line()
  assert(line == "foldl'", "期待値: foldl' / 実際: " .. line)
end)

for lhs, desc in pairs({
  ["\\h"] = "Hoogle",
  ["\\e"] = "評価",
  ["\\r"] = "REPL 開閉",
  ["\\l"] = "REPL 再読込",
  ["\\q"] = "REPL 終了",
}) do
  it(lhs .. " に「" .. desc .. "」が割り当てられている", function()
    local map = vim.fn.maparg(lhs, "n", false, true)
    assert(map.buffer == 1, "バッファローカルなキーマップがありません")
    assert(map.desc:find(desc, 1, true), "説明が違います: " .. tostring(map.desc))
  end)
end

it("Haskell 以外のバッファでは ' の補完が残る", function()
  vim.cmd("enew!")
  assert(vim.fn.maparg("'", "i") == "''<Left>", "グローバルな設定が変わっています")
end)

it("フォーマッタに fourmolu が指定されている", function()
  for _, spec in ipairs(dofile(root .. "/lua/plugins/lang/haskell.lua")) do
    if spec[1] == "mrcjkb/haskell-tools.nvim" and spec.init then
      spec.init()
    end
  end
  local provider = vim.tbl_get(vim.g.haskell_tools or {}, "hls", "default_settings", "haskell", "formattingProvider")
  assert(provider == "fourmolu", "指定がありません: " .. tostring(provider))
end)

-- ビルド&実行のテスト
-- vim.cmd を差し替え、実際にはビルドせず「実行されるはずのコマンド」を調べる
local tmp = vim.fn.resolve(vim.fn.tempname())

--- files を作り、target を開いた状態で lhs を押したときの端末コマンドを返す
local function terminal_cmd(files, target, lhs)
  local dir = tmp .. "/" .. vim.fn.sha256(table.concat(files) .. lhs):sub(1, 8)
  for _, f in ipairs(files) do
    vim.fn.mkdir(vim.fn.fnamemodify(dir .. "/" .. f, ":h"), "p")
    vim.fn.writefile({}, dir .. "/" .. f)
  end
  vim.cmd("edit! " .. vim.fn.fnameescape(dir .. "/" .. target))
  vim.bo.filetype = "haskell"
  dofile(ftplugin)
  local map = vim.fn.maparg(lhs, "n", false, true)
  assert(map.buffer == 1, lhs .. " がバッファローカルで定義されていません")

  local original, captured = vim.cmd, nil
  vim.cmd = function(c)
    captured = c:match("terminal (.*)$") or captured
  end
  local ok, err = pcall(map.callback)
  vim.cmd = original
  assert(ok, err)
  return assert(captured, "端末コマンドが実行されていません"), dir
end

it("単一ファイルは ghc でビルドし、実行はしない(<leader>rb)", function()
  local cmd = terminal_cmd({ "a.hs" }, "a.hs", " rb")
  assert(cmd:find("ghc -Wall", 1, true), cmd)
  assert(cmd:find("-fforce-recomp", 1, true), cmd)
  assert(not cmd:find("&& '[^']*haskell_out'$"), "実行まで含まれています: " .. cmd)
end)

it("単一ファイルはビルドに続けて実行する(<leader>rr)", function()
  local cmd = terminal_cmd({ "b.hs" }, "b.hs", " rr")
  assert(cmd:find("&& '[^']*haskell_out'$"), cmd)
end)

it("*.cabal があれば、その場所で cabal を使う", function()
  local cmd, dir = terminal_cmd({ "p.cabal", "app/Main.hs" }, "app/Main.hs", " rr")
  assert(cmd == "cd '" .. dir .. "' && cabal run", cmd)
  cmd = terminal_cmd({ "q.cabal", "app/Main.hs" }, "app/Main.hs", " rb")
  assert(cmd:find("&& cabal build all", 1, true), cmd)
end)

it("stack.yaml があれば *.cabal より stack を優先する", function()
  local cmd, dir = terminal_cmd({ "stack.yaml", "s.cabal", "app/Main.hs" }, "app/Main.hs", " rr")
  assert(cmd == "cd '" .. dir .. "' && stack build && stack run", cmd)
end)

io.write(failures == 0 and "すべて成功\n" or (failures .. " 件失敗\n"))
os.exit(failures == 0 and 0 or 1)
