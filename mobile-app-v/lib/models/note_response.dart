import 'dart:convert';

class NoteResponse {
  final String id;
  final String title;
  final String contentMd;
  final Set<String> tags;
  final String visibility;
  final DateTime updatedAt;
  final PublicLinkResponse? publicLink;
  final bool canManage;

  NoteResponse({
    required this.id,
    required this.title,
    required this.contentMd,
    required this.tags,
    required this.visibility,
    required this.updatedAt,
    this.publicLink,
    required this.canManage,
  });

  factory NoteResponse.fromJson(Map<String, dynamic> json) {
    return NoteResponse(
      id: json['id'].toString(),
      title: json['title'],
      contentMd: json['contentMd'],
      tags: (json['tags'] as List?)?.map((t) => t.toString()).toSet() ?? {},
      visibility: json['visibility'] ?? 'PRIVATE',
      updatedAt: DateTime.parse(json['updatedAt']),
      publicLink: json['publicLink'] != null
          ? PublicLinkResponse.fromJson(json['publicLink'])
          : null,
      canManage: json['canManage'] ?? false,
    );
  }

  NoteResponse copyWith({
    String? id,
    String? title,
    String? contentMd,
    Set<String>? tags,
    String? visibility,
    bool? canManage,
    PublicLinkResponse? publicLink,
    DateTime? updatedAt,
  }) {
    return NoteResponse(
      id: id ?? this.id,
      title: title ?? this.title,
      contentMd: contentMd ?? this.contentMd,
      tags: tags ?? this.tags,
      visibility: visibility ?? this.visibility,
      updatedAt: updatedAt ?? this.updatedAt,
      publicLink: publicLink ?? this.publicLink,
      canManage: canManage ?? this.canManage,
    );
  }


  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "title": title,
      "contentMd": contentMd,
      "tags": tags.toList(),
      "visibility": visibility,
      "updatedAt": updatedAt.toIso8601String(),
      "publicLink": publicLink?.toJson(),
      "canManage": canManage,
    };
  }
}

class PublicLinkResponse {
  final String id;
  final String urlToken;

  PublicLinkResponse({
    required this.id,
    required this.urlToken,
  });

  factory PublicLinkResponse.fromJson(Map<String, dynamic> json) {
    return PublicLinkResponse(
      id: json['id'],
      urlToken: json['urlToken'],
    );
  }


  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "urlToken": urlToken,
    };
  }
}
