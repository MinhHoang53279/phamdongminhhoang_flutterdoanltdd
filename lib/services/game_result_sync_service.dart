import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/pending_game_result.dart';
import 'api_service.dart';

/// Service quản lý lưu và sync kết quả game
/// - Offline-first: Lưu local trước, sync sau
/// - Chỉ giữ 1 bản gần nhất cho mỗi game type
/// - Auto-sync khi có mạng
class GameResultSyncService {
  static final GameResultSyncService _instance = GameResultSyncService._internal();
  factory GameResultSyncService() => _instance;
  GameResultSyncService._internal();

  final ApiService _apiService = ApiService();
  
  static const String _pendingResultsKey = 'game_results_pending';
  static const Uuid _uuid = Uuid();

  /// Lưu kết quả game vào local + sync nếu có mạng
  /// ✅ Chỉ giữ 1 bản gần nhất cho mỗi game type
  Future<void> recordGameResult({
    required String gameType,
    required bool isWin,
    int score = 0,
    required int timeSeconds,
    int moves = 0,
    int errors = 0,
    int hintsUsed = 0,
    String difficulty = 'medium',
  }) async {
    try {
      // 1. TẠO RESULT
      final result = PendingGameResult(
        id: _uuid.v4(),
        gameType: gameType,
        isWin: isWin,
        score: score,
        timeSeconds: timeSeconds,
        moves: moves,
        errors: errors,
        hintsUsed: hintsUsed,
        difficulty: difficulty,
        timestamp: DateTime.now(),
        isSynced: false,
      );

      debugPrint('📊 [GameResult] Recording: $gameType - ${isWin ? "WIN" : "LOSS"}');
      debugPrint('   Score: $score, Time: ${timeSeconds}s, Moves: $moves');

      // 2. LƯU VÀO LOCAL (CHỈ GIỮ 1 BẢN GẦN NHẤT CHO MỖI GAME TYPE)
      await _saveLatestResult(result);
      debugPrint('✅ [GameResult] Saved locally: ${result.id}');

      // 3. KIỂM TRA MẠNG VÀ SYNC NGAY NẾU CÓ
      final hasNetwork = await _checkNetwork();
      if (hasNetwork) {
        debugPrint('🌐 [GameResult] Network available - syncing immediately');
        await _syncPendingResults();
      } else {
        debugPrint('📴 [GameResult] No network - will sync later');
      }
    } catch (e) {
      debugPrint('❌ [GameResult] Error recording: $e');
      // Không throw exception để không crash app
    }
  }

  /// Lưu result mới, chỉ giữ 1 bản gần nhất cho mỗi game type
  Future<void> _saveLatestResult(PendingGameResult newResult) async {
    final prefs = await SharedPreferences.getInstance();
    final existingJson = prefs.getString(_pendingResultsKey) ?? '[]';
    final List<dynamic> results = jsonDecode(existingJson);

    // Xóa result cũ của cùng game type
    results.removeWhere((r) => r['gameType'] == newResult.gameType);

    // Thêm result mới
    results.add(newResult.toJson());

    // Lưu lại
    await prefs.setString(_pendingResultsKey, jsonEncode(results));
    debugPrint('💾 [GameResult] Saved (total pending: ${results.length})');
  }

  /// Sync tất cả pending results lên server
  Future<void> _syncPendingResults() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existingJson = prefs.getString(_pendingResultsKey);
      if (existingJson == null || existingJson == '[]') {
        debugPrint('📭 [GameResult] No pending results to sync');
        return;
      }

      final List<dynamic> results = jsonDecode(existingJson);
      if (results.isEmpty) return;

      debugPrint('🔄 [GameResult] Syncing ${results.length} pending results...');

      final List<dynamic> remainingResults = [];

      for (var resultJson in results) {
        final result = PendingGameResult.fromJson(resultJson as Map<String, dynamic>);

        if (result.isSynced) {
          debugPrint('⏭️ [GameResult] Already synced: ${result.id}');
          continue;
        }

        try {
          // GỌI API ĐỂ SUBMIT
          await _apiService.submitGameResult(
            gameType: result.gameType,
            isWin: result.isWin,
            score: result.score,
            timeSeconds: result.timeSeconds,
            moves: result.moves,
            errors: result.errors,
            hintsUsed: result.hintsUsed,
            difficulty: result.difficulty,
            timestamp: result.timestamp,
          );

          debugPrint('✅ [GameResult] Synced: ${result.gameType} - ${result.id}');
          // KHÔNG GIỮ LẠI (đã sync thành công)
        } catch (e) {
          debugPrint('❌ [GameResult] Sync failed: ${result.id} - $e');
          // GIỮ LẠI ĐỂ SYNC SAU
          remainingResults.add(resultJson);
        }
      }

      // CẬP NHẬT LẠI DANH SÁCH PENDING
      await prefs.setString(_pendingResultsKey, jsonEncode(remainingResults));
      debugPrint('📊 [GameResult] Sync complete. Remaining: ${remainingResults.length}');
    } catch (e) {
      debugPrint('❌ [GameResult] Sync error: $e');
    }
  }

  /// Kiểm tra kết nối mạng
  Future<bool> _checkNetwork() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    } catch (e) {
      debugPrint('❌ [GameResult] Network check error: $e');
      return false;
    }
  }

  /// Gọi khi app khởi động - Auto sync pending results
  Future<void> syncOnAppStart() async {
    try {
      debugPrint('🚀 [GameResult] App started - checking pending results...');
      final hasNetwork = await _checkNetwork();
      if (hasNetwork) {
        await _syncPendingResults();
      } else {
        debugPrint('📴 [GameResult] No network on app start');
      }
    } catch (e) {
      debugPrint('❌ [GameResult] App start sync error: $e');
    }
  }

  /// Lấy số lượng pending results
  Future<int> getPendingCount() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existingJson = prefs.getString(_pendingResultsKey) ?? '[]';
      final List<dynamic> results = jsonDecode(existingJson);
      return results.where((r) => r['isSynced'] != true).length;
    } catch (e) {
      debugPrint('❌ [GameResult] Get pending count error: $e');
      return 0;
    }
  }

  /// Lấy tất cả pending results (for debugging)
  Future<List<PendingGameResult>> getAllPending() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existingJson = prefs.getString(_pendingResultsKey) ?? '[]';
      final List<dynamic> results = jsonDecode(existingJson);
      return results
          .map((r) => PendingGameResult.fromJson(r as Map<String, dynamic>))
          .where((r) => !r.isSynced)
          .toList();
    } catch (e) {
      debugPrint('❌ [GameResult] Get all pending error: $e');
      return [];
    }
  }

  /// Xóa tất cả pending results (for debugging/testing)
  Future<void> clearAllPending() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_pendingResultsKey);
      debugPrint('🗑️ [GameResult] All pending results cleared');
    } catch (e) {
      debugPrint('❌ [GameResult] Clear error: $e');
    }
  }
}

