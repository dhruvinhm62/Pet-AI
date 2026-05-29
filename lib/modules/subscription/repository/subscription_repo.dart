import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:dog_ai_app/modules/pet_profile/repository/pet_repo.dart';
import 'package:dog_ai_app/modules/subscription/model/subscription_model.dart';
import 'package:dog_ai_app/services/api_service.dart';
import 'package:dog_ai_app/utils/api_endpoints.dart';
import 'package:flutter/material.dart';

abstract class SubscriptionRepository {
  Future<Either<ApiFailure, UserSubscriptionModel>> getSubscriptionStatus();
}

class SubscriptionRepositoryImpl implements SubscriptionRepository {
  // final SecureStorage _secureStorage = SecureStorage();
  final ApiService _apiService = ApiService();
  @override
  Future<Either<ApiFailure, UserSubscriptionModel>> getSubscriptionStatus() async {
    try {
      // final userId = await _secureStorage.readUserId();
      final response = await _apiService.dio.get(
        ApiEndpoints.subscriptionStatus,
        // queryParameters: {'userId': userId ?? ''},
      );
      debugPrint('[SUBSCRIPTION REPO] Response → ${response.data}');
      if (response.statusCode == 200) {
        return Right(UserSubscriptionModel.fromJson(response.data['data']));
      }
      if (response.statusCode == 404) {
        return Left(ApiFailure('Kein Abonnement gefunden'));
      }
      return Left(ApiFailure(response.data['message'] ?? 'Fehler beim Abfragen des Abonnement-Status'));
    } on DioException catch (e) {
      return Left(ApiFailure(e.response?.data['message'] ?? 'Fehler beim Abfragen des Abonnement-Status'));
    } catch (e, s) {
      print(s);
      return Left(ApiFailure('Fehler beim Abfragen des Abonnement-Status: $e'));
    }
  }
}
