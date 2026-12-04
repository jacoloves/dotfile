-- Rust 用設定のテスト
-- 実行方法(.config/nvim で): nvim --headless -u NONE -i NONE -l tests/rust_spec.lua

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

-- グローバルな ' のマッピングを再現する
dofile(root .. "/lua/config/options.lua")

-- Rust のバッファを用意する
vim.cmd("enew")
vim.bo.filetype = "rust"

it("after/ftplugin/rust.lua がエラーなく読み込める", function()
  dofile(root .. "/after/ftplugin/rust.lua")
end)

it("ライフタイムの ' が '' に補完されない", function()
  local keys = vim.api.nvim_replace_termcodes("ifn f<'a>(x: &'a str)<Esc>", true, false, true)
  vim.api.nvim_feedkeys(keys, "xt", false)
  local line = vim.api.nvim_get_current_line()
  -- ( の補完設定が読み込まれても影響を受けないよう、' の部分だけを確認する
  assert(line:find("<'a>", 1, true) and line:find("&'a str", 1, true), "実際: " .. line)
  assert(not line:find("''", 1, true), "'' が入力されています: " .. line)
end)

it("Rust 以外のバッファでは ' の補完が残る", function()
  vim.cmd("enew!")
  assert(vim.fn.maparg("'", "i") == "''<Left>", "グローバルな設定が変わっています")
end)

io.write(failures == 0 and "すべて成功\n" or (failures .. " 件失敗\n"))
os.exit(failures == 0 and 0 or 1)
