import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/api_service.dart';

class ProductoProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  List<Producto> _Producto = [];
  List<Producto> _filteredProductos = [];
  bool _isLoading = false;

  List<Producto> get productos => _filteredProductos;
  bool get isLoading => _isLoading;

  Future<void> fetchProductos() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _apiService.get('/productos');
      if (response.statusCode == 200) {
        List<dynamic> data = jsonDecode(response.body);
        _Producto = data.map((item) => Producto.fromJson(item)).toList();
        _filteredProductos = List.from(_Producto);
      }
    } catch (e) {
      debugPrint('Error fetchProductos: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  void searchProductos(String query) {
    if (query.isEmpty) {
      _filteredProductos = List.from(_Producto);
    } else {
      _filteredProductos = _Producto.where((p) {
        final nameMatch = p.nombre.toLowerCase().contains(query.toLowerCase());
        return nameMatch ;
      }).toList();
    }
    notifyListeners();
  }

  Future<bool> createProducto(Producto producto) async {
    try {
      final response = await _apiService.post('/productos', producto.toJson());
      if (response.statusCode == 201) {
        await fetchProductos();
        return true;
      }
    } catch (e) {
      debugPrint('Error createProducto: $e');
    }
    return false;
  }

  Future<bool> updateProducto(Producto producto) async {
    try {
      final response = await _apiService.post('/productos/${producto.id}?_method=PUT', producto.toJson());
      if (response.statusCode == 200) {
        await fetchProductos();
        return true;
      }
    } catch (e) {
      debugPrint('Error updateProducto: $e');
    }
    return false;
  }

  Future<bool> deleteProducto(int id) async {
    try {
      final response = await _apiService.post('/productos/$id?_method=DELETE', {});
      if (response.statusCode == 200) {
        _Producto.removeWhere((p) => p.id == id);
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('Error deleteProducto: $e');
    }
    return false;
  }
}
