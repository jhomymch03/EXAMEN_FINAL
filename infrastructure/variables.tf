variable "tenancy_ocid" { type = string }
variable "user_ocid" { type = string }
variable "fingerprint" { type = string }
variable "private_key_path" {
  type      = string
  sensitive = true
}
variable "region" { type = string }
variable "compartment_ocid" { type = string }
variable "ubuntu_2404_image_ocid" { type = string }
variable "ssh_public_key" { type = string }
variable "subnet_ocid" { type = string }
variable "availability_domain" { type = string }

variable "ci_ssh_public_key" {
  type        = string
  description = "Dedicated public SSH key for GitHub Actions."
}
variable "instance_shape" {
  type    = string
  default = "VM.Standard.E2.1.Micro"
}

variable "ssh_cidr" {
  type        = string
  description = "Explicitly authorized IPv4 CIDR for SSH access."
  validation {
    condition     = can(cidrnetmask(var.ssh_cidr))
    error_message = "Use a valid IPv4 CIDR."
  }
}
