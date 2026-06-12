import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:smart_expense_tracker/features/transactions/domain/entities/transaction_entity.dart';

class PdfService {
  static final PdfService _instance = PdfService._internal();
  factory PdfService() => _instance;
  PdfService._internal();

  Future<void> exportTransactionLedger({
    required String monthName,
    required List<TransactionEntity> transactions,
    required double totalIncome,
    required double totalExpenses,
    required double totalSavings,
    required String currencySymbol,
  }) async {
    final pdf = pw.Document();

    final DateFormat formatter = DateFormat('yyyy-MM-dd HH:mm');

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // Title & Header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      "Smart Finance Ledger",
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromHex("#6366F1"),
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      "Monthly Ledger Report: $monthName",
                      style: const pw.TextStyle(
                        fontSize: 14,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      "Generated: ${DateFormat('yyyy-MM-dd').format(DateTime.now())}",
                      style: const pw.TextStyle(
                        fontSize: 10,
                        color: PdfColors.grey500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            pw.Divider(color: PdfColors.grey300, thickness: 1),
            pw.SizedBox(height: 16),

            // Financial Summary Block
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _buildSummaryBox(
                  "Total Income",
                  "$currencySymbol${totalIncome.toStringAsFixed(2)}",
                  PdfColor.fromHex("#10B981"),
                ),
                _buildSummaryBox(
                  "Total Expenses",
                  "$currencySymbol${totalExpenses.toStringAsFixed(2)}",
                  PdfColor.fromHex("#EF4444"),
                ),
                _buildSummaryBox(
                  "Net Savings",
                  "$currencySymbol${totalSavings.toStringAsFixed(2)}",
                  PdfColor.fromHex("#06B6D4"),
                ),
              ],
            ),
            pw.SizedBox(height: 24),

            // Ledger Details Header
            pw.Text(
              "Transaction Log",
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
                color: PdfColor.fromHex("#0F172A"),
              ),
            ),
            pw.SizedBox(height: 8),

            // Table of Transactions
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey200, width: 0.5),
              columnWidths: {
                0: const pw.FlexColumnWidth(2.5), // Date
                1: const pw.FlexColumnWidth(2), // Category
                2: const pw.FlexColumnWidth(1.5), // Type
                3: const pw.FlexColumnWidth(3), // Description
                4: const pw.FlexColumnWidth(2), // Amount
              },
              children: [
                // Table Header Row
                pw.TableRow(
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex("#F1F5F9"),
                  ),
                  children: [
                    _buildHeaderCell("Date"),
                    _buildHeaderCell("Category"),
                    _buildHeaderCell("Type"),
                    _buildHeaderCell("Description"),
                    _buildHeaderCell("Amount"),
                  ],
                ),
                // Table Data Rows
                ...transactions.map((tx) {
                  final isInc = tx.type == 'income';
                  final amountText =
                      "${isInc ? '+' : '-'}$currencySymbol${tx.amount.toStringAsFixed(2)}";
                  final amountColor = isInc
                      ? PdfColor.fromHex("#10B981")
                      : PdfColor.fromHex("#EF4444");

                  return pw.TableRow(
                    children: [
                      _buildDataCell(formatter.format(tx.date)),
                      _buildDataCell(tx.category),
                      _buildDataCell(
                        tx.type.toUpperCase(),
                        color: amountColor,
                        bold: true,
                      ),
                      _buildDataCell(
                        tx.description.isNotEmpty ? tx.description : "-",
                      ),
                      _buildDataCell(
                        amountText,
                        color: amountColor,
                        bold: true,
                      ),
                    ],
                  );
                }),
              ],
            ),
          ];
        },
      ),
    );

    // Prompt user to print or save the PDF
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: "Monthly_Financial_Ledger_$monthName.pdf",
    );
  }

  static pw.Widget _buildSummaryBox(
    String label,
    String value,
    PdfColor accentColor,
  ) {
    return pw.Container(
      width: 150,
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300, width: 1),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        color: PdfColors.white,
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildHeaderCell(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
      ),
    );
  }

  static pw.Widget _buildDataCell(
    String text, {
    PdfColor? color,
    bool bold = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: color,
        ),
      ),
    );
  }
}
