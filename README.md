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

- **Status at a glance.** The top of the list says "All good" or how many containers need attention.
- **Problems first.** Containers that are unhealthy, dead, restarting, or that exited with an error are listed before everything else.
- **Grouped by project.** The rest are grouped by Docker Compose project.
- **Container details.** State, uptime, image, ports, project, creation time, full name and ID.
- **Secure connection.** HTTPS only, with a bearer token and a pinned certificate authority (CA).

## How it works

```mermaid
flowchart LR
    Watch["Apple Watch app"] -->|"HTTPS + token"| Gateway["Caddy gateway :8443"]
    Watch <-.->|"finds the Mac's address"| Phone["iPhone app"]
    subgraph Mac["Your Mac"]
        Gateway --> Proxy["docker-socket-proxy"]
        Proxy -->|"read-only"| Docker["Docker"]
    end
```

- **Watch app:** fetches and shows the containers.
- **iPhone app:** looks up your Mac's `.local` name on the Wi-Fi network and sends the address to the Watch.
- **Caddy:** handles HTTPS and rejects requests that don't carry your token.
- **docker-socket-proxy:** the only service that touches the Docker socket. It blocks all write requests.

## Requirements

- A Mac with Docker running
- Xcode 27 or later (the project uses Swift 6.4)
- A watchOS 26.6 or later simulator, or an Apple Watch paired with an iPhone on iOS 26.6 or later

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

Caddy creates its own CA the first time it starts. Export it in the format the app reads:

```bash
docker compose cp gateway:/data/caddy/pki/authorities/local/root.crt local-ca.crt
openssl x509 -in local-ca.crt -outform der -out local-ca.der
```

Check that the gateway answers. This should print a list of containers as JSON:

```bash
source .env
curl --cacert local-ca.crt -H "Authorization: Bearer $GATEWAY_TOKEN" \
  "https://$GATEWAY_HOST:8443/containers/json"
```

### 3. Configure the app

Clone this repository, then replace `WatchWhale Watch App/Environment/local-ca.der` with your own `local-ca.der`.

Create `WatchWhale Watch App/Environment/DebugEnvironment.swift` with the host and token from your `.env` file:

```swift
#if DEBUG
import DockerKit
import Foundation

enum DebugEnvironment {
    static func make() throws -> DockerEnvironment {
        guard let url = URL(string: "https://YOUR-MAC.local:8443"),
              let caURL = Bundle.main.url(forResource: "local-ca", withExtension: "der") else {
            throw URLError(.badURL)
        }
        return try DockerEnvironment(
            name: "Local Mac",
            url: url,
            credential: .bearer(token: "YOUR_GATEWAY_TOKEN"),
            trust: .pinned(certificate: try Data(contentsOf: caURL))
        )
    }
}
#endif
```

This file is in `.gitignore`, so your token stays out of the repository.

### 4. Run it from Xcode

1. Open `WatchWhale.xcodeproj`.
2. Choose the **WatchWhale Watch App** scheme.
3. Choose an Apple Watch simulator and press **Run** (⌘R).

**To use a real Apple Watch:**

1. In **Signing & Capabilities**, select your own team for the iPhone and Watch app targets. If Xcode asks for unique bundle identifiers, change both, and update the Watch target's companion app identifier (`WKCompanionAppBundleIdentifier`) to match the iPhone app.
2. Connect the iPhone to the same Wi-Fi network as the Mac.
3. Run the **WatchWhale** scheme on the iPhone and the **WatchWhale Watch App** scheme on the Watch.
4. Open both apps and allow **Local Network** access on the iPhone. Keep the iPhone app open during the first connection.

## Troubleshooting

| What you see | What to check |
| --- | --- |
| "Wrong token" | The token in `DebugEnvironment.swift` must match `GATEWAY_TOKEN` in `.env`. |
| "Can't load" on the Watch | Check that the gateway is running (`docker compose ps`) and that `local-ca.der` came from this gateway. Deleting the `caddy_data` volume creates a new CA, so export it again. |
| "Can't find your Mac" on the iPhone | Both devices must be on the same Wi-Fi network, and WatchWhale needs Local Network access in Settings. |
| `Cannot find 'DebugEnvironment' in scope` | Create the file from step 3 and use the Debug configuration. Release builds don't work yet. |

## Tests

The shared code is in the `DockerKit` Swift package and can be tested without a simulator:

```bash
cd DockerKit
swift test
```

The live gateway tests are skipped unless `GATEWAY_TOKEN` is set. To run them, copy your `local-ca.der` into `DockerKit/Tests/DockerKitTests/Resources`, then:

```bash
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

- One Docker host, set in code
- Bearer token sign-in only
- Debug builds only
- Read-only

Planned next: several environments that you add in the app, more ways to sign in, and starting, stopping and restarting containers.

---

WatchWhale is an independent project and is not affiliated with or endorsed by Docker, Inc. Docker is a trademark of Docker, Inc.
