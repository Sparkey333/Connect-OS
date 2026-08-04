# ConnectOS

Local Mac helper for an automated **Raspberry Pi OS (Trixie)** image aimed at **Pi 5 + Pironman 5 + Raspberry Pi Connect**.

## Deliverables on this Mac

| Artifact | Path |
|----------|------|
| App UI source | [`app/index.html`](app/index.html) |
| Standalone HTML | `html/` (refreshed by build) |
| Desktop DMG | `~/Desktop/ConnectOS_0.1.0_local.dmg` |

## Build / refresh DMG (this Mac)

```bash
cd ~/Downloads/__AI-Projectz/ConnectOS
chmod +x scripts/*.sh
./scripts/build-local-dmg.sh
```

That rebuilds `ConnectOS.app`, writes a DMG, **copies it to Desktop**, and **opens** it. It also refreshes `html/` and opens the HTML guide.

## Flash microSD

1. Insert card (must show in Disk Utility).
2. Optional: `cp cloudinit/wifi.env.example cloudinit/wifi.env` and edit.
3. `./scripts/flash-connectos.sh`

## Key URLs

- [Raspberry Pi OS downloads](https://www.raspberrypi.com/software/operating-systems/)
- [Raspberry Pi Imager](https://www.raspberrypi.com/software/)
- [Raspberry Pi Connect docs](https://www.raspberrypi.com/documentation/services/connect.html)
- [connect.raspberrypi.com](https://connect.raspberrypi.com/)
- [Pironman 5 docs](https://docs.sunfounder.com/projects/pironman5/en/latest/)
- [Pironman5 GitHub](https://github.com/sunfounder/pironman5)
- [Cloud-init on Pi OS](https://www.raspberrypi.com/news/cloud-init-on-raspberry-pi-os/)
- [Trixie announcement](https://www.raspberrypi.com/news/trixie-the-new-version-of-raspberry-pi-os/)
- [rpi-image-gen](https://github.com/raspberrypi/rpi-image-gen)
- [Debian releases](https://www.debian.org/releases/)

Full checkable steps live in the app/HTML UI.
