// lib/main.dart

import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'models/libros.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CRUD Libros (SQLite)',
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: LibrosPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class LibrosPage extends StatefulWidget {
  @override
  _LibrosPageState createState() => _LibrosPageState();
}

class _LibrosPageState extends State<LibrosPage> {
  final db = DatabaseHelper();
  List<Libro> libros = [];

  @override
  void initState() {
    super.initState();
    _cargarLibros();
  }

  Future<void> _cargarLibros() async {
    final list = await db.getAllLibros();
    setState(() => libros = list);
  }

  void _abrirFormulario({Libro? libro}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: FormLibro(
          libro: libro,
          onSaved: (Libro guardado) async {
            if (libro == null) {
              await db.insertLibro(guardado);
            } else {
              await db.updateLibro(guardado);
            }
            await _cargarLibros();
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  Future<void> _confirmarEliminar(Libro libro) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Eliminar libro'),
        content: Text('¿Deseas eliminar "${libro.titulo}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await db.deleteLibro(libro.id!);
      await _cargarLibros();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Biblioteca SQLite')),
      body: libros.isEmpty
          ? Center(
              child: Text('No hay libros registrados.\nPresiona + para agregar.',
                  textAlign: TextAlign.center))
          : ListView.builder(
              itemCount: libros.length,
              itemBuilder: (_, i) {
                final l = libros[i];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text(l.titulo),
                    subtitle: Text('${l.autor} • ${l.paginas} páginas'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.indigo),
                          onPressed: () => _abrirFormulario(libro: l),
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.redAccent),
                          onPressed: () => _confirmarEliminar(l),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        child: Icon(Icons.add),
      ),
    );
  }
}

class FormLibro extends StatefulWidget {
  final Libro? libro;
  final Function(Libro) onSaved;

  FormLibro({this.libro, required this.onSaved});

  @override
  _FormLibroState createState() => _FormLibroState();
}

class _FormLibroState extends State<FormLibro> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _tituloController;
  late TextEditingController _autorController;
  late TextEditingController _paginasController;

  @override
  void initState() {
    super.initState();
    _tituloController = TextEditingController(text: widget.libro?.titulo ?? '');
    _autorController = TextEditingController(text: widget.libro?.autor ?? '');
    _paginasController =
        TextEditingController(text: widget.libro?.paginas?.toString() ?? '');
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _autorController.dispose();
    _paginasController.dispose();
    super.dispose();
  }

  void _guardar() {
    if (_formKey.currentState?.validate() ?? false) {
      final nuevo = Libro(
        id: widget.libro?.id,
        titulo: _tituloController.text.trim(),
        autor: _autorController.text.trim(),
        paginas: int.parse(_paginasController.text.trim()),
      );
      widget.onSaved(nuevo);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 16),
      child: Wrap(
        children: [
          Text(
            widget.libro == null ? 'Agregar libro' : 'Editar libro',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _tituloController,
                  decoration: InputDecoration(labelText: 'Título'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Ingrese título' : null,
                ),
                TextFormField(
                  controller: _autorController,
                  decoration: InputDecoration(labelText: 'Autor'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Ingrese autor' : null,
                ),
                TextFormField(
                  controller: _paginasController,
                  decoration: InputDecoration(labelText: 'Páginas'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Ingrese número de páginas';
                    }
                    final n = int.tryParse(v.trim());
                    if (n == null || n <= 0) return 'Número inválido';
                    return null;
                  },
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text('Cancelar'),
                    ),
                    ElevatedButton(
                      onPressed: _guardar,
                      child: Text('Guardar'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
