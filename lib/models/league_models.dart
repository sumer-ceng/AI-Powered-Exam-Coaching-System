/// Backend LeagueDto için model
class LeagueDto {
  final int id;
  final String name;
  final int minXp;
  final int? maxXp;
  final String? leagueColor;
  final String? icon;
  final int rankOrder;

  LeagueDto({
    required this.id,
    required this.name,
    required this.minXp,
    this.maxXp,
    this.leagueColor,
    this.icon,
    required this.rankOrder,
  });

  factory LeagueDto.fromJson(Map<String, dynamic> json) {
    return LeagueDto(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      minXp: json['minXp'] ?? 0,
      maxXp: json['maxXp'],
      leagueColor: json['leagueColor'],
      icon: json['icon'],
      rankOrder: json['rankOrder'] ?? 0,
    );
  }

  /// Lig rengi (hex string'den Color'a çevirme için)
  int get colorValue {
    if (leagueColor == null || leagueColor!.isEmpty) {
      return 0xFF9E9E9E; // Default gray
    }
    try {
      String hex = leagueColor!.replaceFirst('#', '');
      if (hex.length == 6) {
        hex = 'FF$hex';
      }
      return int.parse(hex, radix: 16);
    } catch (e) {
      return 0xFF9E9E9E;
    }
  }
}

/// Kullanıcının mevcut lig durumu
class UserLeagueDto {
  final int userId;
  final String userName;
  final int totalXp;
  final LeagueDto currentLeague;
  final LeagueDto? nextLeague;
  final int xpInCurrentLeague;
  final int xpToNextLeague;
  final double progressPercentage;
  final int rankInLeague;
  final int totalUsersInLeague;

  UserLeagueDto({
    required this.userId,
    required this.userName,
    required this.totalXp,
    required this.currentLeague,
    this.nextLeague,
    required this.xpInCurrentLeague,
    required this.xpToNextLeague,
    required this.progressPercentage,
    required this.rankInLeague,
    required this.totalUsersInLeague,
  });

  factory UserLeagueDto.fromJson(Map<String, dynamic> json) {
    return UserLeagueDto(
      userId: json['userId'] ?? 0,
      userName: json['userName'] ?? '',
      totalXp: json['totalXp'] ?? 0,
      currentLeague: LeagueDto.fromJson(json['currentLeague'] ?? {}),
      nextLeague: json['nextLeague'] != null 
          ? LeagueDto.fromJson(json['nextLeague']) 
          : null,
      xpInCurrentLeague: json['xpInCurrentLeague'] ?? 0,
      xpToNextLeague: json['xpToNextLeague'] ?? 0,
      progressPercentage: (json['progressPercentage'] ?? 0).toDouble(),
      rankInLeague: json['rankInLeague'] ?? 0,
      totalUsersInLeague: json['totalUsersInLeague'] ?? 0,
    );
  }
}

/// Lig geçmişi DTO
class UserLeagueHistoryDto {
  final int id;
  final LeagueDto league;
  final DateTime startDate;
  final DateTime? endDate;
  final int? finalXp;
  final int? finalRank;
  final bool isCurrent;

  UserLeagueHistoryDto({
    required this.id,
    required this.league,
    required this.startDate,
    this.endDate,
    this.finalXp,
    this.finalRank,
    required this.isCurrent,
  });

  factory UserLeagueHistoryDto.fromJson(Map<String, dynamic> json) {
    return UserLeagueHistoryDto(
      id: json['id'] ?? 0,
      league: LeagueDto.fromJson(json['league'] ?? {}),
      startDate: DateTime.parse(json['startDate']),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
      finalXp: json['finalXp'],
      finalRank: json['finalRank'],
      isCurrent: json['isCurrent'] ?? false,
    );
  }
}

/// Lig sıralaması - Belirli bir ligteki kullanıcılar
class LeagueLeaderboardDto {
  final LeagueDto league;
  final List<LeagueLeaderboardItemDto> rankings;
  final int totalUsers;
  final LeagueLeaderboardItemDto? currentUserRank;

  LeagueLeaderboardDto({
    required this.league,
    required this.rankings,
    required this.totalUsers,
    this.currentUserRank,
  });

  factory LeagueLeaderboardDto.fromJson(Map<String, dynamic> json) {
    return LeagueLeaderboardDto(
      league: LeagueDto.fromJson(json['league'] ?? {}),
      rankings: (json['rankings'] as List? ?? [])
          .map((r) => LeagueLeaderboardItemDto.fromJson(r))
          .toList(),
      totalUsers: json['totalUsers'] ?? 0,
      currentUserRank: json['currentUserRank'] != null
          ? LeagueLeaderboardItemDto.fromJson(json['currentUserRank'])
          : null,
    );
  }
}

/// Lig sıralaması item
class LeagueLeaderboardItemDto {
  final int rank;
  final int userId;
  final String name;
  final String surname;
  final String? avatarUrl;
  final int totalXp;
  final int currentStreak;
  final bool isCurrentUser;

  LeagueLeaderboardItemDto({
    required this.rank,
    required this.userId,
    required this.name,
    required this.surname,
    this.avatarUrl,
    required this.totalXp,
    required this.currentStreak,
    required this.isCurrentUser,
  });

  factory LeagueLeaderboardItemDto.fromJson(Map<String, dynamic> json) {
    return LeagueLeaderboardItemDto(
      rank: json['rank'] ?? 0,
      userId: json['userId'] ?? 0,
      name: json['name'] ?? '',
      surname: json['surname'] ?? '',
      avatarUrl: json['avatarUrl'],
      totalXp: json['totalXp'] ?? 0,
      currentStreak: json['currentStreak'] ?? 0,
      isCurrentUser: json['isCurrentUser'] ?? false,
    );
  }

  String get fullName => '$name $surname';
}

/// Tüm ligler ve kullanıcı sayıları
class AllLeaguesOverviewDto {
  final List<LeagueOverviewItemDto> leagues;
  final int? currentUserLeagueId;

  AllLeaguesOverviewDto({
    required this.leagues,
    this.currentUserLeagueId,
  });

  factory AllLeaguesOverviewDto.fromJson(Map<String, dynamic> json) {
    return AllLeaguesOverviewDto(
      leagues: (json['leagues'] as List? ?? [])
          .map((l) => LeagueOverviewItemDto.fromJson(l))
          .toList(),
      currentUserLeagueId: json['currentUserLeagueId'],
    );
  }
}

/// Lig özeti item
class LeagueOverviewItemDto {
  final LeagueDto league;
  final int totalUsers;
  final bool isCurrentUserLeague;

  LeagueOverviewItemDto({
    required this.league,
    required this.totalUsers,
    required this.isCurrentUserLeague,
  });

  factory LeagueOverviewItemDto.fromJson(Map<String, dynamic> json) {
    return LeagueOverviewItemDto(
      league: LeagueDto.fromJson(json['league'] ?? {}),
      totalUsers: json['totalUsers'] ?? 0,
      isCurrentUserLeague: json['isCurrentUserLeague'] ?? false,
    );
  }
}

/// Lig değişikliği bilgisi
class LeagueChangeDto {
  final bool hasChanged;
  final LeagueDto? previousLeague;
  final LeagueDto? newLeague;
  final String? message;
  final bool isPromotion;

  LeagueChangeDto({
    required this.hasChanged,
    this.previousLeague,
    this.newLeague,
    this.message,
    required this.isPromotion,
  });

  factory LeagueChangeDto.fromJson(Map<String, dynamic> json) {
    return LeagueChangeDto(
      hasChanged: json['hasChanged'] ?? false,
      previousLeague: json['previousLeague'] != null
          ? LeagueDto.fromJson(json['previousLeague'])
          : null,
      newLeague: json['newLeague'] != null
          ? LeagueDto.fromJson(json['newLeague'])
          : null,
      message: json['message'],
      isPromotion: json['isPromotion'] ?? false,
    );
  }
}

