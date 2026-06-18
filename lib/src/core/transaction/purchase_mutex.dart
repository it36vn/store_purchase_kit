class PurchaseMutex {
  PurchaseMutex._();

  static final PurchaseMutex instance = PurchaseMutex._();

  bool _locked = false;

  bool get isLocked {
    return _locked;
  }

  bool lock() {
    if (_locked) {
      return false;
    }

    _locked = true;

    return true;
  }

  void unlock() {
    _locked = false;
  }
}
