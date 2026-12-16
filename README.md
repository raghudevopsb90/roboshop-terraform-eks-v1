# roboshop-terraform-eks-v1

VPC for RoboShop EKS. One root module, no Terraform modules. `make apply env=dev` and `make apply env=prod` keep separate local state.

## What this creates

- One VPC. Name and CIDR come from `env-<env>/vpc.auto.tfvars`.
- Six subnets: `public1`, `app1`, and `db1` in `us-east-1a`; `public2`, `app2`, and `db2` in `us-east-1b`.
- A same-account, same-region peering connection to the given default VPC, with `auto_accept = true`.
- Three route tables (`public`, `app`, `db`), each associated to the two subnets of that tier.
- A route for the default VPC CIDR on each of those route tables, and a route for this VPC CIDR on the default VPC route table.
- A private EKS cluster (`endpoint_public_access = false`, `endpoint_private_access = true`) on Kubernetes `1.37`, placed in `app1` and `app2`.
- A cluster security group that allows TCP 443 from the default VPC CIDR (`172.31.0.0/16`).
- An EKS access entry for `AWSReservedSSO_DevOpsEngineers_116fe5ae0083f958` with `AmazonEKSAdminViewPolicy`, so that role can view cluster resources, including nodes, in the console. The `/raghu` suffix is the SSO session name; access is granted to the role.
- An EKS access entry for `arn:aws:iam::633788536644:role/workstation-role` with `AmazonEKSClusterAdminPolicy`.
- One Spot managed node group, `${vpc_name}-spot`, in `app1` and `app2`. Instances stay private. Instance types are `t3.medium`, `t3.large`, and `t3.xlarge`. Minimum size is 1, maximum size is 10, and the initial desired size is 1. Later changes to desired size are left alone.
- Interface VPC endpoints for `ec2`, `ecr.api`, `ecr.dkr`, and `sts` in `app1` and `app2`, with private DNS. A security group allows TCP 443 from this VPC CIDR. An S3 gateway endpoint is attached to the app route table so image layers can be pulled with no internet route.

## Environments

| | dev | prod |
|---|---|---|
| VPC | `roboshop-dev` `10.10.0.0/24` | `roboshop-prod` `10.20.0.0/24` |
| public1 / public2 | `.0/27` `.32/27` | `.0/27` `.32/27` |
| app1 / app2 | `.64/26` `.128/26` | `.64/26` `.128/26` |
| db1 / db2 | `.192/27` `.224/27` | `.192/27` `.224/27` |

Both peer to `vpc-0ab12bd117c7816b1` (`172.31.0.0/16`, route table `rtb-08b0ae6a00611f3c1`). Prod uses `10.20.0.0/24` so the two VPCs do not overlap on that route table.

## Apply

```bash
make plan env=dev
make apply env=dev
```

`make init` deletes `.terraform`, points the local backend at `env-<env>/terraform.tfstate`, and copies that environment's `*.auto.tfvars` into the repo root. Those root copies are gitignored.
