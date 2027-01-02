# Developing ShadowGrid

We test changes in WoW Forever through the CurseForge app. **A request to test a feature means an Alpha build. A stable release needs separate approval after in-game testing.** We can repeat the Alpha cycle as often as needed and use Beta for a wider test before release.

| Stage | What happens | Who receives it |
| --- | --- | --- |
| Development | Implement the change, review it and run local checks. | No CurseForge update |
| Alpha | Manually submit a build when the feature is ready to try. | Players who opt into Alpha |
| Beta (optional) | Push the release candidate to `beta` for automatic submission. | Players who accept Beta builds |
| Release | Publish a stable GitHub release from the approved commit. GitHub Actions submits it to CurseForge. | Players on the default Release channel once CurseForge approves the file |

**Previews are public.** Anyone can opt in. Installing a preview replaces the local copy of ShadowGrid and uses the same character settings.

## 1. Agree on the change

Describe what should happen in the game and how we’ll know it works. Include a short example, especially when combat state, target changes or spell timing matter.

> When a mage casts Polymorph on my target, its row should stay in place and show NO DOT. If someone breaks Polymorph early, the normal timers should return immediately.

## 2. Implement and check the build

The developer implements the change and updates the [changelog](CHANGELOG.md). Pick the next base version before the first preview and keep it through the test cycle. Follow the [version checklist](tools/RELEASING.md#prepare-the-next-version) so the manifest, debug output and documentation agree.

Run these commands from the repository root with Python 3. The second command uses an example preview number.

```sh
python3 -B tools/test_package.py
python3 tools/package.py --preview alpha.1
```

The ZIP and changelog go into `dist/`. These commands check packaging locally and never upload anything. Only the version line in `ShadowGrid.toc` differs between the preview and stable addon files built from the same commit.

## 3. Send a preview to CurseForge

For a Beta, push the tested commit with `git push origin HEAD:beta`. Every push advancing `beta` automatically submits a public Beta when uploads are enabled. Pushing to `main` alone does not publish. Avoid a second manual submission for the same build.

For Alpha or manual runs, open [Package ShadowGrid](https://github.com/nixrod/ShadowGrid/actions/workflows/curseforge.yml) and select **Run workflow** on the branch containing the change.

| Goal | Test channel | Submit preview | Check token and patch |
| --- | --- | --- | --- |
| Build a ZIP only | `none`, `alpha` or `beta` | Off | Off |
| Check the connection without uploading | `none`, `alpha` or `beta` | Off | On |
| Send an Alpha to testers | `alpha` | On | Off |
| Send a Beta to testers | `beta` | On | Off |

After the run, check that **Submit to CurseForge** succeeded. Share the build number, commit SHA from the run summary, what changed and what to test. Check the [CurseForge files](https://www.curseforge.com/wow/addons/shadowgrid/files/all) for availability before asking the tester to update.

For example, `1.5.0-alpha.12` is an Alpha for the planned `1.5.0` release. The suffix `12` comes from the GitHub Actions run number, so gaps are normal.

## 4. Test in WoW Forever

**One-time setup.** In the CurseForge app, choose your WoW Forever installation. Under **My Addons**, open ShadowGrid’s menu and set **Release Type** to **Alpha**. This changes the channel for ShadowGrid alone.

For each new build, close WoW, update ShadowGrid in CurseForge and confirm the full preview version in the app. The bundled README and `/shgrid debug` show only the base version.

- [ ] Log in on a priest and run `/shgrid debug` to check for setup errors.
- [ ] Run `/shgrid test` outside combat to inspect the layout. Run it again to return to live tracking.
- [ ] Reproduce the agreed scenario in live play. Sample rows alone cannot verify combat behavior.
- [ ] Check related behavior, such as changing targets, losing a nameplate or leaving combat.

Report the full build number, expected behavior, actual result and steps to reproduce any problem. Include a screenshot or Lua error if useful.

> Tested 1.5.0-alpha.12 in a dungeon. The warning appeared on Polymorph, but it stayed after the first damage tick. Switching targets cleared it.

If a fix is needed, repeat steps 2–4 with a new preview. To leave testing, switch ShadowGrid back to **Release** and install the latest stable file from **Versions** if needed.

## 5. Release the approved commit

Once the tester explicitly approves a specific build for release, the developer tags the **exact commit SHA** recorded for that build. If the branch has moved, use the recorded commit or test the newer code first.

For example, an approved `1.5.0-alpha.12` becomes `v1.5.0` on GitHub. Publish the matching stable GitHub release, then verify the upload in Actions and the approved file on CurseForge. Ordinary pushes, tags alone and GitHub prereleases do not submit a stable update.

If an upload fails, check the CurseForge Files tab before retrying to avoid duplicate submissions. See [release instructions](tools/RELEASING.md) for credentials, the upload switch and manual recovery.
