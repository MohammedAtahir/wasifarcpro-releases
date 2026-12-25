# Wasif ArcGIS Pro Releases

This repository is the public release-artifact store for the Wasif ArcGIS Pro add-in.

**Customer-facing distribution is handled by Wasif on Anvil.** Users should download the add-in through the Wasif Anvil page, not by browsing GitHub. GitHub Releases are the versioned backend storage for the packaged ArcGIS Pro add-in.

## Release architecture

- **GitHub Releases:** store each versioned `.esriAddInX` package and its SHA-256 checksum.
- **Anvil manifest endpoint:** `GET /api/wasif-arcpro/manifest` returns the current release metadata.
- **Anvil download endpoint:** `GET /download/wasif-arcpro` redirects to the exact GitHub release asset.
- **Anvil changelog endpoint/page:** `GET /wasif-arcpro/changelog` serves the release notes.
- **Anvil download page:** reads the manifest and uses the stable Anvil URLs. Do not hardcode versioned GitHub asset URLs in the page.

The manifest follows the contract in [manifest.schema.json](manifest.schema.json). Its `installer_url` is the stable Anvil download URL, not the GitHub asset URL. The Anvil download handler resolves the current version and redirects to the matching GitHub asset.

## Release asset naming

For version `X.Y.Z`, publish these assets in GitHub Release tag `vX.Y.Z`:

- `WasifArcGISPro-X.Y.Z.esriAddInX` — ArcGIS Pro add-in package.
- `WasifArcGISPro-X.Y.Z.sha256` — SHA-256 checksum for that exact package.

Use Semantic Versioning. Keep the release tag, package filename, manifest version, and Anvil redirect target identical.

## Publishing a release

1. Build the add-in from the corresponding source revision using the project build script.
2. Confirm the resulting `.esriAddInX` installs in the target ArcGIS Pro version and the add-in loads successfully.
3. Run `scripts/Prepare-Release.ps1` to copy the package into `dist/` using the required versioned filename and generate its SHA-256 file. Example:

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\scripts\Prepare-Release.ps1" -Version 0.3.0 -AddinPath "C:\path\to\WasifArcGISPro.esriAddInX"
   ```

4. Upload the two generated files from `dist/` to the matching GitHub Release. Do not hash an intermediate DLL, ZIP, or source folder.
5. Create GitHub Release tag `vX.Y.Z`, attach the `.esriAddInX` and matching `.sha256` file, and publish release notes.
6. Update `manifest.json` on `main` with the actual version, minimum supported version, exact SHA-256, and publication date. Never commit placeholder hashes or URLs.
7. Update the Anvil backend so the manifest endpoint serves the new manifest and the download endpoint redirects to the matching GitHub asset.
8. Update the Anvil page/changelog if needed, then test the public manifest, download redirect, checksum, and installation from a clean ArcGIS Pro profile.

## Manifest fields

- `product_id`: always `wasif-arcpro`.
- `latest_version`: published release version, without the `v` prefix.
- `min_supported_version`: oldest add-in version the current release still supports.
- `installer_url`: stable Anvil URL `https://worthy-serpentine-gallinule.anvil.app/download/wasif-arcpro`.
- `release_notes_url`: stable Anvil URL `https://worthy-serpentine-gallinule.anvil.app/wasif-arcpro/changelog`.
- `sha256`: lowercase SHA-256 hex digest of the exact `.esriAddInX` asset.
- `published_at`: publication date in ISO `YYYY-MM-DD` format.

The manifest is intentionally not included until the first real package has been built and its version/hash are known.
