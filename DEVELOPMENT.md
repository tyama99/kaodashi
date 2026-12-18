# 開発メモ（引き継ぎ用）

## 別のPCで作業を始める

### 1. Git と GitHub CLI を入れる

Windows：

```powershell
winget install --id Git.Git -e
winget install --id GitHub.cli -e
```

Mac（Homebrew が必要）：

```sh
brew install git gh
```

インストールしたら、ターミナルを開き直す。

### 2. GitHub にログインする

```powershell
gh auth login --hostname github.com --git-protocol https --web
gh auth setup-git
```

表示されたコードをブラウザで入力して「Authorize」を押す。`gh auth setup-git` は、`git push` のときにログイン情報を自動で渡すための設定。

### 3. プロジェクトを取り出す

作業したいフォルダに移動してから実行する。

```powershell
gh repo clone tyama99/kaodashi
cd kaodashi
```

### 4. コミットの名前を設定する（このリポジトリだけ）

本当のメールアドレスを公開しないよう、GitHub の非公開用アドレスを使う。

```powershell
git config user.name "tyama99"
git config user.email "17703129+tyama99@users.noreply.github.com"
```

### 5. 修正して公開する

```powershell
git pull                      # 作業前に、ほかのPCでの変更を取り込む
# index.html を修正する
git add .
git commit -m "変更内容のメモ"
git push                      # 1〜2分で公開ページに反映される
```

複数のPCで作業するときは、作業前に必ず `git pull` する。

### Claude に作業を頼むとき

「このフォルダの DEVELOPMENT.md を読んでから作業して」と伝えると、構成と処理の流れをつかんでから作業できる。

## 構成

| ファイル | 内容 |
|---|---|
| `index.html` | アプリ本体。HTML・CSS・JavaScript をこの1ファイルにまとめている |
| `sample_board.png` | 見本の穴あき看板（透明な穴が2つ） |
| `sample_doll.png` | 見本の人形（忍者。背景と顔の穴が透明） |
| `tools/make_sample_board.ps1` | `sample_board.png` を作る PowerShell スクリプト |
| `tools/make_sample_doll.ps1` | `sample_doll.png` を作る PowerShell スクリプト |

ビルドの手順はない。`index.html` を直して push すれば、GitHub Pages（main ブランチの直下）にそのまま公開される。
公開アドレス：https://tyama99.github.io/kaodashi/

## 使っているライブラリ（ネットから読み込み）

- MediaPipe Tasks Vision 0.10.14（jsDelivr）
  - Face Landmarker：顔の輪郭（478点のうち輪郭36点）を最大4人分取る
  - Image Segmenter（selfie_segmenter）：人物の領域を判定し、顔のまわりの背景を消す

## 処理の流れ（index.html の中）

1. `startCamera()`：カメラを起動する。前面カメラなら鏡表示にする
2. `setupSize()`：出力サイズを決める（横 1280×720 / 縦 720×1280）。カメラ映像は中央を切り取る（`crop`）
3. `loop()` → `detectForVideo()` で顔を検出 → `updateTracks()` でフレーム間の対応付けと平滑化
4. `updateMask()`：人物領域のマスクを作る（「顔だけ切り出す」がオンのとき）
5. `draw()`：
   - `displayFace()`：表示する顔の大きさを決める。`base` は近いときの自動縮小だけをかけた顔で、人形の大きさの基準になる。表示する顔は、そこに「顔の大きさ」をかけて、あごの位置を固定して拡大・縮小する
   - `renderBoard()`：背景 → 人形（組み込みの衣装、または読み込んだ人形）→ 穴の縁
   - `buildFaceLayer()` と `drawScaledFace()`：顔と髪だけを切り抜いて重ねる
   - 穴あき看板を読み込んだときは `drawFixedHoles()`：看板の穴に顔をはめ込む

## 主な調整値

| 変数 | 意味 |
|---|---|
| `holeScale` | 穴の大きさ（切り出しモードでは、頭の上の髪をどこまで含めるか） |
| `faceScale` | 顔の大きさ |
| `dollScale` | 人形の大きさ |
| `autoFit` | 近いときに顔と人形を自動で縮めるか。上限は `displayFace()` の `cap`（画面の短い辺 × 0.32） |
| `bodyPath()` の `shY` | 組み込み衣装の肩の高さ（首の長さ） |

## 手元での動作確認

カメラは `https://` か `localhost` でしか使えない。PC で試すときは、このフォルダでローカルサーバーを起動する。

```powershell
python -m http.server 8000 --bind 127.0.0.1
```

ブラウザで http://127.0.0.1:8000/ を開く。スマホで試すときは push して GitHub Pages で開く。

## 見本画像を作り直す

```powershell
powershell -ExecutionPolicy Bypass -File tools\make_sample_doll.ps1 -Out "$PWD\sample_doll.png"
```

スクリプトは日本語を含むので、UTF-8（BOM付き）で保存しておくこと。Windows PowerShell 5.1 が BOM なしの UTF-8 を正しく読めないため。
