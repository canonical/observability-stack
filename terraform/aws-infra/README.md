# From Zero to COS: AWS Provisioning & Deployment

This directory contains Terraform modules for automating the process of bootstrapping a fresh AWS account to a fully running instance of COS deployed on a 3-node EKS cluster.

## Prerequisites

Make sure you have the following installed:

- [Terraform](https://developer.hashicorp.com/terraform/tutorials/aws-get-started/install-cli) >= v1.11 (required by COS)
- [AWS CLI](https://github.com/aws/aws-cli) >= 2.26.7
- [Juju](https://snapcraft.io/juju) >= 3.6.11 (older versions hit a [known COS deployment issue](../cos/README.md#known-juju-issue))
- [Just](https://github.com/casey/just) >= 1.40.0
- [`jq`](https://jqlang.org/) (used by the `just` recipes)

### AWS Credentials Setup

Before running any commands, ensure your AWS credentials are configured on the host:

You can do this using one of the following methods:

- [Environment variables](https://docs.aws.amazon.com/cli/v1/userguide/cli-configure-envvars.html)
- [Credentials file](https://docs.aws.amazon.com/cli/v1/userguide/cli-configure-files.html)

The credentials need permission to create IAM users, roles and policies, VPC networking, EKS clusters, add-ons, node groups and access entries, S3 buckets, and the EC2 instance Juju bootstraps as its controller. Use a region with at least two availability zones and enough quota for three `t3.xlarge` worker nodes plus the controller instance.

The cluster, IAM, and bucket names are fixed in `main.tf`. Deploy once per account, and make sure the three bucket names (`cos-loki-bucket`, `cos-mimir-bucket`, `cos-tempo-bucket`) are free: S3 bucket names are global across all AWS accounts. The generated S3 access key currently has `s3:*` on every bucket in the account, so treat it accordingly. Expect AWS charges for the cluster and instances.

---

## Usage

### Bootstrap AWS infrastructure + Juju controller:
In order to provision the AWS infrastructure required for COS, create a `main.tf` file with the following content.

```hcl
module "aws_infra" {
  source              = "git::https://github.com/canonical/observability-stack//terraform/aws-infra"
  region              = var.region
  cos_cloud_name      = var.cos_cloud_name
  cos_controller_name = var.cos_controller_name
  cos_model_name      = var.cos_model_name
}

variable "region" {
  description = "The AWS region where the resources will be provisioned."
  type        = string
}

variable "cos_cloud_name" {
  description = "The name to assign to the Kubernetes cloud when running 'juju add-k8s'."
  type        = string
  default     = "cos-cloud"
}

variable "cos_controller_name" {
  description = "The name to assign to the Juju controller that will manage COS."
  type        = string
  default     = "cos-controller"
}

variable "cos_model_name" {
  description = "The name of the Juju model where COS will be deployed."
  type        = string
  default     = "cos"
}

# Re-export the child outputs so 'terraform output' can feed the COS module.
output "s3_connection" {
  value = {
    endpoint   = module.aws_infra.s3_endpoint
    access_key = module.aws_infra.s3_access_key
    secret_key = module.aws_infra.s3_secret_key
    buckets = {
      loki  = module.aws_infra.loki_bucket
      mimir = module.aws_infra.mimir_bucket
      tempo = module.aws_infra.tempo_bucket
    }
  }
  sensitive = true
}

output "cos_model" {
  value = module.aws_infra.cos_model
}
```
Then, create a `terraform.tfvars` file with the following content:

```hcl
region              = "<aws-region>"
cos_cloud_name      = "<cos-cloud-name>"
cos_controller_name = "<cos-controller-name>"
cos_model_name      = "<cos-model-name>"
```
Then, use terraform to deploy the module:
```bash
terraform init
terraform apply -var-file=terraform.tfvars
```
### Full bootstrap: go from zero to COS:

You can fully bootstrap AWS infra and COS in one of two ways:
#### Option 1: Manual 2-Step Process
1. [Bootstrap AWS infra](#bootstrap-aws-infrastructure--juju-controller) 

Set up the necessary infrastructure and Juju controller on AWS using the `aws-infra` module.

2. [Deploy COS on the freshly created infra](../cos/README.md#deploy-cos-on-aws-eks)

Use the output from step 1 to deploy COS on top of your provisioned infrastructure using the `cos` module. Pass the `s3_connection` output through unchanged, and point `model` at the UUID of the model the bootstrap created. Keep the credentials private.

#### Option 2: Automated via `just`

Clone this repository. From the checkout, change to `terraform/aws-infra` and create a `terraform.tfvars` file with the following content:
```hcl
region = "<your-aws-region>"
# Add other optional variables below
cos_cloud_name = "<cos_cloud_name>"
cos_controller_name = "<cos_controller_name>"
cos_model_name = "<cos_model_name>"
```
Run `just apply`. No Terraform state is needed beforehand: the recipe initializes both modules, applies the AWS infrastructure first, then reads its new outputs to deploy COS. If infrastructure creation fails, COS is not applied.

The Juju Terraform provider targets the current Juju controller, so the COS recipes refuse to run while another controller is selected. If that happens, run `juju switch <cos_controller_name>` and retry. The recipes also resolve the model as `<controller>:<model>` and check that it sits on the cloud created by this module, so a same-named model elsewhere is never used by accident.

The two modules use separate state files. Both contain credentials, so keep them private, and preserve them together with `terraform.tfvars` and your Juju client configuration for subsequent updates and `just destroy`. Changing `cos_model_name` or `cos_cloud_name` after the bootstrap does not create a new Juju model or cloud; only the outputs change.

The destroy recipe removes COS before the infrastructure, and the buckets are configured to delete their contents. If COS was never deployed, or its model is already gone, run `just destroy_infra` instead to remove the remaining AWS resources. Destroying the infrastructure from a fresh Juju client skips controller deletion, so run it with the original Juju client configuration.

If an apply fails, inspect the error and existing AWS and Juju resources before retrying. The bootstrap path is not covered by CI.

---

## Available Commands (via `just`)

- `just init` – Initialize Terraform for AWS infra and COS (the other recipes do this themselves)
- `just apply` – Provision AWS infrastructure, then pipe the necessary outputs to provision COS on top
- `just destroy` – Tear down COS, then the infrastructure
- `just apply_infra` / `just apply_cos` – Apply only one of the two modules
- `just destroy_cos` / `just destroy_infra` – Destroy only one of the two modules

---

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 5.0 |
| <a name="requirement_null"></a> [null](#requirement\_null) | ~> 3.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | ~> 5.0 |
| <a name="provider_local"></a> [local](#provider\_local) | n/a |
| <a name="provider_null"></a> [null](#provider\_null) | ~> 3.0 |

## Modules

No modules.

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_cos_cloud_name"></a> [cos\_cloud\_name](#input\_cos\_cloud\_name) | The name to assign to the Kubernetes cloud when running 'juju add-k8s'. | `string` | `"cos-cloud"` | no |
| <a name="input_cos_controller_name"></a> [cos\_controller\_name](#input\_cos\_controller\_name) | The name to assign to the Juju controller that will manage COS. | `string` | `"cos-controller"` | no |
| <a name="input_cos_model_name"></a> [cos\_model\_name](#input\_cos\_model\_name) | The name of the Juju model where COS will be deployed. | `string` | `"cos"` | no |
| <a name="input_region"></a> [region](#input\_region) | The AWS region where the resources will be provisioned. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_cos_cloud"></a> [cos\_cloud](#output\_cos\_cloud) | n/a |
| <a name="output_cos_controller"></a> [cos\_controller](#output\_cos\_controller) | n/a |
| <a name="output_cos_model"></a> [cos\_model](#output\_cos\_model) | n/a |
| <a name="output_loki_bucket"></a> [loki\_bucket](#output\_loki\_bucket) | n/a |
| <a name="output_mimir_bucket"></a> [mimir\_bucket](#output\_mimir\_bucket) | n/a |
| <a name="output_s3_access_key"></a> [s3\_access\_key](#output\_s3\_access\_key) | n/a |
| <a name="output_s3_endpoint"></a> [s3\_endpoint](#output\_s3\_endpoint) | n/a |
| <a name="output_s3_secret_key"></a> [s3\_secret\_key](#output\_s3\_secret\_key) | n/a |
| <a name="output_tempo_bucket"></a> [tempo\_bucket](#output\_tempo\_bucket) | n/a |
<!-- END_TF_DOCS -->