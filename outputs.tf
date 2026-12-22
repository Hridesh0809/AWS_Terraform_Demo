
output "resource_group_name" {
  description = "Created Resource Group"
  value       = azurerm_resource_group.demo.name
}

output "virtual_network_id" {
  description = "Created Virtual Network ID"
  value       = azurerm_virtual_network.demo.id
}

output "subnet_id" {
  description = "Created subnet ID"
  value       = azurerm_subnet.app.id
}

output "network_security_group_id" {
  description = "Created NSG ID"
  value       = azurerm_network_security_group.app.id
}
