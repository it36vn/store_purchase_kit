enum PurchaseErrorCode {
  success,

  unknown,

  timeout,

  network,

  cancelled,

  pending,

  verificationFailed,

  receiptInvalid,

  signatureInvalid,

  itemUnavailable,

  alreadyOwned,

  consumeFailed,

  acknowledgeFailed,

  restoreFailed,

  sandboxConfigMissing,

  environmentMismatch,

  storeInternalError,

  billingUnavailable,

  developerError,
}
