import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

class SupabaseScreen extends StatefulWidget {
  const SupabaseScreen({super.key});

  @override
  State<SupabaseScreen> createState() => _SupabaseScreenState();
}

class _SupabaseScreenState extends State<SupabaseScreen> {
  List<Map<String, dynamic>> _products = [];
  StreamSubscription<List<Map<String, dynamic>>>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = supabase
        .from('products')
        .stream(primaryKey: ['id'])
        .listen((List<Map<String, dynamic>> data) {
      setState(() => _products = data);
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Supabase products')),
      body: FutureBuilder<List<dynamic>>(
        future: supabase.from('products').select(),
        builder: (context, snapshot) {
          final List<Map<String, dynamic>> items = _products.isNotEmpty
              ? _products
              : (snapshot.data
                      ?.map((e) => Map<String, dynamic>.from(e as Map))
                      .toList() ??
                  const <Map<String, dynamic>>[]);

          if (snapshot.connectionState == ConnectionState.waiting &&
              _products.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError && _products.isEmpty) {
            return Center(child: Text('Ошибка: ${snapshot.error}'));
          }

          if (items.isEmpty) {
            return const Center(child: Text('Нет данных'));
          }

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final product = items[index];
              final title = product['product_name']?.toString() ?? 'Без названия';
              final calories = product['product_calories']?.toString() ?? '—';
              return ListTile(
                title: Text(title),
                subtitle: Text('Калории: $calories'),
              );
            },
          );
        },
      ),
    );
  }
}
