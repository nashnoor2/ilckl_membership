import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/date_format_utils.dart';
import '../../../shared/models/member_model.dart';

class MembershipCardService {
  static const _navy = PdfColor.fromInt(0xFF0F2C59);
  static const _navyDark = PdfColor.fromInt(0xFF0A1D3B);
  static const _teal = PdfColor.fromInt(0xFF00797C);
  static const _gold = PdfColor.fromInt(0xFFD4AF37);
  static const _muted = PdfColor.fromInt(0xFF475569);
  static const _border = PdfColor.fromInt(0xFFD8E0EA);

  Future<Uint8List> generateCardPdf(MemberModel member) async {
    final pdf = pw.Document();

    pw.MemoryImage? logoImage;
    try {
      final data = await rootBundle.load(AppConstants.logoAsset);
      logoImage = pw.MemoryImage(data.buffer.asUint8List());
    } catch (_) {}

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Center(
            child: pw.Container(
              width: 380,
              decoration: pw.BoxDecoration(
                color: PdfColors.white,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(16)),
                border: pw.Border.all(color: _navy, width: 1.5),
              ),
              child: pw.Column(
                mainAxisSize: pw.MainAxisSize.min,
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                children: [
                  // Header band
                  pw.Container(
                    padding: const pw.EdgeInsets.all(18),
                    decoration: const pw.BoxDecoration(
                      color: _navyDark,
                      borderRadius: pw.BorderRadius.vertical(
                        top: pw.Radius.circular(14),
                      ),
                    ),
                    child: pw.Column(
                      children: [
                        if (logoImage != null)
                          pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: const pw.BoxDecoration(
                              color: PdfColors.white,
                              borderRadius: pw.BorderRadius.all(
                                pw.Radius.circular(10),
                              ),
                            ),
                            child: pw.Image(logoImage, height: 42),
                          )
                        else
                          pw.Text(
                            AppConstants.orgShortName,
                            style: pw.TextStyle(
                              fontSize: 24,
                              fontWeight: pw.FontWeight.bold,
                              color: PdfColors.white,
                            ),
                          ),
                        pw.SizedBox(height: 8),
                        pw.Text(
                          'OFFICIAL DIGITAL MEMBERSHIP CARD',
                          style: pw.TextStyle(
                            fontSize: 9.5,
                            fontWeight: pw.FontWeight.bold,
                            color: _gold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Accent stripe
                  pw.Container(height: 4, color: _teal),

                  // Member info
                  pw.Padding(
                    padding: const pw.EdgeInsets.fromLTRB(22, 20, 22, 22),
                    child: pw.Column(
                      children: [
                        pw.Text(
                          member.displayNameWithTitle,
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                            fontSize: 16,
                            fontWeight: pw.FontWeight.bold,
                            color: _navyDark,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          member.membershipType ?? 'Ahli Biasa',
                          style: const pw.TextStyle(
                            fontSize: 11,
                            color: _muted,
                          ),
                        ),
                        pw.SizedBox(height: 16),
                        pw.Divider(color: _border, thickness: 0.8),
                        pw.SizedBox(height: 8),
                        _row(
                          'Membership No',
                          member.membershipNo ?? 'Pending Approval',
                        ),
                        _row('IC Number', member.icNumber ?? '-'),
                        _row('Email', member.email),
                        _row('OKU Category', member.okuCategory ?? '-'),
                        _row('Status', member.membershipStatus),
                        _row(
                          'Valid Until',
                          DateFormatUtils.formatDisplayDate(
                            member.expiryDate,
                            fallback: '-',
                          ),
                        ),
                        pw.SizedBox(height: 18),
                        pw.Container(
                          padding: const pw.EdgeInsets.all(10),
                          decoration: pw.BoxDecoration(
                            color: PdfColors.white,
                            border: pw.Border.all(color: _navy, width: 1.2),
                            borderRadius: const pw.BorderRadius.all(
                              pw.Radius.circular(10),
                            ),
                          ),
                          child: pw.BarcodeWidget(
                            barcode: pw.Barcode.qrCode(),
                            data: member.qrData,
                            width: 132,
                            height: 132,
                          ),
                        ),
                        pw.SizedBox(height: 14),
                        pw.Text(
                          '${AppConstants.orgMalayName} · ${AppConstants.orgRegNo}',
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(
                            fontSize: 8.5,
                            color: _muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _row(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 10.5, color: _muted),
          ),
          pw.SizedBox(width: 12),
          pw.Expanded(
            child: pw.Text(
              value,
              textAlign: pw.TextAlign.right,
              style: pw.TextStyle(
                fontSize: 10.5,
                fontWeight: pw.FontWeight.bold,
                color: _navyDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> printCard(MemberModel member) async {
    await Printing.layoutPdf(
      onLayout: (_) => generateCardPdf(member),
    );
  }
}
