output "resource_group" { value = azurerm_resource_group.main.name }
output "aks_name" { value = azurerm_kubernetes_cluster.main.name }
output "acr_name" { value = azurerm_container_registry.main.name }
output "key_vault_name" { value = azurerm_key_vault.main.name }
output "jump_vm_name" { value = azurerm_linux_virtual_machine.jump.name }
output "jump_private_ip" { value = azurerm_network_interface.jump.private_ip_address }
output "log_analytics_workspace" { value = azurerm_log_analytics_workspace.main.name }
output "hec_secret_name" { value = azurerm_key_vault_secret.hec_token.name }
