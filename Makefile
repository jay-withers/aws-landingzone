TF_DIR := terraform
VARS := -var-file=environments/dev.tfvars

# Both must match the backend in terraform/versions.tf.
STATE_BUCKET := jaywithers-tfstate
REGION := eu-west-2

.DEFAULT_GOAL := help

.PHONY: help install lint fmt validate test state-bucket init plan apply

help: ## Show this help
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-13s\033[0m %s\n", $$1, $$2}'

install: ## Install mise tools and pre-commit hooks (run once after cloning)
	mise install
	pre-commit install
	pre-commit install --hook-type commit-msg

lint: ## Run all pre-commit hooks against every file
	pre-commit run --all-files

fmt: ## terraform fmt -recursive
	terraform -chdir=$(TF_DIR) fmt -recursive

validate: ## terraform init (no backend) + validate
	terraform -chdir=$(TF_DIR) init -backend=false -input=false
	terraform -chdir=$(TF_DIR) validate

test: ## terraform test (mocked provider, no AWS sign-in)
	terraform -chdir=$(TF_DIR) init -backend=false -input=false
	terraform -chdir=$(TF_DIR) test

# Terraform imports it on the first apply and manages it from then on.
state-bucket: ## Create the state bucket, once per account, before the first init
	aws s3api create-bucket --bucket $(STATE_BUCKET) --region $(REGION) \
		--create-bucket-configuration LocationConstraint=$(REGION)

init: ## terraform init against the state bucket (needs aws login)
	terraform -chdir=$(TF_DIR) init -reconfigure

plan: init ## terraform init + plan (needs aws login)
	terraform -chdir=$(TF_DIR) plan $(VARS)

apply: init ## terraform init + apply (needs aws login; nothing applies this for you)
	terraform -chdir=$(TF_DIR) apply $(VARS)
