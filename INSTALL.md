# Installation

Host setup required to run the `vm-*` scripts. Tested on Arch Linux; Debian/Ubuntu equivalents included.

## 1. Install host packages

| Distro        | Command                                                                                              |
| ------------- | ---------------------------------------------------------------------------------------------------- |
| Arch          | `sudo pacman -S qemu-full libvirt virt-install xorriso dnsmasq wget openssh`                         |
| Debian/Ubuntu | `sudo apt install qemu-system-x86 libvirt-daemon-system libvirt-clients virtinst xorriso dnsmasq-base wget openssh-client` |

## 2. Enable libvirt and the default network

```bash
sudo systemctl enable --now libvirtd
virsh net-list        # 'default' must appear as active
# if it doesn't:
virsh net-start default && virsh net-autostart default
```

## 3. Add your user to the libvirt group

```bash
sudo usermod -aG libvirt $USER
# log out and back in, then verify:
virsh list --all      # should work WITHOUT sudo
```

## 4. SSH key

The scripts inject `~/.ssh/id_ed25519.pub` into every VM (override with `SSH_PUB_KEY`). If you don't have one:

```bash
ssh-keygen -t ed25519
```

## 5. Firewall (only if UFW is enabled)

Without these rules, VMs never receive a DHCP lease:

```bash
sudo ufw allow in on virbr0 comment 'libvirt VMs DHCP/DNS/SSH'
sudo ufw route allow in on virbr0 comment 'libvirt VMs internet'
```

## 6. Get the scripts and run them

```bash
git clone https://github.com/AlejandroCampoy/libvirt-simple.git
cd libvirt-simple
./vm-create node1 2 2048 20     # run directly from the repo, no install needed
```

Optionally, to use them as commands from anywhere:

```bash
make install      # symlinks vm-* into ~/.local/bin (override with BIN_DIR=...)
make uninstall    # removes the symlinks
vm-create node1 2 2048 20
```

> **Note:** `vm-create` and `vm-destroy` will ask for your `sudo` password — disk images live in `/var/lib/libvirt/images`, which is root-owned.
