# ConnectOS clear steps

## 1. Insert microSD on this Mac
Confirm the card in Disk Utility.  
https://support.apple.com/guide/disk-utility/welcome/mac

## 2. Install / open Raspberry Pi Imager
https://www.raspberrypi.com/software/

## 3. Flash with ConnectOS automation
```bash
cd ~/Downloads/__AI-Projectz/ConnectOS
./scripts/flash-connectos.sh
```
OS images: https://www.raspberrypi.com/software/operating-systems/  
Cloud-init: https://www.raspberrypi.com/news/cloud-init-on-raspberry-pi-os/

## 4. Boot Pi 5 in Pironman 5
27W PSU + Ethernet. Power on → auto boot.  
https://docs.sunfounder.com/projects/pironman5/en/latest/  
https://www.raspberrypi.com/products/raspberry-pi-5/

## 5. SSH after 2–5 minutes
```bash
ssh ansom@connectos.local
```
https://www.raspberrypi.com/documentation/computers/remote-access.html

## 6. Raspberry Pi Connect
```bash
rpi-connect signin
rpi-connect doctor
```
https://www.raspberrypi.com/documentation/services/connect.html  
https://connect.raspberrypi.com/

## 7. Pironman check
`raspi-config` → Advanced → Shutdown Behaviour → Full Power Off.  
https://docs.sunfounder.com/projects/pironman5/en/latest/pironman5/set_up/set_up_rpi_os.html  
https://github.com/sunfounder/pironman5

## 8. More devices
New hostname per board; same Connect account.  
https://github.com/raspberrypi/rpi-image-gen  
https://github.com/RPi-Distro/pi-gen
