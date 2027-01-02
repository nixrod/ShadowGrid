# Releasing ShadowGrid

The [CurseForge project](https://www.curseforge.com/wow/addons/shadowgrid) is live. Version 1.4.0 has already been published. Use a new addon version for the next release.

## Prepare the next version

1. Set the addon version in `ShadowGrid.toc`, `README.txt` and the debug message in `Grid.lua`. Add a matching entry at the top of `CHANGELOG.md`.
2. If the supported WoW patch changes, test the addon in that client and update the interface number and both READMEs. For Forever 1.60.2 the interface number is `16002`.
3. Run `python3 tools/package.py --tag v1.4.1`, substituting the upcoming tag. Test the ZIP from `dist/` in-game, including `/shgrid test` and `/shgrid debug`.
4. In [Package ShadowGrid](https://github.com/nixrod/ShadowGrid/actions/workflows/curseforge.yml), choose **Run workflow** on the desired branch. Select **Check the CurseForge token and Forever patch** to test authentication and version lookup. Leave **Submit the selected Alpha or Beta** unchecked for this read-only check.

## Send a build to testers

For automatic Beta submission, run `git push origin HEAD:beta` from the intended commit. Each push to `beta` builds a numbered Beta and submits it unless uploads are disabled. Keep development on `main`. Check the workflow's **Submit to CurseForge** step before retrying.

### Manual preview

1. Choose **Run workflow** in [Package ShadowGrid](https://github.com/nixrod/ShadowGrid/actions/workflows/curseforge.yml) and select the branch containing the changes. Set the test channel to **alpha** for work in progress or **beta** for a release candidate.
2. Check **Submit the selected Alpha or Beta** and leave the read-only check off. Run the workflow. The default settings only build a ZIP. A manual run cannot submit a stable release.
3. Save the commit SHA shown in the run summary. Each new run produces a version like `1.4.1-alpha.12`, where 12 is the GitHub workflow run number. The ZIP and manifest carry that version. The bundled README and `/shgrid debug` report the base version.
4. After CurseForge processes the file, testers who opted into that channel can update ShadowGrid. Previews are public. Use a new run for each revision and check the Files tab before retrying an upload.

To build a local preview without submitting it, run `python3 tools/package.py --preview alpha.12`.

## Release the tested commit

After the tester confirms the build, create the stable tag on the **exact commit SHA** recorded above. For example, tag that commit `v1.4.1` for the tested `1.4.1-alpha.12`. If code has changed, send a new preview before tagging. For the same commit, only the version line in the installed manifest changes between preview and stable.

Publish a stable GitHub release for the matching tag. By default, the workflow submits the ZIP and changelog to CurseForge for moderation. Pushing a tag alone or publishing a prerelease skips the upload. Check the CurseForge Files tab before retrying a failed upload to avoid duplicates.

For a manual submission, upload only `dist/ShadowGrid-<version>.zip` and paste the contents of `dist/Changelog.md` into the file notes.

## CurseForge configuration

- Store the [author token](https://authors.curseforge.com/#/settings/api-tokens) as the GitHub Actions repository secret `CF_API_TOKEN`.
- The workflow uses project ID `1921036` and looks up the exact patch from `ShadowGrid.toc` in the [CurseForge versions API](https://support.curseforge.com/support/solutions/articles/9000197321-curseforge-upload-api). It requires exactly one match for the Forever flavor (`88568`). If the check fails, verify the client version and token before publishing.
- To pause both stable and preview uploads, set the GitHub Actions repository variable `CF_UPLOAD_ENABLED` to `false`. Remove the variable or set it to `true` to resume. The workflow only publishes from `nixrod/ShadowGrid`.
