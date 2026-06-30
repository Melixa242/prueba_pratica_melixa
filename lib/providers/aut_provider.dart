
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/producto.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  final List<Producto> _productos = [];
  bool _isLoading = false;
  String? _error;

  List<Producto> get productos => List.unmodifiable(_productos);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> cargarProductos() async {
    _setLoading(true);
    _error = null;

    try {
      final List<Producto> data = await _apiService.getProductos();
      _productos
        ..clear()
        ..addAll(data);
    } catch (e) {
      _error = 'Error al cargar productos: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> crearProducto(Producto producto) async {
    _error = null;
    try {
      final Producto creado = await _apiService.crearProducto(producto);
      _productos.insert(0, creado);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error al crear producto: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> actualizarProducto(Producto producto) async {
    _error = null;
    try {
      final Producto actualizado = await _apiService.actualizarProducto(producto);
      final int index = _productos.indexWhere((item) => item.id == producto.id);
      if (index != -1) {
        _productos[index] = actualizado;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = 'Error al actualizar producto: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> eliminarProducto(int id) async {
    _error = null;
    try {
      await _apiService.eliminarProducto(id);
      _productos.removeWhere((item) => item.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Error al eliminar producto: $e';
      notifyListeners();
      return false;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
  Future<Object> mostrarProducto( int id) async {
    _error = null;
    try {
      final Producto producto = await _apiService.mostrarProducto(id);
      return producto;
    } catch (e) {
      _error = 'Error al mostrar producto: $e';
      notifyListeners();
      return [];
    }

  }


}