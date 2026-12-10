output "public_ip" {
  value = oci_core_instance.web.public_ip
}
output "application_url" {
  value = "http://${oci_core_instance.web.public_ip}"
}
output "instance_id" {
  value = oci_core_instance.web.id
}
