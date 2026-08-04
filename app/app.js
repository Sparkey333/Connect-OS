const STEPS = [
  {
    id: "sd",
    title: "Insert microSD on this Mac",
    body: "Use a USB reader. Confirm the card appears in Disk Utility (not only the internal SSD).",
    links: [
      { label: "Disk Utility help", href: "https://support.apple.com/guide/disk-utility/welcome/mac" },
    ],
  },
  {
    id: "imager",
    title: "Have Raspberry Pi Imager ready",
    body: "Imager CLI is used by the flash script. GUI works as a fallback if you prefer.",
    links: [
      { label: "Download Imager", href: "https://www.raspberrypi.com/software/" },
    ],
  },
  {
    id: "flash",
    title: "Flash ConnectOS automation",
    body: "From the project folder run ./scripts/flash-connectos.sh — writes Trixie Desktop 64-bit + cloud-init (Ethernet, SSH, Connect, Pironman hooks).",
    links: [
      { label: "OS downloads (Trixie)", href: "https://www.raspberrypi.com/software/operating-systems/" },
      { label: "Cloud-init on Pi OS", href: "https://www.raspberrypi.com/news/cloud-init-on-raspberry-pi-os/" },
    ],
  },
  {
    id: "hardware",
    title: "Seat SD in Pi 5 / Pironman 5",
    body: "Use a 27W (5V/5A) PSU. Plug Ethernet for first boot. Power applies → Pi boots automatically.",
    links: [
      { label: "Pironman 5 docs", href: "https://docs.sunfounder.com/projects/pironman5/en/latest/" },
      { label: "Pironman5 GitHub", href: "https://github.com/sunfounder/pironman5" },
      { label: "Pi 5 product page", href: "https://www.raspberrypi.com/products/raspberry-pi-5/" },
    ],
  },
  {
    id: "ssh",
    title: "SSH in after cloud-init (2–5 min)",
    body: "ssh ansom@connectos.local — bootstrap password connectos-boot unless you set CONNECTOS_PASSWORD.",
    links: [
      { label: "Remote access docs", href: "https://www.raspberrypi.com/documentation/computers/remote-access.html" },
    ],
  },
  {
    id: "connect",
    title: "Sign in to Raspberry Pi Connect",
    body: "Run rpi-connect signin then rpi-connect doctor. Screen share needs Desktop + Wayland (already configured).",
    links: [
      { label: "Connect service docs", href: "https://www.raspberrypi.com/documentation/services/connect.html" },
      { label: "connect.raspberrypi.com", href: "https://connect.raspberrypi.com/" },
    ],
  },
  {
    id: "pironman",
    title: "Confirm OLED / fans / power button",
    body: "raspi-config → Advanced → Shutdown Behaviour → Full Power Off. Check pironman5.service if installer finished.",
    links: [
      { label: "Pironman OS setup", href: "https://docs.sunfounder.com/projects/pironman5/en/latest/pironman5/set_up/set_up_rpi_os.html" },
    ],
  },
  {
    id: "fleet",
    title: "Add more devices on the same Connect account",
    body: "Flash again with a new CONNECTOS_HOSTNAME. Same SSH key. One rpi-connect signin per board — they group under your Connect account.",
    links: [
      { label: "rpi-image-gen (own images)", href: "https://github.com/raspberrypi/rpi-image-gen" },
      { label: "pi-gen (official OS builder)", href: "https://github.com/RPi-Distro/pi-gen" },
    ],
  },
];

const LINKS = [
  {
    tag: "Official OS",
    title: "Raspberry Pi OS downloads",
    href: "https://www.raspberrypi.com/software/operating-systems/",
    blurb: "Current Trixie / Legacy Bookworm images.",
  },
  {
    tag: "Imager",
    title: "Raspberry Pi Imager",
    href: "https://www.raspberrypi.com/software/",
    blurb: "Flash tool for this Mac.",
  },
  {
    tag: "Connect",
    title: "Raspberry Pi Connect docs",
    href: "https://www.raspberrypi.com/documentation/services/connect.html",
    blurb: "Remote shell + screen share + OTA notes.",
  },
  {
    tag: "Connect UI",
    title: "connect.raspberrypi.com",
    href: "https://connect.raspberrypi.com/",
    blurb: "Sign-in and device list.",
  },
  {
    tag: "Case",
    title: "SunFounder Pironman 5",
    href: "https://docs.sunfounder.com/projects/pironman5/en/latest/",
    blurb: "OLED, fans, NVMe, power button.",
  },
  {
    tag: "Hardware",
    title: "Raspberry Pi 5",
    href: "https://www.raspberrypi.com/products/raspberry-pi-5/",
    blurb: "BCM2712 + RP1 reference.",
  },
  {
    tag: "Debian",
    title: "Debian releases (Trixie)",
    href: "https://www.debian.org/releases/",
    blurb: "Codename lineage behind Pi OS.",
  },
  {
    tag: "Build",
    title: "rpi-image-gen",
    href: "https://github.com/raspberrypi/rpi-image-gen",
    blurb: "Declarative custom images later.",
  },
  {
    tag: "News",
    title: "Trixie announcement",
    href: "https://www.raspberrypi.com/news/trixie-the-new-version-of-raspberry-pi-os/",
    blurb: "What changed in the current major.",
  },
  {
    tag: "News",
    title: "Cloud-init on Raspberry Pi OS",
    href: "https://www.raspberrypi.com/news/cloud-init-on-raspberry-pi-os/",
    blurb: "How first-boot automation works.",
  },
];

const STORE_KEY = "connectos.steps.v1";

function loadDone() {
  try {
    return JSON.parse(localStorage.getItem(STORE_KEY) || "{}");
  } catch {
    return {};
  }
}

function saveDone(map) {
  localStorage.setItem(STORE_KEY, JSON.stringify(map));
}

async function openExternal(url) {
  try {
    const t = window.__TAURI__;
    if (t) {
      if (t.opener?.openUrl) {
        await t.opener.openUrl(url);
        return;
      }
      if (t.core?.invoke) {
        await t.core.invoke("plugin:opener|open_url", { url });
        return;
      }
    }
  } catch (_) {}
  window.open(url, "_blank", "noopener,noreferrer");
}

function renderSteps() {
  const done = loadDone();
  const root = document.getElementById("step-list");
  root.innerHTML = "";
  STEPS.forEach((step, i) => {
    const li = document.createElement("li");
    li.className = "step" + (done[step.id] ? " done" : "");
    const links = (step.links || [])
      .map((l) => `<a href="${l.href}" data-external>${l.label}</a>`)
      .join(" · ");
    li.innerHTML = `
      <div class="num">${String(i + 1).padStart(2, "0")}</div>
      <div>
        <h3>${step.title}</h3>
        <p>${step.body}${links ? `<br/>${links}` : ""}</p>
      </div>
      <label class="check">
        <input type="checkbox" data-id="${step.id}" ${done[step.id] ? "checked" : ""} />
        done
      </label>
    `;
    root.appendChild(li);
  });
  root.querySelectorAll("input[type=checkbox]").forEach((input) => {
    input.addEventListener("change", () => {
      const map = loadDone();
      map[input.dataset.id] = input.checked;
      saveDone(map);
      renderSteps();
    });
  });
}

function renderLinks() {
  const grid = document.getElementById("link-grid");
  grid.innerHTML = LINKS.map(
    (l) => `
    <a class="link-card" href="${l.href}" data-external>
      <span class="tag">${l.tag}</span>
      <h3>${l.title}</h3>
      <p>${l.blurb}</p>
    </a>`
  ).join("");
}

document.addEventListener("click", (e) => {
  const a = e.target.closest?.("a[href]");
  if (!a) return;
  const href = a.getAttribute("href") || "";
  if (/^(https?:|mailto:)/i.test(href)) {
    e.preventDefault();
    openExternal(href);
  }
});

document.querySelectorAll("[data-copy]").forEach((btn) => {
  btn.addEventListener("click", async () => {
    const text = btn.getAttribute("data-copy") || "";
    try {
      await navigator.clipboard.writeText(text);
      const prev = btn.textContent;
      btn.textContent = "Copied";
      setTimeout(() => (btn.textContent = prev), 1200);
    } catch {
      prompt("Copy this command:", text);
    }
  });
});

renderSteps();
renderLinks();
