import 'package:printing/printing.dart';

import '../../models/statement_summary.dart';
import 'pdf_statement_service.dart';

class PrintService {
  PrintService._();

  static final PrintService instance =
      PrintService._();

  Future<void> previewStatement(
    StatementSummary statement,
  ) async {
    await Printing.layoutPdf(
      onLayout: (format) async {
        return PdfStatementService.instance
            .generateStatement(statement);
      },
    );
  }
}