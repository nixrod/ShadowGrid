# Releasing ShadowGrid

## First CurseForge upload

Run `python3 tools/package.py` from the repository root. Upload only the ZIP from `dist/`. Paste the contents of `dist/Changelog.md` into the file notes. Select the tested Forever version and the Release channel. Review the project before submitting it for moderation.

## Future releases

1. Update the version in ShadowGrid.toc, README.txt and the debug message in Grid.lua. Add the newest entry at the top of CHANGELOG.md.
2. Run `python3 tools/package.py --tag v1.4.0` with the upcoming tag in place of v1.4.0. Test the ZIP in the game and confirm `/shgrid debug` reports the correct version.
3. After the workflow is on the default branch, use **Actions → Package ShadowGrid → Run workflow** to check packaging. A manual run only builds the files. If GitHub wraps the artifact in a second ZIP, extract it first.
4. Publish the matching stable GitHub release. The workflow builds the tagged code and checks the version. An optional upload runs only on a published stable release with the switch enabled. A tag push alone does not publish to CurseForge.

## Optional automatic upload

Leave automatic uploads off until the first manual release is approved. Under GitHub **Settings → Secrets and variables → Actions**, configure these values.

| Type | Name | Value |
| --- | --- | --- |
| Secret | CF_API_TOKEN | A private [CurseForge author token](https://authors.curseforge.com/#/settings/api-tokens). Never put this in the repository or a chat. |
| Variable | CF_PROJECT_ID | Numeric ID shown on your CurseForge project. |
| Variable | CF_GAME_VERSION_ID | The ID of the exact Forever patch in the [Game Versions API](https://support.curseforge.com/support/solutions/articles/9000197321-curseforge-upload-api). This differs from the interface number 16001 and from the game version type. Recheck it when the supported patch changes. |
| Variable | CF_UPLOAD_ENABLED | Set to `true` only when future stable GitHub releases should submit a file for moderation. Remove it to disable uploads. |

Before retrying a failed upload, check the CurseForge Files tab for an existing submission to avoid duplicates.
