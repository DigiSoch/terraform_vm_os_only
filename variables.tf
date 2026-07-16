# =============================================================================
# INPUT VARIABLES
# =============================================================================
# Variables let you pass different values each time without editing the code.
# Think of them like blank fields in a form - you fill them when running:
#   terraform apply -var="vm_name=my-vm"
# If a variable has a "default", you can skip it and the default value is used.

# -----------------------------------------------------------------------------
# VM Name (REQUIRED - no default, you MUST provide this)
# -----------------------------------------------------------------------------
variable "vm_name" {
  description = "Name of the VirtualBox VM (appears in VirtualBox Manager)"
  # NOTE: No "default" means Terraform will ask you for this value
  #       when you run "terraform plan" or "terraform apply"
  # You can pass it like: -var="vm_name=ubuntu-server"
}

# -----------------------------------------------------------------------------
# Vagrant Box Image URL (has a default)
# -----------------------------------------------------------------------------
variable "image" {
  description = "Vagrant box URL (.box file). Must be HTTP or HTTPS - local file paths like C:/box.box do NOT work"
  # Default: Alpine Linux 3.7.0 (~40 MB - very fast to download)
  # Alpine Linux is tiny compared to Ubuntu (which is ~400 MB)
  default = "https://app.vagrantup.com/alpine/boxes/alpine64/versions/3.7.0/providers/virtualbox.box"

  # 💡 TIP: To use a different OS, replace the URL with:
  #   Ubuntu 20.04: https://app.vagrantup.com/ubuntu/boxes/focal64/versions/20240809.0.0/providers/virtualbox.box
  #   Debian 11:    https://app.vagrantup.com/debian/boxes/bullseye64/versions/11.20231113.1/providers/virtualbox.box
  #   CentOS 7:     https://app.vagrantup.com/centos/boxes/7/versions/2004.01/providers/virtualbox.box
}

# -----------------------------------------------------------------------------
# CPU Count
# -----------------------------------------------------------------------------
variable "cpu_counts" {
  description = "Number of CPU cores to give to the VM"
  default     = 1

  # Example: -var="cpu_counts=2" for 2 CPU cores
}

# -----------------------------------------------------------------------------
# Memory (RAM)
# -----------------------------------------------------------------------------
variable "memory" {
  description = "Amount of RAM for the VM. Format: number + space + unit (mib, gib)"
  default     = "512 mib"

  # Examples:
  #   "512 mib"  = 512 MB
  #   "1 gib"    = 1 GB
  #   "2048 mib" = 2 GB
}

# -----------------------------------------------------------------------------
# Network Adapter Type
# -----------------------------------------------------------------------------
variable "network_adapter_type" {
  type        = string
  description = "Type of network adapter: 'nat' or 'bridged'. 'nat' is simpler and doesn't need a host_interface"
  default     = "bridged"

  # Details:
  #   "nat"     - VM shares your PC's IP (like your phone on WiFi). No setup needed.
  #   "bridged" - VM gets its OWN IP on your network (like another computer).
  #               Requires "host_interface" to be set correctly.
  #   "hostonly" - VM can only talk to your PC (private network).
}

# -----------------------------------------------------------------------------
# Host Interface (only needed for bridged mode)
# -----------------------------------------------------------------------------
variable "host_interface" {
  type        = string
  description = "Your computer's network adapter name (for bridged mode). Find yours by running: VBoxManage list bridgedifs"
  default     = "RZ616 Wi-Fi 6E 160MHz"

  # 💡 IMPORTANT: This name MUST match an interface on YOUR machine!
  # Run this command in PowerShell to see available interfaces:
  #   VBoxManage list bridgedifs
  # Pick the one that is "Status: Up" (usually your WiFi adapter).
  # Wrong name = VM will fail to start with "Starting VM: exit status 1"
}
