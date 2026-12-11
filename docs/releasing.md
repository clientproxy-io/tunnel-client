# Client release procedure

Updated 2026-12-11. The public `clientproxy-io/tunnel-client` GitHub tag workflow is the sole official client build/publish path. Local builds are for development and combined server/client testing.

1. Update `Cargo.toml`, the client version in `Cargo.lock`, and `docs/releases/<version>.md`. Validate the matching server/coordinator requirements. Use a new version for changed release assets.
2. Run:

   ```sh
   cargo test --locked
   python3 packaging/synology/test-build-spk.py
   ```

   For transport changes, also run the local server/client end-to-end checks in `../rust-rpxy`.
3. Commit and push source to `main` in `clientproxy-io/tunnel-client`.
4. Push the matching source tag once:

   ```sh
   git tag -a v<version> -m 'Release <version>'
   git push origin v<version>
   ```

5. Monitor `.github/workflows/release.yml`. It verifies tag/version/notes, tests, builds Linux amd64/arm64/armv7, Windows, and macOS Intel/Apple Silicon. It packages amd64/arm64 Debian/RPM, a signed and notarized universal macOS `.pkg`, the Windows installer ZIP and Synology DSM 7 package/feed, and publishes `ghcr.io/clientproxy-io/tunnel-client:<version>` plus `:latest`. The GitHub Release follows successful packages and container publication.
6. Verify release checksums, the Docker manifest architectures, and the Synology manifest/package size and MD5. Synology build numbers must strictly increase; the builder derives them as `major * 1000000 + minor * 1000 + patch`. Never overwrite an already published version with different artifacts.

The coordinator Download page follows the latest client GitHub release. Its `/api/synology` feed reads the latest `synology-feed.json`, with up to 10 minutes of caching. Neither requires a Firebase deploy for a client release.

## macOS signing and notarization

The macOS package job combines native Intel and Apple Silicon builds into one universal binary, signs the binary with the Developer ID Application certificate, signs the installer with the Developer ID Installer certificate, submits it to Apple with `notarytool`, and staples the notarization ticket. Configure these as **repository** Actions secrets:

- `MACOS_APP_CERT_P12_BASE64` and `MACOS_APP_CERT_PASSWORD`
- `MACOS_INSTALLER_CERT_P12_BASE64` and `MACOS_INSTALLER_CERT_PASSWORD`
- `ASC_KEY_ID`, `ASC_ISSUER_ID` and `ASC_API_KEY_P8` (team API key)

The `.p8` and `.p12` files belong in ignored local `crt/` storage and must not be committed. The secrets are configured, but the macOS signing/notarization workflow has not yet been exercised. A matching version tag runs the complete release, including public GitHub, GHCR and Synology publication; there is no non-publishing dry run of that workflow.

There is no local official client publishing script, Google client publisher or Cloudsmith path. Existing Google client packages are historical mirrors; they are not the current client release channel. No GCP or Cloudsmith secret is required by this workflow. Manual workflow dispatch is for a matching source tag and uses the same pipeline; do not publish from a mismatched branch.

The private server (`../rust-rpxy`) uses a different sequence: local Apple Silicon builds via `scripts/build-and-publish.sh`, Google Artifact Registry `tunnel-proxy-apt` / `tunnel-proxy-yum`, then deployment of the same tested local binary. Server GitHub Actions run checks only.
