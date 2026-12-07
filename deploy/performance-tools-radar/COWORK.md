# Deploy the updated Performance Radar (for Cowork on JaredPC)

**Goal:** publish the new Performance Radar to the Vercel project `performance-tools`
(team "4th516-2893's projects", live at `https://performance-tools-delta.vercel.app/radar/`).
Change only the radar page. Every other tool on the site must stay exactly as it is.

## What's in this folder

| File | Purpose |
|---|---|
| `app.html` | The new radar page (same as the claude.ai artifact "Performance Radar", version `1796671759-a8f4`). |
| `index.html` | The radar wrapper page. It's the same as production, minus the old `/radar-fix/fix.js` patch loader: the new page already contains those fixes, and the old patches would fight it. |
| `production-manifest.json` | SHA-1 of all 101 files in the current production deployment (`dpl_4j3aYfX9WnDFiyDEYuPU94kYJjfA`). |
| `deploy-radar.ps1` | Checks the local folder against production, swaps the two radar files (with a backup), and deploys. |

## What changed in the radar

- **Single testing session:** a single test session now makes a full report. It shows each athlete against the team in that session, with no change column and no trends page. Report type (Detect / Preseason vs end of season / Single testing session) is in the Reports section.
- **10-0-5:** added to the change-of-direction tests and scored like the 5-0-5 (mean of the best Left and best Right times).
- **Lift entry:** the Lifts box now takes one row per athlete with a column per lift (`Athlete, Date, Back Squat, Bench Press, …`), and cells pasted straight from Excel. Previously both showed nothing. One line per lift still works.
- **Units:** a new Units choice in Reports, Imperial (lb, in, mph) or Metric (kg, cm, km/h). It sets the units the report shows for lift loads, top speed, goalie rep speeds and jump height. "Loads entered in" under Setup is still the unit the data is typed in.
- **Build from scratch:** every quality can be switched off (All on / All off buttons), and each strength category's lift can be set to None. The radar stays hidden until at least 3 switched-on qualities have results, then adds a spoke for each one after that, up to all 10.
- **Also included:** the earlier artifact work. That covers None per quality, the 1RM/2RM/3RM strength scoring with the four strength categories, and the lift-entry grid.

## Steps

1. **Find the local `performance-tools` folder.** It's the one you deploy from with the Vercel CLI, and it contains `radar\app.html`, `glass\`, `match-stats\` and so on. Its `.vercel\project.json` names project `prj_UfRHtx8FX8E8ZubRnT085rwCD5Yf`.
2. **Make sure the Vercel CLI is logged in:** run `vercel whoami`. The script falls back to `npx vercel` if `vercel` isn't installed.
3. **Dry run:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\deploy-radar.ps1 -ProjectDir "C:\path\to\performance-tools" -DryRun
   ```
   - It should report that the files match production and that nothing is missing or different.
   - **If it lists missing or different files,** the local folder isn't what's live. Don't deploy it as is. Get the latest copy of those files first, or confirm with Jared that the differences are intended.
   - **If almost every text file shows as different,** the cause is usually Git line-ending conversion (CRLF). Confirm with a byte-for-byte compare, then use `-Force`.
4. **Preview deploy:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\deploy-radar.ps1 -ProjectDir "C:\path\to\performance-tools"
   ```
   Open the preview URL it prints, add `/radar/`, and check:
   - The example team loads and the preview shows radar pages.
   - **Report type** is in the Reports section, and **10-0-5** is in the Change of direction test list under Setup.
   - Switching **Units** to Metric changes the Squat values to kg and Top speed to km/h.
   - Pasting a few tab-separated lift rows into the **Lifts** box (Data section) fills the Squat / Hinge / Upper push / Upper pull spokes.
   - **All off** under Qualities on the radar shows "Radar waiting: 0 of 3 qualities". Switching three back on draws a 3-spoke radar, and **All on** draws all 10.
   - No orange "update did not fully apply" bar.
5. **Production:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\deploy-radar.ps1 -ProjectDir "C:\path\to\performance-tools" -Prod
   ```
   Then check `https://performance-tools-delta.vercel.app/radar/` the same way.

## Undo

- **Fastest:** in Vercel, open performance-tools → Deployments → the previous production deployment → **Instant Rollback**.
- **Locally:** the script saves the old `radar\app.html` and `radar\index.html` to `performance-tools-radar-backup-<time>` next to the project folder. Copy them back and deploy again.

## Notes

- Leave `radar-fix\` in place. Nothing loads it after this change, so it's harmless. Delete it later if you like.
- The script never touches any file except `radar\app.html` and `radar\index.html`.
