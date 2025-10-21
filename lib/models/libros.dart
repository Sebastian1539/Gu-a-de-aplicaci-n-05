// lib/models/libros.dart

class Libro {
  int? id;
  String titulo;
  String autor;
  int paginas;

  Libro({
    this.id,
    required this.titulo,
    required this.autor,
    required this.paginas,
  });

  // Convertir objeto a Map (para SQLite)
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'titulo': titulo,
      'autor': autor,
      'paginas': paginas,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  // Crear objeto desde Map
  factory Libro.fromMap(Map<String, dynamic> map) {
    return Libro(
      id: map['id'] as int?,
      titulo: map['titulo'] as String,
      autor: map['autor'] as String,
      paginas: map['paginas'] as int,
    );
  }
}
