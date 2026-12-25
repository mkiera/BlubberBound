# Changelog

Release headings use the complete version without a leading `v`. Tagged sections are kept unchanged. Stable sections collect the results of their beta releases.

## Unreleased

## 1.2.0 - 2026-12-25

- Rename the application from BlubberBound to VacuumSeal. The window, program file, shortcuts and installer use the new name.
- Update installed copies of BlubberBound in place. The queue, settings, update channel and installation folder are kept, and the Start menu, desktop and pinned taskbar shortcuts open VacuumSeal.
- Installed copies of BlubberBound can no longer download Alpha builds. Update to VacuumSeal on the Stable or Beta channel first.

## 1.2.0-beta.1 - 2026-12-25

- Rename the application from BlubberBound to VacuumSeal. The window, program file, shortcuts and installer use the new name.
- Update installed copies of BlubberBound in place. The queue, settings, update channel and installation folder are kept, and the Start menu, desktop and pinned taskbar shortcuts open VacuumSeal.

## 1.1.2 - 2026-12-24

- Fix Auto quality always keeping the original for WMV and FLV videos, for clips trimmed without re-encoding, for TIFF images and for PNG images with transparent areas.
- Fix Auto quality failing for mono audio saved as Opus, Ogg or WebM, for videos with odd or non-square-pixel dimensions such as widescreen DVD files, for videos with transparency saved as WebM, for TIFF images saved as JPEG, and for videos saved to a folder whose path contains an apostrophe, comma, semicolon or square bracket.
- Keep subtitles when Auto quality saves an MKV file.
- Stop Auto quality from using the channel and sample rate choices saved in Advanced settings.
- Save widescreen DVD and other non-square-pixel videos in a format that common players can open.
- Keep the description and color profile of a TIFF image, instead of copying the whole file into the output, when Remove metadata is off.
- Use the nearest supported bitrate for Ogg and Opus audio instead of failing.
- Stop repeating the same encode up to six times when a file cannot reach its size limit.
- Fix in-app update downloads that stopped after two minutes on slower connections. A download now fails only when it stalls for two minutes or runs longer than one hour.
- Fix updates that stopped with "The application files are still in use" while FlipperClipper or a player opened from the app was still running.
- Show in the main window why an update was not installed, such as a failed download or a running compression. The message was shown only in the Updates window.
- Open the running window when you start BlubberBound again, and add any files you opened with it to that queue, instead of starting a second copy that overwrites the queue and settings.
- Keep the file that was compressing queued when you close the app during a compression, so it restarts next time instead of showing as Cancelled.
- Allow settings changes when the saved output folder is missing, and refuse to start the queue or Compress again with one clear message instead of failing each file.
- Close an error message when you dismiss it, or when the problem is solved, instead of showing it again at once.
- Start compressing on the first click after typing a size limit.
- Replace the previous output when you retry a skipped or failed replacement, instead of adding another copy.
- Show file locations as normal Windows paths, and pass them to FlipperClipper and other programs in that form.
- List every supported file type in the Add files window.
- Show the type, size and quality preview for files that were still being read when the app closed, and for failed files that you retry.
- Keep showing "Original kept" after the app restarts.
- Enable Clear finished only when it has something to clear.
- Remove files the app no longer needs when it starts: downloaded update installers, unfinished downloads, old update logs, quality previews left after a crash, and its own temporary folders older than an hour in media folders.

## 1.1.2-beta.3 - 2026-12-24

- Show in the main window why an update was not installed, such as a failed download or a running compression. The message was shown only in the Updates window.

## 1.1.2-beta.2 - 2026-12-24

- Fix Auto quality always keeping the original for WMV and FLV videos, for clips trimmed without re-encoding, for TIFF images and for PNG images with transparent areas.
- Fix Auto quality failing for mono audio saved as Opus, Ogg or WebM, for videos with odd or non-square-pixel dimensions such as widescreen DVD files, for videos with transparency saved as WebM, and for TIFF images saved as JPEG.
- Keep subtitles when Auto quality saves an MKV file.
- Stop Auto quality from using the channel and sample rate choices saved in Advanced settings.
- Save widescreen DVD and other non-square-pixel videos in a format that common players can open.
- Keep the description and color profile of a TIFF image, instead of copying the whole file into the output, when Remove metadata is off.
- Use the nearest supported bitrate for Ogg and Opus audio instead of failing.
- Stop repeating the same encode up to six times when a file cannot reach its size limit.
- Close an error message when you dismiss it, or when the problem is solved, instead of showing it again at once.
- Start compressing on the first click after typing a size limit.
- Replace the previous output when you retry a skipped or failed replacement, instead of adding another copy.
- Show file locations as normal Windows paths, and pass them to FlipperClipper and other programs in that form.
- List every supported file type in the Add files window.
- Show the type, size and quality preview for files that were still being read when the app closed, and for failed files that you retry.
- Keep showing "Original kept" after the app restarts.
- Stop leaving an extra queued file when Compress again cannot use the output folder.
- Enable Clear finished only when it has something to clear.
- Remove quality previews left in the app data folder after a crash.

## 1.1.2-beta.1 - 2026-10-30

- Remove downloaded update installers, unfinished downloads and old update logs when the app starts, and finish removing an unfinished download when the app closes during it.
- Fix updates that stopped with "The application files are still in use" while FlipperClipper or a player opened from the app was still running.
- Fix in-app update downloads that stopped after two minutes on slower connections. A download now fails only when it stalls for two minutes or runs longer than one hour.
- Keep the file that was compressing queued when you close the app during a compression, so it restarts next time instead of showing as Cancelled.
- Open the running window when you start BlubberBound again, and add any files you opened with it to that queue, instead of starting a second copy that overwrites the queue and settings.
- Remove temporary folders left in media folders after a crash or forced close. Only the app's own folders older than an hour are removed at startup.
- Allow settings changes when the saved output folder is missing, and refuse to start the queue once with a clear message instead of failing each file.
- Fix Auto quality failing for videos saved to a folder whose path contains an apostrophe, comma, semicolon or square bracket.

## 1.1.1 - 2026-09-18

- Keep output formats selectable in Auto quality and use the selected format for saved files.

## 1.1.0 - 2026-09-15

- Add Auto quality compression for each queued file. It searches for smaller video output that passes frame comparisons, checks image pixels and audio samples exactly, and keeps the original when no smaller output passes.
- Choose Auto video quality from short sections across the file, then verify the encoded output. Limit long videos to one full encode plus one retry, remove a redundant full decode, and show the current pass and percentage.
- Bundle FFmpeg 9.0 so copied AAC audio stays aligned in Auto quality's MKV output.
- Keep the Advanced button in the heading row when Auto quality is selected, and leave it disabled. Remove the compression mode description and add space before Size limit.
- Fix in-app alpha installation by accepting GitHub's signed artifact storage redirect from nightly.link without sending credentials to the storage host.
- Show each completed compression's elapsed time in minutes and seconds, and retain it after restarting the app.

## 1.1.0-beta.3 - 2026-09-15

- Speed up Auto video verification by counting output frames during the comparison, removing a second full decode.
- Choose Auto settings with a quality margin and limit long videos to one full encode plus one retry. Show the current pass and percentage during encoding and verification.

## 1.1.0-beta.2 - 2026-09-15

- Fix Auto quality sometimes keeping the original despite a smaller valid output. Search short sections across longer videos to choose quality faster.
- Bundle FFmpeg 9.0 so copied AAC audio stays aligned in Auto quality's MKV output.
- Keep the Advanced button in the heading row when Auto quality is selected, and leave it disabled. Remove the compression mode description and add space before Size limit.

## 1.1.0-beta.1 - 2026-09-15

- Add Auto quality compression for each queued file. It searches for the smallest video candidate that passes frame comparisons, checks image pixels and audio samples exactly, and keeps the original when no smaller output passes.
- Fix in-app alpha installation by accepting GitHub's signed artifact storage redirect from nightly.link without sending credentials to the storage host.

## 1.0.0-beta.5 - 2026-09-12

- Fix in-app updates by exiting promptly after starting the installer and allowing older versions to close before replacing application files.
- Test running-application upgrades and relaunch during Windows packaging.
## 1.0.0-beta.4 - 2026-09-12

- Track video compression progress by encoded frames and refresh progress more frequently, reserving completion for a checked and saved output.
- Keep original resolution unless the user selects a resolution limit or manual scaling.
- Save the smallest output produced when a size limit cannot be met, with a warning showing the actual size.
- Use Compress throughout the interface and add a file-compressor description below the title.
- Open application settings from the gear button and make Advanced a distinct button.
- Explain each compression mode, disable unused controls, reset inactive quality and bitrate values, and restore the preferred encoder when leaving constant-quality mode.
- Add MKV and MOV video output, plus M4A, AAC, and Ogg audio output.

## 1.0.0-beta.3 - 2026-09-12

- Keep the GPLv3 license without requiring acceptance during installation.

## 1.0.0-beta.2 - 2026-09-12

- Use BlubberBound for the executable, installation and settings folders, shortcuts, and installer download.
- Publish only the Windows installer, without portable archives or checksum files.
- Skip app builds for documentation-only changes and avoid duplicate branch installers for release-tagged commits.

## 1.0.0-beta.1 - 2026-09-12

- Rename the application to BlubberBound and use the new icon.
- Run the desktop application with a Rust backend while retaining saved settings, queue entries, and the Windows testing launcher.
- Preview short video and audio samples or compressed images before exporting, with original and output comparison.
- Add advanced bitrate, constant-quality, scaling, frame-rate, encoder, audio, image-quality, and metadata controls.
- Squeeze completed files again, either creating another copy or replacing the previous output after compression succeeds.

## 1.0.0 - 2026-09-13

- Compress batches of videos, audio, and still images to a size limit per file, with MP4, WebM, MP3, Opus, WebP, and JPEG output.
- Add files by dropping them, selecting them, or choosing a folder, and keep the queue and settings between sessions.
- Choose hardware or software video encoding, limit resolution, and see progress and the resulting file sizes.
- Keep original files and create numbered output copies when a filename already exists, with retry, skip, and stop controls.
- Open completed files, show them in Explorer, or send video output to an installed FlipperClipper.
- Choose Stable, Beta, or Alpha in Updates, inspect release notes, and install a selected build while preserving settings.
- Rename the application to BlubberBound and use the new icon.
- Run the desktop application with a Rust backend while retaining saved settings, queue entries, and the Windows testing launcher.
- Preview short video and audio samples or compressed images before exporting, with original and output comparison.
- Add advanced bitrate, constant-quality, scaling, frame-rate, encoder, audio, image-quality, and metadata controls.
- Compress completed files again, either creating another copy or replacing the previous output after compression succeeds.
- Use BlubberBound for the executable, installation and settings folders, shortcuts, and installer download.
- Publish only the Windows installer, without portable archives or checksum files.
- Skip app builds for documentation-only changes and avoid duplicate branch installers for release-tagged commits.
- Keep the GPLv3 license without requiring acceptance during installation.
- Track video compression progress by encoded frames and refresh progress more frequently, reserving completion for a checked and saved output.
- Keep original resolution unless the user selects a resolution limit or manual scaling.
- Save the smallest output produced when a size limit cannot be met, with a warning showing the actual size.
- Use Compress throughout the interface and add a file-compressor description below the title.
- Open application settings from the gear button and make Advanced a distinct button.
- Explain each compression mode, disable unused controls, reset inactive quality and bitrate values, and restore the preferred encoder when leaving constant-quality mode.
- Add MKV and MOV video output, plus M4A, AAC, and Ogg audio output.
- Fix in-app updates by exiting promptly after starting the installer and allowing older versions to close before replacing application files.
- Test running-application upgrades and relaunch during Windows packaging.
