# libvirt-simple

Simple Bash scripts to create and manage local KVM/libvirt virtual machines, built for fast throwaway labs (e.g. a 3-node Docker Swarm cluster).

Each VM is an Ubuntu 24.04 cloud image booted with cloud-init: your SSH key is injected, and Docker (`docker.io`) + `qemu-guest-agent` are preinstalled, so nodes are ready to use in ~1–2 minutes.

## Requirements

Host packages: `qemu` / `libvirt` / `virt-install` / `xorriso` / `wget` / `openssh`.

- Your user must be in the `libvirt` group:
  ```bash
  sudo usermod -aG libvirt $USER   # re-login afterwards
  ```
- The libvirt `default` NAT network must be active (`virsh net-list`).
- If you run UFW (or another firewall) on the host, allow the libvirt bridge, otherwise VMs never get DHCP leases:
  ```bash
  sudo ufw allow in on virbr0 comment 'libvirt VMs DHCP/DNS/SSH'
  sudo ufw route allow in on virbr0 comment 'libvirt VMs internet'
  ```

## Install

No installation needed — clone and run the scripts directly:

```bash
git clone https://github.com/AlejandroCampoy/libvirt-simple.git
cd libvirt-simple
./vm-create node1 2 2048 20
```

Optionally, install them into your PATH to use them from anywhere:

```bash
make install      # symlinks vm-* into ~/.local/bin (override with BIN_DIR=...)
make uninstall    # removes the symlinks
```

See [INSTALL.md](INSTALL.md) for the full host setup (packages, libvirt group, firewall).

## Commands

### `vm-create <name> [vcpus] [memory_mb] [disk_gb]`

Creates and boots a VM. Example: `vm-create node1 2 2048 20` (defaults: 2 vCPU, 2048 MB, 20 GB).

- Downloads the Ubuntu 24.04 cloud image to `/var/lib/libvirt/images` (only the first time, ~600 MB).
- Creates a qcow2 disk and a cloud-init seed ISO per VM.
- Waits for the VM to get an IP and prints the SSH command.

Environment variables:

| Variable      | Default                     | Purpose                |
| ------------- | --------------------------- | ---------------------- |
| `SSH_PUB_KEY` | `~/.ssh/id_ed25519.pub`     | Key injected into VMs  |
| `VM_USER`     | `alejandro`                 | User created in VMs    |

### `vm-start <name>`

Starts a **shut-off** VM and keeps the IP it had before it was stopped.

It does this by adding a static DHCP reservation (MAC → previous IP) to the
libvirt `default` network and then starting the VM, so dnsmasq hands out the
same address. The previous IP is read from the active DHCP leases (or the
dnsmasq leases file as a fallback).

If the DHCP lease has already expired (VM off for too long), the previous IP
cannot be recovered, so `vm-start` does nothing and tells you to recreate the
VM with `vm-destroy` + `vm-create`.

Environment variables:

| Variable      | Default   | Purpose                          |
| ------------- | --------- | -------------------------------- |
| `VM_NETWORK`  | `default` | libvirt network to reserve on    |
| `VM_USER`     | `alejandro` | User printed in the SSH command |

### `vm-list`

Lists all defined VMs with state, IP and ready-to-paste SSH command.

### `vm-ssh <name>`

SSH into a VM by name.

### `vm-destroy <name>`

Stops the VM and deletes it together with all its disks and the cloud-init seed.

## Example: 3-node Docker Swarm lab

```bash
vm-create node1 2 2048 20
vm-create node2 2 2048 20
vm-create node3 2 2048 20
vm-list

vm-ssh node1
docker swarm init --advertise-addr <node1-ip>
# then run the printed 'docker swarm join' command on node2 and node3
```

## Notes

- VMs get DHCP addresses on `192.168.122.0/24`. Since `vm-create` adds a static DHCP reservation (MAC → IP) to the `default` network right after first boot, **each VM keeps its IP across reboots** — use `vm-start` (instead of bare `virsh start`) to start a shut-off VM and keep the same address. Reservations are removed automatically by `vm-destroy`.
- First boot takes ~1–2 minutes while cloud-init installs packages.
- All VMs are headless (no graphical console needed); inspect one anytime with `virsh console <name>`.
