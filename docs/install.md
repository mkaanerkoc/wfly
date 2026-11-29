# Install by hand, update, uninstall

The [install script](../README.md#install) does exactly the steps below. Use them if you'd rather see each one.

## 1. Install Docker Desktop

Download it from <https://www.docker.com/products/docker-desktop/>, install it and start it. Wait until it says
*Docker Desktop is running*.

- **Windows:** pick *Use WSL 2* when the installer asks, and restart when it tells you to. If Docker complains that
  virtualization is off, enable *Intel VT-x* (Intel CPUs) or *SVM* (AMD CPUs) in the BIOS.
- Under *Settings → General*, tick *Start Docker Desktop when you sign in*, so wfly comes back after a reboot.

## 2. Download the image

From the [latest release](https://github.com/mkaanerkoc/wfly/releases/latest), download into a new folder
(for example `wfly` in your home folder):

| Your computer | File |
|---|---|
| Windows PC, Intel Mac, Linux PC | `wfly-image-amd64.tar.gz` |
| Apple Silicon Mac (M1 to M4), ARM Linux | `wfly-image-arm64.tar.gz` |

Also download **`compose.yml`** into the same folder.

Optional: compare the file's SHA-256 with the one in `SHA256SUMS`
(`Get-FileHash wfly-image-amd64.tar.gz` in PowerShell, `shasum -a 256 wfly-image-arm64.tar.gz` on a Mac).

## 3. Load and start it

Open a terminal in that folder. On Windows, right-click the folder in File Explorer and pick *Open in Terminal*.

```sh
docker load -i wfly-image-amd64.tar.gz      # the file you downloaded
docker compose up -d
```

Open <http://localhost:8095> and follow the setup.

## Update

Download the new image from Releases into the same folder, then:

```sh
docker load -i wfly-image-amd64.tar.gz
docker compose up -d
```

Or run the install script again. Docker swaps in the new image. Your `wfly-data` volume (accounts, password, logs) stays
as it is. Stop any run you have going first: an update restarts wfly, which cancels resting orders.

## Uninstall

```sh
docker compose down
docker volume rm wfly-data      # deletes your keys, password and logs: back up first (see running.md)
docker image rm wfly:latest
```
