# =============================================================================
# OUTPUT VALUES
# =============================================================================
# "output" blocks display useful information after "terraform apply" finishes.
# They are printed to the terminal so you can see the result.

output "IPAddr" {

  # This gets the IP address of the VM's first network adapter
  # Let's break down the expression step by step:
  #
  # virtualbox_vm.node.*.network_adapter
  #   → Get ALL network_adapters from the VM resource named "node"
  #
  # virtualbox_vm.node.*.network_adapter.0
  #   → Get ONLY the first adapter (index 0 = first one)
  #
  # virtualbox_vm.node.*.network_adapter.0.ipv4_address
  #   → Get the IPv4 address property from that adapter
  #
  # element(LIST, 1)
  #   → If the VM had multiple adapters (e.g., NAT + bridged),
  #     this picks the second adapter (index 1) which is often bridged.
  #     If there's only one adapter, it picks index 0.
  #     → The element() function safely picks from the list.
  #
  # 💡 TIP: If you get null here, the VM's Guest Additions
  #         may not be running yet. Wait a moment and try:
  #         terraform refresh

  value = element(virtualbox_vm.node.*.network_adapter.0.ipv4_address, 1)
}
