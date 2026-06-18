import 'dart:async';

import 'package:flutter/services.dart';

import '../constants/channel_constant.dart';

class StoreChannel {
  StoreChannel._();

  static final StoreChannel instance = StoreChannel._();

  final MethodChannel methodChannel = const MethodChannel(
    ChannelConstant.methodChannel,
  );

  final EventChannel eventChannel = const EventChannel(
    ChannelConstant.eventChannel,
  );

  Stream<dynamic> purchaseStream() {
    return eventChannel.receiveBroadcastStream();
  }
}
