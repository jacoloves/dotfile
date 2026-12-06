-- C++ 用設定のテスト
-- 実行方法(.config/nvim で): nvim --headless -u NONE -i NONE -l tests/cpp_spec.lua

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

-- leader キーを本番と同じにする(キーマップの確認に必要)
vim.g.mapleader = " "

-- C++ のバッファを用意する
vim.cmd("enew")
vim.bo.filetype = "cpp"

it("after/ftplugin/cpp.lua がエラーなく読み込める", function()
  dofile(root .. "/after/ftplugin/cpp.lua")
end)

it("<leader>rb(ビルド)と <leader>rr(ビルド&実行)がバッファローカルで定義される", function()
  for _, lhs in ipairs({ "<leader>rb", "<leader>rr" }) do
    local map = vim.fn.maparg(lhs, "n", false, true)
    assert(map.buffer == 1, lhs .. " がバッファローカルで定義されていません")
  end
end)

it("C++ 以外のバッファにはキーマップが漏れない", function()
  vim.cmd("enew!")
  vim.bo.filetype = "lua"
  assert(vim.fn.maparg("<leader>rr", "n") == "", "<leader>rr が他言語に漏れています")
end)

it("plugins/lang/clangd.lua が clang-format を conform に登録している", function()
  local spec = dofile(root .. "/lua/plugins/lang/clangd.lua")
  local found = false
  for _, s in ipairs(spec) do
    if s[1] == "stevearc/conform.nvim" then
      found = vim.tbl_contains(s.opts.formatters_by_ft.cpp or {}, "clang-format")
    end
  end
  assert(found, "conform.nvim に cpp = { 'clang-format' } がありません")
end)

it(".clangd が C++20 を指定している", function()
  local path = vim.fn.expand("~/ghq/github.com/jacoloves/algo-and-ds/.clangd")
  local f = assert(io.open(path), path .. " がありません")
  local body = f:read("*a")
  f:close()
  assert(body:find("-std=c++20", 1, true), "-std=c++20 がありません")
end)

io.write(failures == 0 and "すべて成功\n" or (failures .. " 件失敗\n"))
os.exit(failures == 0 and 0 or 1)
