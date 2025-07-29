// import 'package:dio/dio.dart';
// import '../../../app/constants.dart';
// import 'complaint_details_model.dart';
//
// class ApiService {
//   final Dio _dio = Dio();
//
//
//   Future<ComplaintDetails> getComplaintDetails(String complaintId) async {
//     final String url = '${Constants.baseUrl1}/client/complaints/1/$complaintId';
//
//     try {
//       final response = await _dio.get(url);
//
//       if (response.statusCode == 200) {
//         return ComplaintDetails.fromJson(response.data);
//       } else {
//         throw Exception(
//             'Failed to load complaint details. Status code: ${response.statusCode}');
//       }
//     } on DioException catch (e) {
//       throw Exception('Dio error: ${e.message}');
//     } catch (e) {
//       throw Exception('Unexpected error: $e');
//     }
//   }
//
//
//   Future<ComplaintDetails> submitComplaint(Map<String, dynamic> complaintData) async {
//     try {
//       final response = await _dio.post(
//           '${Constants.baseUrl1}/client/complaints/submit',
//         options: Options(headers: {
//           'Content-Type': 'application/json',
//         }),
//       );
//
//       if (response.statusCode == 201) {
//         return ComplaintDetails.fromJson(response.data);
//       } else {
//         throw Exception(
//             'Failed to submit complaint. Status code: ${response.statusCode}');
//       }
//     } on DioException catch (e) {
//       throw Exception('Dio error during submission: ${e.message}');
//     } catch (e) {
//       throw Exception('Unexpected error during submission: $e');
//     }
//   }
// }
