
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'firebase_service.dart';
import 'ai_letter_service.dart';

class LetterPreviewScreen extends StatefulWidget {
  final String to;
  final String from;
  final String rollNumber;
  final String subject;
  final String purpose;

  const LetterPreviewScreen({
    super.key,
    required this.to,
    required this.from,
    required this.rollNumber,
    required this.subject,
    required this.purpose,
  });

  @override
  State<LetterPreviewScreen> createState() =>
      _LetterPreviewScreenState();
}

class _LetterPreviewScreenState extends State<LetterPreviewScreen> {
  late TextEditingController dateController;
  late TextEditingController fromController;
  late TextEditingController toController;
  late TextEditingController subjectController;
  late TextEditingController salutationController;
  late TextEditingController bodyController;
  late TextEditingController thanksController;
  late TextEditingController closingController;

  final TextEditingController tutorController =
  TextEditingController(text: 'Tutor');

  final TextEditingController coordinatorController =
  TextEditingController(text: 'Academic Co-ordinator');

  final TextEditingController hodController =
  TextEditingController(text: 'Head of the Department');

  final FirebaseService firebaseService = FirebaseService();
  final AILetterService aiLetterService = AILetterService();

  static const Color primaryColor = Color(0xFF3457D5);

  bool isSaving = false;
  bool isGenerating = false;
  bool isDownloading = false;

  static const String collegeName =
      'Sri Ramakrishna Engineering College,';

  static const String collegeAddress =
      'Vattamalaipalayam - Coimbatore.';

  late String initialStudentName;
  late String initialDepartment;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();

    dateController = TextEditingController(
      text: '${now.day.toString().padLeft(2, '0')}/'
          '${now.month.toString().padLeft(2, '0')}/'
          '${now.year}',
    );

    final studentLines = widget.from
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    initialStudentName = studentLines.isNotEmpty
        ? studentLines.first
        .replaceAll(RegExp(r'\s*\[.*?\]'), '')
        .trim()
        : '';

    initialDepartment =
    studentLines.length > 1 ? studentLines[1] : '';

    final roll = widget.rollNumber.trim();

    final nameWithRoll = roll.isNotEmpty
        ? '$initialStudentName [$roll]'
        : initialStudentName;

    fromController = TextEditingController(
      text: [
        nameWithRoll,
        initialDepartment,
        collegeName,
        collegeAddress,
      ].where((line) => line.trim().isNotEmpty).join('\n'),
    );

    toController = TextEditingController(
      text: [
        widget.to.trim(),
        'Sri Ramakrishna Engineering College',
        collegeAddress,
      ].where((line) => line.isNotEmpty).join('\n'),
    );

    subjectController = TextEditingController(
      text: widget.subject.trim(),
    );

    salutationController = TextEditingController(
      text: 'Respected Sir/Madam,',
    );

    bodyController = TextEditingController(
      text: 'I am writing to request your permission regarding '
          '${widget.purpose.trim()}.\n\n'
          'I kindly request you to consider my request and grant '
          'the necessary permission.',
    );

    thanksController = TextEditingController(
      text: 'Thanking you.',
    );

    closingController = TextEditingController(
      text: 'Yours faithfully,',
    );
  }

  String get studentName {
    final firstLine =
        fromController.text.trim().split('\n').first;

    return firstLine
        .replaceAll(RegExp(r'\s*\[.*?\]'), '')
        .trim();
  }

  String getCompleteLetter() {
    return '''
Date: ${dateController.text.trim()}

From
${fromController.text.trim()}

To
${toController.text.trim()}

Subject
${subjectController.text.trim()}

${salutationController.text.trim()}

${bodyController.text.trim()}

${thanksController.text.trim()}

${closingController.text.trim()}
$studentName
''';
  }

  // Generate letter using Gemini AI.
  Future<void> generateWithAI() async {
    if (isGenerating || isSaving || isDownloading) return;

    if (widget.purpose.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the purpose of your letter.'),
        ),
      );
      return;
    }

    setState(() {
      isGenerating = true;
    });

    try {
      final result = await aiLetterService.generateLetter(
        subject: subjectController.text.trim(),
        purpose: widget.purpose.trim(),
      );

      if (!mounted) return;

      setState(() {
        subjectController.text = result['subject'] ?? '';
        bodyController.text = result['body'] ?? '';
        thanksController.text = 'Thanking you.';
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Letter generated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('AI generation failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isGenerating = false;
        });
      }
    }
  }

  // Reset letter.
  void resetLetter() {
    setState(() {
      subjectController.text = widget.subject.trim();

      bodyController.text =
      'I am writing to request your permission regarding '
          '${widget.purpose.trim()}.\n\n'
          'I kindly request you to consider my request and grant '
          'the necessary permission.';

      thanksController.text = 'Thanking you.';
    });
  }

  // Save letter to Firebase.
  Future<void> saveLetterToFirebase() async {
    if (isSaving || isGenerating || isDownloading) return;

    setState(() {
      isSaving = true;
    });

    try {
      await firebaseService.saveLetter(
        to: toController.text.trim(),
        from: fromController.text.trim(),
        rollNumber: widget.rollNumber,
        subject: subjectController.text.trim(),
        keywords: widget.purpose.trim(),
        generatedLetter: getCompleteLetter(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Letter saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save letter: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // PDF fonts.
  late pw.Font pdfRegularFont;
  late pw.Font pdfBoldFont;

  // PDF text style: 12 pt Times New Roman.
  pw.TextStyle pdfTextStyle({
    double fontSize = 12,
    bool bold = false,
  }) {
    return pw.TextStyle(
      font: bold ? pdfBoldFont : pdfRegularFont,
      fontSize: fontSize,
    );
  }

  // PDF header image.
  pw.Widget pdfHeaderImage(pw.MemoryImage headerImage) {
    final headerWidth = PdfPageFormat.a4.width - 80;

    return pw.SizedBox(
      width: headerWidth,
      child: pw.Stack(
        children: [
          pw.Image(
            headerImage,
            width: headerWidth,
            fit: pw.BoxFit.contain,
          ),
          pw.Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: pw.SizedBox(
              width: headerWidth * 0.025,
              child: pw.Container(
                color: PdfColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // PDF signature.
  pw.Widget pdfSignature(String title) {
    return pw.Expanded(
      child: pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.SizedBox(height: 25),
          pw.Container(
            height: 1,
            color: PdfColors.black,
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            title,
            textAlign: pw.TextAlign.center,
            style: pdfTextStyle(
              fontSize: 8,
              bold: true,
            ),
          ),
        ],
      ),
    );
  }

  // PDF signature footer.
  pw.Widget pdfSignatureFooter() {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pdfSignature(tutorController.text.trim()),
        pw.SizedBox(width: 15),
        pdfSignature(coordinatorController.text.trim()),
        pw.SizedBox(width: 15),
        pdfSignature(hodController.text.trim()),
      ],
    );
  }

  // Download PDF.
  Future<void> downloadLetterAsPdf() async {
    if (isDownloading || isSaving || isGenerating) return;

    setState(() {
      isDownloading = true;
    });

    try {
      final regularFontData =
      await rootBundle.load('assets/fonts/times.ttf');

      final boldFontData =
      await rootBundle.load('assets/fonts/timesbd.ttf');

      pdfRegularFont = pw.Font.ttf(regularFontData);
      pdfBoldFont = pw.Font.ttf(boldFontData);

      final headerBytes =
      await rootBundle.load('assets/images/srec_header.jpeg');

      final headerImage =
      pw.MemoryImage(headerBytes.buffer.asUint8List());

      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(
            40,
            30,
            40,
            90,
          ),
          footer: (context) {
            if (context.pageNumber != context.pagesCount) {
              return pw.SizedBox();
            }

            return pw.Container(
              alignment: pw.Alignment.bottomCenter,
              child: pdfSignatureFooter(),
            );
          },
          build: (context) {
            return [
              pw.Center(
                child: pdfHeaderImage(headerImage),
              ),

              pw.SizedBox(height: 12),

              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  dateController.text.trim(),
                  style: pdfTextStyle(),
                ),
              ),

              pw.SizedBox(height: 10),

              pw.Text(
                'From',
                style: pdfTextStyle(bold: true),
              ),

              pw.Text(
                fromController.text.trim(),
                style: pdfTextStyle(),
              ),

              pw.SizedBox(height: 10),

              pw.Text(
                'To',
                style: pdfTextStyle(bold: true),
              ),

              pw.Text(
                toController.text.trim(),
                style: pdfTextStyle(),
              ),

              pw.SizedBox(height: 10),

              pw.Text(
                'Subject',
                style: pdfTextStyle(bold: true),
              ),

              pw.Text(
                subjectController.text.trim(),
                style: pdfTextStyle(bold: true),
              ),

              pw.SizedBox(height: 12),

              pw.Text(
                salutationController.text.trim(),
                style: pdfTextStyle(bold: true),
              ),

              pw.SizedBox(height: 8),

              pw.Text(
                bodyController.text.trim(),
                style: pdfTextStyle(),
                textAlign: pw.TextAlign.justify,
              ),

              pw.SizedBox(height: 12),

              pw.Text(
                thanksController.text.trim(),
                style: pdfTextStyle(),
              ),

              pw.SizedBox(height: 18),

              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(
                      closingController.text.trim(),
                      style: pdfTextStyle(),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      studentName,
                      style: pdfTextStyle(bold: true),
                    ),
                  ],
                ),
              ),
            ];
          },
        ),
      );

      final pdfBytes = await pdf.save();

      if (!mounted) return;

      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: 'LETTERLY_Letter.pdf',
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to create PDF: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isDownloading = false;
        });
      }
    }
  }

  // Responsive preview text style.
  TextStyle letterStyle({
    double fontSize = 10,
    FontWeight fontWeight = FontWeight.normal,
    double height = 1.15,
    double scale = 1,
  }) {
    return TextStyle(
      fontFamily: 'Times New Roman',
      fontSize: fontSize * scale,
      fontWeight: fontWeight,
      color: Colors.black,
      height: height,
    );
  }

  // Editable document field.
  Widget editableField(
      TextEditingController controller, {
        double fontSize = 10,
        FontWeight fontWeight = FontWeight.normal,
        int minLines = 1,
        int? maxLines = 1,
        TextAlign textAlign = TextAlign.left,
        double scale = 1,
      }) {
    return TextField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      textAlign: textAlign,
      style: letterStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        scale: scale,
      ),
      decoration: const InputDecoration(
        border: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        isDense: true,
      ),
    );
  }

  // Section heading.
  Widget sectionHeading(String title, double scale) {
    return Text(
      title,
      style: letterStyle(
        fontSize: 10,
        fontWeight: FontWeight.bold,
        scale: scale,
      ),
    );
  }

  // Preview header image.
  Widget previewHeaderImage(double headerWidth) {
    return SizedBox(
      width: headerWidth,
      child: Stack(
        children: [
          Image.asset(
            'assets/images/srec_header.jpeg',
            width: headerWidth,
            fit: BoxFit.fitWidth,
            alignment: Alignment.center,
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Text(
                  'SREC COLLEGE HEADER',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: headerWidth * 0.025,
            child: const ColoredBox(
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // Preview signature.
  Widget signatureBlock(
      TextEditingController controller,
      double scale,
      ) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 22 * scale),
          Container(
            height: 1,
            color: Colors.black87,
          ),
          SizedBox(height: 4 * scale),
          editableField(
            controller,
            fontSize: 8,
            fontWeight: FontWeight.w600,
            textAlign: TextAlign.center,
            scale: scale,
          ),
        ],
      ),
    );
  }

  // Responsive action button.
  Widget actionButton({
    required double width,
    required VoidCallback? onPressed,
    required IconData icon,
    required String label,
    required Color backgroundColor,
    bool loading = false,
    bool outlined = false,
  }) {
    return SizedBox(
      width: width,
      height: 50,
      child: outlined
          ? OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
      )
          : ElevatedButton.icon(
        onPressed: onPressed,
        icon: loading
            ? const SizedBox(
          height: 18,
          width: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Colors.white,
          ),
        )
            : Icon(icon),
        label: Text(
          label,
          textAlign: TextAlign.center,
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    dateController.dispose();
    fromController.dispose();
    toController.dispose();
    subjectController.dispose();
    salutationController.dispose();
    bodyController.dispose();
    thanksController.dispose();
    closingController.dispose();

    tutorController.dispose();
    coordinatorController.dispose();
    hodController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE9EBF0),

      appBar: AppBar(
        title: const Text(
          'Edit Your Letter',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFF7F8FC),
        elevation: 0,
      ),

      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;

          // A4 preview width with a desktop maximum.
          final pageWidth = math.min(
            794.0,
            screenWidth - 32,
          );

          final pageHeight = pageWidth * 297 / 210;

          // Scale all preview elements together.
          final scale = pageWidth / 794;

          final pagePadding = pageWidth * 0.045;
          final headerWidth = pageWidth - (pagePadding * 2);

          // Action buttons become two columns on larger screens.
          final isDesktop = screenWidth >= 700;

          final actionWidth = math.min(
            794.0,
            screenWidth - 32,
          );

          final buttonWidth = isDesktop
              ? (actionWidth - 12) / 2
              : actionWidth;

          return SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: math.min(
                  850.0,
                  screenWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'A4 DOCUMENT PREVIEW',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          color: primaryColor,
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Responsive A4 document.
                      Container(
                        width: pageWidth,
                        height: pageHeight,
                        padding: EdgeInsets.all(pagePadding),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.12),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            previewHeaderImage(headerWidth),

                            SizedBox(height: 12 * scale),

                            editableField(
                              dateController,
                              fontSize: 10,
                              textAlign: TextAlign.right,
                              scale: scale,
                            ),

                            SizedBox(height: 3 * scale),

                            sectionHeading('From', scale),

                            editableField(
                              fromController,
                              fontSize: 10,
                              minLines: 4,
                              maxLines: 4,
                              scale: scale,
                            ),

                            SizedBox(height: 3 * scale),

                            sectionHeading('To', scale),

                            editableField(
                              toController,
                              fontSize: 10,
                              minLines: 3,
                              maxLines: 3,
                              scale: scale,
                            ),

                            SizedBox(height: 4 * scale),

                            sectionHeading('Subject', scale),

                            editableField(
                              subjectController,
                              fontSize: 10,
                              minLines: 1,
                              maxLines: 2,
                              fontWeight: FontWeight.w600,
                              scale: scale,
                            ),

                            SizedBox(height: 5 * scale),

                            editableField(
                              salutationController,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              scale: scale,
                            ),

                            SizedBox(height: 4 * scale),

                            Expanded(
                              child: TextField(
                                controller: bodyController,
                                expands: true,
                                maxLines: null,
                                textAlignVertical: TextAlignVertical.top,
                                style: letterStyle(
                                  fontSize: 10,
                                  height: 1.2,
                                  scale: scale,
                                ),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                  isDense: true,
                                ),
                              ),
                            ),

                            editableField(
                              thanksController,
                              fontSize: 10,
                              scale: scale,
                            ),

                            SizedBox(height: 4 * scale),

                            Align(
                              alignment: Alignment.centerRight,
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.end,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  editableField(
                                    closingController,
                                    fontSize: 10,
                                    textAlign: TextAlign.right,
                                    scale: scale,
                                  ),

                                  SizedBox(height: 3 * scale),

                                  Text(
                                    studentName,
                                    textAlign: TextAlign.right,
                                    style: letterStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      scale: scale,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 4 * scale),

                            Row(
                              crossAxisAlignment:
                              CrossAxisAlignment.end,
                              children: [
                                signatureBlock(
                                  tutorController,
                                  scale,
                                ),
                                SizedBox(width: 6 * scale),
                                signatureBlock(
                                  coordinatorController,
                                  scale,
                                ),
                                SizedBox(width: 6 * scale),
                                signatureBlock(
                                  hodController,
                                  scale,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      // Responsive action buttons.
                      SizedBox(
                        width: actionWidth,
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            actionButton(
                              width: buttonWidth,
                              onPressed: isGenerating ||
                                  isSaving ||
                                  isDownloading
                                  ? null
                                  : generateWithAI,
                              icon: Icons.auto_awesome,
                              label: isGenerating
                                  ? 'Generating with AI...'
                                  : 'Generate Letter with AI',
                              backgroundColor: const Color(0xFF6C43C6),
                              loading: isGenerating,
                            ),

                            actionButton(
                              width: buttonWidth,
                              onPressed: isGenerating ||
                                  isSaving ||
                                  isDownloading
                                  ? null
                                  : resetLetter,
                              icon: Icons.refresh,
                              label: 'Reset Letter Body',
                              backgroundColor: primaryColor,
                              outlined: true,
                            ),

                            actionButton(
                              width: buttonWidth,
                              onPressed: isSaving ||
                                  isGenerating ||
                                  isDownloading
                                  ? null
                                  : saveLetterToFirebase,
                              icon: Icons.cloud_upload_outlined,
                              label: isSaving
                                  ? 'Saving...'
                                  : 'Save Letter to Firebase',
                              backgroundColor: primaryColor,
                              loading: isSaving,
                            ),

                            actionButton(
                              width: buttonWidth,
                              onPressed: isDownloading ||
                                  isSaving ||
                                  isGenerating
                                  ? null
                                  : downloadLetterAsPdf,
                              icon: Icons.download,
                              label: isDownloading
                                  ? 'Preparing PDF...'
                                  : 'Download Letter as PDF',
                              backgroundColor: const Color(0xFF16845B),
                              loading: isDownloading,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 25),

                      const Text(
                        'LETTERLY • Smart Letter Generator',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 15),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
