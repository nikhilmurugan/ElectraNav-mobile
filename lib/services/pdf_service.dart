import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../models/trip_plan_model.dart';

class PdfService {
  PdfService._();

  static Future<void> generateTripReport(
    BuildContext context,
    TripPlanResponse result,
  ) async {
    try {
      final pdf = pw.Document();

      final route = result.recommendedRoute;

      final logoBytes =
          (await rootBundle.load('assets/images/logo.png'))
              .buffer
              .asUint8List();

      final logo = pw.MemoryImage(logoBytes);

      final now = DateTime.now();

      final date =
          "${now.day.toString().padLeft(2, '0')}/"
          "${now.month.toString().padLeft(2, '0')}/"
          "${now.year}";

      final time =
          "${now.hour.toString().padLeft(2, '0')}:"
          "${now.minute.toString().padLeft(2, '0')}";

      String recommendation;

      if (route.remainingBattery >= 60 &&
          route.riskScore < 3 &&
          route.chargingStops == 0) {
        recommendation = "Excellent route. No charging required.";
      } else if (route.remainingBattery >= 40) {
        recommendation = "Recommended route with comfortable battery margin.";
      } else if (route.chargingStops > 0 &&
          route.remainingBattery >= 20) {
        recommendation =
            "Charging stop(s) recommended for safe completion.";
      } else {
        recommendation =
            "Battery critically low. Charge immediately before travel.";
      }

      pdf.addPage(
        pw.MultiPage(
          margin: const pw.EdgeInsets.all(30),
    
            build: (context) => [

            // Header
            pw.Container(
              padding: const pw.EdgeInsets.all(18),
              decoration: pw.BoxDecoration(
                color: PdfColors.blue900,
                borderRadius: pw.BorderRadius.circular(12),
              ),
              child: pw.Row(
                children: [
                  pw.Container(
                    width: 55,
                    height: 55,
                    child: pw.Image(logo),
                  ),
                  pw.SizedBox(width: 15),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        "ElectraNav",
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        "Professional EV Trip Report",
                        style: const pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            pw.SizedBox(height: 25),

            pw.Text(
              "Trip Summary",
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue800,
              ),
            ),

            pw.Divider(),

            pw.SizedBox(height: 15),

            _infoRow("Start Location", "Generated from ElectraNav"),
            _infoRow("Destination", "Generated from ElectraNav"),
            _infoRow("Route Type", "Recommended"),

            pw.SizedBox(height: 20),

            pw.Table(
              border: pw.TableBorder.all(
                color: PdfColors.grey400,
              ),
              children: [

                _tableRow(
                  "Distance",
                  "${route.distanceKm.toStringAsFixed(2)} km",
                ),

                _tableRow(
                  "Estimated Time",
                  "${route.durationMin.toStringAsFixed(0)} mins",
                ),

                _tableRow(
                  "Energy Consumption",
                  "${route.energyKwh.toStringAsFixed(2)} kWh",
                ),

                _tableRow(
                  "Battery Remaining",
                  "${route.batteryLeftKwh.toStringAsFixed(1)} %",
                ),

                _tableRow(
                  "Charging Stops",
                  "${route.chargingStops}",
                ),

                _tableRow(
                  "Charging Cost",
                  "₹${route.chargingCost.toStringAsFixed(0)}",
                ),

                _tableRow(
                  "Risk Score",
                  route.riskScore.toStringAsFixed(2),
                ),

                _tableRow(
                  "Road Condition",
                  route.roadCondition,
                ),

              ],
            ),

            pw.SizedBox(height: 25),

            pw.Container(
              padding: const pw.EdgeInsets.all(15),
              decoration: pw.BoxDecoration(
                color: PdfColors.green50,
                borderRadius: pw.BorderRadius.circular(10),
                border: pw.Border.all(
                  color: PdfColors.green300,
                ),
              ),
              child: pw.Column(
                crossAxisAlignment:
                    pw.CrossAxisAlignment.start,
                children: [

                  pw.Text(
                    "AI Recommendation",
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 16,
                      color: PdfColors.green800,
                    ),
                  ),

                  pw.SizedBox(height: 8),

                  pw.Text(
                    recommendation,
                    style: const pw.TextStyle(
                      fontSize: 12,
                    ),
                  ),

                ],
              ),
            ),

            pw.SizedBox(height: 25),

            pw.Divider(),

            pw.SizedBox(height: 10),

            _infoRow("Generated Date", date),

            _infoRow("Generated Time", time),

            _infoRow("Version", "1.0"),

            pw.SizedBox(height: 15),

            pw.Center(
              child: pw.Text(
                "Generated by ElectraNav",
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue700,
                ),
              ),
            ),

            pw.SizedBox(height: 5),

            pw.Center(
              child: pw.Text(
                "© ElectraNav",
                style: const pw.TextStyle(
                  fontSize: 10,
                  color: PdfColors.grey700,
                ),
              ),
            ),
          ],
        ),
      );
            final bytes = await pdf.save();

      final directory = await getApplicationDocumentsDirectory();

      final file = File(
        "${directory.path}/ElectraNav_Trip_Report.pdf",
      );

      await file.writeAsBytes(bytes);

      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => bytes,
      );

      await Share.shareXFiles(
        [
          XFile(file.path),
        ],
        text: "ElectraNav Trip Report",
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Trip Report generated successfully.",
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Failed to generate PDF\n$e",
            ),
          ),
        );
      }
    }
  }

  static pw.Widget _infoRow(
    String title,
    String value,
  ) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 140,
            child: pw.Text(
              title,
              style: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(value),
          ),
        ],
      ),
    );
  }

  static pw.TableRow _tableRow(
    String title,
    String value,
  ) {
    return pw.TableRow(
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          color: PdfColors.grey200,
          child: pw.Text(
            title,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ),
        pw.Container(
          padding: const pw.EdgeInsets.all(10),
          child: pw.Text(value),
        ),
      ],
    );
  }
}