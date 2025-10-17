import 'package:flutter/material.dart';

// Ship Types theo Hasbro standard
enum ShipType {
  carrier(5, '🛩️', 'Aircraft Carrier'),
  battleship(4, '🚢', 'Battleship'),
  cruiser(3, '🚤', 'Cruiser'),
  submarine(3, '🤿', 'Submarine'),
  destroyer(2, '⚓', 'Destroyer');

  const ShipType(this.size, this.icon, this.displayName);
  final int size;
  final String icon;
  final String displayName;
}

// Mine Types
enum MineType {
  standard('💣', 'Standard Mine', 15),
  magnetic('🧲', 'Magnetic Mine', 20),
  proximity('📡', 'Proximity Mine', 25);

  const MineType(this.icon, this.displayName, this.energyCost);
  final String icon;
  final String displayName;
  final int energyCost;
}

// Ship-based Skills
enum BattleshipSkill {
  // Carrier Skills
  radarScan('🔍', 'Radar Scan', 20, 3, ShipType.carrier, '3x3 area scan'),
  airStrike('💥', 'Air Strike', 30, 4, ShipType.carrier, '2x2 area attack'),
  
  // Battleship Skills
  artilleryStrike('🎯', 'Artillery Strike', 25, 3, ShipType.battleship, 'Pierces armor'),
  
  // Cruiser Skills
  sonarPing('📊', 'Sonar Ping', 15, 2, ShipType.cruiser, 'Cross pattern detection'),
  
  // Submarine Skills
  torpedoStrike('🚀', 'Torpedo Strike', 20, 3, ShipType.submarine, 'Ignores mines'),
  stealthMode('👻', 'Stealth Mode', 25, 5, ShipType.submarine, 'Invisible 3 turns'),
  
  // Destroyer Skills
  depthCharge('💢', 'Depth Charge', 18, 2, ShipType.destroyer, 'Anti-submarine'),
  electronicWarfare('⚡', 'Electronic Warfare', 22, 4, ShipType.destroyer, 'Jam radar 2 turns');

  const BattleshipSkill(this.icon, this.displayName, this.energyCost, this.cooldown, this.requiredShip, this.description);
  final String icon;
  final String displayName;
  final int energyCost;
  final int cooldown;
  final ShipType requiredShip;
  final String description;
}

// Game State
enum GamePhase {
  placement,
  mineDeployment,
  battle,
  gameOver
}

enum AttackResult {
  miss,
  hit,
  sunk,
  mine,
  blocked
}

// Game Models
class BattleshipGame {
  final String gameId;
  final String player1Id;
  final String? player2Id;
  final GamePhase phase;
  final String currentTurn;
  final int player1Energy;
  final int player2Energy;
  final Map<String, int> skillCooldowns;
  final List<Ship> player1Fleet;
  final List<Ship> player2Fleet;
  final List<Mine> player1Mines;
  final List<Mine> player2Mines;
  final List<Attack> attackHistory;
  final DateTime createdAt;
  final DateTime? updatedAt;

  BattleshipGame({
    required this.gameId,
    required this.player1Id,
    this.player2Id,
    required this.phase,
    required this.currentTurn,
    required this.player1Energy,
    required this.player2Energy,
    required this.skillCooldowns,
    required this.player1Fleet,
    required this.player2Fleet,
    required this.player1Mines,
    required this.player2Mines,
    required this.attackHistory,
    required this.createdAt,
    this.updatedAt,
  });
}

class Ship {
  final ShipType type;
  final List<GridPosition> positions;
  final bool isHorizontal;
  final List<bool> hitPositions;
  final bool isSunk;

  Ship({
    required this.type,
    required this.positions,
    required this.isHorizontal,
    required this.hitPositions,
    required this.isSunk,
  });

  bool get isDestroyed => hitPositions.every((hit) => hit);
}

class Mine {
  final MineType type;
  final GridPosition position;
  final bool isTriggered;

  Mine({
    required this.type,
    required this.position,
    required this.isTriggered,
  });
}

class GridPosition {
  final int x;
  final int y;

  GridPosition(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GridPosition && runtimeType == other.runtimeType && x == other.x && y == other.y;

  @override
  int get hashCode => x.hashCode ^ y.hashCode;

  @override
  String toString() => '${String.fromCharCode(65 + x)}${y + 1}';
}

class Attack {
  final GridPosition position;
  final AttackResult result;
  final String playerId;
  final BattleshipSkill? skillUsed;
  final DateTime timestamp;

  Attack({
    required this.position,
    required this.result,
    required this.playerId,
    this.skillUsed,
    required this.timestamp,
  });
}

// UI Models
class SkillButtonData {
  final BattleshipSkill skill;
  final bool isAvailable;
  final int remainingCooldown;
  final bool hasRequiredShip;

  SkillButtonData({
    required this.skill,
    required this.isAvailable,
    required this.remainingCooldown,
    required this.hasRequiredShip,
  });
}

class GameStats {
  final int shipsRemaining;
  final int energy;
  final int minesRemaining;
  final int turnNumber;
  final String gameTime;

  GameStats({
    required this.shipsRemaining,
    required this.energy,
    required this.minesRemaining,
    required this.turnNumber,
    required this.gameTime,
  });
}
