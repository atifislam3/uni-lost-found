class ItemModel {
  final String id;
  final String title;
  final String description;
  final String location;
  final String status;
  final String contactNumber;
  final String imageUrl;
  final DateTime dateReported;
  final bool isApproved;
  final String reportedBy;

  ItemModel({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.status,
    required this.contactNumber,
    required this.imageUrl,
    required this.dateReported,
    this.isApproved = false,
    required this.reportedBy,
  });

  factory ItemModel.fromJson(Map<dynamic, dynamic> json, String id) {
    return ItemModel(
      id: id,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      location: json['location'] ?? '',
      status: json['status'] ?? 'lost',
      contactNumber: json['contactNumber'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      dateReported: json['dateReported'] != null 
          ? DateTime.parse(json['dateReported']) 
          : DateTime.now(),
      isApproved: json['isApproved'] ?? false,
      reportedBy: json['reportedBy'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'location': location,
      'status': status,
      'contactNumber': contactNumber,
      'imageUrl': imageUrl,
      'dateReported': dateReported.toIso8601String(),
      'isApproved': isApproved,
      'reportedBy': reportedBy,
    };
  }

  ItemModel copyWith({
    String? id,
    String? title,
    String? description,
    String? location,
    String? status,
    String? contactNumber,
    String? imageUrl,
    DateTime? dateReported,
    bool? isApproved,
    String? reportedBy,
  }) {
    return ItemModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      status: status ?? this.status,
      contactNumber: contactNumber ?? this.contactNumber,
      imageUrl: imageUrl ?? this.imageUrl,
      dateReported: dateReported ?? this.dateReported,
      isApproved: isApproved ?? this.isApproved,
      reportedBy: reportedBy ?? this.reportedBy,
    );
  }
}
