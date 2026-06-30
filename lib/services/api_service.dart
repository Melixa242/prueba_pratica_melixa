import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/producto.dart';


class ApiService {
  final String baseUrl = "https://api.escuelajs.co/api/v1/products";
  final _storage = const FlutterSecureStorage();

  Map<String, String> get _defaultHeaders => {
        'Content-Type': 'application/json',
      };

  Future<List<Producto>> getProductos() async {
    final http.Response response = await http.get(
      Uri.parse(baseUrl),
      headers: _defaultHeaders,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
      return data
          .map((item) => Producto.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    throw Exception('No se pudo cargar la lista de productos');
  }

  Future<Producto> crearProducto(Producto producto) async {
    final http.Response response = await http.post(
      Uri.parse(baseUrl),
      headers: _defaultHeaders,
      body: jsonEncode(producto.toJson()),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;
      return Producto.fromJson(data);
    }

    throw Exception('No se pudo crear el producto');
  }

  Future<Producto> actualizarProducto(Producto producto) async {
    if (producto.id == null) {
      throw Exception('El producto no tiene id para actualizar');
    }

    final http.Response response = await http.put(
      Uri.parse('$baseUrl/${producto.id}'),
      headers: _defaultHeaders,
      body: jsonEncode(producto.toJson()),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;
      return Producto.fromJson(data);
    }

    throw Exception('No se pudo actualizar el producto');
  }

  Future<void> eliminarProducto(int id) async {
    final http.Response response = await http.delete(
      Uri.parse('$baseUrl/$id'),
      headers: _defaultHeaders,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }

    throw Exception('No se pudo eliminar el producto');
  }

  Future<http.Response> get(String endpoint) async {
    final String? token = await _storage.read(key: 'token');
    return http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        ..._defaultHeaders,
        if (token != null) 'Authorization': 'Bearer $token',
      },
    );
  }

  Future<http.Response> post(String endpoint, Map<String, dynamic> data) async {
    final String? token = await _storage.read(key: 'token');
    return http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: {
        ..._defaultHeaders,
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(data),
    );
  }

  Future<Producto> mostrarProducto(int id) async {
    final http.Response response = await http.get(
      Uri.parse('$baseUrl/$id'),
      headers: _defaultHeaders,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final Map<String, dynamic> data =
          jsonDecode(response.body) as Map<String, dynamic>;
      return Producto.fromJson(data);
    }

    throw Exception('No se pudo cargar el producto');
  }

}