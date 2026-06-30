import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/producto.dart';
import '../providers/aut_provider.dart';

class ProductoScreen extends StatefulWidget {
	const ProductoScreen({super.key});

	@override
	State<ProductoScreen> createState() => _ProductoScreenState();
}

class _ProductoScreenState extends State<ProductoScreen> {
	@override
	void initState() {
		super.initState();
		WidgetsBinding.instance.addPostFrameCallback((_) {
			context.read<AuthProvider>().cargarProductos().catchError((Object error, StackTrace stackTrace) {
				debugPrint('Error al cargar productos en initState: $error');
			});
		});
	}

	Future<void> _abrirFormulario({Producto? producto}) async {
		final TextEditingController nombreCtrl =
				TextEditingController(text: producto?.nombre ?? '');
		final TextEditingController precioCtrl =
				TextEditingController(text: producto?.precio ?? '');
		final TextEditingController imagenCtrl =
				TextEditingController(text: producto?.imagen ?? '');

		await showDialog<void>(
			context: context,
			builder: (BuildContext dialogContext) {
				return AlertDialog(
					title: Text(producto == null ? 'Crear producto' : 'Editar producto'),
					content: SingleChildScrollView(
						child: Column(
							mainAxisSize: MainAxisSize.min,
							children: <Widget>[
								TextField(
									controller: nombreCtrl,
									decoration: const InputDecoration(labelText: 'Nombre'),
								),
								const SizedBox(height: 12),
								TextField(
									controller: precioCtrl,
									keyboardType: TextInputType.number,
									decoration: const InputDecoration(labelText: 'Precio'),
								),
								const SizedBox(height: 12),
								TextField(
									controller: imagenCtrl,
									decoration:
											const InputDecoration(labelText: 'URL de imagen'),
								),
							],
						),
					),
					actions: <Widget>[
						TextButton(
							onPressed: () => Navigator.of(dialogContext).pop(),
							child: const Text('Cancelar'),
						),
						ElevatedButton(
							onPressed: () async {
								final String nombre = nombreCtrl.text.trim();
								final String precio = precioCtrl.text.trim();
								final String imagen = imagenCtrl.text.trim();

								if (nombre.isEmpty || precio.isEmpty || imagen.isEmpty) {
									ScaffoldMessenger.of(context).showSnackBar(
										const SnackBar(
											content: Text('Todos los campos son obligatorios'),
										),
									);
									return;
								}

								final AuthProvider provider = context.read<AuthProvider>();
								final Producto payload = Producto(
									id: producto?.id,
									nombre: nombre,
									precio: precio,
									imagen: imagen,
									categoria: producto?.categoria,
								);

								final bool ok = producto == null
										? await provider.crearProducto(payload)
										: await provider.actualizarProducto(payload);

								if (!mounted) {
									return;
								}

								if (ok) {
									Navigator.of(dialogContext).pop();
								}

								final String mensaje = ok
										? (producto == null
												? 'Producto creado correctamente'
												: 'Producto actualizado correctamente')
										: (provider.error ?? 'Ocurrio un error');

								ScaffoldMessenger.of(context).showSnackBar(
									SnackBar(content: Text(mensaje)),
								);
							},
							child: Text(producto == null ? 'Guardar' : 'Actualizar'),
						),
					],
				);
			},
		);
	}

	Future<void> _eliminarProducto(Producto producto) async {
		if (producto.id == null) {
			return;
		}

		final AuthProvider provider = context.read<AuthProvider>();
		final bool ok = await provider.eliminarProducto(producto.id!);
		if (!mounted) {
			return;
		}

		ScaffoldMessenger.of(context).showSnackBar(
			SnackBar(
				content: Text(
					ok
							? 'Producto eliminado correctamente'
							: (provider.error ?? 'No se pudo eliminar'),
				),
			),
		);
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			appBar: AppBar(
				title: const Text('CRUD de Productos'),
			),
			body: Consumer<AuthProvider>(
				builder: (BuildContext context, AuthProvider provider, Widget? child) {
					if (provider.isLoading) {
						return const Center(child: CircularProgressIndicator());
					}

					if (provider.productos.isEmpty) {
						return Center(
							child: Column(
								mainAxisSize: MainAxisSize.min,
								children: <Widget>[
									const Text('No hay productos para mostrar'),
									const SizedBox(height: 8),
									ElevatedButton(
										onPressed: provider.cargarProductos,
										child: const Text('Recargar'),
									),
								],
							),
						);
					}

					return RefreshIndicator(
						onRefresh: provider.cargarProductos,
						child: ListView.separated(
							itemCount: provider.productos.length,
							separatorBuilder: (_, __) => const Divider(height: 1),
							itemBuilder: (BuildContext context, int index) {
								final Producto producto = provider.productos[index];
								return ListTile(
									leading: CircleAvatar(
										backgroundImage: producto.imagen.isNotEmpty
												? NetworkImage(producto.imagen)
												: null,
										child: producto.imagen.isEmpty
												? const Icon(Icons.image_not_supported_outlined)
												: null,
									),
									title: Text(producto.nombre),
									subtitle: Text(
										'Precio: ${producto.precio}${producto.categoria != null ? ' | ${producto.categoria}' : ''}',
									),
									trailing: Wrap(
										spacing: 4,
										children: <Widget>[
											IconButton(
												icon: const Icon(Icons.edit_outlined),
												onPressed: () => _abrirFormulario(producto: producto),
											),
											IconButton(
												icon: const Icon(Icons.delete_outline),
												onPressed: () => _eliminarProducto(producto),
											),
										],
									),
								);
							},
						),
					);
				},
			),
			floatingActionButton: FloatingActionButton(
				onPressed: () => _abrirFormulario(),
				child: const Icon(Icons.add),
			),
		);
	}
}
