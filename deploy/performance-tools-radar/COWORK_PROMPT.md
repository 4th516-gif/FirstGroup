Paste everything below the line into Cowork on JaredPC.

---

Deploy the updated Performance Radar to my Vercel project "performance-tools" (team "4th516-2893's projects", live at https://performance-tools-delta.vercel.app/radar/). Change only the radar page. Every other tool on the site must stay as it is.

1. Get the deployment bundle from GitHub: repo `4th516-gif/FirstGroup`, branch `claude/awesome-ritchie-xatkvu`, folder `deploy/performance-tools-radar/`. Download that whole folder (app.html, index.html, production-manifest.json, deploy-radar.ps1, COWORK.md) to a working folder, e.g. `C:\Users\<me>\Downloads\radar-deploy`. Read COWORK.md; it explains every step.

2. Find my local performance-tools project folder: the one I deploy from with the Vercel CLI, which contains `radar\app.html`, and whose `.vercel\project.json` names `prj_UfRHtx8FX8E8ZubRnT085rwCD5Yf`. If you can't find it, ask me before going further.

3. Check `vercel whoami` works. If it doesn't, stop and ask me to log in.

4. Dry run first, from the bundle folder:
   `powershell -ExecutionPolicy Bypass -File .\deploy-radar.ps1 -ProjectDir "<project folder>" -DryRun`
   If it reports files that are missing or different from production, stop and show me the list. Don't use -Force unless I say so.

5. Preview deploy (same command without -DryRun). Open the preview URL + `/radar/` and check:
   - The example team loads with radar pages in the preview.
   - Reports has **Report type** and **Units**. Switching Units to Metric shows Squat in kg and Top speed in km/h.
   - Under Setup, the Change of direction list includes **10-0-5**.
   - Pasting tab-separated lift rows (Athlete, Date, Lift, Load, Reps, Body mass) into the Lifts box fills the Squat / Hinge / Upper push / Upper pull spokes.
   - Clicking **All off** (Qualities on the radar) hides the radar with "Radar waiting: 0 of 3", and **All on** brings back all 10 spokes.
   - No orange "update did not fully apply" bar.
   Send me the preview URL and what you saw.

6. If all of that passes, deploy to production with `-Prod` and check https://performance-tools-delta.vercel.app/radar/ the same way. If anything looks wrong, roll back in Vercel (Deployments → previous production → Instant Rollback) and tell me.
