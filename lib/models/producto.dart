class Producto {
  final int? id;
  final String imagen;
  final String nombre;
  final String precio;
  final String? categoria;

  Producto({
    this.id,
    required this.imagen,
    required this.nombre,
    required this.precio,
    this.categoria,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    final categoriaRaw = json['categoria'] ?? json['category'];
    final imagenRaw = json['imagen'] ?? json['images'];

    return Producto(
      id: json['id'] as int?,
      imagen: imagenRaw is List ? imagenRaw.first.toString() : (imagenRaw ?? '').toString(),
      nombre: (json['nombre'] ?? json['title'] ?? '').toString(),
      precio: (json['precio'] ?? json['price'] ?? '').toString(),
      categoria: categoriaRaw is Map
          ? (categoriaRaw['name'] ?? '').toString()
          : (categoriaRaw?.toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': nombre,
      'price': double.tryParse(precio) ?? 0,
      'description': 'Producto creado desde la app Flutter',
      'categoryId': 1,
      'images': [imagen],
    };
  }

 
  }

