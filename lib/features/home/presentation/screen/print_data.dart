import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/material.dart';
import 'package:test_app/features/home/presentation/data/db_handler.dart';
import 'package:test_app/core/services/printer_service.dart';

class PrintData {
  static Future<void> printDataDetails(BuildContext context) async {
    final printerService = PrinterService();
    if (!printerService.isConnected || printerService.printer == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Printer is not connected. Please connect first.")),
        );
      }
      return;
    }

    try {
      final dataList = await DbHandler().readData();
      final printer = printerService.printer!;

      printer.text(
        'DATA DETAILS',
        styles: const PosStyles(
          align: PosAlign.center,
          bold: true,
          height: PosTextSize.size2,
          width: PosTextSize.size2,
        ),
        linesAfter: 1,
      );

      printer.hr();

      printer.row([
        PosColumn(text: 'ID', width: 2, styles: const PosStyles(bold: true, align: PosAlign.center)),
        PosColumn(text: 'NAME', width: 7, styles: const PosStyles(bold: true, align: PosAlign.center)),
        PosColumn(text: 'AGE', width: 3, styles: const PosStyles(bold: true, align: PosAlign.center)),
      ]);

      printer.hr();

      for (var data in dataList) {
        printer.row([
          PosColumn(text: data['id']?.toString() ?? "", width: 2, styles: const PosStyles(align: PosAlign.center)),
          PosColumn(text: data['name']?.toString() ?? "", width: 7, styles: const PosStyles(align: PosAlign.center)),
          PosColumn(text: data['age']?.toString() ?? "", width: 3, styles: const PosStyles(align: PosAlign.center)),
        ]);
      }

      printer.hr();
      printer.feed(2);
      printer.cut();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Printed successfully!")),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Exception: $e")),
        );
      }
    }
  }
}