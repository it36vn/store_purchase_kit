import 'dart:async';
import '../../../core/channel/store_channel.dart';
import '../../../core/constants/method_constant.dart';

class StoreNativeBridge {
  final StoreChannel _channel = StoreChannel.instance;

  Future<void> initialize() async {
    await _channel.methodChannel.invokeMethod(MethodConstant.initialize);
  }

  Future<void> purchase(Map<String, dynamic> args) async {
    await _channel.methodChannel.invokeMethod(MethodConstant.purchase, args);
  }

  Future<void> restore() async {
    await _channel.methodChannel.invokeMethod(MethodConstant.restore);
  }

  Future<dynamic> getPurchases() async {
    final result = await _channel.methodChannel.invokeMethod(
      MethodConstant.getPurchases,
    );

    return result ?? [];
  }

  Stream<dynamic> purchaseStream() {
    return _channel.purchaseStream();
  }

  Future<void> acknowledge(String token) async {
    await _channel.methodChannel.invokeMethod(MethodConstant.acknowledge, {
      "token": token,
    });
  }

  Future<void> consume(String token) async {
    await _channel.methodChannel.invokeMethod(MethodConstant.consume, {
      "token": token,
    });
  }

  Future<void> finishPurchase(String transactionId) async {
    await _channel.methodChannel.invokeMethod(MethodConstant.finishPurchase, {
      "transactionId": transactionId,
    });
  }
}
