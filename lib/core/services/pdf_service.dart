import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import '../../features/medicine_scanner/domain/models/medicine_models.dart';
import '../../features/symptom_ai/domain/models/symptom_models.dart';
import '../../features/cost_estimation/domain/models/cost_models.dart';

class PdfService {
  static Future<File> generateCostReport(EstimationResult estimate) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader('Healthcare Cost Estimation Report'),
              pw.SizedBox(height: 20),
              
              _buildSectionTitle('Summary'),
              _buildInfoRow('Condition', estimate.condition),
              _buildInfoRow('City', estimate.city),
              _buildInfoRow('Hospital Type', estimate.hospitalType),
              
              pw.SizedBox(height: 20),
              _buildSectionTitle('Cost Breakdown'),
              _buildInfoRow('Consultation', 'Rs. ${estimate.consultation}'),
              _buildInfoRow('Diagnostic Tests', 'Rs. ${estimate.tests}'),
              _buildInfoRow('Medicines', 'Rs. ${estimate.medicines}'),
              _buildInfoRow('Treatment/Surgery', 'Rs. ${estimate.treatment}'),
              pw.Divider(),
              _buildInfoRow('Total Estimated Cost', 'Rs. ${estimate.total}'),
              
              if (estimate.recommendedTests.isNotEmpty) ...[
                pw.SizedBox(height: 20),
                _buildSectionTitle('Recommended Tests'),
                pw.Bullet(text: estimate.recommendedTests.join(', ')),
              ],

              pw.Spacer(),
              _buildFooter(),
            ],
          );
        },
      ),
    );

    return _saveDocument(name: 'cost_estimate_${DateTime.now().millisecondsSinceEpoch}.pdf', pdf: pdf);
  }

  static Future<File> generateMedicineReport(Medicine medicine) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader('Medicine Identification Report'),
              pw.SizedBox(height: 20),
              _buildSectionTitle('Brand Information'),
              _buildInfoRow('Brand Name', medicine.brandName),
              _buildInfoRow('Generic Name', medicine.genericName),
              _buildInfoRow('Manufacturer', medicine.manufacturer),
              _buildInfoRow('MRP', 'Rs. ${medicine.pricePerStrip ?? medicine.price}'),
              
              pw.SizedBox(height: 20),
              _buildSectionTitle('Medical Details'),
              _buildInfoRow('Category', medicine.category),
              _buildInfoRow('Dosage Form', medicine.dosageForm),
              _buildInfoRow('Usage', medicine.usage),
              
              pw.SizedBox(height: 20),
              _buildSectionTitle('Uses'),
              pw.Bullet(text: medicine.uses.join(', ')),
              
              pw.SizedBox(height: 20),
              _buildSectionTitle('Side Effects'),
              pw.Bullet(text: medicine.sideEffects.join(', ')),

              pw.Spacer(),
              _buildFooter(),
            ],
          );
        },
      ),
    );

    return _saveDocument(name: 'medicine_${medicine.brandName.replaceAll(' ', '_')}.pdf', pdf: pdf);
  }

  static Future<File> generateSymptomReport(List<Symptom> symptoms, List<PredictedCondition> predictions) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader('Symptom AI Analysis Report'),
              pw.SizedBox(height: 20),
              
              _buildSectionTitle('Reported Symptoms'),
              ...symptoms.map((s) => _buildInfoRow(s.name, '${s.severity} (${s.duration ?? 'N/A'})')),
              
              pw.SizedBox(height: 20),
              _buildSectionTitle('AI Predictions'),
              ...predictions.map((p) => pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 10),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(p.name, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                    pw.Text('Confidence: ${(p.probability * 100).toStringAsFixed(1)}%'),
                    pw.Text('Description: ${p.description}'),
                    pw.Text('Specialist: ${p.recommendedSpecialist}'),
                  ],
                ),
              )),

              pw.Spacer(),
              _buildFooter(),
            ],
          );
        },
      ),
    );

    return _saveDocument(name: 'symptom_analysis_${DateTime.now().millisecondsSinceEpoch}.pdf', pdf: pdf);
  }

  static pw.Widget _buildHeader(String title) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('MediBudget', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
            pw.Text(title, style: pw.TextStyle(fontSize: 14, color: PdfColors.grey700)),
          ],
        ),
        pw.Text('Date: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}'),
      ],
    );
  }

  static pw.Widget _buildSectionTitle(String title) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: const pw.BoxDecoration(color: PdfColors.blue100),
      width: double.infinity,
      child: pw.Text(title, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14, color: PdfColors.blue900)),
    );
  }

  static pw.Widget _buildInfoRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(width: 120, child: pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
          pw.Expanded(child: pw.Text(value)),
        ],
      ),
    );
  }

  static pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.Divider(),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('Generated by MediBudget AI Health Assistant', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
            pw.Text('This is not a medical prescription.', style: const pw.TextStyle(fontSize: 10, color: PdfColors.red600)),
          ],
        ),
      ],
    );
  }

  static Future<File> _saveDocument({required String name, required pw.Document pdf}) async {
    final bytes = await pdf.save();
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$name');
    await file.writeAsBytes(bytes);
    return file;
  }
}
