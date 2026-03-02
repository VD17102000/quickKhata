import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/sale_model.dart';
import '../utils/database_service.dart';
import '../controllers/setup_controller.dart';

class ReportsController extends GetxController {
  final fromDate = Rx<DateTime>(DateTime.now().subtract(const Duration(days: 7)));
  final toDate = Rx<DateTime>(DateTime.now());
  final sales = <Sale>[].obs;
  final isLoading = false.obs;
  final selectedExportType = 'pdf'.obs;

  double get totalSales => sales.fold(0.0, (s, sale) => s + sale.totalAmount);
  double get cashSales => sales.where((s) => s.paymentMethod == 'cash').fold(0.0, (s, sale) => s + sale.totalAmount);
  double get onlineSales => sales.where((s) => s.paymentMethod == 'online').fold(0.0, (s, sale) => s + sale.totalAmount);

  @override
  void onInit() {
    super.onInit();
    loadSales();
  }

  Future<void> loadSales() async {
    isLoading.value = true;
    try {
      final start = DateTime(fromDate.value.year, fromDate.value.month, fromDate.value.day);
      final end = DateTime(toDate.value.year, toDate.value.month, toDate.value.day, 23, 59, 59);
      final result = await DatabaseService.instance.getSalesByDateRange(start, end);

      // Load sale items for each
      for (var sale in result) {
        await sale.saleItems.load();
      }
      sales.value = result;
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
      await loadSales();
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
      await loadSales();
    }
  }

  Future<void> exportPDF() async {
    final pdf = pw.Document();
    final restaurantName = SetupController.restaurantName;
    final fmt = DateFormat('dd MMM yyyy');
    final numFmt = NumberFormat('#,##0.00');

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (context) => [
        pw.Header(
          level: 0,
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
                pw.Text(restaurantName, style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                pw.Text('Sales Report', style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey600)),
                pw.Text('${fmt.format(fromDate.value)} - ${fmt.format(toDate.value)}',
                    style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey600)),
              ]),
            ],
          ),
        ),
        pw.SizedBox(height: 20),
        pw.Row(children: [
          _buildPdfSummaryBox('Total Sales', '₹${numFmt.format(totalSales)}'),
          pw.SizedBox(width: 10),
          _buildPdfSummaryBox('Total Orders', '${sales.length}'),
          pw.SizedBox(width: 10),
          _buildPdfSummaryBox('Cash', '₹${numFmt.format(cashSales)}'),
          pw.SizedBox(width: 10),
          _buildPdfSummaryBox('Online', '₹${numFmt.format(onlineSales)}'),
        ]),
        pw.SizedBox(height: 20),
        pw.Text('Sale Details', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        pw.Table.fromTextArray(
          headers: ['Date', 'Items', 'Payment', 'Amount'],
          data: sales.map((s) {
            final items = s.saleItems.map((i) => '${i.itemName} x${i.qty}').join(', ');
            return [
              DateFormat('dd/MM/yy HH:mm').format(s.createdAt),
              items.length > 40 ? '${items.substring(0, 40)}...' : items,
              s.paymentMethod.toUpperCase(),
              '₹${numFmt.format(s.totalAmount)}',
            ];
          }).toList(),
          headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey700),
          cellAlignments: {3: pw.Alignment.centerRight},
          rowDecoration: const pw.BoxDecoration(
            border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300)),
          ),
        ),
      ],
    ));

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'quickkhata_report_${DateFormat('yyyy_MM_dd').format(DateTime.now())}.pdf',
    );
  }

  pw.Widget _buildPdfSummaryBox(String label, String value) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfColors.grey300),
          borderRadius: pw.BorderRadius.circular(8),
        ),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
          pw.Text(value, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
        ]),
      ),
    );
  }
}
