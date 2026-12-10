data "oci_core_subnet" "existing" {
  subnet_id = var.subnet_ocid
}
data "oci_core_image" "ubuntu" {
  image_id = var.ubuntu_2404_image_ocid
}
data "oci_core_shapes" "compatible" {
  compartment_id      = var.compartment_ocid
  availability_domain = var.availability_domain
  image_id            = var.ubuntu_2404_image_ocid
}
data "oci_core_route_tables" "existing" {
  compartment_id = var.compartment_ocid
  vcn_id         = data.oci_core_subnet.existing.vcn_id
}
data "oci_core_instances" "existing" {
  compartment_id      = var.compartment_ocid
  availability_domain = var.availability_domain
}
output "inspection" {
  value = {
    subnet = {
      name           = data.oci_core_subnet.existing.display_name
      public_allowed = !data.oci_core_subnet.existing.prohibit_public_ip_on_vnic
      vcn_id         = data.oci_core_subnet.existing.vcn_id
      security_lists = data.oci_core_subnet.existing.security_list_ids
      routes         = one([for rt in data.oci_core_route_tables.existing.route_tables : rt.route_rules if rt.id == data.oci_core_subnet.existing.route_table_id])
    }
    image = {
      name  = data.oci_core_image.ubuntu.display_name
      state = data.oci_core_image.ubuntu.state
      os    = data.oci_core_image.ubuntu.operating_system
    }
    shapes = [for s in data.oci_core_shapes.compatible.shapes : s.name]
    instances = [for i in data.oci_core_instances.existing.instances : {
      name  = i.display_name
      shape = i.shape
      state = i.state
    }]
  }
}
