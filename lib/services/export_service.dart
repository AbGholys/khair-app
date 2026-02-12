
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';

enum ExportType { excel, pdf }

class ExportService {

  static Future<void> createExcelReport(List<Map<String, dynamic>> records) async {
    final excel = Excel.createExcel();
    final sheet = excel[excel.getDefaultSheet()!];

    // Headers
    sheet.appendRow([
      TextCellValue('المستفيد'),
      TextCellValue('الكمية (كيس)'),
      TextCellValue('تاريخ الصرف'),
    ]);

    // Rows
    for (final record in records) {
      sheet.appendRow([
        TextCellValue(record['beneficiaryName'].toString()),
        IntCellValue(record['quantity'] as int),
        TextCellValue(DateFormat('yyyy-MM-dd').format(DateTime.parse(record['distributedAt']))),
      ]);
    }

    // Saving the file
    final directory = await getApplicationDocumentsDirectory();
    final path = '${directory.path}/Khair_Report_${DateTime.now().toIso8601String()}.xlsx';
    final fileBytes = excel.save();
    if (fileBytes != null) {
      File(path)
        ..createSync(recursive: true)
        ..writeAsBytesSync(fileBytes);
    }
  }

  static Future<void> createPdfReport(List<Map<String, dynamic>> records) async {
    final pdf = pw.Document();

    // Load the Arabic font
    final fontData = await rootBundle.load("assets/fonts/Tajawal-Regular.ttf");
    final ttf = pw.Font.ttf(fontData);

    // Calculate totals
    final totalRecords = records.length;
    final totalQuantity = records.fold<int>(0, (sum, record) => sum + (record['quantity'] as int));

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: ttf, bold: ttf, italic: ttf, boldItalic: ttf),
        header: (pw.Context context) {
           return pw.Container(
              alignment: pw.Alignment.centerRight,
              margin: const pw.EdgeInsets.only(bottom: 20.0),
              child: pw.Text('تقرير الصرف', textDirection: pw.TextDirection.rtl, style: pw.Theme.of(context).defaultTextStyle.copyWith(fontSize: 24)));
        },
        footer: (pw.Context context) {
          return pw.Container(
            alignment: pw.Alignment.center,
            margin: const pw.EdgeInsets.only(top: 10.0),
            child: pw.Text('صفحة ${context.pageNumber} من ${context.pagesCount}', textDirection: pw.TextDirection.rtl)
          );
        },
        build: (pw.Context context) => [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                 pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                  children: [
                    pw.Text('إجمالي السجلات: $totalRecords'),
                    pw.Text('إجمالي الكمية: $totalQuantity'),
                  ]
                ),
                pw.SizedBox(height: 20),
                pw.TableHelper.fromTextArray(
                  headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  cellAlignment: pw.Alignment.center,
                  headerAlignment: pw.Alignment.center,
                  headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
                  data: <List<String>>[
                    <String>['تاريخ الصرف', 'الكمية', 'اسم المستفيد'], 
                    ...records.map((rec) => [
                          DateFormat('yyyy-MM-dd').format(DateTime.parse(rec['distributedAt'])),
                          rec['quantity'].toString(),
                          rec['beneficiaryName'].toString(),
                        ])
                  ],
                ),
              ]
            )
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }
}
