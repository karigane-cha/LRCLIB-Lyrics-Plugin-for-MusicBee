# LRCLIB Lyrics for MusicBee

MusicBee の歌詞プロバイダとして LRCLIB から再生中の曲の歌詞を取得し、同じフォルダーに同名の歌詞ファイルも保存するプラグインです。同期歌詞は `.lrc`、非同期歌詞は `.txt` として保存します。

公開済み v0.1.1 では「埋め込み歌詞の処理」の「削除」「上書き」が音楽ファイルのタグを変更する場合があります。既存タグを保持したい場合は、公開済み版で「無視」を選んでください。

本プラグインは LRCLIB API を利用する独立したプラグインで、LRCLIB の公式プラグインではありません。

## 機能

- LRCLIB の `/api/get` を使ったメタデータ検索と `/api/search` によるフォールバック検索
- 同期歌詞のみを取得するモード（既定）と、非同期歌詞も許可するモード
- 同期歌詞は同名 `.lrc`、非同期歌詞は同名 `.txt` として保存
- 歌詞を取得する条件を選択可能
- 埋め込み歌詞の削除・上書き設定
- 歌詞候補の確認画面を「表示しない」「複数候補の場合のみ表示」「常に表示」から選択
- 「常に表示」では検索結果が 1 件でも、曲情報と歌詞を確認してから保存
- MusicBee の「ツール」メニューから、既存歌詞の有無に関係なく「LRCLIB で再検索」
- MusicBee の歌詞プロバイダとして登録し、歌詞パネルからの検索に対応
- MusicBee のプラグイン画面に「プラグイン情報」と「プラグイン設定」を表示し、設定はポップアップで編集可能
- プラグイン設定ポップアップのテーマを Windows 設定との同期・ライト・ダークから選択
- プラグインの表示言語を自動・日本語・英語から選択
- 同一曲への重複リクエスト抑止、LRCLIB API への直列リクエスト、レート制限への対応、既定 12 秒の通信タイムアウト、MusicBee のログへの結果出力

非同期歌詞には同期タイムコードを付与せず、プレーンテキストの `.txt` として保存します。

## 導入方法

現在、安全性に関する修正および検証を進めているため、GitHub Actions による新しいインストール用成果物の公開を一時停止しています。必要な修正と検証が完了した後、成果物の公開を再開する予定です。

GitHub Actions ではビルド検証を継続します。今回のソース変更は公開済みの v0.1.1 には含まれません。v0.1.1 には冒頭の注意事項が引き続き適用されます。今回、新しい正式 Release は作成しません。

1. [公開済み v0.1.1](https://github.com/karigane-cha/LRCLIB-Lyrics-Plugin-for-MusicBee/releases/tag/v0.1.1) からインストール用 ZIP をダウンロードし、MusicBee のプラグイン インストール機能で ZIP を指定します。手動で配置する場合は、ZIP 内の `mb_LrclibLyrics.dll` を MusicBee の `Plugins` フォルダーへコピーし、MusicBee を再起動します。
2. MusicBee のプラグイン画面で「プラグイン情報」をクリックするとバージョンなどを確認できます。「プラグイン設定」をクリックすると設定項目をポップアップで編集できます。
3. MusicBee の **編集 > 設定 > タグ(2) > 歌詞** で、歌詞プロバイダ `LRCLIB` を有効にし、必要に応じて優先順位を上げます。

## 設定

| 設定 | 既定値 | 内容 |
| --- | --- | --- |
| 同期歌詞のみを取得する | 有効 | `syncedLyrics` を持つ結果だけを `.lrc` として保存します。無効時は非同期歌詞も `.txt` として保存します。 |
| 歌詞を取得する条件 | `.lrc`／`.txt`／埋め込み歌詞がない | 同名の `.lrc` のみがない場合／同名の `.lrc` または `.txt` がない場合／同名の `.lrc`・`.txt` と埋め込み歌詞がない場合、の 3 種類から選びます。非同期歌詞を残して同期歌詞を取得するには、`.lrc` のみがない場合を選択します。 |
| 埋め込み歌詞の処理 | 無視 | `無視` は既存タグを変更しません。通常の自動取得では `削除` は検索前に Lyrics タグを削除し、削除できない場合は取得を中止します。`上書き` は取得した歌詞を Lyrics タグへ保存します。手動の「LRCLIB で再検索」では、候補の保存を確定した後にこの設定を適用します。 |
| 歌詞候補の確認画面 | 複数候補の場合のみ表示 | `表示しない` は先頭候補を自動採用します。`複数候補の場合のみ表示` は候補が複数あるときに確認画面を表示します。`常に表示` は検索結果が 1 件でも、曲情報と歌詞を確認してから保存できます。 |
| 既存の歌詞ファイルを上書きする | 無効 | 通常の自動取得時に、既存の `.lrc`／`.txt` を検索結果で置き換えるかどうかを指定します。手動の「LRCLIB で再検索」では、保存先の同名ファイルを置き換える前に個別に確認します。異なる拡張子のファイルは残します。 |
| プラグイン設定ポップアップのテーマ | Windows の設定に同期 | Windows のアプリテーマに合わせるほか、ライトモードまたはダークモードを固定できます。 |
| プラグインの言語 | 自動 | 「自動」では日本語環境で日本語、それ以外の環境で英語を使用します。英語または日本語に固定することもできます。 |

設定は MusicBee のプラグイン画面にある「プラグイン設定」から変更できます。設定ファイルは MusicBee のプラグイン永続ストレージに `LrclibLyrics.settings.json` として保存されます。

再生中のローカル曲は、MusicBee の「ツール」メニューにある「LRCLIB で再検索」から手動で検索できます。同名の `.lrc`／`.txt` や埋め込み歌詞が存在していても検索でき、検索開始時には既存歌詞を変更しません。候補画面で保存を選んだ場合、保存先に同名ファイルがあれば置き換えを確認します。確認をキャンセルするとファイルと埋め込み歌詞は変更されません。

## ビルド

このリポジトリは従来形式の `.csproj` を使い、.NET Framework 4.8、C# 7.3 を対象とします。Visual Studio 本体は必須ではありません。VS Code は編集に使い、ビルドには Visual Studio Build Tools 2022 の MSBuild を使えます。

### Visual Studio Build Tools 2022 と VS Code

1. [Visual Studio Build Tools 2022 のインストーラー](https://aka.ms/vs/17/release/vs_buildtools.exe) をダウンロードして起動します。ワークロードとコンポーネント名は [Microsoft Learn](https://learn.microsoft.com/en-us/visualstudio/install/workload-component-id-vs-build-tools?view=vs-2022) で確認できます。
2. 「ワークロード」で **.NET desktop build tools** を選びます。このワークロードには MSBuild と C# コンパイラーが含まれます。
3. 「個別のコンポーネント」で **.NET Framework 4.8 SDK** と **.NET Framework 4.8 targeting pack** が選択されていることを確認します。後者がない場合は追加してインストールします。
4. Visual Studio Installer でインストールを完了します。VS Code は別途インストールしてください。

このプロジェクトに必要なのは .NET Framework 4.8 の SDK と targeting pack です。これは現行版の「.NET SDK」とは別のコンポーネントです。最新の .NET SDK はこの従来形式プロジェクトのビルドには不要なので、選択されている場合は外せます。.NET Framework 4.8 Developer Pack を個別に使う場合は [Microsoft のダウンロード ページ](https://dotnet.microsoft.com/en-us/download/dotnet-framework/net48) から入手できます。

### PowerShell 7 からのビルド

リポジトリのルートで実行します。通常の PowerShell 7 では `msbuild` が `PATH` にないことがあるため、[`vswhere.exe` の MSBuild 検索例](https://github.com/microsoft/vswhere/wiki/Find-MSBuild)を使い、Visual Studio Build Tools 2022 に含まれる MSBuild を探せます。

```powershell
$programFilesX86 = [Environment]::GetFolderPath('ProgramFilesX86')
$vswhere = Join-Path $programFilesX86 'Microsoft Visual Studio\Installer\vswhere.exe'
if (-not (Test-Path -LiteralPath $vswhere)) { throw 'vswhere.exe was not found. Install Visual Studio Build Tools 2022.' }

$msbuild = & $vswhere -latest -products '*' -version '[17.0,18.0)' -requires Microsoft.Component.MSBuild -find 'MSBuild\**\Bin\MSBuild.exe' | Select-Object -First 1
if (-not $msbuild) { throw 'MSBuild.exe was not found. Install the .NET desktop build tools workload.' }

& $msbuild .\MusicBee.LrclibLyrics.sln /p:Configuration=Release '/p:Platform=Any CPU'
if ($LASTEXITCODE -ne 0) { throw "MSBuild failed with exit code $LASTEXITCODE." }
```

Developer PowerShell for Visual Studio 2022 を使う場合は、同じくリポジトリのルートで次を実行できます。

```powershell
msbuild MusicBee.LrclibLyrics.sln /p:Configuration=Release '/p:Platform=Any CPU'
```

### Visual Studio 2022 でのビルド

Visual Studio 2022 を使う場合は、`MusicBee.LrclibLyrics.sln` を開き、`Release | Any CPU` をビルドします。Visual Studio Installer で .NET desktop development ワークロードと .NET Framework 4.8 Developer Pack を利用可能にしてください。

### 出力先

- Debug: `src/MusicBee.LrclibLyrics/bin/Debug/mb_LrclibLyrics.dll`
- Release: `src/MusicBee.LrclibLyrics/bin/Release/mb_LrclibLyrics.dll`

ファイル名を変更せず、そのまま MusicBee の `Plugins` フォルダーへ配置できます。

MusicBee は 64-bit Windows 上でも 32-bit プロセスとして動作するため、依存するネイティブ DLL を追加する場合は x86 互換性に注意してください。本プラグインはマネージド DLL のみです。

## リリース作成

Release workflow は `v*` タグの push で起動し、タグは `vX.Y.Z` 形式である必要があります。ビルドした DLL の Assembly version と File version がタグのバージョンに一致しない場合、workflow は失敗し、GitHub Release は作成されません。一致した場合は `mb_LrclibLyrics-vX.Y.Z.zip` を作成して GitHub Release に添付します。ZIP には `mb_LrclibLyrics.dll` と `LICENSE` のみを含みます。

## 今後追加を検討している機能

- 現在曲だけでなく、選択曲／プレイリストを対象にした手動一括取得（確認ダイアログとレート制限付き）
- 取得済み・未検出曲のローカルキャッシュ（同一曲での連続 API 呼び出し防止）
- API エラーと書き込み失敗を表示する小さなステータスパネル

## ライセンス

MIT License。
