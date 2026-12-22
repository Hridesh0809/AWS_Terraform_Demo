# Azure Infrastructure as Code using Terraform

## Project Overview

This project demonstrates how to provision and manage Azure infrastructure using **Terraform (Infrastructure as Code)**.

Terraform is used to automate the creation of Azure resources instead of manually provisioning them through the Azure Portal.

The project creates the following Azure resources:

- Azure Resource Group
- Azure Virtual Network (VNet)
- Azure Subnet
- Network Security Group (NSG)
- Subnet and NSG Association

The infrastructure is defined using Terraform's HashiCorp Configuration Language (HCL).

## Architecture

```text
Azure Subscription
       |
       |
Resource Group
(rg-tf-network-demo)
       |
       |
Virtual Network
(vnet-tf-network-demo)
Address Space: 10.10.0.0/16
       |
       |
Application Subnet
(snet-app)
Address Prefix: 10.10.1.0/24
       |
       |
Network Security Group
(nsg-app)
       |
       |
Subnet-NSG Association
```

## Technologies Used

- Microsoft Azure
- Terraform
- Azure CLI
- HashiCorp Configuration Language (HCL)
- Visual Studio Code
- PowerShell

## Project Structure

```text
terraform-azure-network/
│
├── main.tf
├── variables.tf
├── outputs.tf
├── terraform.tfvars
├── .gitignore
└── README.md
```

### File Descriptions

| File | Description |
|---|---|
| `main.tf` | Defines Terraform provider configuration and Azure infrastructure resources. |
| `variables.tf` | Declares input variables used by Terraform resources. |
| `terraform.tfvars` | Contains environment-specific configuration values. |
| `outputs.tf` | Defines output values such as Resource Group name and resource IDs. |
| `.gitignore` | Prevents sensitive and local Terraform files from being committed to GitHub. |
| `README.md` | Project documentation and setup instructions. |

## Prerequisites

Before running this project, make sure you have the following installed:

1. An active Azure subscription.
2. Azure CLI.
3. Terraform CLI.
4. Visual Studio Code (recommended).
5. An Azure account with permissions to create Azure resources.

### Installation Links

- [Install Terraform](https://developer.hashicorp.com/terraform/install)
- [Install Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli)
- [Download Visual Studio Code](https://code.visualstudio.com/)

Verify installations:

```powershell
terraform -version
az version
```

## Important: terraform.tfvars is Not Committed to GitHub

The `terraform.tfvars` file is intentionally excluded from this GitHub repository because it contains environment-specific configuration values that should not be publicly exposed.

For this project, the file contains the Azure subscription ID and resource configuration values.

**To run this project, you must create your own local `terraform.tfvars` file.**

### Step 1: Create terraform.tfvars

Create a file named `terraform.tfvars` in the root directory of the project.

### Step 2: Add the following configuration

```hcl
subscription_id      = "YOUR-AZURE-SUBSCRIPTION-ID"

resource_group_name  = "rg-tf-network-demo"
location             = "Central India"

virtual_network_name = "vnet-tf-network-demo"
subnet_name          = "snet-app"
nsg_name             = "nsg-app"

environment          = "dev"
```

Replace `YOUR-AZURE-SUBSCRIPTION-ID` with your actual Azure subscription ID.

You can retrieve your subscription ID using:

```powershell
az account show --query id -o tsv
```

**Note:** The subscription ID is an identifier, not an authentication secret. However, this project keeps it in the untracked local configuration file to avoid exposing environment-specific configuration. Never store passwords, access tokens, client secrets, or other credentials in Git.

### Step 3: Ensure the file is ignored by Git

The `.gitignore` file should contain:

```gitignore
# Terraform local directory
.terraform/

# Terraform state files
*.tfstate
*.tfstate.*

# Terraform plan files
*.tfplan
plan.out

# Environment-specific variable files
*.tfvars
*.tfvars.json

# Crash logs
crash.log
crash.*.log

# Override files
override.tf
override.tf.json
*_override.tf
*_override.tf.json
```

The `.tfvars` file will remain available locally but will not be committed to GitHub.

**Important:** Terraform state files can also contain sensitive information. Never commit state files to a public repository.

## Azure Authentication

Before executing Terraform commands, authenticate with Azure using Azure CLI.

### Step 1: Login to Azure

```powershell
az login
```

A browser window will open. Sign in using your Azure account.

### Step 2: Check available subscriptions

```powershell
az account list --output table
```

### Step 3: Select the required subscription

```powershell
az account set --subscription "YOUR-SUBSCRIPTION-ID"
```

### Step 4: Verify the selected subscription

```powershell
az account show --output table
```

Terraform AzureRM Provider uses the Azure CLI authentication context for local development.

## Terraform Configuration

### 1. Initialize Terraform

Navigate to the project directory and execute:

```powershell
terraform init
```

This command:

- Initializes the Terraform working directory.
- Downloads the required AzureRM provider.
- Creates the local `.terraform` directory.
- Initializes the configured backend.

### 2. Format Terraform files

```powershell
terraform fmt
```

Formats the Terraform configuration files according to standard HCL formatting conventions.

### 3. Validate Terraform configuration

```powershell
terraform validate
```

Checks the configuration for syntax and consistency errors.

Expected output:

```text
Success! The configuration is valid.
```

### 4. Generate the execution plan

```powershell
terraform plan
```

Terraform compares the configuration with the current infrastructure state and displays the proposed changes.

For a new deployment, the expected summary is:

```text
Plan: 5 to add, 0 to change, 0 to destroy.
```

### 5. Apply the configuration

```powershell
terraform apply
```

Review the execution plan and type `yes` when Terraform asks for confirmation.

Terraform will provision the Azure resources defined in `main.tf`.

Expected output:

```text
Apply complete! Resources: 5 added, 0 changed, 0 destroyed.
```

## Verify Azure Resources

After successful deployment, verify the resources in the Azure Portal.

Open:

https://portal.azure.com/

Navigate to the Resource Group:

`rg-tf-network-demo`

You should find the following resources:

- Virtual Network: `vnet-tf-network-demo`
- Network Security Group: `nsg-app`

The subnet `snet-app` is nested inside the Virtual Network.

### Verify using Azure CLI

List Resource Group resources:

```powershell
az resource list `
  --resource-group rg-tf-network-demo `
  --output table
```

Verify Virtual Network:

```powershell
az network vnet show `
  --resource-group rg-tf-network-demo `
  --name vnet-tf-network-demo `
  --output table
```

Verify Subnet:

```powershell
az network vnet subnet show `
  --resource-group rg-tf-network-demo `
  --vnet-name vnet-tf-network-demo `
  --name snet-app `
  --output table
```

Verify Network Security Group:

```powershell
az network nsg show `
  --resource-group rg-tf-network-demo `
  --name nsg-app `
  --output table
```

## Terraform State Management

Terraform maintains a state file to track the infrastructure resources managed by the configuration.

By default, Terraform stores the state locally in:

```text
terraform.tfstate
```

### List managed resources

```powershell
terraform state list
```

Expected output:

```text
azurerm_network_security_group.app
azurerm_resource_group.demo
azurerm_subnet.app
azurerm_subnet_network_security_group_association.app
azurerm_virtual_network.demo
```

### Inspect a resource in the state

```powershell
terraform state show azurerm_resource_group.demo
```

### Display Terraform outputs

```powershell
terraform output
```

**Note:** For team and production environments, consider using an Azure Storage Account as a remote Terraform backend with appropriate access controls and state protection.

## Update Existing Infrastructure

Terraform can also update existing Azure infrastructure.

For example, if you modify a resource configuration in `main.tf`, execute:

```powershell
terraform plan
```

Review the proposed changes and execute:

```powershell
terraform apply
```

Terraform will identify the required changes and update the infrastructure accordingly.

Some configuration changes may require resource replacement rather than an in-place update.

## Destroy Azure Infrastructure

After completing the practical exercise, you can remove the resources created by Terraform.

### Step 1: Preview destruction

```powershell
terraform plan -destroy
```

### Step 2: Destroy resources

```powershell
terraform destroy
```

Review the plan and type `yes` to confirm.

Expected output:

```text
Destroy complete! Resources: 5 destroyed.
```

### Step 3: Verify Terraform state

```powershell
terraform state list
```

There should be no managed resources remaining.

**Note:** Terraform destroys only the resources managed by the current state. Other existing Resource Groups and resources in your Azure subscription are not automatically deleted.

## Key Terraform Concepts Covered

This project demonstrates the following Terraform concepts:

| Concept | Description |
|---|---|
| HCL | HashiCorp Configuration Language |
| Provider | AzureRM provider integration |
| Resource | Azure infrastructure definitions |
| Variables | Reusable input configuration |
| Outputs | Displaying infrastructure information |
| State | Mapping Terraform configuration to actual infrastructure |
| Dependencies | Managing resource creation order |
| Init | Initializing the Terraform project |
| Plan | Previewing infrastructure changes |
| Apply | Provisioning infrastructure |
| Destroy | Removing managed infrastructure |

## Learning Outcomes

By completing this project, you will understand how to:

- Provision Azure infrastructure using Terraform.
- Configure and authenticate the AzureRM provider.
- Create Resource Groups, Virtual Networks, Subnets and NSGs.
- Manage configuration using variables and outputs.
- Understand Terraform state management.
- Execute Terraform's initialization, planning and deployment workflow.
- Verify deployed infrastructure using Azure CLI and Azure Portal.
- Manage infrastructure changes and cleanup using Terraform.

## References

- [Terraform Official Documentation](https://developer.hashicorp.com/terraform/docs)
- [AzureRM Provider Documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure CLI Documentation](https://learn.microsoft.com/en-us/cli/azure/)
- [Terraform Azure Documentation](https://learn.microsoft.com/en-us/azure/terraform/)

---

**Author:** Azure Infrastructure as Code – Terraform Hands-on Project

**Purpose:** Learning and practical implementation of Infrastructure as Code using Terraform and Microsoft Azure.# AWS_Terraform_Demo
A learning project that uses Terraform to create and manage AWS infrastructure as code.
