// import 'dart:io';

// import 'package:dartz/dartz.dart';
// import 'package:dio/dio.dart';
// import 'package:dog_ai_app/services/api_service.dart';
// import 'package:dog_ai_app/utils/api_endpoints.dart';
// import 'package:dog_ai_app/utils/failures.dart';

// class ImageUploadService {
//   final ApiService _apiService;

//   ImageUploadService({ApiService? apiService}) : _apiService = apiService ?? ApiService();

//   /// Upload image to server and get image URL
//   Future<Either<Failure, String>> uploadImage(File imageFile) async {
//     try {
//       final formData = FormData.fromMap({
//         'image': await MultipartFile.fromFile(
//           imageFile.path,
//           filename: 'image_${DateTime.now().millisecondsSinceEpoch}.jpg',
//         ),
//       });

//       final response = await _apiService.dio.post(
//         ApiEndpoints.uploadImage,
//         data: formData,
//         options: Options(headers: {'Content-Type': 'multipart/form-data'}),
//       );

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         final data = response.data;
//         print('🔍 Image upload response data: $data');
//         final imageUrl = data['data']['url'] ?? data['imageUrl'] ?? data['url'] ?? data['image_url'];
//         print('🔍 Extracted image URL: $imageUrl');
//         if (imageUrl != null && imageUrl.isNotEmpty) {
//           return Right(imageUrl);
//         } else {
//           return Left(ServerFailure('Image URL not found in response'));
//         }
//       } else {
//         return Left(ServerFailure('Failed to upload image: ${response.statusCode}'));
//       }
//     } on DioException catch (e) {
//       if (e.type == DioExceptionType.connectionTimeout || e.type == DioExceptionType.receiveTimeout) {
//         return Left(NetworkFailure('Connection timeout. Please check your internet connection.'));
//       } else if (e.type == DioExceptionType.connectionError) {
//         return Left(NetworkFailure('No internet connection. Please check your network.'));
//       } else {
//         return Left(ServerFailure('Upload failed: ${e.message}'));
//       }
//     } catch (e) {
//       return Left(ServerFailure('Unexpected error: $e'));
//     }
//   }
// }
