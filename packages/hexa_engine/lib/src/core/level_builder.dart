/// Builder contract for assembling variant-specific game setups from parsed
/// configuration without coupling callers to concrete setup internals.
abstract interface class ILevelBuilder<TSetup> {
  /// Produces the assembled setup instance.
  TSetup build();
}
