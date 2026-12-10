resource "oci_core_network_security_group" "web" {
  compartment_id = var.compartment_ocid
  vcn_id         = data.oci_core_subnet.existing.vcn_id
  display_name   = "tdc13-react-web"
}
resource "oci_core_network_security_group_security_rule" "http" {
  network_security_group_id = oci_core_network_security_group.web.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source                    = "0.0.0.0/0"
  source_type               = "CIDR_BLOCK"
  description               = "Public React page"
  tcp_options {
    destination_port_range {
      min = 80
      max = 80
    }
  }
}
resource "oci_core_network_security_group_security_rule" "ssh" {
  network_security_group_id = oci_core_network_security_group.web.id
  direction                 = "INGRESS"
  protocol                  = "6"
  source                    = var.ssh_cidr
  source_type               = "CIDR_BLOCK"
  description               = "SSH key access for deployment"
  tcp_options {
    destination_port_range {
      min = 22
      max = 22
    }
  }
}
resource "oci_core_network_security_group_security_rule" "egress" {
  network_security_group_id = oci_core_network_security_group.web.id
  direction                 = "EGRESS"
  protocol                  = "all"
  destination               = "0.0.0.0/0"
  destination_type          = "CIDR_BLOCK"
  description               = "Install Docker and pull Docker Hub images"
}
resource "oci_core_instance" "web" {
  compartment_id      = var.compartment_ocid
  availability_domain = var.availability_domain
  display_name        = "tdc13-react"
  shape               = var.instance_shape

  dynamic "shape_config" {
    for_each = endswith(var.instance_shape, ".Flex") ? [1] : []
    content {
      ocpus         = 1
      memory_in_gbs = 2
    }
  }

  source_details {
    source_type             = "image"
    source_id               = var.ubuntu_2404_image_ocid
    boot_volume_size_in_gbs = 50
  }
  create_vnic_details {
    subnet_id        = var.subnet_ocid
    assign_public_ip = true
    display_name     = "tdc13-react-vnic"
    hostname_label   = "tdc13-react"
    nsg_ids          = [oci_core_network_security_group.web.id]
  }
  metadata = {
    ssh_authorized_keys = join("\n", [trimspace(var.ssh_public_key), trimspace(var.ci_ssh_public_key)])
    user_data           = filebase64("${path.module}/cloud-init.sh")
  }
  lifecycle {
    precondition {
      condition     = !data.oci_core_subnet.existing.prohibit_public_ip_on_vnic
      error_message = "The selected subnet does not allow a public IP."
    }
    precondition {
      condition     = contains([for s in data.oci_core_shapes.compatible.shapes : s.name], var.instance_shape)
      error_message = "The selected shape is not compatible with this image."
    }
    precondition {
      condition     = data.oci_core_image.ubuntu.state == "AVAILABLE"
      error_message = "The Ubuntu image is not available."
    }
  }
}
