# tofu-aws-bedrock

Module Terraform/OpenTofu réutilisable pour donner accès à AWS Bedrock à des
utilisateurs (via IAM Identity Center) et à des comptes de service (IAM Users)
dans un compte AWS cible, depuis un compte principal (Identity Center).

## Ce que fait le module

- Crée des utilisateurs dans IAM Identity Center (`bedrock_users`)
- Crée un groupe et y ajoute ces utilisateurs
- Crée un Permission Set avec accès Bedrock complet et l'assigne au groupe
  sur le compte cible
- Crée des comptes de service IAM (`service_accounts`) dans le compte cible,
  avec Access Key et policy Bedrock

## Pré-requis

Le module ne configure **aucun provider** lui-même : il déclare deux alias
de provider (`aws.principal` et `aws.target`) via `configuration_aliases`,
que le projet appelant doit fournir. Cela permet à chaque projet consommateur
de garder son propre backend, ses credentials et sa région.

## Utilisation

```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  alias  = "principal"
  region = "eu-west-3"
}

provider "aws" {
  alias  = "target"
  region = "eu-west-3"
  assume_role {
    role_arn = "arn:aws:iam::${var.target_account_id}:role/OrganizationAccountAccessRole"
  }
}

module "bedrock_access" {
  source = "git::https://<host>/<org>/tofu-aws-bedrock.git?ref=v1.0.0"

  providers = {
    aws.principal = aws.principal
    aws.target    = aws.target
  }

  target_account_id  = "123456789012"
  bedrock_group_name = "bedrock-users"

  bedrock_users = {
    "jdoe" = {
      email       = "jdoe@example.org"
      given_name  = "Jean"
      family_name = "Dupont"
    }
  }

  service_accounts = {
    "app-my-project" = {
      description = "Service account Bedrock pour my-project"
    }
  }
}
```

Voir [`examples/basic`](./examples/basic) pour un exemple complet.

## Variables

| Nom | Description | Type | Défaut |
|---|---|---|---|
| `target_account_id` | ID (12 chiffres) du compte AWS cible | `string` | — (requis) |
| `bedrock_users` | Utilisateurs IAM Identity Center | `map(object)` | `{}` |
| `bedrock_group_name` | Nom du groupe Identity Center | `string` | `"bedrock-users"` |
| `service_accounts` | Comptes de service IAM | `map(object)` | `{}` |
| `tags` | Tags communs | `map(string)` | `{ ManagedBy = "terraform" }` |

## Outputs

| Nom | Description |
|---|---|
| `principal_account_id` | ID du compte principal |
| `target_account_id` | ID du compte cible |
| `bedrock_users` | Noms des utilisateurs créés |
| `bedrock_group_id` | ID du groupe Identity Center |
| `service_accounts` | Noms des comptes de service créés |
| `service_account_access_keys` | IDs des Access Keys (la clé secrète n'est jamais exposée) |

## Publier une nouvelle version

```bash
git tag v1.0.0
git push origin v1.0.0
```

Les projets consommateurs épinglent une version via `?ref=v1.0.0` dans le
`source` du module, pour éviter qu'une évolution du module ne casse un
projet existant sans mise à jour explicite.
