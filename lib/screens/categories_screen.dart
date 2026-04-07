import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../providers/category_provider.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Categories'),
        backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFF0D9488),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _showAddEditCategory(context, null),
          ),
        ],
      ),
      body: Consumer<CategoryProvider>(
        builder: (context, cp, _) {
          if (cp.categories.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.category_rounded, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  const Text('No categories yet'),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: () => _showAddEditCategory(context, null),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Category'),
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF0D9488)),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: cp.categories.length,
            itemBuilder: (context, index) {
              final cat = cp.categories[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D9488).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(cat.iconData, color: const Color(0xFF0D9488)),
                  ),
                  title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_rounded),
                        onPressed: () => _showAddEditCategory(context, cat),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_rounded, color: Color(0xFFDC2626)),
                        onPressed: () => _confirmDelete(context, cat),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditCategory(context, null),
        backgroundColor: const Color(0xFF0D9488),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  void _showAddEditCategory(BuildContext context, CategoryModel? existing) {
    final nameController = TextEditingController(text: existing?.name ?? '');
    int selectedIconCode = existing?.iconCodePoint ?? Icons.category.codePoint;
    final iconOptions = [
      Icons.shopping_cart,
      Icons.restaurant,
      Icons.directions_car,
      Icons.medical_services,
      Icons.receipt_long,
      Icons.category,
      Icons.home_rounded,
      Icons.school_rounded,
      Icons.sports_esports,
      Icons.pets,
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                existing == null ? 'Add Category' : 'Edit Category',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Category Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Icon', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: iconOptions.map((icon) {
                  final isSelected = icon.codePoint == selectedIconCode;
                  return IconButton(
                    onPressed: () => setModalState(() => selectedIconCode = icon.codePoint),
                    style: IconButton.styleFrom(
                      backgroundColor: isSelected ? const Color(0xFF0D9488).withValues(alpha: 0.2) : null,
                    ),
                    icon: Icon(icon),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () async {
                  final name = nameController.text.trim();
                  if (name.isEmpty) return;
                  final cp = ctx.read<CategoryProvider>();
                  if (existing != null) {
                    await cp.updateCategory(CategoryModel(
                      id: existing.id,
                      name: name,
                      iconCodePoint: selectedIconCode,
                      sortOrder: existing.sortOrder,
                    ));
                  } else {
                    await cp.addCategory(CategoryModel(
                      id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
                      name: name,
                      iconCodePoint: selectedIconCode,
                      sortOrder: cp.categories.length,
                    ));
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(content: Text(existing == null ? 'Category added' : 'Category updated')),
                    );
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0D9488),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(existing == null ? 'Add' : 'Update'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, CategoryModel cat) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Delete "${cat.name}"? Expenses under this category will keep the category name.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await context.read<CategoryProvider>().deleteCategory(cat.id);
              if (context.mounted) Navigator.pop(context);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Category deleted')));
              }
            },
            child: const Text('Delete', style: TextStyle(color: Color(0xFFDC2626))),
          ),
        ],
      ),
    );
  }
}
