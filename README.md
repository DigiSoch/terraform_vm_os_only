# Terraform VirtualBox VM Provisioner

Provision VirtualBox VMs using Terraform with the [terra-farm/virtualbox](https://github.com/terra-farm/virtualbox) provider.

## Prerequisites

- [Terraform](https://www.terraform.io/downloads) (tested with v1.15.8)
- [VirtualBox](https://www.virtualbox.org/) with `VBoxManage` available in PATH

## Project Structure

| File | Purpose |
|------|---------|
| `providers.tf` | Provider configuration (terra-farm/virtualbox) |
| `variables.tf` | Input variables with defaults |
| `main.tf` | VM resource definition |
| `output.tf` | Output values (VM IP address) |
| `terraform.tfvars` | (optional) Your variable values |

## Quick Start

```powershell
# Initialize providers
terraform init

# Preview changes
terraform plan

# Create VM (prompts for vm_name if not set)
terraform apply -var="vm_name=my-vm"

# Or use a tfvars file
terraform apply -var-file="terraform.tfvars"

# Destroy VM
terraform destroy -var="vm_name=my-vm"
```

## Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `vm_name` | *(required)* | Name of the VM |
| `image` | `https://app.vagrantup.com/alpine/...` | Vagrant box URL (HTTPS only) |
| `cpu_counts` | `1` | Number of CPU cores |
| `memory` | `"512 mib"` | RAM (e.g. `"1024 mib"`, `"2 gib"`) |
| `network_adapter_type` | `"bridged"` | `nat`, `bridged`, or `hostonly` |
| `host_interface` | `"RZ616 Wi-Fi 6E 160MHz"` | Host interface for bridged mode |

### Variable file example (`terraform.tfvars`)

```hcl
vm_name             = "my-vm"
cpu_counts          = 2
memory              = "1024 mib"
network_adapter_type = "bridged"
host_interface      = "RZ616 Wi-Fi 6E 160MHz"
```

## Important Notes

### Image must be an HTTPS URL

The `terra-farm/virtualbox` provider only supports `http://` and `https://` URLs for the `image` field. Local file paths do **not** work.

```hcl
# Correct
image = "https://app.vagrantup.com/alpine/boxes/alpine64/versions/3.7.0/providers/virtualbox.box"

# Will fail: unsupported scheme
image = "C:/path/to/box.box"
image = "file:///C:/path/to/box.box"
```

The provider caches downloaded boxes in `.terraform/virtualbox/gold/`, so subsequent applies reuse the cached copy without re-downloading.

### Small image recommendation

For faster provisioning, use small Vagrant boxes like Alpine Linux:
- `alpine/alpine64` v3.7.0 — ~40 MB
- URL: `https://app.vagrantup.com/alpine/boxes/alpine64/versions/3.7.0/providers/virtualbox.box`

Larger boxes (Ubuntu, Debian, etc.) can take significantly longer to download and import.

### Bridged network host interface

When using `network_adapter_type = "bridged"`, the `host_interface` must match an actual network interface on your machine. List available interfaces:

```powershell
VBoxManage list bridgedifs
```

Example output:
```
Name:            RZ616 Wi-Fi 6E 160MHz
Name:            Realtek PCIe GbE Family Controller
```

Use the exact name from the list. If the wrong name is set, the VM will fail to start.

### NAT networking

Use `network_adapter_type = "nat"` if you don't need the VM on your local network. NAT does not require a `host_interface` value.

## Authentication & SSH Access

The Vagrant box determines the default credentials. For most boxes (including Alpine and Ubuntu):

| Username | Password |
|----------|----------|
| `vagrant` | `vagrant` |

Connect via SSH:

```bash
ssh vagrant@<VM_IP>
```

The VM IP is displayed in the `terraform apply` output under `Outputs: IPAddr`.

### Setting custom SSH credentials

The `user_data` field (commented out in `main.tf`) lets you run a script on first boot to configure users, passwords, SSH keys, etc.

#### 1. Create `user_data` file

Create `user_data` in the project folder:

```bash
#!/bin/sh
# Add a user with password
adduser -D myuser
echo "myuser:mypassword" | chpasswd

# Or set root password
echo "root:myrootpass" | chpasswd

# Install SSH server (Alpine Linux)
apk add openssh
rc-update add sshd
/etc/init.d/sshd start
```

#### 2. Uncomment `user_data` in `main.tf`

```hcl
resource "virtualbox_vm" "node" {
  name      = var.vm_name
  image     = var.image
  cpus      = var.cpu_counts
  memory    = var.memory
  user_data = file("${path.module}/user_data")

  network_adapter {
    type           = var.network_adapter_type
    host_interface = var.host_interface
  }
}
```

> **Note:** The `user_data` script runs inside the VM after boot, so it depends on the OS inside the Vagrant box. For Alpine Linux, use `apk`; for Ubuntu/Debian, use `apt`.

### Using SSH keys with user_data

```bash
#!/bin/sh
mkdir -p /home/vagrant/.ssh
echo "ssh-rsa AAAAB3NzaC1yc2E..." >> /home/vagrant/.ssh/authorized_keys
chown -R vagrant:vagrant /home/vagrant/.ssh
chmod 600 /home/vagrant/.ssh/authorized_keys
```

## Common Errors

| Error | Cause | Fix |
|-------|-------|-----|
| `unsupported scheme c` / `unsupported scheme file` | Local file path used for `image` | Use an HTTPS URL instead |
| `machine already exists` | Previous apply created the VM but state was lost | `VBoxManage unregistervm "<name>" --delete` |
| `Starting VM: exit status 1` | Invalid bridged interface name | Run `VBoxManage list bridgedifs` and use the correct name |
| `can't convert vbox network to terraform data` | Guest network properties not ready yet | Usually transient; the VM is running. Use `terraform state show virtualbox_vm.node` to check |
| `no available releases match` | Wrong provider source in `providers.tf` | Use `terra-farm/virtualbox` version `0.2.2-alpha.1` |

## Useful Commands

```powershell
# List VMs
VBoxManage list vms

# List running VMs
VBoxManage list runningvms

# Show VM details
VBoxManage showvminfo "<vm_name>"

# List bridged network interfaces
VBoxManage list bridgedifs

# SSH into the VM
ssh vagrant@<ip>
```

## Clean Up

```powershell
terraform destroy -var="vm_name=test-vm"
```

This stops and removes the VM from VirtualBox.
