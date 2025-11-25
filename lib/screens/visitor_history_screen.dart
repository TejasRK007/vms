import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../models/visitor_model.dart';
import '../widgets/visitor_photo_widget.dart';

class VisitorHistoryScreen extends StatefulWidget {
  final String visitorId;
  final String visitorName;

  const VisitorHistoryScreen({
    Key? key,
    required this.visitorId,
    required this.visitorName,
  }) : super(key: key);

  @override
  State<VisitorHistoryScreen> createState() => _VisitorHistoryScreenState();
}

class _VisitorHistoryScreenState extends State<VisitorHistoryScreen> {
  Visitor? _currentVisitor;
  List<Map<String, dynamic>>? _sortedHistory;

  Future<void> _generatePdfReport(Visitor visitor, List<Map<String, dynamic>> visitHistory) async {
    try {
      if (visitHistory.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No visit history to generate report')),
          );
        }
        return;
      }

      final dateFormat = DateFormat('dd MMM yyyy');
      final timeFormat = DateFormat('hh:mm a');
      final dateTimeFormat = DateFormat('dd MMM yyyy, hh:mm a');

      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(40),
          build: (pw.Context context) {
            return [
              // Header
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Visitor Visit History',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue,
                      ),
                    ),
                    pw.Text(
                      'Report',
                      style: pw.TextStyle(
                        fontSize: 18,
                        color: PdfColors.grey700,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // Visitor Information
              pw.Container(
                padding: const pw.EdgeInsets.all(15),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Visitor Information',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Row(
                      children: [
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'Name: ${visitor.name}',
                                style: const pw.TextStyle(fontSize: 12),
                              ),
                              pw.SizedBox(height: 5),
                              pw.Text(
                                'Contact: ${visitor.contact}',
                                style: const pw.TextStyle(fontSize: 12),
                              ),
                              pw.SizedBox(height: 5),
                              pw.Text(
                                'Email: ${visitor.email}',
                                style: const pw.TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                'Total Visits: ${visitHistory.length}',
                                style: pw.TextStyle(
                                  fontSize: 12,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              pw.SizedBox(height: 5),
                              pw.Text(
                                'Generated: ${dateTimeFormat.format(DateTime.now())}',
                                style: const pw.TextStyle(fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // Visit History Table
              pw.Text(
                'Visit History',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),

              // Table with visit details
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                columnWidths: {
                  0: const pw.FlexColumnWidth(1.5),
                  1: const pw.FlexColumnWidth(1.5),
                  2: const pw.FlexColumnWidth(1.5),
                  3: const pw.FlexColumnWidth(1),
                  4: const pw.FlexColumnWidth(1),
                },
                children: [
                  // Header Row
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Date',
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Check-In Time',
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Check-Out Time',
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Host',
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(
                          'Status',
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                  // Data Rows
                  ...visitHistory.map((visit) {
                    final checkIn = visit['checkIn'] is Timestamp 
                        ? (visit['checkIn'] as Timestamp).toDate() 
                        : DateTime.parse(visit['checkIn'].toString());
                    
                    final checkOut = visit['checkOut'] != null 
                        ? (visit['checkOut'] is Timestamp 
                            ? (visit['checkOut'] as Timestamp).toDate() 
                            : DateTime.parse(visit['checkOut'].toString()))
                        : null;
                    
                    final checkInDate = dateFormat.format(checkIn);
                    final checkInTime = timeFormat.format(checkIn);
                    final checkOutDate = checkOut != null
                        ? dateFormat.format(checkOut)
                        : 'N/A';
                    final checkOutTime = checkOut != null
                        ? timeFormat.format(checkOut)
                        : 'N/A';
                    final duration = checkOut != null
                        ? checkOut.difference(checkIn)
                        : null;
                    final durationText = duration != null
                        ? '${duration.inHours}h ${duration.inMinutes.remainder(60)}m'
                        : 'Ongoing';
                    
                    final status = visit['status'] ?? 'unknown';
                    final hostName = visit['hostName'] ?? 'Unknown';
                    final purpose = visit['purpose'] ?? 'Not specified';

                    return pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                checkInDate,
                                style: const pw.TextStyle(fontSize: 9),
                              ),
                              if (duration != null) ...[
                                pw.SizedBox(height: 2),
                                pw.Text(
                                  'Duration: $durationText',
                                  style: pw.TextStyle(
                                    fontSize: 7,
                                    color: PdfColors.grey600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                checkInTime,
                                style: pw.TextStyle(
                                  fontSize: 9,
                                  color: PdfColors.blue,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                checkOutTime,
                                style: pw.TextStyle(
                                  fontSize: 9,
                                  color: checkOut != null
                                      ? PdfColors.green
                                      : PdfColors.grey700,
                                  fontWeight: pw.FontWeight.bold,
                                ),
                              ),
                              if (checkOut != null) ...[
                                pw.SizedBox(height: 2),
                                pw.Text(
                                  checkOutDate,
                                  style: pw.TextStyle(
                                    fontSize: 8,
                                    color: PdfColors.grey600,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(
                                hostName,
                                style: const pw.TextStyle(fontSize: 9),
                              ),
                              pw.SizedBox(height: 2),
                              pw.Text(
                                purpose,
                                style: pw.TextStyle(
                                  fontSize: 8,
                                  color: PdfColors.grey600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8),
                          child: pw.Container(
                            padding: const pw.EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: pw.BoxDecoration(
                              color: _getStatusColor(status),
                              borderRadius: const pw.BorderRadius.all(
                                pw.Radius.circular(3),
                              ),
                            ),
                            child: pw.Text(
                              status.toUpperCase(),
                              style: pw.TextStyle(
                                fontSize: 8,
                                color: PdfColors.white,
                                fontWeight: pw.FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ],
              ),
              pw.SizedBox(height: 20),

              // Summary Section
              pw.Container(
                padding: const pw.EdgeInsets.all(15),
                decoration: pw.BoxDecoration(
                  color: PdfColors.blue50,
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Summary',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 10),
                    pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'Total Visits: ${visitHistory.length}',
                              style: const pw.TextStyle(fontSize: 10),
                            ),
                            pw.SizedBox(height: 5),
                            pw.Text(
                              'Completed: ${visitHistory.where((v) => v['checkOut'] != null).length}',
                              style: const pw.TextStyle(fontSize: 10),
                            ),
                          ],
                        ),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'Still Inside: ${visitHistory.where((v) => v['checkOut'] == null).length}',
                              style: const pw.TextStyle(fontSize: 10),
                            ),
                            pw.SizedBox(height: 5),
                            pw.Text(
                              'First Visit: ${visitHistory.isNotEmpty ? dateFormat.format((visitHistory.last['checkIn'] is Timestamp ? (visitHistory.last['checkIn'] as Timestamp).toDate() : DateTime.parse(visitHistory.last['checkIn'].toString()))) : "N/A"}',
                              style: const pw.TextStyle(fontSize: 10),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Footer
              pw.SizedBox(height: 30),
              pw.Divider(),
              pw.SizedBox(height: 10),
              pw.Text(
                'This is an automated report generated by Visitor Management System',
                style: pw.TextStyle(
                  fontSize: 8,
                  color: PdfColors.grey600,
                  fontStyle: pw.FontStyle.italic,
                ),
                textAlign: pw.TextAlign.center,
              ),
            ];
          },
        ),
      );

      // Show PDF preview and allow printing/sharing
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF report generated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('PDF generation failed: $e')),
        );
      }
    }
  }

  PdfColor _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return PdfColors.green;
      case 'approved':
      case 'checked-in':
        return PdfColors.blue;
      case 'pending':
        return PdfColors.orange;
      case 'rejected':
        return PdfColors.red;
      default:
        return PdfColors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.visitorName}\'s Visit History'),
        actions: [
          Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              tooltip: 'Generate PDF Report',
              onPressed: () {
                if (_currentVisitor != null && _sortedHistory != null) {
                  _generatePdfReport(_currentVisitor!, _sortedHistory!);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please wait for data to load'),
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('visitors')
            .doc(widget.visitorId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Visitor not found'));
          }

          final visitorData = snapshot.data!.data() as Map<String, dynamic>;
          final visitor = Visitor.fromMap(visitorData, widget.visitorId);

          if (visitor.visitHistory == null || visitor.visitHistory!.isEmpty) {
            return const Center(
              child: Text('No visit history available for this visitor'),
            );
          }

          // Sort visit history by check-in date (most recent first)
          final sortedHistory = List.from(visitor.visitHistory!);
          sortedHistory.sort((a, b) {
            final aDate = a['checkIn'] is Timestamp 
                ? (a['checkIn'] as Timestamp).toDate() 
                : DateTime.now();
            final bDate = b['checkIn'] is Timestamp 
                ? (b['checkIn'] as Timestamp).toDate() 
                : DateTime.now();
            return bDate.compareTo(aDate); // Most recent first
          });

          // Store visitor and history for PDF generation
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _currentVisitor = visitor;
                _sortedHistory = sortedHistory.cast<Map<String, dynamic>>();
              });
            }
          });

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sortedHistory.length,
            itemBuilder: (context, index) {
              final visit = sortedHistory[index];
              final checkIn = visit['checkIn'] is Timestamp 
                  ? (visit['checkIn'] as Timestamp).toDate() 
                  : DateTime.parse(visit['checkIn'].toString());
              
              final checkOut = visit['checkOut'] != null 
                  ? (visit['checkOut'] is Timestamp 
                      ? (visit['checkOut'] as Timestamp).toDate() 
                      : DateTime.parse(visit['checkOut'].toString()))
                  : null;
              
              final dateFormat = DateFormat('MMM dd, yyyy');
              final timeFormat = DateFormat('hh:mm a');
              
              final status = visit['status'] ?? 'unknown';
              final purpose = visit['purpose'] ?? 'Not specified';
              final hostName = visit['hostName'] ?? 'Unknown';

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Display visitor photo if available
                      VisitorPhotoWidget(
                        photoUrl: (visitor.photoUrl != null && visitor.photoUrl!.isNotEmpty)
                            ? visitor.photoUrl!
                            : (visitor.idImageUrl != null && visitor.idImageUrl!.isNotEmpty)
                                ? visitor.idImageUrl!
                                : null,
                        height: 100,
                        width: 100,
                        enableEnlarge: true,
                        heroTag: 'visitor_history_photo_${visitor.id}',
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            dateFormat.format(checkIn),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          _buildStatusChip(status),
                        ],
                      ),
                      const Divider(),
                      _buildInfoRow('Purpose', purpose),
                      _buildInfoRow('Host', hostName),
                      _buildInfoRow('Check-in', timeFormat.format(checkIn)),
                      if (checkOut != null)
                        _buildInfoRow('Check-out', timeFormat.format(checkOut)),
                      if (visit['meetingNotes'] != null)
                        _buildInfoRow('Notes', visit['meetingNotes']),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String label;

    switch (status.toLowerCase()) {
      case 'pending':
        color = Colors.orange;
        label = 'Pending';
        break;
      case 'approved':
        color = Colors.blue;
        label = 'Approved';
        break;
      case 'checked-in':
        color = Colors.green;
        label = 'Checked In';
        break;
      case 'completed':
        color = Colors.purple;
        label = 'Completed';
        break;
      case 'rejected':
        color = Colors.red;
        label = 'Rejected';
        break;
      default:
        color = Colors.grey;
        label = 'Unknown';
    }

    return Chip(
      label: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}