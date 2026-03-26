<p align="center">
  <img src="https://img.icons8.com/sf-regular-filled/96/network-card.png" width="80" alt="PortWatch Icon"/>
</p>

<h1 align="center">PortWatch</h1>

<p align="center">
  A lightweight macOS menu bar app that monitors active local service ports.
</p>

<p align="center">
  <a href="https://github.com/techinpark/PortWatch/releases/latest"><img src="https://img.shields.io/github/v/release/techinpark/PortWatch?style=flat-square" alt="Release"></a>
  <img src="https://img.shields.io/badge/platform-macOS%2014.0%2B-blue?style=flat-square" alt="Platform">
  <img src="https://img.shields.io/badge/swift-6.0-orange?style=flat-square" alt="Swift">
  <a href="LICENSE"><img src="https://img.shields.io/github/license/techinpark/PortWatch?style=flat-square" alt="License"></a>
</p>

<p align="center">
  <a href="README_ko.md">한국어</a>
</p>

---

## What is PortWatch?

When you're running multiple dev servers simultaneously, it's hard to keep track of which port is serving what. **PortWatch** sits quietly in your menu bar and shows you all active service ports at a glance.

Click a service to open it in your browser. Need more? Check process details, view network connections, or stop services — all from the menu bar.

## Features

- **Real-time Port Monitoring** — Scans listening TCP ports every 5 seconds
- **Smart Service Detection** — Automatically identifies Next.js, Vite, Django, Redis, PostgreSQL, and 20+ services
- **Project Detection** — Shows which project directory each service is running from
- **One-Click Browser Open** — Click any service to open `localhost:PORT` instantly
- **Process Management** — Stop or force-kill services directly from the menu bar
- **Grouped by Type** — Services organized into Web Apps, API Servers, Databases, and Others
- **Status Indicators** — Green dots for active services at a glance
- **Lightweight** — Native SwiftUI, minimal resource usage

## Installation

### Homebrew (Recommended)

```bash
brew tap techinpark/tap
brew install --cask portwatch
```

### Manual Download

Download the latest `.zip` from the [Releases](https://github.com/techinpark/PortWatch/releases/latest) page, unzip, and drag `PortWatch.app` to your `/Applications` folder.

### Build from Source

Requires [XcodeGen](https://github.com/yonaskolb/XcodeGen) and Xcode 16+.

```bash
git clone https://github.com/techinpark/PortWatch.git
cd PortWatch
xcodegen generate
open PortWatch.xcodeproj
```

Then build and run with `Cmd + R`.

## Usage

1. Launch PortWatch — a network icon appears in your menu bar
2. Click the icon to see all active services grouped by type
3. Hover over a service to reveal quick actions:
   - **Safari icon** — Open in browser
   - **Copy icon** — Copy URL to clipboard
   - **... menu** — Process details, network connections, stop/force stop
4. Configure refresh interval and filters in **Settings**

## Supported Services

| Type | Services |
|------|----------|
| **Web Apps** | React, Next.js, Vite, Angular, Parcel, Expo, Metro |
| **API Servers** | Django, FastAPI, Flask, Express, Phoenix, Spring, Nginx |
| **Databases** | PostgreSQL, MySQL, Redis, MongoDB, RabbitMQ, Elasticsearch |

PortWatch detects services using a combination of process name and port number heuristics. Unrecognized services are still shown under "Other Services".

## Requirements

- macOS 14.0 (Sonoma) or later
- App runs **outside the sandbox** to access `lsof` for port scanning

## Contributing

Contributions are welcome! Feel free to:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'feat: add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

## Author

**techinpark** — [@techinpark](https://github.com/techinpark)
