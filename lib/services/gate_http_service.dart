/// Result of a gate HTTP operation.
class GateHttpResult {
  final bool success;
  final String? error;

  const GateHttpResult({
    required this.success,
    this.error,
  });
}

/// Abstract service for HTTP operations to open the gate.
abstract class GateHttpService {
  /// Attempts to open the gate via HTTP request.
  /// Returns a result indicating success or failure with error message.
  Future<GateHttpResult> openGate();
}


