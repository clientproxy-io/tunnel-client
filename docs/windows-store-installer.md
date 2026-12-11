# Windows Store installer preparation

The regular client release currently provides a Windows ZIP with PowerShell
service setup scripts. Microsoft Store submission for a traditional desktop app
requires an offline `.exe` or `.msi` installer. The Inno Setup project at
`packaging/windows/tunnel-client.iss` builds a Windows service installer without
changing the existing ZIP release.

## Build an unsigned preview

Run the **Package Windows installer** workflow from GitHub Actions and enter the
version to package. It creates an unsigned installer for installation and UX
review. That artifact is not suitable for Store submission.

## Signing before Store submission

The certificate option under consideration is Certum SimplySign cloud signing;
its private key is not delivered as an exportable PFX. The current preview
workflow does not sign files. After the certificate is purchased, confirm the
available SimplySign authentication and CI/CD method, then add a signing step
that uses the cloud key. Do not put private-key material in the repository.

Before submission, the client executable, WinSW service wrapper, and final
installer must be signed. Store submission also requires a versioned HTTPS
download URL pointing directly to the installer; the installer must be offline
and support silent installation. The workflow only creates a preview artifact;
it does not submit to Partner Center, publish a GitHub Release, or host the file.

The installer creates the Windows service and default config at
`C:\ProgramData\clientproxy\tunnel-client\env.conf`. The user adds their own
API URL, tunnel ID, and API key before starting the service. Uninstall removes
the service, program files, and local configuration.
