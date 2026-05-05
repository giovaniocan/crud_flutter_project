import 'package:flutter/material.dart';

import '../models/product.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nomeController;
  late final TextEditingController _precoController;
  late final TextEditingController _descricaoController;
  late final TextEditingController _categoriaController;
  late final TextEditingController _imagemController;

  bool get isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController(text: widget.product?.nome ?? '');
    _precoController = TextEditingController(
      text: widget.product?.preco.toString() ?? '',
    );
    _descricaoController =
        TextEditingController(text: widget.product?.descricao ?? '');
    _categoriaController =
        TextEditingController(text: widget.product?.categoria ?? '');
    _imagemController = TextEditingController(text: widget.product?.imagem ?? '');
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _precoController.dispose();
    _descricaoController.dispose();
    _categoriaController.dispose();
    _imagemController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final product = Product(
      id: widget.product?.id,
      nome: _nomeController.text.trim(),
      preco: double.tryParse(_precoController.text.replaceAll(',', '.')) ?? 0,
      descricao: _descricaoController.text.trim(),
      categoria: _categoriaController.text.trim(),
      imagem: _imagemController.text.trim(),
    );

    Navigator.pop(context, product);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Produto' : 'Cadastrar Produto'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nomeController,
                decoration: const InputDecoration(
                  labelText: 'Nome',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe o nome';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _precoController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Preco',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final preco =
                      double.tryParse((value ?? '').replaceAll(',', '.'));
                  if (preco == null || preco <= 0) {
                    return 'Informe um preco valido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _categoriaController,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe a categoria';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _imagemController,
                decoration: const InputDecoration(
                  labelText: 'URL da imagem',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descricaoController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Descricao',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Informe a descricao';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _save,
                child: Text(isEditing ? 'Salvar alteracoes' : 'Cadastrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
