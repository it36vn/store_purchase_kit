import '../../model/purchase_status.dart';

class TransactionStateMachine {
  PurchaseStatus _state = PurchaseStatus.idle;

  PurchaseStatus get state {
    return _state;
  }

  bool move(PurchaseStatus next) {
    switch (_state) {
      case PurchaseStatus.idle:
        if (next == PurchaseStatus.loading) {
          _state = next;
          return true;
        }
        break;

      case PurchaseStatus.loading:
        if (next == PurchaseStatus.pending) {
          _state = next;
          return true;
        }
        break;

      case PurchaseStatus.pending:
        if (next == PurchaseStatus.purchasing) {
          _state = next;
          return true;
        }
        break;

      case PurchaseStatus.purchasing:
        if (next == PurchaseStatus.purchased || next == PurchaseStatus.failed) {
          _state = next;
          return true;
        }
        break;

      case PurchaseStatus.purchased:
        if (next == PurchaseStatus.verifying) {
          _state = next;
          return true;
        }
        break;

      case PurchaseStatus.verifying:
        if (next == PurchaseStatus.completed || next == PurchaseStatus.failed) {
          _state = next;
          return true;
        }
        break;

      default:
        break;
    }

    return false;
  }
}
