import 'dart:convert';

String storageName(String id) {
  return base64Url.encode(utf8.encode(id)).replaceAll('=', '');
}
