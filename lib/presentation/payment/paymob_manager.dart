// import 'package:dio/dio.dart';
// import 'package:firebase_helpers/firebase_helpers.dart';
// import '../../app/constants.dart';
// import '../../domain/models/user.dart';
//
// class PaymobManager{
//   Dio dio = Dio();
//   Future<String> payWithPaymob(int amount) async{
//     try{
// String token = await getToken();
// int orderId = await getOrderId(token: token, amount: (100*amount).toString());
// String paymentKey = await getPaymentKey(token: token,orderId: orderId.toString(),amount: (100 *amount).toString());
//     return paymentKey;
//
//     }catch(e){
// rethrow;
//     }
//
//   }
//
//
//
//
//
//     Future<String> getToken() async{
//     try{
//       Response response = await dio.post('https://accept.paymob.com/api/auth/tokens',
//           data: {"api_key":Constants.PAY_MOB_API_KEY}
//       );
//       return response.data['token'];
//     }catch(e){
// rethrow;
//     } }
//   Future<int> getOrderId({required String token,required String amount}) async{
//     try {
//       Response response = await dio.post(
//           'https://accept.paymob.com/api/ecommerce/orders',
//           data: {
//             'auth_token': token,
//             "delivery_needed": "true",
//             "amount_cents": amount,
//             "currency": "EGP",
//             "items": []
//           });
//       return response.data['id'];
//     }catch(e){
//       rethrow;
//     }
//   }
//   Future<String> getPaymentKey({required String token,required String orderId,required String amount}) async{
//     try{
//       User? user = await FirebaseHelper().getCurrentUserData();
//       Response response = await dio.post('https://accept.paymob.com/api/acceptance/payment_keys',
//           data: {
//         'auth_token':token,
//             "amount_cents": amount,
//             "currency":"EGP",
//             "integration_id":4539675,
//             "lock_order_when_paid":"false",
//             "order_id":orderId,
//             "billing_data":{
//           "apartment": "NA",
//               "email":user!.email,
//               "floor":"NA",
//               "name":user.name,
//               "street":"NA",
//               "building":"NA",
//               "shipping_method":"NA",
//               "postal_code":"NA",
//               "city":"NA",
//               "state":"NA"
//
//
//
//             }
//           });
//       return response.data['token'];
//
//     }catch(e){
// rethrow;
//     }
//
//   }
//
//
// }
//
