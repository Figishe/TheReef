---
name: cinematics
description: Convert TheReef cinematic MOV exports to Bink 1 with FFmpeg and RAD Video Tools 1994i, verify both streams, and install the BIK files for Gothic playback and Workshop packaging.
---

## Convert cinematics to Bink 1

Use PowerShell on Windows with `ffmpeg` and `ffprobe` on `PATH` and RAD Video
Tools **1994i** installed. This workflow was used for `arrival.bik` and
`weather_calm_down.bik`. Both kept their source 1920×1080 resolution, 24 fps,
and stereo audio at 48 kHz.

Run from the repository root. Set `$source` to the finished MOV export and
`$name` to the filename used by `PlayVideo`. If the source is on Google Drive,
wait for sync and check the duration in the `ffprobe` output before continuing.
For the outro, use `G:\My Drive\Gothic\TheReef\Cinematic\WeatherCalmDown\WeatherCalmsDown.mov`
and set `$name` to `weather_calm_down.bik`.

```powershell
$source = 'G:\My Drive\Gothic\TheReef\Cinematic\Arrival\Arrival.mov'
$name = 'arrival.bik'
$binkc = 'C:\Program Files (x86)\RADVideo1994i\binkc.exe'
$work = Join-Path $env:TEMP ('TheReef-Bink-' + [guid]::NewGuid())
New-Item -ItemType Directory -Path $work -ErrorAction Stop | Out-Null
$mov = Join-Path $work 'source.mov'
$avi = Join-Path $work 'source.avi'
$bik = Join-Path $work $name
Copy-Item -LiteralPath $source -Destination $mov -ErrorAction Stop
ffprobe -v error -show_entries stream=codec_type,width,height,r_frame_rate,nb_frames,sample_rate,channels:format=duration -of compact $mov
if ($LASTEXITCODE -ne 0) { throw 'Could not read the MOV export.' }
```

Convert to high quality MJPEG AVI with 16-bit PCM audio. The compressed AVI
keeps the intermediate small and avoided the out-of-memory error seen with an
uncompressed AVI. No scaling or frame rate conversion is applied.

```powershell
ffmpeg -nostdin -v error -i $mov -map 0:v:0 -map 0:a:0 `
    -c:v mjpeg -q:v 2 -pix_fmt yuvj420p -c:a pcm_s16le $avi
if ($LASTEXITCODE -ne 0) { throw 'AVI conversion failed.' }

Start-Process -FilePath $binkc -WorkingDirectory $work -Wait `
    -ArgumentList ('"{0}" "{1}" /D900000 /L4 /U2' -f $avi, $bik)
if (!(Test-Path -LiteralPath $bik -PathType Leaf)) { throw 'Bink output is missing.' }
```

Use the `.bik` extension for Bink 1. `/D900000` sets the target data rate in
bytes per second, `/L4` sets audio compression, and `/U2` limits encoder CPU
usage to two cores. The encoder may take several minutes. Close its completion
dialog when prompted. If RAD reports that it cannot create a temporary file,
start the recipe again so it uses a fresh working directory.

Check that the BIK reports `BIKi`, the source dimensions and frame count, and a
stereo audio stream. The encoder may report 24 fps as `5000000/208333`.
The second command checks that FFmpeg can decode both streams to the end.

```powershell
ffprobe -v error -count_frames -show_entries stream=codec_name,codec_tag_string,width,height,r_frame_rate,nb_read_frames,sample_rate,channels:format=duration -of compact $bik
if ($LASTEXITCODE -ne 0) { throw 'Could not read the BIK.' }
ffmpeg -nostdin -v error -xerror -i $bik -map 0:v:0 -map 0:a:0 -f null NUL
if ($LASTEXITCODE -ne 0) { throw 'BIK decoding failed.' }
```

After verification, install the BIK in both places. These commands replace an
existing video with the same name. Adjust `$game` for a different Gothic install.

```powershell
$repo = Join-Path (Get-Location).Path 'Gothic\_work\data\Video'
$game = 'C:\Program Files (x86)\Steam\steamapps\common\Gothic\_work\data\Video'
Copy-Item -LiteralPath $bik -Destination (Join-Path $repo $name) -ErrorAction Stop
Copy-Item -LiteralPath $bik -Destination (Join-Path $game $name) -ErrorAction Stop
```

You can delete the temporary directory printed by `$work` after copying.

`build_workshop.py` finds literal `PlayVideo("name.bik")` calls in the content
scripts and includes those mod videos in the Workshop manifest. New or changed
calls require a rebuilt `REEF.DAT` before testing in Gothic or packaging.
