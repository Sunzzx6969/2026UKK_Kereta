import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:ukk2026/widgets/gradient_scaffold.dart';
import 'package:ukk2026/utils/app_colors.dart';
import 'package:qr_flutter/qr_flutter.dart';

class TicketDetailView extends StatelessWidget {
  final Map<String, dynamic> ticketData;

  const TicketDetailView({super.key, required this.ticketData});

  String _formatCurrency(dynamic value) {
    if (value == null) return "Rp 0";
    final number = int.tryParse(value.toString()) ?? 0;
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(number);
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr == '' || dateStr == '0000-00-00 00:00:00') {
      return '-';
    }
    try {
      DateTime dt = DateTime.parse(dateStr);
      return DateFormat('yyyy-MM-dd HH:mm:ss', 'id_ID').format(dt);
    } catch (e) {
      return dateStr;
    }
  }

  Future<void> _printPdf() async {
    final doc = pw.Document();

    // Helper format rupiah untuk PDF
    String formatRupiah(dynamic value) {
      if (value == null) return "Rp 0";
      final number = int.tryParse(value.toString()) ?? 0;
      return NumberFormat.currency(
        locale: 'id_ID',
        symbol: 'Rp ',
        decimalDigits: 0,
      ).format(number);
    }

    // Get passenger data
    List<dynamic> passengers = ticketData['detail_penumpang'] ?? [];

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(40),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // HEADER
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      "E-TIKET KERETA",
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      "PEKERTA INDONESIA",
                      style: const pw.TextStyle(fontSize: 12),
                    ),
                  ],
                ),
                pw.Divider(thickness: 2),
                pw.SizedBox(height: 20),

                // NAMA KERETA & KODE BOOKING
                pw.Text(
                  "Nama Kereta: ${ticketData['nama_kereta'] ?? 'UKK'}",
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  "Kode Booking: ${ticketData['id_pembelian'] ?? '-'}",
                  style: const pw.TextStyle(fontSize: 14),
                ),
                pw.SizedBox(height: 30),

                // QR CODE - CENTERED
                pw.Center(
                  child: pw.BarcodeWidget(
                    data: ticketData['id_pembelian']?.toString() ?? '',
                    barcode: pw.Barcode.qrCode(),
                    width: 200,
                    height: 200,
                  ),
                ),
                pw.SizedBox(height: 30),

                pw.Divider(),
                pw.SizedBox(height: 15),

                // DETAIL PERJALANAN
                _buildPdfRow(
                  "Jadwal Berangkat",
                  ticketData['tanggal_berangkat'] ?? '-',
                ),
                _buildPdfRow(
                  "Rute",
                  "${ticketData['asal_keberangkatan'] ?? 'Asal'} -> ${ticketData['tujuan_keberangkatan'] ?? 'Tujuan'}",
                ),
                _buildPdfRow("Status", "LUNAS"),

                pw.SizedBox(height: 15),
                pw.Divider(),
                pw.SizedBox(height: 15),

                // DETAIL PENUMPANG (SEMUA)
                pw.Text(
                  "Detail Penumpang:",
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 10),

                // Loop semua penumpang
                ...passengers.map((p) {
                  String nama = p['nama_penumpang']?.toString() ?? '-';
                  String gerbong = p['nama_gerbong']?.toString() ?? '-';
                  String kursi = p['no_kursi']?.toString() ?? '-';

                  return pw.Container(
                    margin: const pw.EdgeInsets.only(bottom: 8),
                    padding: const pw.EdgeInsets.all(8),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: PdfColors.grey400),
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(4),
                      ),
                    ),
                    child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Text(
                          nama,
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          "Gerbong $gerbong / Kursi $kursi",
                          style: const pw.TextStyle(fontSize: 11),
                        ),
                      ],
                    ),
                  );
                }).toList(),

                pw.SizedBox(height: 15),
                pw.Divider(),
                pw.SizedBox(height: 15),

                // TOTAL BAYAR
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      "Total Bayar",
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      formatRupiah(ticketData['total_harga']),
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => doc.save(),
    );
  }

  // Helper method untuk build row dalam PDF
  pw.Widget _buildPdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 12)),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            textAlign: pw.TextAlign.right,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Get passenger data
    List<dynamic> passengers = ticketData['detail_penumpang'] ?? [];

    return GradientScaffold(
      appBar: AppBar(
        title: const Text(
          "E-Tiket Kereta",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Badge
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accentOrange,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  "E-TIKET RESMI",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Main Ticket Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Top Section - Train Info
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.accentOrange,
                          AppColors.accentOrange.withOpacity(0.8),
                        ],
                      ),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.train,
                              color: Colors.white,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              ticketData['nama_kereta'] ?? 'UKK',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "ID: ${ticketData['id_pembelian'] ?? '-'}",
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // QR Code Section
                  Container(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey.shade200,
                              width: 2,
                            ),
                          ),
                          child: QrImageView(
                            data: ticketData['id_pembelian']?.toString() ?? '',
                            version: QrVersions.auto,
                            size: 150,
                            backgroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Tunjukkan kode ini kepada petugas saat boarding.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),

                  const Divider(height: 1),

                  // Ticket Details
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Passengers List
                        ...passengers.map((p) {
                          String name = p['nama_penumpang']?.toString() ?? '-';
                          String seat = p['no_kursi']?.toString() ?? '-';
                          String coach = p['nama_gerbong']?.toString() ?? '-';

                          return Column(
                            children: [
                              _buildDetailRow("Penumpang", name, Icons.person),
                              const SizedBox(height: 8),
                              _buildDetailRow(
                                "Kursi",
                                "$coach / $seat",
                                Icons.airline_seat_recline_normal,
                              ),
                              if (passengers.indexOf(p) !=
                                  passengers.length - 1)
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: Divider(height: 1, thickness: 0.5),
                                )
                              else
                                const SizedBox(height: 16),
                            ],
                          );
                        }).toList(),

                        // Route
                        _buildDetailRow(
                          "Rute",
                          "${ticketData['asal_keberangkatan'] ?? 'Magelang'} → ${ticketData['tujuan_keberangkatan'] ?? 'Malang'}",
                          Icons.route,
                        ),
                        const SizedBox(height: 16),

                        // Departure Time
                        _buildDetailRow(
                          "Waktu",
                          _formatDate(ticketData['tanggal_berangkat']),
                          Icons.access_time,
                        ),
                        const SizedBox(height: 20),

                        const Divider(),
                        const SizedBox(height: 16),

                        // Total Price
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Total Bayar",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A2947),
                              ),
                            ),
                            Text(
                              _formatCurrency(ticketData['total_harga']),
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.accentOrange,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Print/Save PDF Button
            ElevatedButton.icon(
              onPressed: _printPdf,
              icon: const Icon(Icons.picture_as_pdf, size: 20),
              label: const Text(
                "SIMPAN E-TIKET (PDF)",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0D1B3E),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: Colors.white.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                elevation: 0,
              ),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.accentOrange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.accentOrange, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Color(0xFF1A2947), fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Color(0xFF0D1B3E),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
