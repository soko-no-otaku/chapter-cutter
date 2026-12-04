<#
.SYNOPSIS
動画から指定したチャプターを切り出します。

.DESCRIPTION
ffprobe.exe でチャプター情報を取得し、ffmpeg.exe で指定範囲を切り出します。
開始チャプターの開始時刻から終了チャプターの終了時刻までが対象です。
終了チャプターを省略すると、開始チャプターだけを切り出します。

引数は次の順序で指定してください（チャプター番号は 1 から始まります）。
  1. source          入力動画のファイルパス。
  2. output_filename 出力動画のファイルパス。
  3. start_chapter   切り出す開始チャプター番号。
  4. end_chapter     切り出す終了チャプター番号（省略可能）。

.EXAMPLE
PS> .\chapter-cutter.ps1 some-long-video.mp4 chapter-10.mp4 10

チャプター 10 だけを切り出します。

.EXAMPLE
PS> .\chapter-cutter.ps1 "input video.mp4" "chapters 3-5.mp4" 3 5

チャプター 3 から 5 までを切り出します。空白を含むパスは引用符で囲みます。

.INPUTS
なし。パイプライン入力には対応していません。

.OUTPUTS
指定したパスに動画ファイルを作成します。

.NOTES
ffmpeg.exe と ffprobe.exe をインストールし、PATH を通しておく必要があります。
入力動画にはチャプター情報が必要です。存在するチャプター番号を指定し、
終了チャプター番号は開始チャプター番号以上にしてください。
#>

$source  = $args[0]
$output_filename = $args[1]

$start_chapter = $args[2]
if ($args.Length -eq 3) {
    $end_chapter = $start_chapter
} else {
    $end_chapter = $args[3]
}

$chapter_list = (ffprobe.exe -print_format json -show_chapters $source | ConvertFrom-Json)[0].chapters

$start_time = $chapter_list[$start_chapter - 1].start_time
$end_time   = $chapter_list[$end_chapter - 1].end_time
$duration   = $end_time - $start_time

ffmpeg.exe -ss $start_time -i $source -t $duration $output_filename
