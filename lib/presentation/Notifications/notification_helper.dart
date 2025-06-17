import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:googleapis_auth/auth_io.dart' as auth;

class NotificationService {
  static Future<String> getAccessToken() async {
    // Correct JSON format for service account credentials
    final serviceAccountJson = {
      "type": "service_account",
      "project_id": "tawsili",
      "private_key_id": "ac819d938f1c79f558c08c4d8e2d563a2433a35d",
      "private_key": "-----BEGIN PRIVATE KEY-----\nMIIEvwIBADANBgkqhkiG9w0BAQEFAASCBKkwggSlAgEAAoIBAQCswB9xowECpg0G\nAXs69qCFmpKrJPHvABEvAp2OKgrF4ckbjmrq5pSzEj5aWdigmMVvgM+G89Av+Q7E\naB3XSBcHUnrsjeuQy3aqW/y7Wpw1qeNkfANNXHkwKwFv4vf0SIkiYJDijr06avg3\nnN/GwxhHassms3jHceqvLQ6PuwKGhGPTbqm6rQ4e2m2uCuFZ+kCWGvpZZWqjHq2D\nFEoHEKZKYoOhGQzXG+nhRnbwNmxCw+0CsN2bvFTVmbayK9cXWf6EK73suRt20b9h\nMie36rb6VL9ZiZ+spsKynqAUT84pkCQBrn5bA1BDHW78fB+deB+rd1p1+K/2BMTv\nHuesnbQjAgMBAAECggEAFs8f4mQIivN8I7oIAyneLwB7nh+jgWWLtJ55SXSRSz27\nzSjO7X4NeIlk9I60ChxccT5bkwYtNlsBpqWCpH1ZwQyUZhh6V89tjHfXKluqkBwC\n21kpIcqfG7Y0mzPSKQ3MwYkTiD5wNhQ6pYklM3wTVWwAhSHMRYqWgekGk6wNsiSg\nQVDy7jkpgX9t1XQoPpLqvWo00ctUFE7yPJjpfD/pVi0v6vcptJ6b1OtBRVrXAn/p\nn3cg7VD722gty5lc//xStImbXWhgGRg7+PTmr7FF7N2wviGsNNKxNVzIjWPeEoo7\nBdA1kogKW0C6LwnbdxGjx7WjxdheTSN658a8+Olx+QKBgQDaOrl9L8uQiF2/GODy\nj8EbWP6ZtR7HgIARWj8hrWlgGdh3fEOMoBbKzhBLQRxscfHWAOIS7YLleWb1ebMq\n+XEhd64YLfSxJy+RGn+xVGoOhoTXaixqRl4idL11O+zDf+uCux52wDmwV08Y/csN\nAhMTPr/t3Fsexjyo3iFQZXkpeQKBgQDKplNKiUA8+HA/JCLlSVVYVM4CzzLfovJb\nimcrcSMBCb5LvwLuxhx0hjWHaZ0yKdpLw80N6b8E1ZjtypWyX54BBdW9AhCif3jF\nMO5693I7aNU1UZPST6jRtJj/lmfjSUmAt2+Cgu3jiGjIrm66rxXGulqIwVBT0Xe6\nJNAbcUI/ewKBgQCEkLXLATS0eNIR2sgTMRZKSZZnwumOoVWqtNqy14eylCC1/KuA\nCmOuEN0/Ca99hP42VNUAUH16bnQH3ETlbx+1B+Ge2JPS5Y30pFc7Xp8KcdbSkLGo\nYVSfs7C/PYbG/7cN9CM+WejxYSgwc0NchI0X3L90e65ylFOW9VDhaLLgaQKBgQC9\n7CXRjFJ9EeW493gQ5aqrz0cIEQI/3+o96reIWk8REP2c5dasy1Uty/5s+4mM0va4\n3TfXm0MgF8Ns0Nl9Q+nEUaCgtEe807TvMk2/RxtzHGv9vYfJqkiwyQ4/M8oKZJMT\npFdIvMaQ4W467mfuZFsHVe21j19mPsFz3j6ACaSp8wKBgQDClK2DbmsljUrnFoXY\nAoKti3uR90sdn76/ytj8fkhpPhMWTKU5srV4XM9zlwhRH056S2CLz7BSj4AAT1ps\n7FH6HdkAdm3pGCwzgtEZGuRn7mLu8B9Vmy3TEVFl3LszpqtR4/zEY3TUcng/0Jit\n74qX8PX88B/r2/3a0hicHRWlag==\n-----END PRIVATE KEY-----\n",
      "client_email": "test-769@tawsili.iam.gserviceaccount.com",
      "client_id": "104419177315271667098",
      "auth_uri": "https://accounts.google.com/o/oauth2/auth",
      "token_uri": "https://oauth2.googleapis.com/token",
      "auth_provider_x509_cert_url": "https://www.googleapis.com/oauth2/v1/certs",
      "client_x509_cert_url": "https://www.googleapis.com/robot/v1/metadata/x509/test-769%40tawsili.iam.gserviceaccount.com",
      "universe_domain": "googleapis.com"
    };

    final scopes = [
      "https://www.googleapis.com/auth/userinfo.email",
      "https://www.googleapis.com/auth/firebase.database",
      "https://www.googleapis.com/auth/firebase.messaging"
    ];

    // Create credentials
    final credentials = auth.ServiceAccountCredentials.fromJson(serviceAccountJson);

    // Get the access credentials
    final accessCredentials = await auth.obtainAccessCredentialsViaServiceAccount(
      credentials,
      scopes,
      http.Client(),
    );

    return accessCredentials.accessToken.data;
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