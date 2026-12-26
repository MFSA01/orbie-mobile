/// Empat hasil fixture dan satu respons batas kemampuan (MVP-D08).
enum ValidationOutcome {
  supported('SUPPORTED BY THIS REFERENCE FIXTURE'),
  notRepresented('NOT REPRESENTED BY THIS FIXTURE'),
  insufficientInformation('INSUFFICIENT INFORMATION'),
  knownMismatch('KNOWN MISMATCH UNDER FIXTURE RULES'),

  /// Batas kemampuan aplikasi, bukan status kecocokan kelima.
  notSupportedByDemonstrator('NOT SUPPORTED BY THIS DEMONSTRATOR');

  const ValidationOutcome(this.code);

  final String code;
}

enum RejectionReason {
  slotsFull,
  chainTooShort,
  structuralPart,
  invalidChoice,
  restoreMismatch,
}

class Rejection {
  const Rejection(
    this.reason,
    this.outcome, {
    this.capacity = 0,
    this.used = 0,
  });

  final RejectionReason reason;
  final ValidationOutcome outcome;
  final int capacity;
  final int used;
}
