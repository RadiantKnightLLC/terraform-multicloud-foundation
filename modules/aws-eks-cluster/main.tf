# Data sources for EKS
 data "aws_caller_identity" "current" {}
 data "aws_partition" "current" {}
 
 # IAM Role for EKS Cluster
 resource "aws_iam_role" "cluster" {
   name = "${var.cluster_name}-cluster-role"
 
   assume_role_policy = jsonencode({
     Version = "2012-10-17"
     Statement = [
       {
         Action = "sts:AssumeRole"
         Effect = "Allow"
         Principal = {
           Service = "eks.amazonaws.com"
         }
       }
     ]
   })
 
   tags = var.tags
 }
 
 resource "aws_iam_role_policy_attachment" "cluster_policies" {
   for_each = toset([
     "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKSClusterPolicy",
     "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKSVPCResourceController",
   ])
 
   policy_arn = each.value
   role       = aws_iam_role.cluster.name
 }
 
 # IAM Role for EKS Node Group
 resource "aws_iam_role" "node_group" {
   name = "${var.cluster_name}-node-group-role"
 
   assume_role_policy = jsonencode({
     Version = "2012-10-17"
     Statement = [
       {
         Action = "sts:AssumeRole"
         Effect = "Allow"
         Principal = {
           Service = "ec2.amazonaws.com"
         }
       }
     ]
   })
 
   tags = var.tags
 }
 
 resource "aws_iam_role_policy_attachment" "node_group_policies" {
   for_each = toset([
     "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKSWorkerNodePolicy",
     "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEKS_CNI_Policy",
     "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly",
   ])
 
   policy_arn = each.value
   role       = aws_iam_role.node_group.name
 }
 
 # Security Group for EKS Cluster
 resource "aws_security_group" "cluster" {
   name_prefix = "${var.cluster_name}-cluster-sg"
   description = "EKS cluster security group"
   vpc_id      = var.vpc_id
 
   egress {
     from_port   = 0
     to_port     = 0
     protocol    = "-1"
     cidr_blocks = ["0.0.0.0/0"]
   }
 
   tags = merge(var.tags, {
     Name = "${var.cluster_name}-cluster-sg"
   })
 }
 
 resource "aws_security_group_rule" "cluster_ingress" {
   count = length(var.cluster_security_group_additional_rules)
 
   security_group_id = aws_security_group.cluster.id
   type              = "ingress"
   
   from_port   = var.cluster_security_group_additional_rules[count.index].from_port
   to_port     = var.cluster_security_group_additional_rules[count.index].to_port
   protocol    = var.cluster_security_group_additional_rules[count.index].protocol
   cidr_blocks = lookup(var.cluster_security_group_additional_rules[count.index], "cidr_blocks", null)
   source_security_group_id = lookup(var.cluster_security_group_additional_rules[count.index], "source_security_group_id", null)
 }
 
 # EKS Cluster
 resource "aws_eks_cluster" "main" {
   name     = var.cluster_name
   role_arn = aws_iam_role.cluster.arn
   version  = var.kubernetes_version
 
   vpc_config {
     subnet_ids              = var.subnet_ids
     endpoint_private_access = var.cluster_endpoint_private_access
     endpoint_public_access  = var.cluster_endpoint_public_access
     public_access_cidrs     = var.cluster_endpoint_public_access_cidrs
     security_group_ids      = [aws_security_group.cluster.id]
   }
 
   enabled_cluster_log_types = var.cluster_enabled_log_types
 
   encryption_config {
     provider {
       key_arn = var.kms_key_arn != null ? var.kms_key_arn : aws_kms_key.eks[0].arn
     }
     resources = ["secrets"]
   }
 
   depends_on = [
     aws_iam_role_policy_attachment.cluster_policies,
     aws_cloudwatch_log_group.eks,
   ]
 
   tags = var.tags
 }
 
 # KMS Key for envelope encryption (if not provided)
 resource "aws_kms_key" "eks" {
   count = var.kms_key_arn == null ? 1 : 0
 
   description             = "EKS Secret Encryption Key"
   deletion_window_in_days = 7
   enable_key_rotation     = true
 
   tags = var.tags
 }
 
 resource "aws_kms_alias" "eks" {
   count = var.kms_key_arn == null ? 1 : 0
 
   name          = "alias/${var.cluster_name}-eks"
   target_key_id = aws_kms_key.eks[0].key_id
 }
 
 # CloudWatch Log Group for EKS
 resource "aws_cloudwatch_log_group" "eks" {
   count = length(var.cluster_enabled_log_types) > 0 ? 1 : 0
 
   name              = "/aws/eks/${var.cluster_name}/cluster"
   retention_in_days = var.cluster_log_retention_days
 
   tags = var.tags
 }
 
 # OIDC Provider for IRSA
 resource "aws_iam_openid_connect_provider" "oidc_provider" {
   client_id_list  = ["sts.amazonaws.com"]
   thumbprint_list = [data.tls_certificate.oidc.certificates[0].sha1_fingerprint]
   url             = aws_eks_cluster.main.identity[0].oidc[0].issuer
 
   tags = merge(var.tags, {
     Name = "${var.cluster_name}-oidc-provider"
   })
 }
 
 data "tls_certificate" "oidc" {
   url = aws_eks_cluster.main.identity[0].oidc[0].issuer
 }
 
 # EKS Managed Node Group
 resource "aws_eks_node_group" "main" {
   for_each = var.eks_managed_node_groups
 
   cluster_name    = aws_eks_cluster.main.name
   node_group_name = each.value.name
   node_role_arn   = aws_iam_role.node_group.arn
   subnet_ids      = var.private_subnet_ids
 
   ami_type       = lookup(each.value, "ami_type", "AL2_x86_64")
   capacity_type  = lookup(each.value, "capacity_type", "ON_DEMAND")
   disk_size      = lookup(each.value, "disk_size", 20)
   instance_types = lookup(each.value, "instance_types", ["t3.medium"])
 
   scaling_config {
     desired_size = lookup(each.value.scaling_config, "desired_size", 2)
     min_size     = lookup(each.value.scaling_config, "min_size", 1)
     max_size     = lookup(each.value.scaling_config, "max_size", 3)
   }
 
   update_config {
     max_unavailable_percentage = lookup(each.value, "max_unavailable_percentage", 25)
   }
 
   labels = lookup(each.value, "labels", {})
 
   dynamic "taint" {
     for_each = lookup(each.value, "taints", [])
     content {
       key    = taint.value.key
       value  = lookup(taint.value, "value", null)
       effect = taint.value.effect
     }
   }
 
   depends_on = [
     aws_iam_role_policy_attachment.node_group_policies,
   ]
 
   tags = merge(var.tags, each.value.tags)
 
   lifecycle {
     ignore_changes = [scaling_config[0].desired_size]
   }
 }
 
 # Security Group for Node Groups
 resource "aws_security_group" "node_group" {
   name_prefix = "${var.cluster_name}-node-group-sg"
   description = "EKS node group security group"
   vpc_id      = var.vpc_id
 
   egress {
     from_port   = 0
     to_port     = 0
     protocol    = "-1"
     cidr_blocks = ["0.0.0.0/0"]
   }
 
   tags = merge(var.tags, {
     Name                                        = "${var.cluster_name}-node-group-sg"
     "kubernetes.io/cluster/${var.cluster_name}" = "owned"
   })
 }
 
 resource "aws_security_group_rule" "node_group_ingress_self" {
   description              = "Allow nodes to communicate with each other"
   from_port                = 0
   to_port                  = 65535
   protocol                 = "-1"
   security_group_id        = aws_security_group.node_group.id
   source_security_group_id = aws_security_group.node_group.id
   type                     = "ingress"
 }
 
 resource "aws_security_group_rule" "node_group_ingress_cluster" {
   description              = "Allow worker Kubelets and pods to receive communication from the cluster control plane"
   from_port                = 1025
   to_port                  = 65535
   protocol                 = "tcp"
   security_group_id        = aws_security_group.node_group.id
   source_security_group_id = aws_security_group.cluster.id
   type                     = "ingress"
 }
 
 resource "aws_security_group_rule" "cluster_ingress_node_https" {
   description              = "Allow pods to communicate with the cluster API Server"
   from_port                = 443
   to_port                  = 443
   protocol                 = "tcp"
   security_group_id        = aws_security_group.cluster.id
   source_security_group_id = aws_security_group.node_group.id
   type                     = "ingress"
 }
