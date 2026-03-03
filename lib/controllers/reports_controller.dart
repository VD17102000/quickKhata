import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../models/sale_model.dart';
import '../utils/database_service.dart';
import '../controllers/setup_controller.dart';

class ReportsController extends GetxController {
  final fromDate =
      Rx<DateTime>(DateTime.now().subtract(const Duration(days: 7)));
  final toDate = Rx<DateTime>(DateTime.now());
  final sales = <Sale>[].obs;
  final isLoading = false.obs;
  final isExporting = false.obs;

  double get totalSales => sales.fold(0.0, (s, sale) => s + sale.totalAmount);
  double get cashSales => sales
      .where((s) => s.paymentMethod == 'cash')
      .fold(0.0, (s, sale) => s + sale.totalAmount);
  double get onlineSales => sales
      .where((s) => s.paymentMethod == 'online')
      .fold(0.0, (s, sale) => s + sale.totalAmount);

  @override
  void onInit() {
    super.onInit();
    loadSales();
  }

  void loadSales() {
    isLoading.value = true;
    try {
      final start = DateTime(
          fromDate.value.year, fromDate.value.month, fromDate.value.day);
      final end = DateTime(
          toDate.value.year, toDate.value.month, toDate.value.day, 23, 59, 59);
      sales.value = DatabaseService.instance.getSalesByDateRange(start, end);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> selectFromDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: fromDate.value,
      firstDate: DateTime(2020),
      lastDate: toDate.value,
    );
    if (picked != null) {
      fromDate.value = picked;
      loadSales();
    }
  }

  Future<void> selectToDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: toDate.value,
      firstDate: fromDate.value,
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      toDate.value = picked;
      loadSales();
    }
  }

  Future<void> exportPDF() async {
    if (sales.isEmpty) {
      Get.snackbar('No Data', 'No sales found for this date range',
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    isExporting.value = true;
    try {
      final pdf = pw.Document();
      final restaurantName = SetupController.restaurantName;
      final fmt = DateFormat('dd MMM yyyy');
      final numFmt = NumberFormat('#,##0.00');

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (context) => [
            // ── Header ──────────────────────────────────────
            pw.Container(
              padding: const pw.EdgeInsets.only(bottom: 16),
              decoration: const pw.BoxDecoration(
                border:
                    pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(restaurantName,
                            style: pw.TextStyle(
                                fontSize: 22, fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 4),
                        pw.Text('Sales Report',
                            style: const pw.TextStyle(
                                fontSize: 14, color: PdfColors.grey600)),
                        pw.Text(
                            '${fmt.format(fromDate.value)} — ${fmt.format(toDate.value)}',
                            style: const pw.TextStyle(
                                fontSize: 11, color: PdfColors.grey500)),
                      ]),
                  pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text('QuickKhata',
                            style: pw.TextStyle(
                                fontSize: 13,
                                fontWeight: pw.FontWeight.bold,
                                color: PdfColors.orange700)),
                        pw.Text('Manage Your Sales',
                            style: const pw.TextStyle(
                                fontSize: 9, color: PdfColors.grey500)),
                      ]),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // ── Summary boxes ────────────────────────────────
            pw.Row(children: [
              _pdfBox('Total Sales', 'Rs.${numFmt.format(totalSales)}',
                  PdfColors.orange50, PdfColors.orange700),
              pw.SizedBox(width: 8),
              _pdfBox('Total Orders', '${sales.length}', PdfColors.blue50,
                  PdfColors.blue700),
              pw.SizedBox(width: 8),
              _pdfBox('Cash', 'Rs.${numFmt.format(cashSales)}',
                  PdfColors.green50, PdfColors.green700),
              pw.SizedBox(width: 8),
              _pdfBox('Online', 'Rs.${numFmt.format(onlineSales)}',
                  PdfColors.purple50, PdfColors.purple700),
            ]),
            pw.SizedBox(height: 24),

            // ── Table ────────────────────────────────────────
            pw.Text('Transaction Details',
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Table.fromTextArray(
              headers: ['Date & Time', 'Items', 'Payment', 'Amount'],
              data: sales.map((s) {
                final itemStr =
                    s.items.map((i) => '${i.itemName} x${i.qty}').join(', ');
                return [
                  DateFormat('dd/MM/yy hh:mm a').format(s.createdAt),
                  itemStr.length > 38
                      ? '${itemStr.substring(0, 38)}...'
                      : itemStr,
                  s.paymentMethod.toUpperCase(),
                  'Rs.${numFmt.format(s.totalAmount)}',
                ];
              }).toList(),
              headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration:
                  const pw.BoxDecoration(color: PdfColors.blueGrey800),
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                3: pw.Alignment.centerRight
              },
              rowDecoration: const pw.BoxDecoration(
                  border: pw.Border(
                      bottom: pw.BorderSide(color: PdfColors.grey200))),
              oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey50),
              cellStyle: const pw.TextStyle(fontSize: 10),
              headerHeight: 28,
              cellHeight: 32,
            ),
            pw.SizedBox(height: 24),

            // ── Footer ───────────────────────────────────────
            pw.Divider(color: PdfColors.grey300),
            pw.SizedBox(height: 8),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                    'Generated: ${DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now())}',
                    style: const pw.TextStyle(
                        fontSize: 9, color: PdfColors.grey500)),
                pw.Text('QuickKhata — Manage Your Sales',
                    style: const pw.TextStyle(
                        fontSize: 9, color: PdfColors.grey500)),
              ],
            ),
          ],
        ),
      );

      // Save to file and share (no printing package needed)
      final dir = await getApplicationDocumentsDirectory();
      final fileName =
          'quickkhata_${DateFormat('yyyy_MM_dd').format(DateTime.now())}.pdf';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(await pdf.save());

      await Share.shareXFiles(
        [XFile(file.path, mimeType: 'application/pdf')],
        subject: '$restaurantName — Sales Report',
      );
    } catch (e) {
      Get.snackbar('Export Failed', 'Error: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    } finally {
      isExporting.value = false;
    }
  }

  pw.Widget _pdfBox(
      String label, String value, PdfColor bgColor, PdfColor textColor) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          color: bgColor,
          border: pw.Border.all(color: PdfColors.grey200),
          borderRadius: pw.BorderRadius.circular(6),
        ),
        child: pw
            .Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text(label,
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600)),
          pw.SizedBox(height: 3),
          pw.Text(value,
              style: pw.TextStyle(
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                  color: textColor)),
        ]),
      ),
    );
  }
}
