# Troubleshooting

**The page doesn't open at http://localhost:8095.**
Check that Docker Desktop is running, then `docker compose ps` in your `wfly` folder. If wfly isn't `running`, look at
`docker compose logs --tail 100`. If another program uses port 8095, change the first `8095` in `compose.yml`
(for example `"127.0.0.1:8096:8095"`) and open that port instead.

**"Docker isn't running" from the install script.**
Start Docker Desktop and wait until it says it is running. On Windows, the first start after installing can take a
few minutes.

**Activation says the code was already used.**
Each code activates one install. If you reinstalled and deleted the `wfly-data` volume, the new install has a new ID.
Ask for your code to be reset, or restore your backup, which carries the old activation.

**A red banner says wfly isn't activated.**
The license expired or was revoked. Open *Settings → License* and press *Check now*. If the computer was offline
for more than 7 days, this fixes it.

**Binance error -1021, "Timestamp for this request is outside of the recvWindow" (Windows).**
After the PC wakes from sleep, the clock inside Docker's WSL 2 machine can lag. Quit Docker Desktop, run
`wsl --shutdown` in PowerShell, and start Docker Desktop again. Deribit sign-in errors after a wake-up have the same
fix.

**A key test fails.**
Check the permissions in [exchange-keys.md](exchange-keys.md). On Binance, an IP restriction that no longer matches
your home IP is the usual cause. For Deribit, a test.deribit.com key needs *Testnet* ticked.

**Docker says the image is for a different platform.**
You loaded the wrong file: `amd64` is for Windows and Intel or AMD PCs, `arm64` for Apple Silicon Macs. Load the other one.

**I forgot the console password.** See [running.md](running.md#forgot-the-console-password).
