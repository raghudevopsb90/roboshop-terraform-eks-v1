resource "aws_iam_role" "cluster" {
  name = "${var.vpc_name}-eks"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "eks.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "cluster" {
  role       = aws_iam_role.cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_security_group" "cluster" {
  name        = "${var.vpc_name}-eks"
  description = "EKS API access from the default VPC"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Kubernetes API from the default VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [var.default_vpc_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "${var.vpc_name}-eks"
  })
}

# resource "aws_eks_cluster" "main" {
#   name     = "${var.vpc_name}-eks"
#   version  = var.eks_version
#   role_arn = aws_iam_role.cluster.arn
#
#   vpc_config {
#     subnet_ids              = local.app_subnet_ids
#     endpoint_private_access = true
#     endpoint_public_access  = false
#     security_group_ids      = [aws_security_group.cluster.id]
#   }
#
#   tags = local.common_tags
#
#   depends_on = [aws_iam_role_policy_attachment.cluster]
# }
