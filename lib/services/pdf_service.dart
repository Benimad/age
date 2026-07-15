import 'dart:io';
import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:smartage/models/calculation_result.dart';

class PdfService {
  /// Share a calculation result as a nicely formatted text summary.
  static Future<void> shareResult(CalculationResult result) async {
    final dateFmt = DateFormat('MMMM d, yyyy');
    final numFmt = NumberFormat.decimalPattern();
    final name = result.name?.isNotEmpty == true ? result.name! : null;

    final text = '''
✨ ${name != null ? "$name's Age" : 'Age Calculation'} — Smart Age

🎂 Born: ${dateFmt.format(result.dateOfBirth)}
⏳ Age: ${result.years} years, ${result.months} months, ${result.days} days

📊 That's also:
• ${numFmt.format(result.years * 12 + result.months)} months
• ${numFmt.format(result.weeks)} weeks
• ${numFmt.format(result.hours)} hours

🎉 Next birthday: ${dateFmt.format(result.nextBirthday)}
⭐ Zodiac: ${result.zodiacSign} · Chinese zodiac: ${result.chineseZodiac}
💎 Birthstone: ${result.birthstone} · Flower: ${result.birthFlower}

Calculated with Smart Age — age calculator & birthday tracker.
''';

    await Share.share(text.trim());
  }

  /// Legacy PDF generation (currently disabled — pdf package not bundled).
  static Future<Uint8List> generatePdf(CalculationResult result) async {
    return Uint8List(0);
  }

  /// Share PDF
  static Future<void> sharePdf(Uint8List pdfBytes, String fileName) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName.pdf');
    await file.writeAsBytes(pdfBytes);
    await Share.shareXFiles([XFile(file.path)],
        text: 'Age Calculation Report');
  }

  /// Print PDF
  static Future<void> printPdf(Uint8List pdfBytes) async {
    // PDF printing disabled
  }
}
