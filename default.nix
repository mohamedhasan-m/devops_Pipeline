
# Unified AWS + OpenTofu + Kubernetes Development Shell
#
# Single development environment for cloud infrastructure,
# infrastructure as code, and Kubernetes orchestration.

{
  pkgs,
  pkgsUnstable ? pkgs,
  extraPackages ? [ ],
}:

pkgs.mkShell {
  buildInputs =
    with pkgs;
    [
      # ==========================================
      # AWS
      # ==========================================

      awscli2
      aws-vault

      # ==========================================
      # Infrastructure as Code
      # ==========================================

      terraform
      pkgsUnstable.opentofu
      terraform-docs
      tflint

      # ==========================================
      # Security & Compliance
      # ==========================================

      tfsec
      trivy

      # ==========================================
      # Secrets Management
      # ==========================================

      sops
      age
      openbao

      # ==========================================
      # Kubernetes Core CLI
      # ==========================================

      kubectl
      kubectx
      argocd

      # ==========================================
      # Kubernetes Package Management
      # ==========================================

      kubernetes-helm-wrapped
      helmfile
      kustomize
      helm-docs

      # ==========================================
      # Kubernetes Validation & Linting
      # ==========================================

      kubeconform
      kube-linter
      conftest
      pluto

      # ==========================================
      # Kubernetes Terminal & Logs
      # ==========================================

      k9s
      stern

      # ==========================================
      # Local Kubernetes Testing
      # ==========================================

      kind
      minikube

      # ==========================================
      # CI/CD
      # ==========================================

      actionlint
      pre-commit

      # ==========================================
      # Development
      # ==========================================

      python3

      # ==========================================
      # Utilities
      # ==========================================

      jq
      yq

    ]
    ++ extraPackages;

  shellHook = ''
    # ==========================================
    # Terrakube Workspace
    # ==========================================

    if _remote="$(git config --get remote.origin.url 2>/dev/null)"; then
      TF_WORKSPACE="$(basename -s .git "$_remote")"
      export TF_WORKSPACE
    elif _gitdir="$(git rev-parse --path-format=absolute --git-common-dir 2>/dev/null)"; then
      TF_WORKSPACE="$(basename "$(dirname "$_gitdir")")"
      export TF_WORKSPACE
    fi

    unset _remote _gitdir

    # ==========================================
    # Terrakube Backend Configuration
    # ==========================================

    if [ -z "''${TERRAKUBE_ENV_OPTIONAL:-}" ]; then
      if [ -n "''${TF_CLOUD_HOSTNAME:-}" ] &&
         [ -n "''${TF_CLOUD_ORGANIZATION:-}" ]; then

        export TF_CLOUD_HOSTNAME TF_CLOUD_ORGANIZATION

      elif [ -n "''${TF_CLOUD_ENV_CMD:-}" ]; then

        read -ra _tf_cloud_cmd <<<"$TF_CLOUD_ENV_CMD"

        {
          read -r TF_CLOUD_HOSTNAME
          read -r TF_CLOUD_ORGANIZATION
        } < <("''${_tf_cloud_cmd[@]}")

        unset _tf_cloud_cmd

        if [ -z "''${TF_CLOUD_HOSTNAME:-}" ] ||
           [ -z "''${TF_CLOUD_ORGANIZATION:-}" ]; then

          echo "ERROR: Terrakube backend coordinates missing." >&2
          echo "Set TERRAKUBE_ENV_OPTIONAL=1 for offline validation." >&2
          return 1
        fi

        export TF_CLOUD_HOSTNAME TF_CLOUD_ORGANIZATION

      else
        echo "Terrakube: backend coordinates not configured."
        echo "Set TF_CLOUD_HOSTNAME and TF_CLOUD_ORGANIZATION."
        echo "Or use TERRAKUBE_ENV_OPTIONAL=1 for offline validation."
      fi
    fi

    # ==========================================
    # Environment Banner
    # ==========================================

    if [ -z "''${DIRENV_IN_ENVRC:-}" ]; then

      echo ""
      echo "═══════════════════════════════════════════════════════════════"
      echo "       Unified Cloud Infrastructure Environment"
      echo "═══════════════════════════════════════════════════════════════"

      echo ""
      echo "AWS:"
      echo "  AWS CLI:       $(aws --version 2>/dev/null)"
      echo "  AWS Vault:     $(aws-vault --version 2>/dev/null)"

      echo ""
      echo "Infrastructure as Code:"
      echo "  Terraform:     $(terraform version -json 2>/dev/null | jq -r '.terraform_version' 2>/dev/null)"
      echo "  OpenTofu:      $(tofu version 2>/dev/null | head -1)"
      echo "  Terraform Docs: $(terraform-docs --version 2>/dev/null)"
      echo "  TFLint:        $(tflint --version 2>/dev/null | head -1)"

      echo ""
      echo "Security:"
      echo "  tfsec:         $(tfsec --version 2>/dev/null)"
      echo "  Trivy:         $(trivy --version 2>/dev/null | head -1)"

      echo ""
      echo "Secrets:"
      echo "  SOPS:          $(sops --version 2>/dev/null)"
      echo "  Age:           $(age --version 2>/dev/null)"

      echo ""
      echo "Kubernetes:"
      echo "  kubectl:       $(kubectl version --client 2>/dev/null | head -1)"
      echo "  Helm:          $(helm version --short 2>/dev/null)"
      echo "  Helmfile:      $(helmfile --version 2>/dev/null | head -1)"
      echo "  Kustomize:     $(kustomize version 2>/dev/null)"
      echo "  Kind:          $(kind --version 2>/dev/null)"

      echo ""
      echo "Getting Started:"
      echo "  AWS:           aws sts get-caller-identity"
      echo "  OpenTofu:      tofu init && tofu validate"
      echo "  Terraform:     terraform init && terraform validate"
      echo "  Kubernetes:    kubectl cluster-info"
      echo "  Helm:          helm list -A"
      echo "  K9s:           k9s"
      echo "  Kind:          kind create cluster"
      echo ""
      echo "═══════════════════════════════════════════════════════════════"
      echo ""

    fi
  '';
}
