# Demonstrate ClaimLens without a USB cable

Connect the laptop to the phone's hotspot, or connect both to the same trusted
Wi-Fi. The laptop runs FastAPI and PaddleOCR; Firebase still requires internet.
Keep the laptop awake and connected throughout the demonstration.

Find the laptop's IPv4 address on that network with `Get-NetIPConfiguration`.
From the repository, start the API, substituting that address and the configured
Python environment:

```powershell
.\services\api\start-lan.ps1 -Address <laptop-ip> -PythonPath <python-executable>
```

This listens only on the selected network address, keeps credentials unchanged,
and writes a private Flutter configuration to
`$env:LOCALAPPDATA\claimelens\lan-build.json`. Keep the terminal open. If Windows
asks for network access, allow it only on the network used for this demonstration.
An inbound firewall rule, if needed, should restrict the API port to that network
or the phone's address; do not disable Windows Firewall.

Build and install the mobile app once while USB debugging is available:

```powershell
flutter build apk --debug --dart-define-from-file="$env:LOCALAPPDATA\claimelens\lan-build.json"
```

Use the Flutter workspace `mobile/claimlens_mobile`. Install the resulting APK
without clearing existing app data. Remove USB port forwarding before testing.
Open `http://<laptop-ip>:8000/api/v1/health` in the phone browser; then verify app
login, private document access, upload/OCR and chat with the cable unplugged.

The sign-in screen's **Development connection** can also set
`http://<laptop-ip>:8000/api/v1` on an existing debug build. A changed hotspot or
Wi-Fi address requires updating this setting or rebuilding the configuration.
This approach avoids a temporary public tunnel but depends on the local network.
Use demonstration documents/accounts on a trusted network: this local demo uses
HTTP. It is not a public HTTPS deployment and stops when the laptop sleeps or
switches off.
