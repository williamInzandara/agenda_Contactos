
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/contact_db.dart';
import '../models/contact.dart';
import '../hive/hive_config.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Contact> contacts = [];
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController addressCtrl = TextEditingController();
  final TextEditingController searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load([String? q]) async {
    final data = await ContactDB.getAll(query: q);
    setState(() => contacts = data);
  }

  Future<void> _saveContact({Contact? edit}) async {
    final isEdit = edit != null;
    if (isEdit) {
      nameCtrl.text = edit.name;
      phoneCtrl.text = edit.phone;
      emailCtrl.text = edit.email ?? '';
      addressCtrl.text = edit.address ?? '';
    } else {
      nameCtrl.clear();
      phoneCtrl.clear();
      emailCtrl.clear();
      addressCtrl.clear();
    }

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isEdit ? 'Editar contacto' : 'Nuevo contacto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nombre')),
              TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: 'Teléfono'), keyboardType: TextInputType.phone),
              TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Correo')),
              TextField(controller: addressCtrl, decoration: const InputDecoration(labelText: 'Dirección')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final c = Contact(
                id: edit?.id,
                name: nameCtrl.text.trim(),
                phone: phoneCtrl.text.trim(),
                email: emailCtrl.text.trim().isEmpty ? null : emailCtrl.text.trim(),
                address: addressCtrl.text.trim().isEmpty ? null : addressCtrl.text.trim(),
              );
              if (isEdit) {
                await ContactDB.update(c);
              } else {
                await ContactDB.insert(c);
              }
              if (mounted) Navigator.pop(context);
              _load(searchCtrl.text.trim());
            },
            child: Text(isEdit ? 'Guardar' : 'Crear'),
          ),
        ],
      ),
    );
  }

  Future<void> _delete(Contact c) async {
    await ContactDB.delete(c.id!);
    _load(searchCtrl.text.trim());
  }

  bool _isFavorite(int id) {
    final favBox = HiveConfig.favorites;
    final List favs = favBox.get('ids', defaultValue: <int>[]) as List;
    return favs.contains(id);
  }

  void _toggleFavorite(int id) {
    final favBox = HiveConfig.favorites;
    final List favs = favBox.get('ids', defaultValue: <int>[]) as List;
    if (favs.contains(id)) {
      favs.remove(id);
    } else {
      favs.add(id);
    }
    favBox.put('ids', favs);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final themeNotifier = Provider.of<ThemeNotifier>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agenda de Contactos'),
        actions: [
          IconButton(
            tooltip: 'Cambiar tema',
            onPressed: () {
              themeNotifier.toggleTheme();
            },
            icon: Icon(themeNotifier.isDark ? Icons.dark_mode : Icons.light_mode),
          ),
          IconButton(
            tooltip: 'Limpiar búsqueda',
            onPressed: () {
              searchCtrl.clear();
              _load();
            },
            icon: const Icon(Icons.clear),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: searchCtrl,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre...',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  onPressed: () => _load(searchCtrl.text.trim()),
                  icon: const Icon(Icons.arrow_forward),
                ),
              ),
              onSubmitted: (v) => _load(v.trim()),
            ),
          ),
          Expanded(
            child: contacts.isEmpty
                ? const Center(child: Text('Sin contactos. ¡Agrega uno!'))
                : ListView.builder(
                    itemCount: contacts.length,
                    itemBuilder: (_, i) {
                      final c = contacts[i];
                      return ListTile(
                        leading: CircleAvatar(child: Text(c.name.isNotEmpty ? c.name[0].toUpperCase() : '?')),
                        title: Text(c.name),
                        subtitle: Text([c.phone, c.email].where((e) => e != null && e.toString().isNotEmpty).join(' • ')),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(_isFavorite(c.id!) ? Icons.star : Icons.star_border),
                              onPressed: () => _toggleFavorite(c.id!),
                            ),
                            IconButton(icon: const Icon(Icons.edit), onPressed: () => _saveContact(edit: c)),
                            IconButton(icon: const Icon(Icons.delete), onPressed: () => _delete(c)),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _saveContact(),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class ThemeNotifier extends ChangeNotifier {
  bool _isDark = HiveConfig.settings.get('darkMode', defaultValue: false) as bool;
  bool get isDark => _isDark;

  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  void toggleTheme() {
    _isDark = !_isDark;
    HiveConfig.settings.put('darkMode', _isDark);
    notifyListeners();
  }
}
