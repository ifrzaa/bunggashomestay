import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class PdfInvoiceService {
  Future<void> generateInvoice(Map<String, dynamic> booking) async {
    final pdf = pw.Document();

    // 1. Load Font (Optional but good for custom look)
    final font = await PdfGoogleFonts.nunitoExtraLight();

    // 2. Load Logo
    // If you don't have one, comment these 2 lines out and remove 'image: logo' below
    final logoData = await rootBundle.load('assets/images/bunggaslogo.png');
    final logo = pw.MemoryImage(logoData.buffer.asUint8List());

    // 3. Extract Data
    final String bookingId = booking['bookingIdDisplay'] ?? 'Unknown';
    final String title = booking['unitTitle'] ?? 'Homestay Stay';
    final double price = (booking['pricePerNight'] ?? 0).toDouble();
    final double serviceFee = (booking['serviceFee'] ?? 0).toDouble();
    final double total = (booking['totalPrice'] ?? 0).toDouble();
    final int nights = booking['nights'] ?? 1;
    final DateTime checkIn = (booking['checkIn']).toDate();
    final String dateStr = DateFormat('dd MMM yyyy').format(DateTime.now());

    // 4. Create PDF Page
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // --- HEADER ---
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  // Logo Placeholder (Uncomment image line if you have asset)
                  pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        //pw.Text("BUNGGAS HOMESTAY", style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
                        pw.Image(logo, width: 80),
                      ]
                  ),
                  pw.Text("INVOICE", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                ],
              ),
              pw.SizedBox(height: 10),

              // Company Details (Right Aligned)
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text("BUNGGAS HOMESTAY"),
                      pw.Text("REG: 123000123000"),
                      pw.Text("bunggashomestay@gmail.com | 013 812 7233"),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 30),

              // --- INVOICE META DATA ---
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Container(
                    width: 200,
                    child: pw.Column(
                      children: [
                        _buildMetaRow("BOOKING ID:", bookingId),
                        _buildMetaRow("INVOICE NUMBER:", "INV-$bookingId"),
                        _buildMetaRow("INVOICE DATE:", dateStr),
                        _buildMetaRow("DUE:", dateStr),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 30),

              // --- TABLE ---
              pw.Container(
                decoration: pw.BoxDecoration(
                  borderRadius: pw.BorderRadius.circular(4),
                  border: pw.Border.all(color: PdfColors.grey300),
                ),
                child: pw.Column(
                  children: [
                    // Header
                    pw.Container(
                      color: PdfColors.grey200,
                      padding: const pw.EdgeInsets.all(10),
                      child: pw.Row(
                        children: [
                          pw.Expanded(flex: 3, child: pw.Text("Description", style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                          pw.Expanded(flex: 1, child: pw.Text("Qty", textAlign: pw.TextAlign.center, style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                          pw.Expanded(flex: 1, child: pw.Text("Price", textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                          pw.Expanded(flex: 1, child: pw.Text("Amount", textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
                        ],
                      ),
                    ),
                    // Row 1: Room
                    _buildTableRow(title, nights.toString(), price.toStringAsFixed(2), (price * nights).toStringAsFixed(2)),
                    // Row 2: Service Fee
                    _buildTableRow("Service Fee", "1", serviceFee.toStringAsFixed(2), serviceFee.toStringAsFixed(2)),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // --- TOTALS SECTION ---
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Container(
                    width: 250,
                    padding: const pw.EdgeInsets.all(10),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.grey100,
                      borderRadius: pw.BorderRadius.circular(4),
                    ),
                    child: pw.Column(
                      children: [
                        _buildMetaRow("Sub total (excl. GST)", "RM${total.toStringAsFixed(2)}"),
                        _buildMetaRow("Total GST:", "RM0.00"),
                        pw.Divider(),
                        pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text("Total Amount:", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                            pw.Text("RM${total.toStringAsFixed(2)}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              pw.Spacer(),

              // --- FOOTER / PAYMENT INSTRUCTIONS ---
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text("PAYMENT INSTRUCTIONS", style: pw.TextStyle(color: PdfColors.grey700, fontSize: 10)),
                      pw.SizedBox(height: 5),
                      pw.Text("Bunggas Homestay"),
                      pw.Text("Bank name: CIMB"),
                      pw.Text("SWIFT/IBAN: NZ0201230012"),
                      pw.Text("Account number: 7638474657"),
                      pw.Text("Please use as INV-$bookingId as a reference number"),
                      pw.SizedBox(height: 10),
                      pw.Text("For any questions please contact us at\nbunggashomestay@gmail.com"),
                    ],
                  ),
                  // Bottom Right Logo
                  pw.Column(
                      children: [
                        //pw.Text("BUNGGAS HOMESTAY", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Image(logo, width: 60),
                      ]
                  )
                ],
              ),
            ],
          );
        },
      ),
    );

    // 5. Open Print/Share Dialog
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  // --- NEW: GENERATE MONTHLY SUMMARY REPORT ---
  Future<void> generateMonthlySummary({
    required String monthYear,
    required double totalRevenue,
    required String topCustomer,
    required List<DocumentSnapshot> bookings,
  }) async {
    final pdf = pw.Document();
    final logoData = await rootBundle.load('assets/images/bunggaslogo.png');
    final logo = pw.MemoryImage(logoData.buffer.asUint8List());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Image(logo, width: 80),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text("MONTHLY REPORT", style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: PdfColors.blue900)),
                  pw.Text("Period: $monthYear"),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Divider(),
          pw.SizedBox(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text("TOTAL REVENUE", style: pw.TextStyle(color: PdfColors.grey700, fontSize: 10)),
                  pw.Text("RM ${totalRevenue.toStringAsFixed(2)}", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.teal)),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text("TOP CUSTOMER", style: pw.TextStyle(color: PdfColors.grey700, fontSize: 10)),
                  pw.Text(topCustomer, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                  pw.Text("Total Bookings: ${bookings.length}"),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 30),
          pw.TableHelper.fromTextArray(
            border: pw.TableBorder.all(color: PdfColors.grey300),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
            headers: ['Date', 'Customer Email', 'Unit', 'Amount'],
            data: bookings.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              var rawDate = data['bookingDate'] ?? data['createdAt'];
              DateTime date = rawDate is Timestamp ? rawDate.toDate() : DateTime.now();
              return [
                DateFormat('dd/MM/yy').format(date),
                data['customerEmail'] ?? 'N/A',
                data['unitTitle'] ?? 'N/A',
                "RM ${data['totalPrice'] ?? data['price'] ?? '0'}"
              ];
            }).toList(),
          ),
          pw.Spacer(),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text("Generated on: ${DateFormat('dd MMM yyyy').format(DateTime.now())}", style: const pw.TextStyle(fontSize: 10)),
          ),
        ],
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // --- Helper Widgets for PDF ---

  pw.Widget _buildMetaRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 10)),
          pw.Text(value, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
        ],
      ),
    );
  }

  pw.Widget _buildTableRow(String desc, String qty, String price, String amount) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(10),
      child: pw.Row(
        children: [
          pw.Expanded(flex: 3, child: pw.Text(desc)),
          pw.Expanded(flex: 1, child: pw.Text(qty, textAlign: pw.TextAlign.center)),
          pw.Expanded(flex: 1, child: pw.Text(price, textAlign: pw.TextAlign.right)),
          pw.Expanded(flex: 1, child: pw.Text(amount, textAlign: pw.TextAlign.right)),
        ],
      ),
    );
  }
}
