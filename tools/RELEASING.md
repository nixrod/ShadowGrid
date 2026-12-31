# Releasing ShadowGrid

The [CurseForge project](https://www.curseforge.com/wow/addons/shadowgrid) is live. Version 1.4.0 has already been published. Use a new addon version for the next release.

## Build and test

1. Set the addon version in `ShadowGrid.toc`, `README.txt` and the debug message in `Grid.lua`. Add a matching entry at the top of `CHANGELOG.md`.
2. If the supported WoW patch changes, test the addon in that client and update the interface number and both READMEs. For Forever 1.60.2 the interface number is `16002`.
3. Run `python3 tools/package.py --tag v1.4.1`, substituting the upcoming tag. Test the ZIP from `dist/` in-game, including `/shgrid test` and `/shgrid debug`.
4. In [Package ShadowGrid](https://github.com/nixrod/ShadowGrid/actions/workflows/curseforge.yml), choose **Run workflow** on the desired branch. Select **Check the CurseForge token and Forever patch** to test authentication and version lookup. Manual runs never upload to CurseForge.

## Publish a release

Publish a stable GitHub release for the matching tag. By default, the workflow submits the ZIP and changelog to CurseForge for moderation. Pushing a tag alone or publishing a prerelease skips the upload. Check the CurseForge Files tab before retrying a failed upload to avoid duplicates.

For a manual submission, upload only `dist/ShadowGrid-<version>.zip` and paste the contents of `dist/Changelog.md` into the file notes.

## CurseForge configuration

- Store the [author token](https://authors.curseforge.com/#/settings/api-tokens) as the GitHub Actions repository secret `CF_API_TOKEN`.
- The workflow uses project ID `1921036` and looks up the exact patch from `ShadowGrid.toc` in the [CurseForge versions API](https://support.curseforge.com/support/solutions/articles/9000197321-curseforge-upload-api). It requires exactly one match for the Forever flavor (`88568`). If the check fails, verify the client version and token before publishing.
- To pause automatic uploads, set the GitHub Actions repository variable `CF_UPLOAD_ENABLED` to `false`. Remove the variable or set it to `true` to resume. The workflow only publishes from `nixrod/ShadowGrid`.
