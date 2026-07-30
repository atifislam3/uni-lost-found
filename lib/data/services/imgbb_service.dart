import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ImgbbService {
  // Use dotenv to securely retrieve the API Key
  String get _apiKey => dotenv.env['IMGBB_API_KEY'] ?? '';
  static const String _uploadUrl = 'https://api.imgbb.com/1/upload';

  Future<String?> uploadImage(File imageFile) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse('$_uploadUrl?key=$_apiKey'));
      
      // Read image as bytes and add to multipart request
      final file = await http.MultipartFile.fromPath(
        'image', 
        imageFile.path,
      );
      
      request.files.add(file);

      final response = await request.send();
      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        final jsonResult = json.decode(responseData);
        
        // Return the direct URL to the hosted image
        if (jsonResult['success'] == true) {
          return jsonResult['data']['url'] as String;
        }
      }
      return null;
    } catch (e) {
      print('ImgBB Upload Error: $e');
      return null;
    }
  }
}
