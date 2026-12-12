# FFmpeg patch stack

`build.sh` applies these with `git am --3way`, in name order, on FFmpeg `n9.0.2`
(`addins/9.0.sh`). The only variant built is `gpl 9.0`.

| Patches | Source | Pin |
|---|---|---|
| 0001-0044 | [VMAFx/ffmpeg-patches](https://github.com/VMAFx/ffmpeg-patches) shared fix series | `v0.7.0` |
| 0045-0067 | [vidiko/pelorus](https://github.com/vidiko/pelorus) `ffmpeg-patches/series.txt` | `46483626` |
| 0068-0071 | [VMAFx/vmafx](https://github.com/VMAFx/vmafx) `ffmpeg-patches/series.txt` | `ca02ef28` |

0070 (vmafx filter) is hand-merged: its `configure` line sits after Pelorus's
`require_pkg_config libpelorus` lines.

The libraries come from `scripts.d/45-vmaf.sh` (VMAFx, CPU engine) and
`scripts.d/45-pelorus.sh` (libpelorus), pinned to the same commits.

To regenerate: apply the three series to a checkout of `n9.0.2` in this order,
fix any conflict, then
`git format-patch --zero-commit --no-signature -o patches/ffmpeg n9.0.2..HEAD`.
