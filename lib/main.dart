import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const RelayEngineeringApp());
}

class RelayEngineeringApp extends StatelessWidget {
  const RelayEngineeringApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Relay Engineering',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  CollectionReference<Map<String, dynamic>> get relevadores =>
      FirebaseFirestore.instance.collection('Relevadores');

  void mostrarFormulario(
      BuildContext context, {
        DocumentSnapshot<Map<String, dynamic>>? documento,
      }) {
    final datos = documento?.data();

    final codigoController =
    TextEditingController(text: datos?['Codigo']?.toString() ?? '');
    final nombreController =
    TextEditingController(text: datos?['Nombre']?.toString() ?? '');
    final precioController =
    TextEditingController(text: datos?['Precio']?.toString() ?? '');
    final proveedorController =
    TextEditingController(text: datos?['Proveedor']?.toString() ?? '');
    final unidadesController =
    TextEditingController(text: datos?['Unidades']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            documento == null
                ? 'Agregar relevador'
                : 'Actualizar relevador',
          ),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: codigoController,
                  decoration: const InputDecoration(
                    labelText: 'Código',
                  ),
                ),
                TextField(
                  controller: nombreController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                  ),
                ),
                TextField(
                  controller: precioController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Precio',
                  ),
                ),
                TextField(
                  controller: proveedorController,
                  decoration: const InputDecoration(
                    labelText: 'Proveedor',
                  ),
                ),
                TextField(
                  controller: unidadesController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Unidades',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                final codigo = codigoController.text.trim();
                final nombre = nombreController.text.trim();
                final proveedor = proveedorController.text.trim();
                final precio = int.tryParse(precioController.text.trim()) ?? 0;
                final unidades =
                    int.tryParse(unidadesController.text.trim()) ?? 0;

                if (codigo.isEmpty || nombre.isEmpty) {
                  return;
                }

                final informacion = {
                  'Codigo': codigo,
                  'Nombre': nombre,
                  'Precio': precio,
                  'Proveedor': proveedor,
                  'Unidades': unidades,
                };

                if (documento == null) {
                  await relevadores.doc(codigo).set(informacion);
                } else {
                  await documento.reference.update(informacion);
                }

                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  void confirmarEliminacion(
      BuildContext context,
      DocumentSnapshot<Map<String, dynamic>> documento,
      ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminar relevador'),
          content: const Text(
            '¿Deseas eliminar este relevador de la base de datos?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                await documento.reference.delete();

                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Relay Engineering',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Relevadores de protección',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Información almacenada en Cloud Firestore.',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: relevadores.snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error al consultar Firestore:\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final documentos = snapshot.data?.docs ?? [];

                if (documentos.isEmpty) {
                  return const Center(
                    child: Text(
                      'No existen relevadores registrados.',
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: documentos.length,
                  itemBuilder: (context, index) {
                    final documento = documentos[index];
                    final datos = documento.data();

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.electric_bolt),
                        ),
                        title: Text(
                          datos['Codigo']?.toString() ?? documento.id,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          '${datos['Nombre'] ?? ''}\n'
                              'Proveedor: ${datos['Proveedor'] ?? ''} | '
                              'Unidades: ${datos['Unidades'] ?? 0}',
                        ),
                        isThreeLine: true,
                        onTap: () => mostrarFormulario(
                          context,
                          documento: documento,
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => confirmarEliminacion(
                            context,
                            documento,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => mostrarFormulario(context),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
    );
  }
}