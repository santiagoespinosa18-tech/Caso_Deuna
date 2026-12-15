output "cluster_endpoint" {
  value = aws_rds_cluster.this.endpoint
}
output "cluster_reader_endpoint" {
  value = aws_rds_cluster.this.reader_endpoint
}
output "cluster_identifier" {
  value = aws_rds_cluster.this.cluster_identifier
}
