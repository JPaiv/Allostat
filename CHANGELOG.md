# Changelog

Each release has a section here. The release page shows the same text.

## v0.1.0 - 2026-12-15

Allostat coordinates controllers that share a budget for actions such
as restarting nodes. The API is `v1alpha1`.

- Contracts set limits on observation age, clock skew and concurrent
  actions. Requests and grants have deadlines.
- The coordinator records each decision and tracks open grants in a
  ledger. A new `True` observation for a target prompts a check of its
  open grants. Only evidence that meets the contract's release conditions
  can close an overdue or failed grant automatically.
- `allostat replay` checks decisions and releases from records offline.
- `allostat version` prints the build version.
- One install file deploys the coordinator and its access rules and
  resource types.
- The quickstart shows how two controllers share one restart budget.
- Guides cover contracts, messages, missing answers and installation.
