-- 補完まわりの設定のテスト
-- 実行方法(.config/nvim で): nvim --headless -u NONE -i NONE -l tests/completion_spec.lua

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

--- ファイルの内容を1つの文字列として読み込む
local function read(path)
  return table.concat(vim.fn.readfile(root .. "/" .. path), "\n")
end

it("LuaSnip extra が読み込まれる(Haskell スニペットを補完に出すため)", function()
  assert(read("lua/config/lazy.lua"):find("lazyvim.plugins.extras.coding.luasnip", 1, true), "import がありません")
end)

it("無効化される nvim-cmp の設定が残っていない", function()
  for _, spec in ipairs(dofile(root .. "/lua/plugins/coding.lua")) do
    assert(spec[1] ~= "hrsh7th/nvim-cmp", "nvim-cmp の spec があります")
    assert(spec[1] ~= "L3MON4D3/LuaSnip", "LuaSnip のキーを打ち消す spec があります")
  end
end)

io.write(failures == 0 and "すべて成功\n" or (failures .. " 件失敗\n"))
os.exit(failures == 0 and 0 or 1)
