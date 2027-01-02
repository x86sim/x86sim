# Getting started

From the download to a running iPhone takes three steps, and a Mac takes one more. You need no Mac and no Apple ID.

- [Before you start](#before-you-start)
- [Your first iPhone](#your-first-iphone)
- [Your first Mac](#your-first-mac)
- [A command for your terminal](#a-command-for-your-terminal)
- [Windows](#windows) · [NixOS](#nixos) · [Containers and VMs](#containers-and-vms)
- [When something doesn't work](#when-something-doesnt-work)

## Before you start

| | You need |
|---|---|
| **System** | x86-64 Linux with glibc 2.39 or newer: Ubuntu 24.04, Debian 13, Fedora 40, Arch, or anything later. Or Windows with [WSL 2](#windows) |
| **Kernel** | 6.11 or newer is best. Older ones work, more slowly. On Ubuntu 24.04: `sudo apt install linux-generic-hwe-24.04` |
| **Memory** | 8 GB for a simulator, 16 GB to be comfortable. For a Mac or another [retail device](RETAIL.md), 16 GB at least and 32 GB to be comfortable |
| **Disk** | 45 GB free while iOS downloads and unpacks |
| **Graphics** | Any GPU with a Vulkan driver (NVIDIA, AMD, Intel). Without one, devices draw on the CPU |

> [!IMPORTANT]
> Apple's license allows its simulators and operating systems only on Apple-branded computers. Read
> [Apple's software and terms](../README.md#apples-software-and-terms) and decide for yourself before you go on.

## Your first iPhone

**1. Install x86Sim.**

```sh
curl -fsSL https://raw.githubusercontent.com/x86sim/x86sim/main/build/release/install.sh | sh
```

The [script](../build/release/install.sh) downloads the latest release, checks it, and adds x86Sim to your app menu and
the `x86sim` command to your terminal. It needs no root and stays in your home folder. x86Sim updates itself afterwards;
running the script again updates it too.

**2. Open it** from the app menu, or type `x86sim`.

x86Sim's window opens: the **hub**, where your devices live.

**3. Follow Setup.** It checks your computer, downloads iOS 27.2 from Apple (about 8 GB), prepares it and makes your
first iPhone. When the iPhone reaches its home screen, click it as you would tap it.

**Without the script:** x86Sim is one file. Take `x86sim-*-x86_64.AppImage` from the
[latest release](https://github.com/x86sim/x86sim/releases/latest), then:

```sh
chmod +x x86sim-*-x86_64.AppImage
./x86sim-*-x86_64.AppImage
```

**As a package:** the [latest release](https://github.com/x86sim/x86sim/releases/latest) also has one for each of these.
It brings what x86Sim needs and doesn't update itself: install the newer package instead.

| System | Install the downloaded file |
|---|---|
| Ubuntu, Debian | `sudo apt install ./x86sim-*-x86_64.deb` |
| Fedora | `sudo dnf install ./x86sim-*-x86_64.rpm` |
| openSUSE Tumbleweed | `sudo zypper install --allow-unsigned-rpm ./x86sim-*-x86_64.rpm` |
| Arch | `sudo pacman -U x86sim-*-x86_64.pkg.tar.zst` |

Nearly everything goes into your home folder. If your system blocks the sandboxing x86Sim uses (Ubuntu does by default),
Setup asks for your password once.

Next:

- **Add another device:** **Devices** › **Add device**. For an Apple TV, an Apple Watch or a Vision Pro, download its
  system on the **Versions** page first.
- **Install an app:** drop an `.app` or an `.ipa` on the device.
- **Build one:** see [Building apps](BUILDING-APPS.md).

### Optional: Apple's simulator parts

Touch, keys and app commands work out of the box on x86Sim's own code. If you have Xcode, or a free Apple ID to
download it with, Setup's **Apple's simulator parts** step uses the parts Apple's own Simulator uses instead. They also
bring the 3D model of the iPhone Duo. You can add them at any time.

## Your first Mac

x86Sim can also run the systems Apple ships on real devices: macOS on a MacBook Air, iOS on an iPhone 14, and
[four more](RETAIL.md). They are newer and heavier than the simulators, and marked experimental.

In the hub: **Add device** › **Retail** › **MacBook Air (M1)**. Or in a terminal:

```sh
x86sim firmware fetch MacBookAir10,1          # macOS 27.3.1 from Apple: 13.7 GB, about 30 GB when ready
x86sim device create --retail --model "MacBook Air (M1)" "My Mac"
x86sim start "My Mac"
```

Open it in the hub. If it asks for a password, the user is **Darwin** and the password is `darwin`. Your mouse and
keyboard work as on a Mac, with the left Ctrl key as Command.

## A command for your terminal

Everything the hub does, a command does too. The install script adds `x86sim` to `~/.local/bin`. If your terminal doesn't
find it, log in again or add that folder to your `PATH`.

If you downloaded the AppImage yourself, start it once and then add the command. It stays right when x86Sim updates
itself:

```sh
mkdir -p ~/.local/bin
ln -s ~/.local/share/x86sim/x86sim.AppImage ~/.local/bin/x86sim
x86sim help
```

The guides write `x86sim` for this command.

## Windows

x86Sim runs in WSL 2. [Install it](#your-first-iphone) in your Linux distribution there, then start the hub:

```sh
x86sim serve --bg
```

Open the first `local` link it prints in your Windows browser. The link carries a token, which the hub asks for there.

Devices draw on the CPU. Drawing on the GPU needs x86Sim's own build of a graphics driver; see
[Windows (WSL 2)](reference/USAGE.md#windows-wsl-2).

## NixOS

Run the AppImage with `appimage-run`, and create `/opt` once:

```nix
systemd.tmpfiles.rules = [ "d /opt 0755 root root -" ];
```

To build apps too, `appimage-run` needs a few more packages: [NixOS and containers](reference/USAGE.md#nixos-and-containers)
has the expression.

## Containers and VMs

x86Sim works in podman and docker containers as an ordinary user, and in Firecracker VMs. Nothing has to be nested:
x86Sim doesn't use KVM. Start `x86sim serve` and open the hub from another machine.
[Details](reference/USAGE.md#nixos-and-containers).

## When something doesn't work

**Start with the check.** It names what is missing and how to get it:

```sh
x86sim check
```

The hub shows the same on its **Setup** page, and its **Install** button adds missing programs with your package manager.

| What you see | What to do |
|---|---|
| The AppImage doesn't start | Install FUSE (the package `fuse3`). Where there is none, unpack the AppImage: `./x86sim-*.AppImage --appimage-extract`, then run `squashfs-root/AppRun` |
| `GLIBC_2.39 not found` | Your system is older than x86Sim supports. Use a newer one, or a container with one |
| The device is slow, or says it draws on the CPU | Install your GPU's Vulkan driver, then see `x86sim gpu` |
| Slow drawing on an AMD GPU | Give your user access to `/dev/udmabuf`. Setup checks this |
| A start is refused | `x86sim limits` says why: too little free memory, or a busy computer |
| A device hangs | `x86sim recover NAME`, or restart it from the hub |
| An `.ipa` is refused | App Store downloads are encrypted for the device they were bought on. Use a development, ad-hoc or enterprise build |

Still stuck? `x86sim diagnose` collects what helps in one archive;
then [open an issue](https://github.com/x86sim/x86sim/issues).
