<p align="center">
  <img src="docs/images/logo.png" alt="WatchWhale logo: a heartbeat line whose peak is a whale's tail" width="140">
</p>

<h1 align="center">WatchWhale</h1>

<p align="center">Your Docker containers, on your wrist.</p>

WatchWhale is an Apple Watch app that shows the status and health of your Docker containers. Raise your wrist to see how many containers are running, which ones need attention, and what's inside each one.

It connects over HTTPS to a small gateway that you run next to Docker, and it is read-only: it can look at your containers but never start, stop or change them.

## Screenshots

| Overview | Containers | Details |
| :---: | :---: | :---: |
| <img src="docs/images/overview.png" alt="Overview screen: 5 containers need attention, 8 running" width="240"> | <img src="docs/images/containers.png" alt="Container list with status icons and uptime" width="240"> | <img src="docs/images/details.png" alt="Details of a running container with its image and ports" width="240"> |

## Features

- **Several environments.** Add your Mac and remote servers in the iPhone app. Each one gets its own card on the Watch, and you can search them by name.
- **Status at a glance.** Each card says "all good" or how many containers need attention.
- **Problems first.** The list opens on the containers that need attention: unhealthy, dead, restarting, or exited with an error. Containers that finished normally or were stopped with `docker stop` (exit code 143) are shown in grey.
- **Grouped by project.** Containers are grouped by Docker Compose project.
- **Stays up to date.** The status refreshes every 30 seconds while the app is open. When the server can't be reached, the Watch shows the last known status and when it was seen.
- **Container details.** State, uptime, restarts, health checks, image, ports, project, creation time, full name and ID.
- **Secure connection.** HTTPS only, with a bearer token kept in the Keychain. For a Mac on your network, the app also pins the gateway's certificate authority (CA).

## How it works

```mermaid
flowchart LR
    Watch["Apple Watch app"] -->|"HTTPS + token"| Gateway["Caddy gateway :8443"]
    Watch <-.->|"environments, tokens and the Mac's address"| Phone["iPhone app"]
    subgraph Mac["Your Mac"]
        Gateway --> Proxy["docker-socket-proxy"]
        Proxy -->|"read-only"| Docker["Docker"]
    end
```

- **Watch app:** fetches and shows the containers.
- **iPhone app:** where you add and edit environments. It sends them to the Watch, looks up your Mac's `.local` name on the Wi-Fi network and passes the address on.
- **Caddy:** handles HTTPS and rejects requests that don't carry your token.
- **docker-socket-proxy:** the only service that touches the Docker socket. It blocks all write requests.

## Requirements

- A Mac with Docker running
- Xcode 27 or later (the project uses Swift 6.4)
- An iPhone on iOS 26.6 or later paired with an Apple Watch on watchOS 26.6 or later, or a paired set of simulators

## Run it

### 1. Start the gateway

Create a folder **outside this repository**, for example `~/watchwhale-gateway`, with these two files.

`docker-compose.yml`

```yaml
name: watchwhale-gateway
services:
  docker-socket-proxy:
    image: tecnativa/docker-socket-proxy
    restart: unless-stopped
    environment:
      CONTAINERS: 1
      INFO: 1
      POST: 0
    volumes:
      - /var/run/docker.sock:/var/run/docker.sock:ro
    networks:
      - backend

  gateway:
    image: caddy:2
    restart: unless-stopped
    depends_on:
      - docker-socket-proxy
    ports:
      - "8443:8443"
    environment:
      GATEWAY_HOST: ${GATEWAY_HOST}
      GATEWAY_TOKEN: ${GATEWAY_TOKEN}
    volumes:
      - ./Caddyfile:/etc/caddy/Caddyfile:ro
      - caddy_data:/data
      - caddy_config:/config
    networks:
      - backend
      - public

networks:
  backend:
    internal: true
  public: {}

volumes:
  caddy_data:
  caddy_config:
```

`Caddyfile`

```caddyfile
{
	skip_install_trust
	default_sni {$GATEWAY_HOST}
	auto_https disable_redirects
}

https://{$GATEWAY_HOST}:8443, https://:8443 {
	tls internal

	@unauthorized not header Authorization "Bearer {$GATEWAY_TOKEN}"
	respond @unauthorized 401

	reverse_proxy docker-socket-proxy:2375
}
```

In that folder, save your Mac's network name and a random token, then start the gateway:

```bash
echo "GATEWAY_HOST=$(scutil --get LocalHostName | tr '[:upper:]' '[:lower:]').local" > .env
echo "GATEWAY_TOKEN=$(openssl rand -hex 32)" >> .env
docker compose up -d
```

### 2. Export the certificate

Caddy creates its own CA the first time it starts. Export it so that you can add it in the iPhone app:

```bash
docker compose cp gateway:/data/caddy/pki/authorities/local/root.crt local-ca.crt
```

Check that the gateway answers. This should print a list of containers as JSON:

```bash
source .env
curl --cacert local-ca.crt -H "Authorization: Bearer $GATEWAY_TOKEN" \
  "https://$GATEWAY_HOST:8443/containers/json"
```

### 3. Run the apps from Xcode

1. Clone this repository and open `WatchWhale.xcodeproj`.
2. Run the **WatchWhale** scheme on the iPhone and the **WatchWhale Watch App** scheme on the paired Watch.

**To use real devices:**

1. In **Signing & Capabilities**, select your own team for the iPhone and Watch app targets. If Xcode asks for unique bundle identifiers, change both, and update the Watch target's companion app identifier (`WKCompanionAppBundleIdentifier`) to match the iPhone app.
2. Connect the iPhone to the same Wi-Fi network as the Mac.
3. Allow **Local Network** access on the iPhone when it asks.

### 4. Add your environment

1. Copy `local-ca.crt` to the iPhone, for example with iCloud Drive, so that you can open it in Files.
2. In WatchWhale on the iPhone, tap **+** and enter a name, your `GATEWAY_HOST` as the address, and your `GATEWAY_TOKEN` as the token.
3. Tap **Import Certificate** and choose `local-ca.crt`.
4. Tap **Test Connection**, then **Save**.
5. Open WatchWhale on the Watch. Keep the iPhone app open the first time, so that the Watch can receive the environment and its token.

An address that ends in `.local` is a Mac on your network. It uses port 8443 unless you enter another one, and it needs the certificate. Any other address is a remote server, which must have a certificate from a public authority. IP addresses aren't accepted.

## Troubleshooting

| What you see | What to check |
| --- | --- |
| "The token is wrong." or "Check the token on iPhone" | The token of the environment must match `GATEWAY_TOKEN` in `.env`. |
| "Open WatchWhale on your iPhone to send the token." | The Watch has the environment but not its token yet. Open the iPhone app and keep it open near the Watch. |
| "Can't find this address" on the Watch | The server's name couldn't be looked up. Check the spelling of the address on the iPhone. For a Mac, check that it is awake and on the same Wi-Fi network, and that WatchWhale has Local Network access in the iPhone's Settings. |
| "Can't connect" on the Watch | Open the environment to see the reason. If it asks about the gateway, check that it is running (`docker compose ps`). |
| "The certificate doesn't match this server." | Import the `local-ca.crt` of this gateway. Deleting the `caddy_data` volume creates a new CA, so export it again. |

## Tests

The shared code is in the `DockerKit` Swift package and can be tested without a simulator:

```bash
cd DockerKit
swift test
```

The live gateway tests are skipped unless `GATEWAY_TOKEN` is set. To run them, convert your certificate into the test resources, then pass your host and token:

```bash
openssl x509 -in ~/watchwhale-gateway/local-ca.crt -outform der \
  -out Tests/DockerKitTests/Resources/local-ca.der
GATEWAY_HOST=your-mac.local GATEWAY_TOKEN=your-token swift test
```

## Project structure

```text
WatchWhale/             iPhone companion app
WatchWhale Watch App/   Apple Watch app
DockerKit/              Models, networking and certificate checks, with tests
docs/images/            README images
```

## Security

- **Keep the token private.** The gateway can't change containers, but a token holder can read container details and logs, which may include environment variables and passwords.
- **Keep the gateway on a network you trust.** Don't expose port 8443 to the internet.

## Current limits

- Bearer token sign-in only
- Read-only

Planned next: more ways to sign in, and starting, stopping and restarting containers.

---

WatchWhale is an independent project and is not affiliated with or endorsed by Docker, Inc. Docker is a trademark of Docker, Inc.
