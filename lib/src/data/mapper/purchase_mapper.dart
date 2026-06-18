import '../../../store_purchase_kit.dart';
import '../../domain/entities/purchase_order.dart';
import '../dto/purchase_dto.dart';

class PurchaseMapper {
  static PurchaseResult toEntity(PurchaseDto dto) {
    return PurchaseResult(
      transactionId: dto.transactionId,
      originalTransactionId: null,
      orderId: dto.orderId,
      userId: dto.userId,
      productId: dto.productId,
      purchaseToken: dto.purchaseToken,
      receipt: dto.receipt,
      signature: dto.signature,
      platform: dto.platform,
      environment: dto.environment == "sandbox"
          ? PurchaseEnvironment.sandbox
          : PurchaseEnvironment.production,
      status: PurchaseStatus.values.firstWhere(
        (e) => e.name == dto.status,
        orElse: () => PurchaseStatus.failed,
      ),
      purchaseTime: DateTime.fromMillisecondsSinceEpoch(dto.purchaseTime),
    );
  }

  static PurchaseDto fromOrder(
    PurchaseOrder order,
    String transactionId,
    String token,
    String receipt,
    String signature,
    String platform,
  ) {
    return PurchaseDto(
      transactionId: transactionId,
      orderId: order.orderId,
      userId: order.userId,
      productId: order.productId,
      purchaseToken: token,
      receipt: receipt,
      signature: signature,
      platform: platform,
      environment: "production",
      status: "purchased",
      purchaseTime: DateTime.now().millisecondsSinceEpoch,
    );
  }
}
