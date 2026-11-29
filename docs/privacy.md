# Your data and activation

## What stays on your computer

Everything that is yours lives in the Docker volume `wfly-data` (`/data` inside the container):

- API keys (`wfly/accounts/<id>.env`, readable by wfly only)
- the console password, stored as a salted PBKDF2 hash
- plans, order logs, run events and trade history

The image itself holds none of it, so updating or reinstalling wfly keeps your data. Your keys are only ever sent to
the exchange they belong to.

## What the activation check sends

wfly needs an activation code before it trades. It talks to the license server:

- **On activation:** your code, a random install ID made on your computer, and the wfly version.
- **Every 6 hours after that:** the install ID, the version, and the current license.

The server records the IP address each request comes from. **Nothing about your exchange accounts, keys, balances,
positions or trades is ever sent.**

The license the server returns is signed and lasts 7 days, renewed at every check-in. So:

- A short internet outage changes nothing.
- If wfly can't check in for more than 7 days, it stops placing **new** orders until it can. Cancel, flatten and
  stopping runs always work, so you are never stuck with open orders.
- *Settings → License* shows the status and has a *Check now* button.

## One code, one install

A code activates one install. Moving to a new computer? Restore a backup there ([running.md](running.md)) and stop
the old one, or ask for a new code. Copies of one install running in two places show up as a shared copy.
