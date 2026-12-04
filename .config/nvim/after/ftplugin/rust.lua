-- Rust バッファ専用の設定
-- after/ftplugin 配下は、Rust ファイルを開くたびに Neovim が自動で読み込む

-- グローバルな「' を打つと '' になる」設定を、このバッファだけ打ち消す
-- Rust ではライフタイム(<'a>, &'a str)やループラベル('outer:)で ' を単独で使うため
vim.keymap.set("i", "'", "'", { buffer = 0, desc = "' をそのまま入力" })
