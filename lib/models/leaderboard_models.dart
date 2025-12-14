/// Backend LeaderboardItemDto için model
class LeaderboardItemDto {
  final int rank;
  final int userId;
  final String name;
  final String surname;
  final String? avatarUrl;
  final String? schoolName;
  final int? gradeLevel;
  final int totalXp;
  final int currentStreak;
  final bool isCurrentUser;

  LeaderboardItemDto({
    required this.rank,
    required this.userId,
    required this.name,
    required this.surname,
    this.avatarUrl,
    this.schoolName,
    this.gradeLevel,
    required this.totalXp,
    required this.currentStreak,
    required this.isCurrentUser,
  });

  factory LeaderboardItemDto.fromJson(Map<String, dynamic> json) {
    return LeaderboardItemDto(
      rank: json['rank'] ?? 0,
      userId: json['userId'] ?? 0,
      name: json['name'] ?? '',
      surname: json['surname'] ?? '',
      avatarUrl: json['avatarUrl'],
      schoolName: json['schoolName'],
      gradeLevel: json['gradeLevel'],
      totalXp: json['totalXp'] ?? 0,
      currentStreak: json['currentStreak'] ?? 0,
      isCurrentUser: json['isCurrentUser'] ?? false,
    );
  }

  String get fullName => '$name $surname';
}

/// Backend LeaderboardResponse için model
class LeaderboardResponse {
  final String leagueType;
  final String? leagueName;
  final List<LeaderboardItemDto> rankings;
  final LeaderboardItemDto? currentUserRank;
  final int totalUsers;

  LeaderboardResponse({
    required this.leagueType,
    this.leagueName,
    required this.rankings,
    this.currentUserRank,
    required this.totalUsers,
  });

  factory LeaderboardResponse.fromJson(Map<String, dynamic> json) {
    return LeaderboardResponse(
      leagueType: json['leagueType'] ?? 'General',
      leagueName: json['leagueName'],
      rankings: (json['rankings'] as List? ?? [])
          .map((r) => LeaderboardItemDto.fromJson(r))
          .toList(),
      currentUserRank: json['currentUserRank'] != null
          ? LeaderboardItemDto.fromJson(json['currentUserRank'])
          : null,
      totalUsers: json['totalUsers'] ?? 0,
    );
  }
}

/// Backend AllLeaguesResponse için model
class AllLeaguesResponse {
  final LeaderboardResponse general;
  final LeaderboardResponse? school;
  final LeaderboardResponse? grade;

  AllLeaguesResponse({
    required this.general,
    this.school,
    this.grade,
  });

  factory AllLeaguesResponse.fromJson(Map<String, dynamic> json) {
    return AllLeaguesResponse(
      general: LeaderboardResponse.fromJson(json['general'] ?? {}),
      school: json['school'] != null
          ? LeaderboardResponse.fromJson(json['school'])
          : null,
      grade: json['grade'] != null
          ? LeaderboardResponse.fromJson(json['grade'])
          : null,
    );
  }
}

/// Backend XpTransactionDto için model
class XpTransactionDto {
  final int id;
  final int amount;
  final String sourceType;
  final String? description;
  final DateTime earnedAt;

  XpTransactionDto({
    required this.id,
    required this.amount,
    required this.sourceType,
    this.description,
    required this.earnedAt,
  });

  factory XpTransactionDto.fromJson(Map<String, dynamic> json) {
    return XpTransactionDto(
      id: json['id'] ?? 0,
      amount: json['amount'] ?? 0,
      sourceType: json['sourceType'] ?? '',
      description: json['description'],
      earnedAt: DateTime.parse(json['earnedAt']),
    );
  }
}

/// Backend GeneralRankDto için model
class GeneralRankDto {
  final int rank;
  final int totalUsers;

  GeneralRankDto({
    required this.rank,
    required this.totalUsers,
  });

  factory GeneralRankDto.fromJson(Map<String, dynamic> json) {
    return GeneralRankDto(
      rank: json['rank'] ?? 0,
      totalUsers: json['totalUsers'] ?? 0,
    );
  }
}

/// Backend SchoolRankDto için model
class SchoolRankDto {
  final int rank;
  final int totalUsers;
  final String schoolName;

  SchoolRankDto({
    required this.rank,
    required this.totalUsers,
    required this.schoolName,
  });

  factory SchoolRankDto.fromJson(Map<String, dynamic> json) {
    return SchoolRankDto(
      rank: json['rank'] ?? 0,
      totalUsers: json['totalUsers'] ?? 0,
      schoolName: json['schoolName'] ?? '',
    );
  }
}

/// Backend GradeRankDto için model
class GradeRankDto {
  final int rank;
  final int totalUsers;
  final int gradeLevel;
  final String gradeName;

  GradeRankDto({
    required this.rank,
    required this.totalUsers,
    required this.gradeLevel,
    required this.gradeName,
  });

  factory GradeRankDto.fromJson(Map<String, dynamic> json) {
    return GradeRankDto(
      rank: json['rank'] ?? 0,
      totalUsers: json['totalUsers'] ?? 0,
      gradeLevel: json['gradeLevel'] ?? 0,
      gradeName: json['gradeName'] ?? '',
    );
  }
}

/// Backend UserXpSummaryDto için model
class UserXpSummaryDto {
  final int userId;
  final int totalXp;
  final int todayXp;
  final int weekXp;
  final int monthXp;
  final int currentStreak;
  final GeneralRankDto generalRank;
  final SchoolRankDto? schoolRank;
  final GradeRankDto? gradeRank;

  UserXpSummaryDto({
    required this.userId,
    required this.totalXp,
    required this.todayXp,
    required this.weekXp,
    required this.monthXp,
    required this.currentStreak,
    required this.generalRank,
    this.schoolRank,
    this.gradeRank,
  });

  factory UserXpSummaryDto.fromJson(Map<String, dynamic> json) {
    return UserXpSummaryDto(
      userId: json['userId'] ?? 0,
      totalXp: json['totalXp'] ?? 0,
      todayXp: json['todayXp'] ?? 0,
      weekXp: json['weekXp'] ?? 0,
      monthXp: json['monthXp'] ?? 0,
      currentStreak: json['currentStreak'] ?? 0,
      generalRank: GeneralRankDto.fromJson(json['generalRank'] ?? {}),
      schoolRank: json['schoolRank'] != null
          ? SchoolRankDto.fromJson(json['schoolRank'])
          : null,
      gradeRank: json['gradeRank'] != null
          ? GradeRankDto.fromJson(json['gradeRank'])
          : null,
    );
  }
}

