# Running wfly day to day

All commands run in a terminal in your `wfly` folder (`cd ~/wfly`, or `cd $HOME\wfly` in PowerShell).

| What | How |
|---|---|
| Open the console | <http://localhost:8095> |
| Stop wfly | `docker compose stop`. wfly first cancels its resting orders and tidies up open runs, which can take up to 3 minutes. |
| Start it again | `docker compose up -d`. It also starts by itself with Docker Desktop. |
| See its log | `docker compose logs -f --tail 200` |
| Restart | `docker compose restart` |
| Change accounts, password, license | **Settings** in the console header |

## Keep the computer awake

wfly only works while the computer is awake and Docker runs. If it sleeps during a run, Deribit's cancel-on-disconnect
and the Binance watchdog cancel the resting orders, but anything already filled stays as it is.

- **Windows:** *Settings → System → Power → Screen and sleep*: set *When plugged in, put my device to sleep after* to
  **Never**. The screen may still turn off; only sleep stops wfly.
- **macOS:** run `caffeinate -i` in a terminal during the run, or turn on *Prevent automatic sleeping* (Battery
  settings) while plugged in.

## Back up your data

Everything that is yours lives in the Docker volume **`wfly-data`**. This writes `wfly-backup.tgz` into the current
folder. It contains your API keys, so keep it private:

```sh
docker run --rm --user root -v wfly-data:/data -v "${PWD}:/backup" --entrypoint tar wfly:latest czf /backup/wfly-backup.tgz -C /data .
```

Restore it, for example on a new computer after installing wfly:

```sh
docker compose down
docker run --rm --user root -v wfly-data:/data -v "${PWD}:/backup" --entrypoint sh wfly:latest -c "tar xzf /backup/wfly-backup.tgz -C /data && chown -R wfly:wfly /data"
docker compose up -d
```

A restored backup carries your activation with it. Run it on **one** computer at a time: the same install checking in
from two places looks like a shared copy and can get the license revoked.

## Forgot the console password

```sh
docker compose exec wfly rm /data/wfly/console.json
docker compose restart
```

Open <http://localhost:8095> again: the setup asks for a new password. Your accounts and activation are kept.

## Use it from your phone

In `compose.yml`, change `"127.0.0.1:8095:8095"` to `"8095:8095"`, then run `docker compose up -d`. On the phone, open
`http://<this computer's IP>:8095` and log in with the console password.

Only do this on a network you trust: the connection is plain HTTP. The first-run setup only works from the computer
itself. The install script keeps your edited `compose.yml` when it updates.
