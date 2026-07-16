# =============================================================================
# MAIN RESOURCE - VirtualBox VM
# =============================================================================
# This file defines what resources to create.
# "resource" = something Terraform will create/manage (a VM in this case).

# "resource" "PROVIDER_TYPE" "LOCAL_NAME" {
#   PROVIDER_TYPE = "virtualbox_vm" (this is the VirtualBox VM resource type)
#   LOCAL_NAME    = "node" (our internal name for this VM, used to reference it)
# }
resource "virtualbox_vm" "node" {

  # VM name - shows up in VirtualBox Manager GUI
  # "var.vm_name" pulls the value from variables.tf (or -var flag)
  name = var.vm_name

  # Vagrant box image URL (.box file)
  # Must be HTTP/HTTPS (local file paths do NOT work with this provider)
  image = var.image

  # Number of CPU cores
  cpus = var.cpu_counts

  # RAM size (e.g., "512 mib", "1 gib", "2048 mib")
  memory = var.memory

  # ---------------------------------------------------------------------------
  # USER DATA (script that runs on first boot inside the VM)
  # ---------------------------------------------------------------------------
  # 🔒 COMMENTED OUT BY DEFAULT - uncomment to use
  # "user_data" lets you run commands inside the VM when it first starts.
  # Use it to:
  #   - Set custom SSH user/password
  #   - Install software (apk add, apt install)
  #   - Add SSH keys for passwordless login
  #   - Configure the OS
  #
  # The file "user_data" should be in the same folder as this main.tf.
  # "${path.module}" means "the folder containing this .tf file"
  #
  # Example user_data file (for Alpine Linux):
  #   #!/bin/sh
  #   echo "root:myrootpass" | chpasswd
  #   adduser -D myuser
  #   echo "myuser:mypassword" | chpasswd
  #   apk add openssh
  #   rc-update add sshd
  #   /etc/init.d/sshd start
  #
  # For Ubuntu/Debian, use "apt" instead of "apk":
  #   #!/bin/bash
  #   echo "ubuntu:myubuntu" | chpasswd
  #   apt update && apt install -y openssh-server
  #
  #user_data = file("${path.module}/user_data")

  # ---------------------------------------------------------------------------
  # NETWORK ADAPTER
  # ---------------------------------------------------------------------------
  # Configures how the VM connects to the network
  network_adapter {

    # Network mode: "nat", "bridged", or "hostonly"
    # "nat"     = VM shares your PC's internet (no extra setup)
    # "bridged" = VM gets its own IP on your router (like a real computer)
    type = var.network_adapter_type

    # Your PC's network adapter name (only needed for "bridged" mode)
    # Find available names with: VBoxManage list bridgedifs
    host_interface = var.host_interface
  }
}
