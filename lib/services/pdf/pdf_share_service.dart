import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

/// Service pour partager, sauvegarder, imprimer et previsualiser des PDF.
class PdfShareService {
  /// Partage le PDF via le systeme de partage natif (share sheet).
  ///
  /// Sur le web, le fichier est telecharge directement.
  Future<void> sharePdf(Uint8List pdfBytes, String fileName) async {
    if (kIsWeb) {
      // Sur le web on utilise Printing pour declencher un telechargement.
      await Printing.sharePdf(bytes: pdfBytes, filename: fileName);
      return;
    }

    // Sur mobile/desktop : ecrire un fichier temporaire puis partager.
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName');
    await file.writeAsBytes(pdfBytes);

    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/pdf')],
      subject: fileName.replaceAll('.pdf', ''),
    );
  }

  /// Sauvegarde le PDF dans le dossier documents de l'appareil.
  ///
  /// Retourne le chemin complet du fichier sauvegarde.
  Future<String> savePdf(Uint8List pdfBytes, String fileName) async {
    if (kIsWeb) {
      // Sur le web, on ne peut pas sauvegarder localement => telechargement.
      await Printing.sharePdf(bytes: pdfBytes, filename: fileName);
      return fileName;
    }

    final directory = await getApplicationDocumentsDirectory();
    final filePath = '${directory.path}/$fileName';
    final file = File(filePath);
    await file.writeAsBytes(pdfBytes);
    return filePath;
  }

  /// Imprime le PDF via le dialogue d'impression natif.
  Future<void> printPdf(Uint8List pdfBytes, String fileName) async {
    await Printing.layoutPdf(
      onLayout: (_) async => pdfBytes,
      name: fileName,
      format: PdfPageFormat.a4,
    );
  }

  /// Affiche un apercu du PDF avec possibilite d'imprimer.
  ///
  /// Utilise le widget [PdfPreview] de la librairie `printing`.
  Future<void> previewPdf(
    BuildContext context,
    Uint8List pdfBytes,
    String fileName,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _PdfPreviewScreen(
          pdfBytes: pdfBytes,
          fileName: fileName,
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Ecran interne d'apercu PDF
// -----------------------------------------------------------------------------

class _PdfPreviewScreen extends StatelessWidget {
  final Uint8List pdfBytes;
  final String fileName;

  const _PdfPreviewScreen({
    required this.pdfBytes,
    required this.fileName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(fileName.replaceAll('.pdf', '')),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Partager',
            onPressed: () => PdfShareService().sharePdf(pdfBytes, fileName),
          ),
          IconButton(
            icon: const Icon(Icons.print),
            tooltip: 'Imprimer',
            onPressed: () => PdfShareService().printPdf(pdfBytes, fileName),
          ),
        ],
      ),
      body: PdfPreview(
        build: (_) async => pdfBytes,
        canChangeOrientation: false,
        canChangePageFormat: false,
        canDebug: false,
        allowPrinting: true,
        allowSharing: true,
        pdfFileName: fileName,
      ),
    );
  }
}
