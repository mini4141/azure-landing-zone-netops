variable "subscription_id" {
  type        = string
  description = "Azure subscription id (passed by scripts/deploy.sh)"
}

variable "env" {
  type    = string
  default = "dev"
}

variable "location" {
  type    = string
  default = "southeastasia"
}

variable "hub_address_space" {
  type    = string
  default = "10.10.0.0/16"
}

variable "spoke_address_space" {
  type    = string
  default = "10.20.0.0/16"
}

variable "node_count" {
  type    = number
  default = 1
}

variable "aks_vm_size" {
  type    = string
  default = "Standard_FX2ms_v2"
}

variable "jump_vm_size" {
  type    = string
  default = "Standard_FX2ms_v2"
}

variable "admin_ssh_public_key" {
  type        = string
  description = "Public key for the jump VM admin user (no SSH is used, Azure needs one)"
}
