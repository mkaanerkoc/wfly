# wfly

**An options trading console that runs on your own computer and trades your own exchange accounts.**

wfly trades options with **two strategies**: one with a **concave** payoff and one with a **convex** payoff. It runs
in Docker on your machine, and you use it in your browser. Your API keys never leave your computer.

![wfly console: ATM spread and IV across exchanges](docs/images/console-atm.png)

> wfly is **invite-only**. To use it you need an activation code from the person who invited you. This repository
> holds the ready-built Docker images and the guide. The source code is not public.

## What it does

- **Two strategies, run for you.** A concave one and a convex one, each placed and managed automatically.
- **Guards on every resting order.** On Deribit, a cancel-on-disconnect kill switch is armed before any order rests.
  On Binance, a watchdog process inside the container cancels if wfly stops. Exchanges with neither get
  immediate-or-cancel orders only.
- **One console for several exchanges.** It supports Deribit (live and testnet), Binance options and Hypercall, with
  several accounts and subaccounts side by side.
- **Market view.** It shows at-the-money spreads, IVs and the term structure on Deribit, Binance, Bybit, OKX and
  Hypercall, from public quotes.
- **Manual tools.** An order ticket with bid, ask and IV; flatten, and a one-click *cancel all orders*.
- **Records.** Trade history with fees, and a full order log.

| Setup takes five minutes | Order ticket |
|---|---|
| ![Setup: exchange accounts](docs/images/setup-3-accounts.png) | ![Order ticket](docs/images/console-ticket.png) |

## Backtest

Each strategy on its own, starting with $10,000:

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/pnl-dark.png">
  <img alt="Growth of $10,000 in backtest, Jan 2024 to Nov 2026: concave strategy to $67,828 (its two legs alone: $54,557 and $12,433), convex strategy to $22,711" src="docs/images/pnl-light.png">
</picture>

| Strategy | $10,000 became | Per year | Worst drawdown | Worst week | Best week |
|---|---:|---:|---:|---:|---:|
| Concave (both legs) | $67,828 | +94 % | −11.4 % | −9.7 % | +5.6 % |
| ↳ Concave leg 1 alone | $54,557 | +80 % | −12.2 % | −9.7 % | +4.8 % |
| ↳ Concave leg 2 alone | $12,433 | +8 % | −6.4 % | −4.3 % | +2.4 % |
| Convex | $22,711 | +33 % | −11.6 % | −2.0 % | +57.7 % |

The concave strategy has two legs. Leg 1 trades every week. Leg 2 trades only when implied volatility is high, in 35
of the 151 weeks, so on its own it grows slowly. Run together, it adds about $13,000 to leg 1 and lowers the worst
drawdown slightly.

The two strategies complement each other. The concave strategy earns small amounts most weeks and loses on large
moves. The convex one pays a small cost in the weeks it trades and earns on large moves.

These are **backtest results, not live trading**. They use historical BTC and ETH option prices from January 2024 to
November 2026, include Deribit fees and bid/offer spreads, and reinvest profits. That period has no crash on the
scale of March 2020 or the FTX collapse. Most of the convex result comes from a few large weeks, and in a 2021–23
replica it earned roughly nothing. Real results will differ.

## Install

You need [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running. On Windows, choose
*Use WSL 2* when its installer asks.

**Windows** (PowerShell):

```powershell
irm https://raw.githubusercontent.com/mkaanerkoc/wfly/main/install.ps1 | iex
```

**macOS / Linux** (Terminal):

```sh
curl -fsSL https://raw.githubusercontent.com/mkaanerkoc/wfly/main/install.sh | sh
```

The script downloads the latest image for your processor from
[Releases](https://github.com/mkaanerkoc/wfly/releases) and checks its SHA-256. It then loads the image into Docker,
starts wfly in a `wfly` folder in your home directory, and opens <http://localhost:8095>. Run the same command again
to update. Your data stays.

If you'd rather install by hand, see [docs/install.md](docs/install.md).

## First start

The browser opens the setup wizard:

1. **Activation.** Enter your code (`WFLY-XXXX-XXXX-XXXX-XXXX`). One code activates one install.
2. **Console password.** It protects the page, because anyone who can open it can trade your accounts.
3. **Exchange accounts.** Paste an API key per account. wfly tests each one with a read-only call before saving it.
   [docs/exchange-keys.md](docs/exchange-keys.md) shows which permissions to give it. Never enable withdrawals.
4. **Checklist.** A short list for running it safely, then the console opens.

Start with a **Deribit testnet** account (test.deribit.com, play money) until you know how a run behaves.

## Guides

| | |
|---|---|
| [Install by hand, update, uninstall](docs/install.md) | the commands behind the install script |
| [Exchange API keys](docs/exchange-keys.md) | Deribit, Binance options and Hypercall, step by step |
| [Running wfly day to day](docs/running.md) | start and stop, sleep settings, logs, backup, phone access, password reset |
| [Your data and activation](docs/privacy.md) | what stays on your computer and what the activation check sends |
| [Troubleshooting](docs/troubleshooting.md) | common errors and how to fix them |

## Important

wfly sends **real orders with real money** through the keys you give it. Options trading can lose money quickly,
and an order that only partly fills can leave you with a position you didn't plan. Nothing here is financial advice,
and past results don't predict future ones. You are responsible for your accounts, your sizing, and the tax and legal
rules where you live.

Use of the images is governed by [LICENSE](LICENSE): one install per activation code, no redistribution.
