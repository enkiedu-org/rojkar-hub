# Rojkar hub

Keeps the Rojkar apps of you, your family or your team in step within seconds, and lets you share projects. You run it
yourself. Everything is encrypted on your devices: the hub sees no task, no project, no name.

Rojkar also works without it, on one device or through a Nextcloud.

[Deutsch](README.de.md) · [Español](README.es.md)

**You need:** a server with Docker (Unraid, TrueNAS SCALE or any Linux) and a reverse proxy with an https address, e.g.
Nginx Proxy Manager or Caddy. It takes about ten minutes.

## Step 1: open the server's shell

- **Unraid:** the **`>_`** icon at the top right.
- **TrueNAS SCALE:** **System → Shell**.
- **Any other Linux server:** log in with SSH.

## Step 2: paste one line

Put in the address your apps shall use, paste the line and press Enter.

**Unraid:**

```sh
curl -fsSL https://raw.githubusercontent.com/enkiedu-org/rojkar-hub/main/install.sh | HUB_ADDRESS=https://rojkar.example.org bash
```

**TrueNAS SCALE and other Linux servers:**

```sh
curl -fsSL https://raw.githubusercontent.com/enkiedu-org/rojkar-hub/main/install.sh | sudo HUB_ADDRESS=https://rojkar.example.org bash
```

You can [read the installer](install.sh) first. It pulls one image, checked by its digest, starts one container without
privileges and prints your one-time set-up code. It changes nothing else on the server.

## Step 3: forward your address to the hub

Forward `https://rojkar.example.org` to port **4540** of the server.

- **Nginx Proxy Manager:** Hosts → Proxy Hosts → Add. Scheme `http`, your server's IP, port `4540`; tab SSL: a certificate and
  **Force SSL**; tab Advanced: `proxy_read_timeout 300s; client_max_body_size 10m;`
- **Caddy:** `rojkar.example.org { reverse_proxy 10.0.0.5:4540 }`

`https://rojkar.example.org/v1/health` must now show `rojkar-hub`.

## Step 4: open the admin page

The admin page answers only on the server itself, on port **4541**. On your own computer:

```sh
ssh -L 4541:localhost:4541 root@your-server
```

Leave this open and go to `http://localhost:4541`. Enter the set-up code, choose a password, then switch on the second factor
under Security.

**Never forward port 4541** through the reverse proxy or your router. With a VPN such as Tailscale or WireGuard on the server you
can add `ADMIN_BIND=<the server's VPN address>` to the line of step 2 and need no tunnel.

## Step 5: invite people, yourself first

**New invitation** gives a link and a code for one person, once, for 7 days. Open the link on a phone with Rojkar, or type address
and code under Settings → Account and sync → Create an account. Everybody chooses their own passphrase; you never see it and cannot reset it. The
recovery key the app shows does that.

What others may do in a shared project (everything, edit, edit without deleting, only read) is chosen in the app for each project.

## Update, back up, remove

- **Update:** paste the line of step 2 again; your settings and data stay. If the new version does not start, the old one runs on.
- **Back up:** `docker stop rojkar-hub`, copy the volume `rojkar-hub-data`, `docker start rojkar-hub`.
- **Remove:** `docker rm -f rojkar-hub`. Your data stays until `docker volume rm rojkar-hub-data`.

## What is protected, and what is not

- Tasks, projects, comments and names are encrypted on the devices. Whoever steals the server's data finds how many accounts and
  devices there are, how much they store, when they were last there and who shares projects with whom, by number.
- The admin page is a server of its own inside the container, knows no part of the sync, and can neither read nor hand out anything.
  It closes for 15 minutes after five wrong tries.
- The code was audited once, by an AI and not by a security firm; the serious findings were fixed. No software is completely
  secure: keep the hub, Docker and your server up to date.

Problems and questions: [Issues](https://github.com/enkiedu-org/rojkar-hub/issues). Please never post links with a code.

[EULA](EULA.md) · [Open-source parts](THIRD-PARTY.md)
