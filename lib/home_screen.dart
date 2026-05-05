import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'main.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // --- FUNCIÓN PARA BORRAR (DELETE) ---
  void _borrarAuto(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar auto?'),
        content: const Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCELAR')),
          TextButton(
            onPressed: () {
              FirebaseFirestore.instance.collection('autos').doc(id).delete();
              Navigator.pop(ctx);
            },
            child: const Text('ELIMINAR', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // --- FUNCIÓN PARA AGREGAR O EDITAR (CREATE / UPDATE) ---
  void _mostrarFormulario(BuildContext context, {String? id, Map<String, dynamic>? data}) {
    final modeloCtrl = TextEditingController(text: data != null ? data['modelo'] : '');
    final marcaCtrl = TextEditingController(text: data != null ? data['marca'] : '');
    final urlCtrl = TextEditingController(text: data != null ? data['urlImagen'] : '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          top: 25, left: 25, right: 25,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(id == null ? 'Nuevo Auto' : 'Editar Auto', 
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: MyApp.azulCian)),
            const SizedBox(height: 20),
            TextField(controller: modeloCtrl, decoration: const InputDecoration(labelText: 'Modelo')),
            const SizedBox(height: 10),
            TextField(controller: marcaCtrl, decoration: const InputDecoration(labelText: 'Marca')),
            const SizedBox(height: 10),
            TextField(controller: urlCtrl, decoration: const InputDecoration(labelText: 'URL de Imagen')),
            const SizedBox(height: 25),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: MyApp.azulCian,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              onPressed: () {
                final nuevoData = {
                  'modelo': modeloCtrl.text,
                  'marca': marcaCtrl.text,
                  'urlImagen': urlCtrl.text,
                  'fecha': Timestamp.now(),
                };

                if (id == null) {
                  FirebaseFirestore.instance.collection('autos').add(nuevoData);
                } else {
                  FirebaseFirestore.instance.collection('autos').doc(id).update(nuevoData);
                }
                Navigator.pop(context);
              },
              child: Text(id == null ? 'GUARDAR' : 'ACTUALIZAR'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('IAmoviles Agencia'),
          actions: [
            IconButton(icon: const Icon(Icons.logout), onPressed: () => FirebaseAuth.instance.signOut()),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.table_rows), text: 'TABLA'),
              Tab(icon: Icon(Icons.grid_view_rounded), text: 'GRID'),
            ],
          ),
        ),
        body: StreamBuilder(
          stream: FirebaseFirestore.instance.collection('autos').orderBy('fecha', descending: true).snapshots(),
          builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final docs = snapshot.data!.docs;

            return TabBarView(
              children: [
                // --- VISTA TABLA CON EDITAR Y BORRAR ---
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                    child: DataTable(
                      columnSpacing: 15,
                      columns: const [
                        DataColumn(label: Text('Auto')),
                        DataColumn(label: Text('Modelo')),
                        DataColumn(label: Text('Acciones')),
                      ],
                      rows: docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        return DataRow(cells: [
                          DataCell(Image.network(data['urlImagen'], width: 40, errorBuilder: (_,__,___) => const Icon(Icons.car_repair))),
                          DataCell(Text(data['modelo'])),
                          DataCell(Row(
                            children: [
                              IconButton(icon: const Icon(Icons.edit, color: Colors.blue, size: 20), 
                                onPressed: () => _mostrarFormulario(context, id: doc.id, data: data)),
                              IconButton(icon: const Icon(Icons.delete, color: Colors.red, size: 20), 
                                onPressed: () => _borrarAuto(context, doc.id)),
                            ],
                          )),
                        ]);
                      }).toList(),
                    ),
                  ),
                ),

                // --- VISTA GRID CON MENÚ DE OPCIONES ---
                GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, childAspectRatio: 0.75, crossAxisSpacing: 15, mainAxisSpacing: 15,
                  ),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    return Card(
                      elevation: 4,
                      clipBehavior: Clip.antiAlias,
                      child: Stack( // Usamos Stack para poner botones sobre la imagen
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: Image.network(data['urlImagen'], fit: BoxFit.cover, width: double.infinity)),
                              Padding(
                                padding: const EdgeInsets.all(8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(data['modelo'], style: const TextStyle(fontWeight: FontWeight.bold)),
                                    Text(data['marca'], style: const TextStyle(fontSize: 12)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Positioned(
                            top: 5, right: 5,
                            child: CircleAvatar(
                              backgroundColor: Colors.white.withOpacity(0.8),
                              child: PopupMenuButton(
                                icon: const Icon(Icons.more_vert, color: MyApp.azulCian),
                                onSelected: (val) {
                                  if (val == 'edit') _mostrarFormulario(context, id: doc.id, data: data);
                                  if (val == 'delete') _borrarAuto(context, doc.id);
                                },
                                itemBuilder: (ctx) => [
                                  const PopupMenuItem(value: 'edit', child: Text('Editar')),
                                  const PopupMenuItem(value: 'delete', child: Text('Borrar')),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: MyApp.azulCian,
          onPressed: () => _mostrarFormulario(context),
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}