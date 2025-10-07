import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:googleapis_auth/auth_io.dart' as auth;
// To use rootBundle, you might need to import this:
// import 'package:flutter/services.dart' show rootBundle;

class NotificationService {
  static Future<String> getAccessToken() async {
    // TODO: Implement a secure way to load your service account credentials.
    // Do not commit your credentials to version control.
    // One way is to add the JSON file to your assets and load it at runtime.
    // Make sure to add the asset file to your .gitignore.
    //
    // Example:
    // final String response = await rootBundle.loadString('assets/credentials.json');
    // final serviceAccountJson = json.decode(response);

    // Replace the line below with your actual implementation.
    throw UnimplementedError('Securely load your service account credentials and then remove this error.');

    // Once you have your 'serviceAccountJson', you can use the rest of the code:
    /*
    final scopes = [
      "https://www.googleapis.com/auth/userinfo.email",
      "https://www.googleapis.com/auth/firebase.database",
      "https://www.googleapis.com/auth/firebase.messaging"
    ];

    final credentials = auth.ServiceAccountCredentials.fromJson(serviceAccountJson);

    final accessCredentials = await auth.obtainAccessCredentialsViaServiceAccount(
      credentials,
      scopes,
      http.Client(),
    );

    return accessCredentials.accessToken.data;
    */
  }

  static Future<bool> sendNotification(String deviceToken, String title, String body) async {
    final String accessToken = await getAccessToken();
    const String endpointFCM = 'https://fcm.googleapis.com/v1/projects/tawsili/messages:send';

    final Map<String, dynamic> message = {
      'message': {
        'token': deviceToken,
        'notification': {
          "title": title,
          "body": body
        },
        'data': {
          "route": "serviceScreen"
        }
      }
    };

    try {
      final http.Response response = await http.post(
          Uri.parse(endpointFCM),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $accessToken'
          },
          body: jsonEncode(message)
      );

      if (response.statusCode == 200) {
        print('Notification sent successfully');
        return true; // Return true for success
      } else {
        print('Failed to send notification. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
        return false; // Return false for failure
      }
    } catch (e) {
      print('Error sending notification: $e');
      return false; // Return false for error
    }
  }
}
