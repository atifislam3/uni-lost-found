import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ImgbbService {
  // Hardcoded API key for MVP simplicity (as requested)
  static const String _apiKey = '6ce561e63f75025d79f41fd5a1163594';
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
