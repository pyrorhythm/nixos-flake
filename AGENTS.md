# NixOS workstation

Work in English. Use ASCII for agent instructions and commit messages.
Check the repository, pinned sources and running host rather than guessing.

## Ownership

- NixOS owns hardware, boot, recovery, core packages, systemd services and
  authentication infrastructure. Preserve Aurora's kernel, firmware, overlays,
  Borealis graphics and caches. Define SSH/GPG agents and pinentry here.
  Run one agent per role per user, not a shared privileged process.
- Home Manager owns personal packages, preferences, SSH client rules, GPG
  options, identity selection and runtime key loading. Use a distinct SSH
  identity per host. Share system packages and rebuild the root flake, not
  individual profiles. Keep editable extensions outside immutable packages.
- Prefer small, explicitly imported .nix modules and structured options.
  When native files are necessary, load them from home-manager/configs/<app>/
  at evaluation time. Do not embed raw configs in Nix or patch examples in shell.
- If no suitable solution exists, build a small, tested, low-maintenance tool
  for the agreed use case. Reuse established security libraries and providers.
  Keep independent flakes in separate ignored checkouts with their own Git
  history and locks. Pin published revisions, never local absolute paths.

## Consent and recovery

- Before each change to user experience, including temporary tests, inspect
  current behavior and offer 2-3 feasible choices. Recommend one, explain
  tradeoffs and wait for explicit approval. This includes defaults, apps,
  input, appearance, prompts, autostart, networking and agent permissions.
- Ask again for changed scope or fallbacks. Plans and silence are not consent.
  Continue independent work and read-only inspection. Record decisions,
  verify outcomes with the user and explain how to undo changes.
- Ask before privileged actions, activation, reboot or disruption. Preserve
  connectivity, including daemon proxies, and provide a rollback command.
  Apply the same rules to delegated agents.

## Credentials

- Prefer Secure Enclave backing only after verifying per-user isolation,
  credential support and independent recovery. Approve Touch ID separately
  for each consumer. Never enroll on activation, assume pinentry can release
  a password after a biometric match or remove password fallback.
- Keep private keys, passwords, tokens and subscription URLs out of Git,
  the Nix store, command arguments, logs and chat. Use an approved vault or
  restricted runtime files. Keep sessions and mutable state outside the store.
- For service secrets use sops-nix and age with independent host and offline
  recovery identities. Track only public recipients, declarations and agreed
  ciphertext. Unattended activation must not depend on interactive unlock.

## Git and verification

- Check root, branch, status and history before editing. Respect nested repos,
  existing edits and staging. Avoid unrelated input or lock changes.
- Work in dependency order. Stage only one reversible unit, review its diff,
  run focused checks and use Conventional Commits. Commits stay local.
  Get explicit permission before pushing or rewriting history.
- Test affected outputs. Report commits by repository, remaining issues and
  which checks passed: evaluation, build, activation and runtime.
