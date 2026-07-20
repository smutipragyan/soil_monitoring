import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

typedef OnMessageCallback = void Function(Map<String, dynamic> data);

class MqttService {
  static final MqttService _instance = MqttService._internal();

  factory MqttService() {
    return _instance;
  }

  MqttService._internal();

  late MqttServerClient client;
  bool isConnected = false;
  int messageCount = 0;
  final List<OnMessageCallback> _callbacks = [];

  final String brokerHost = 'broker.hivemq.com';
  final int brokerPort = 8884;
  final String topicSub = 'agro/sensor';
  final String topicPub = 'agro/control';
  late String clientId;

  Future<void> connect() async {
    if (isConnected) return;

    clientId = 'agrosphere_flutter_${DateTime.now().millisecondsSinceEpoch}';
    client = MqttServerClient(brokerHost, clientId);
    client.port = brokerPort;
    client.secure = true;
    client.onConnected = _onConnected;
    client.onDisconnected = _onDisconnected;
    client.onSubscribed = _onSubscribed;
    client.pongCallback = _onPong;

    final connMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .will()
        .withWillTopic('agro/status')
        .withWillMessage('Offline')
        .startClean()
        .withWillQos(MqttQos.atLeastOnce);

    client.connectionMessage = connMessage;

    try {
      await client.connect();
    } catch (e) {
      debugPrint('MQTT Connection error: $e');
      client.disconnect();
      rethrow;
    }

    client.updates!.listen(_onMessageReceived);
  }

  void _onConnected() {
    debugPrint('[MQTT] Connected');
    isConnected = true;
    client.subscribe(topicSub, MqttQos.atLeastOnce);
  }

  void _onDisconnected() {
    debugPrint('[MQTT] Disconnected');
    isConnected = false;
  }

  void _onSubscribed(String topic) {
    debugPrint('[MQTT] Subscribed to $topic');
  }

  void _onPong() {
    debugPrint('[MQTT] Pong');
  }

  void _onMessageReceived(List<MqttReceivedMessage<MqttMessage>> messages) {
    for (final message in messages) {
      final topic = message.topic;
      final recMess = message.payload as MqttPublishMessage;
      final payload = MqttPublishPayload.bytesToStringAsString(
        recMess.payload.message,
      );

      debugPrint('[MQTT] Message on $topic: $payload');
      messageCount++;

      try {
        final data = jsonDecode(payload) as Map<String, dynamic>;
        for (final callback in _callbacks) {
          callback(data);
        }
      } catch (e) {
        debugPrint('[MQTT] JSON decode error: $e');
      }
    }
  }

  void subscribe(OnMessageCallback callback) {
    if (!_callbacks.contains(callback)) {
      _callbacks.add(callback);
    }
  }

  void unsubscribe(OnMessageCallback callback) {
    _callbacks.remove(callback);
  }

  void publish(Map<String, dynamic> payload) {
    if (!isConnected) {
      debugPrint('MQTT not connected');
      return;
    }

    final builder = MqttClientPayloadBuilder()..addString(jsonEncode(payload));
    client.publishMessage(topicPub, MqttQos.atLeastOnce, builder.payload!);
    debugPrint('[MQTT] Published: $payload');
  }

  void disconnect() {
    if (isConnected) {
      client.disconnect();
      isConnected = false;
      debugPrint('[MQTT] Disconnected');
    }
  }
}
