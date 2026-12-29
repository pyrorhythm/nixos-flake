{
  # Aurora owns SEP readiness, PAM integration and the patched fprintd assertion.
  aurora.sep = {
    requirePasswordAfterBoot = true;
    greeterFingerprint.enable = false;
  };
}
