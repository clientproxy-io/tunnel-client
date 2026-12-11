ClientProxy Tunnel Client
=========================

The installer registers the tunnel client as a Windows service. The client has no
graphical interface.

1. Edit this file as Administrator:
   C:\ProgramData\clientproxy\tunnel-client\env.conf

2. Set TUNNEL_API_URL, TUNNEL_ID, and TUNNEL_API_KEY using the values from your
   ClientProxy account.

3. In an elevated PowerShell window, apply the configuration and start the
   service:
   & "C:\Program Files\clientproxy\tunnel-client\install.ps1"

To check its status:
   Get-Service tunnel-client

Logs are in:
   C:\Program Files\clientproxy\tunnel-client\tunnel-client.log

To update the configuration, edit env.conf and run install.ps1 again as
Administrator. This refreshes the service environment before it starts.

Uninstall the application from Windows Settings > Apps > Installed apps. The
uninstaller stops and removes the service and deletes the local configuration.

Documentation: https://clientproxy.io/docs
