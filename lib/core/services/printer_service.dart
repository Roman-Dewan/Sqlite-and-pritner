import 'package:esc_pos_printer_plus/esc_pos_printer_plus.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/material.dart';

class PrinterService extends ChangeNotifier {
  static final PrinterService _instance = PrinterService._internal();

  factory PrinterService() {
    return _instance;
  }

  PrinterService._internal();

  NetworkPrinter? _printer;
  bool _isConnected = false;
  bool _isConnecting = false;
  String _ipAddress = '';

  NetworkPrinter? get printer => _printer;
  bool get isConnected => _isConnected;
  bool get isConnecting => _isConnecting;
  String get ipAddress => _ipAddress;

  Future<String?> connect(String ip) async {
    _ipAddress = ip;
    _isConnecting = true;
    notifyListeners();

    try {
      final profile = await CapabilityProfile.load();
      final printer = NetworkPrinter(PaperSize.mm80, profile);
      final res = await printer.connect(ip, port: 9100);

      if (res == PosPrintResult.success) {
        _printer = printer;
        _isConnected = true;
        _isConnecting = false;
        notifyListeners();
        return null; // Success
      } else {
        _isConnecting = false;
        notifyListeners();
        return res.msg; // Error message
      }
    } catch (e) {
      _isConnecting = false;
      notifyListeners();
      return e.toString();
    }
  }

  void disconnect() {
    if (_printer != null) {
      _printer!.disconnect();
      _printer = null;
    }
    _isConnected = false;
    notifyListeners();
  }
}
