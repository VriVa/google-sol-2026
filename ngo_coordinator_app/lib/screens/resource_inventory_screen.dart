import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class ResourceInventoryScreen extends StatefulWidget {
  const ResourceInventoryScreen({super.key});

  @override
  State<ResourceInventoryScreen> createState() => _ResourceInventoryScreenState();
}

class _ResourceInventoryScreenState extends State<ResourceInventoryScreen> {
  final List<Map<String, dynamic>> _inventory = [
    {'name': 'Food Packets', 'stock': 1250, 'unit': 'packs', 'status': 'Healthy', 'icon': Icons.food_bank},
    {'name': 'Medical Kits', 'stock': 45, 'unit': 'kits', 'status': 'Low Stock', 'icon': Icons.medical_services},
    {'name': 'Blankets', 'stock': 300, 'unit': 'pcs', 'status': 'Healthy', 'icon': Icons.bed},
    {'name': 'Shelter Tents', 'stock': 12, 'unit': 'tents', 'status': 'Critical', 'icon': Icons.house_siding},
    {'name': 'Water Bottles', 'stock': 5000, 'unit': 'liters', 'status': 'Healthy', 'icon': Icons.water_drop},
    {'name': 'Hygiene Kits', 'stock': 120, 'unit': 'kits', 'status': 'Moderate', 'icon': Icons.clean_hands},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.offWhite,
      appBar: AppBar(
        title: const Text('Resource Inventory'),
        backgroundColor: AppTheme.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Alerts Banner
          Container(
            padding: const EdgeInsets.all(16),
            color: AppTheme.urgencyCritical.withOpacity(0.1),
            child: Row(
              children: [
                const Icon(Icons.warning, color: AppTheme.urgencyCritical),
                const SizedBox(width: 12),
                const Expanded(child: Text('2 items are running critically low across branches.', style: TextStyle(color: AppTheme.urgencyCritical, fontWeight: FontWeight.w600))),
                TextButton(
                  onPressed: () {},
                  child: const Text('Restock', style: TextStyle(color: AppTheme.urgencyCritical)),
                )
              ],
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _inventory.length,
              itemBuilder: (context, index) {
                final item = _inventory[index];
                final isCritical = item['status'] == 'Critical' || item['status'] == 'Low Stock';
                final color = isCritical ? AppTheme.urgencyCritical : AppTheme.primaryGreen;
                
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(item['icon'], color: color),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item['name'], style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                            Text('${item['stock']} ${item['unit']} available', style: const TextStyle(color: AppTheme.textSecondary)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(item['status'], style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
                          ),
                          const SizedBox(height: 8),
                          const ActionChip(label: Text('Log Usage'), visualDensity: VisualDensity.compact),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
