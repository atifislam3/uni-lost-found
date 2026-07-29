import 'package:flutter/material.dart';

enum ItemStatus { lost, found, returned }

extension ItemStatusExtension on ItemStatus {
  String get label {
    switch (this) {
      case ItemStatus.lost:
        return 'Lost';
      case ItemStatus.found:
        return 'Found';
      case ItemStatus.returned:
        return 'Returned';
    }
  }

  Color get color {
    switch (this) {
      case ItemStatus.lost:
        return Colors.red;
      case ItemStatus.found:
        return Colors.green;
      case ItemStatus.returned:
        return Colors.blue;
    }
  }
}

class ItemModel {
  final String id;
  final String title;
  final String description;
  final String location;
  final ItemStatus status;
  final String contactNumber;
  final String? imageUrl;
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
    this.imageUrl,
    required this.dateReported,
    this.isApproved = false,
    required this.reportedBy,
  });

  factory ItemModel.fromJson(Map<String, dynamic> json) {
    return ItemModel(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      location: json['location'] as String? ?? '',
      status: ItemStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => ItemStatus.lost,
      ),
      contactNumber: json['contactNumber'] as String? ?? '',
      imageUrl: json['imageUrl'] as String?,
      dateReported: json['dateReported'] != null
          ? DateTime.parse(json['dateReported'] as String)
          : DateTime.now(),
      isApproved: json['isApproved'] as bool? ?? false,
      reportedBy: json['reportedBy'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'location': location,
      'status': status.name,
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
    ItemStatus? status,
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
