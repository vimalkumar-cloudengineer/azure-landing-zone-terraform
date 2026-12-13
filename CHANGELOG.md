# Changelog

## v2.0.0 (unreleased)

### Changed
- Restructured into a module library. Twelve single-purpose modules under `modules/`, each with variables, outputs, README and a validated example.
- Layers are now thin root compositions that only call modules.
- `state_contributor_principal_ids` in `00-bootstrap` is now a map keyed by a friendly name.

### Added
- New modules: `state-backend`, `management-groups`, `monitoring`, `identity-rbac`, `container-registry`, `key-vault`, `app-gateway-for-containers`.
- `identity-rbac` takes any set of groups with standing and PIM eligible roles.
- Optional action group in `monitoring` and AcrPush assignments in `container-registry`.
- `moved` blocks in every layer, so deployments made with v1 move into the modules without being recreated. Private endpoints and the ALB Controller identity get new names and are replaced.
- tflint (all rules and the azurerm ruleset) in CI. CI now validates every module example as well as the layers.

## v1.0.0

- Layered Azure landing zone: state bootstrap, management groups and policy, hub with Azure Firewall, private AKS platform.
- CI with terraform fmt, validate, Checkov and Trivy.
