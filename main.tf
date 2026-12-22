
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
  }
}

provider "azurerm" {
  features {}

  subscription_id = var.subscription_id
}

# 1. Resource Group
resource "azurerm_resource_group" "demo" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    environment = var.environment
    managed_by  = "terraform"
    project     = "azure-network-demo"
  }
}

# 2. Virtual Network
resource "azurerm_virtual_network" "demo" {
  name                = var.virtual_network_name
  location            = azurerm_resource_group.demo.location
  resource_group_name = azurerm_resource_group.demo.name

  address_space = ["10.10.0.0/16"]

  tags = {
    environment = var.environment
    managed_by  = "terraform"
  }
}

# 3. Application Subnet
resource "azurerm_subnet" "app" {
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.demo.name
  virtual_network_name = azurerm_virtual_network.demo.name

  address_prefixes = ["10.10.1.0/24"]
}

# 4. Network Security Group
resource "azurerm_network_security_group" "app" {
  name                = var.nsg_name
  location            = azurerm_resource_group.demo.location
  resource_group_name = azurerm_resource_group.demo.name

  tags = {
    environment = var.environment
    managed_by  = "terraform"
  }
}

# 5. Attach NSG to Subnet
resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = azurerm_subnet.app.id
  network_security_group_id = azurerm_network_security_group.app.id
}
