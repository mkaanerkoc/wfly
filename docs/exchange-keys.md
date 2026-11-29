# Exchange API keys

wfly trades through API keys you create on each exchange. One account in wfly is one set of keys, so a Deribit main
account and a subaccount are two accounts. The setup tests every key with a read-only call before it saves it, and
you can add, replace or remove accounts later under **Settings → Accounts**.

**Never give a key permission to withdraw.** wfly never needs it.

## Deribit

1. Log in at **deribit.com**, or at **test.deribit.com** for a testnet account. Testnet has its own login and keys,
   and its money is play money. Start there.
2. For a subaccount, switch to it first: every subaccount has its own keys.
3. Open *Account → API → Add new key*.
4. Scopes:
   - **Account: read and write.** The cancel-on-disconnect guard needs it.
   - **Trade: read and write.**
   - **Wallet: none.** Leave block trade and custody off.
5. Paste the **Client ID** and **Client secret** into wfly. Tick *Testnet* for a test.deribit.com key.

Deribit is the best-protected venue: wfly arms cancel-on-disconnect before any order rests, so if your computer
or connection drops, Deribit cancels the resting orders itself.

## Binance options

1. Open the **Options** account first (*Derivatives → Options*) and move some USDT into it.
2. *Profile → API Management → Create API → System generated* (HMAC).
3. *Edit restrictions*: tick **Enable Reading** and **Enable European Options**. Leave **withdrawals off**.
4. Restrict the key to your IP address (recommended). If your home IP changes, the key stops working until you
   update the restriction.
5. Paste the **API key** and **Secret key** into wfly.

Most Binance accounts get no options kill switch. wfly guards resting orders with a watchdog process inside the
container instead, so they are only protected while the container runs. Keep the computer awake during a run
([running.md](running.md#keep-the-computer-awake)).

## Hypercall

1. In Hypercall, create an **API (agent) wallet** and authorise it for your trading account.
2. Paste the **agent wallet's private key**. Never paste your main wallet's key: an agent key can trade but can't
   withdraw.
3. Paste the **trading account's address**, the one that holds the funds. Leave it empty if the key belongs to that
   account itself.

The test reads the account balance. The key's signature is first checked on the first order. Hypercall has no
cancel-on-disconnect, so wfly sends immediate-or-cancel orders only there.

## Where keys are stored

In the Docker volume `wfly-data`, at `/data/wfly/accounts/<id>.env`, readable by wfly only. They are never sent
anywhere except to the exchange they belong to. See [privacy.md](privacy.md).
