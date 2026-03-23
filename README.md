# PDF2Images — PDFをドロップするだけで全ページ画像化するmacOSアプリ

## Why（なぜ作ったか）

- NotebookLMで生成したPDFスライドをSNSで共有したかった
- 毎回プレビュー.appで1ページずつ書き出すのが面倒だった
- AIに「PDFを画像に分割するアプリ作って」と頼んだら10分で完成した
- **ソースコードは1行も自分で書いていない**

## What（何ができるか）

### macOSアプリ版

PDFをアイコンにドラッグ&ドロップ → デスクトップに画像フォルダが出現

- `original/` — オリジナル画像
- `trimmed/` — NotebookLMの透かし回避用にトリミング済み（上下24px + 縦横比維持）

### CLI版

ターミナルからオプション指定で柔軟に変換

- フォーマット選択（PNG/JPG/WebP）
- DPI指定、ページ範囲指定、品質指定

## Architecture

```mermaid
graph LR
    A[PDF ファイル] -->|ドロップ| B[PDF2Images.app<br/>AppleScript]
    A -->|CLI| C[pdf2images<br/>Bash]
    B --> D[ImageMagick + Ghostscript]
    C --> D
    D --> E[original/]
    D --> F[trimmed/]
```

## Quick Start

```bash
# 依存インストール
brew install imagemagick ghostscript

# アプリ版: ビルド
osacompile -o ~/Desktop/PDF2Images.app pdf2images_app.applescript

# CLI版: パスの通った場所にコピー
cp pdf2images ~/.local/bin/
chmod +x ~/.local/bin/pdf2images

# 使う
pdf2images report.pdf
```

### CLI オプション

```
Usage: pdf2images [OPTIONS] <input.pdf> [output_dir]

Options:
  -f, --format FORMAT   出力形式: png (default), jpg, webp
  -d, --dpi DPI         解像度 (default: 300)
  -q, --quality Q       JPEG/WebP 品質 1-100 (default: 90)
  -p, --pages RANGE     ページ指定 (例: "1-5", "1,3,5", "2-")
  -h, --help            ヘルプ表示
  -v, --version         バージョン表示

Examples:
  pdf2images report.pdf
  pdf2images -f jpg -d 150 report.pdf ./output
  pdf2images -p 1-3 report.pdf
  pdf2images -f webp -q 80 report.pdf
```

## How it was made（どう作ったか）

1. Claude Code（AI）に「PDFをページごとに分割して画像にするスクリプト作って」と指示
2. 動作確認 → 「アプリにできる？ドロップで動くように」と追加指示
3. バグ修正も全てAIが対応（Ghostscript未インストール、ページ数取得の型エラー等）
4. **人間がやったこと: 要件を伝えてテストしただけ**

## Lessons Learned

1. macOSの`osacompile`でAppleScriptを.appにできる（知らなかった）
2. ImageMagickのPDF処理にはGhostscriptが必要
3. `magick identify`のページ数取得が浮動小数点を返す場合がある → `mdls`が安定
4. AppleScriptからFinderを操作するにはApple Events権限が必要 → `open`コマンドで回避
5. AIに段階的に要件を伝えるだけで、実用的なGUIアプリが作れる

## 動作環境

- macOS（Apple Silicon / Intel）
- ImageMagick 7+
- Ghostscript

## License

MIT License — 詳細は [LICENSE](./LICENSE) を参照
