/// A single cloud-backup snapshot request/result, gated behind the
/// `cloud_backup` add-on on the profile's active subscription.
class BackupSnapshotModel {
  final int id;
  final String status;
  final String trigger;
  final String? fileUrl;
  final int? fileSizeBytes;
  final int birdCount;
  final int documentCount;
  final String? errorMessage;
  final DateTime? requestedAt;
  final DateTime? completedAt;

  const BackupSnapshotModel({
    required this.id,
    required this.status,
    required this.trigger,
    required this.fileUrl,
    required this.fileSizeBytes,
    required this.birdCount,
    required this.documentCount,
    required this.errorMessage,
    required this.requestedAt,
    required this.completedAt,
  });

  bool get isPending => status == 'pending';
  bool get isProcessing => status == 'processing';
  bool get isReady => status == 'ready';
  bool get isFailed => status == 'failed';

  factory BackupSnapshotModel.fromJson(Map<String, dynamic> j) =>
      BackupSnapshotModel(
        id: (j['id'] as num?)?.toInt() ?? 0,
        status: j['status'] as String? ?? '',
        trigger: j['trigger'] as String? ?? 'manual',
        fileUrl: j['file_url'] as String?,
        fileSizeBytes: (j['file_size_bytes'] as num?)?.toInt(),
        birdCount: (j['bird_count'] as num?)?.toInt() ?? 0,
        documentCount: (j['document_count'] as num?)?.toInt() ?? 0,
        errorMessage: j['error_message'] as String?,
        requestedAt: j['requested_at'] != null
            ? DateTime.tryParse(j['requested_at'].toString())
            : null,
        completedAt: j['completed_at'] != null
            ? DateTime.tryParse(j['completed_at'].toString())
            : null,
      );
}
