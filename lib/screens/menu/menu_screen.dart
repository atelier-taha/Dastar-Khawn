import 'package:flutter/material.dart';

class MenuArgs {
  final String? initialQuery;
  const MenuArgs({this.initialQuery});
}

class MenuScreen extends StatefulWidget {
  static const routeName = '/menu';
  final String? initialQuery;

  const MenuScreen({super.key, this.initialQuery});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final TextEditingController _search = TextEditingController();
  String _category = 'All';

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null && widget.initialQuery!.isNotEmpty) {
      _search.text = widget.initialQuery!;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Sample dishes
    final dishes = <DishVM>[
      DishVM(
        title: 'Paneer Tikka',
        description: 'Grilled cottage cheese with Indian spices',
        priceCents: 15000, // PKR 150
        rating: 4.7,
        calories: 280,
        category: 'Lunch',
        veg: true,
        imageUrl: 'https://picsum.photos/seed/paneer_tikka/800/500',
      ),
      DishVM(
        title: 'Aloo Bun',
        description: 'Soft bun stuffed with spicy potato mix',
        priceCents: 12000,
        rating: 4.5,
        calories: 220,
        category: 'Breakfast',
        veg: true,
        imageUrl: 'https://picsum.photos/seed/aloo_bun/800/500',
      ),
      DishVM(
        title: 'Chicken Pulao',
        description: 'Fragrant rice with tender chicken pieces',
        priceCents: 18000,
        rating: 4.6,
        calories: 350,
        category: 'Lunch',
        veg: false,
        imageUrl: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQOTMXh1sIq0vF56EditTNUziSGM3ezohTaaw&s0',
      ),
      DishVM(
        title: 'Anda Kofta',
        description: 'Egg kofta in rich gravy',
        priceCents: 16000,
        rating: 4.3,
        calories: 310,
        category: 'Dinner',
        veg: false,
        imageUrl: 'https://www.chilitochoc.com/wp-content/uploads/2020/03/kofta-curry-3.jpg',
      ),
    ];

    final filtered = dishes.where((d) {
      final matchesCategory = _category == 'All' || d.category == _category;
      final q = _search.text.trim().toLowerCase();
      final matchesQuery =
          q.isEmpty || d.title.toLowerCase().contains(q) || d.description.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Gradient header with title, subtitle, actions and search
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF8A00), Color(0xFFFF3D3D)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Explore Menu',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700)),
                              SizedBox(height: 4),
                              Text('Discover delicious meals',
                                  style: TextStyle(color: Colors.white70)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.tune, color: Colors.white),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Filters (demo)')),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.more_vert, color: Colors.white),
                          onPressed: () {},
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: TextField(
                        controller: _search,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Search dishes...',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderSide: BorderSide.none,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Category chips row
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _Chip(label: 'All', selected: _category == 'All', onTap: () => _setCat('All')),
                    _Chip(label: 'Breakfast', emoji: '🍳', selected: _category == 'Breakfast', onTap: () => _setCat('Breakfast')),
                    _Chip(label: 'Lunch', emoji: '🍛', selected: _category == 'Lunch', onTap: () => _setCat('Lunch')),
                    _Chip(label: 'Dinner', emoji: '🍽', selected: _category == 'Dinner', onTap: () => _setCat('Dinner')),
                    _Chip(label: 'Snacks', emoji: '🥟', selected: _category == 'Snacks', onTap: () => _setCat('Snacks')),
                  ],
                ),
              ),
            ),

            // Count
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text('${filtered.length} items found',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),

            // Dish list
            SliverList.builder(
              itemCount: filtered.length,
              itemBuilder: (ctx, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6),
                child: _DishCard(vm: filtered[i]),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }

  void _setCat(String c) => setState(() => _category = c);
}

class DishVM {
  final String title;
  final String description;
  final int priceCents; // PKR
  final double rating;
  final int calories;
  final String category;
  final bool veg;
  final String imageUrl;

  DishVM({
    required this.title,
    required this.description,
    required this.priceCents,
    required this.rating,
    required this.calories,
    required this.category,
    required this.veg,
    required this.imageUrl,
  });
}

class _Chip extends StatelessWidget {
  final String label;
  final String? emoji;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    this.emoji,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? scheme.surface : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? Colors.orange : scheme.outlineVariant),
            boxShadow: selected
                ? [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 8)]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (emoji != null) ...[
                Text(emoji!, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
              ],
              Text(label),
            ],
          ),
        ),
      ),
    );
  }
}

class _DishCard extends StatelessWidget {
  final DishVM vm;
  const _DishCard({required this.vm});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12)],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image with overlays
          Stack(
            children: [
              _NetImage(url: vm.imageUrl, height: 180),
              Positioned(
                left: 8,
                top: 8,
                child: _VegBadge(veg: vm.veg),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: CircleAvatar(
                  backgroundColor: scheme.surface.withOpacity(0.9),
                  child: const Icon(Icons.favorite_border),
                ),
              ),
              Positioned(
                left: 8,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: scheme.surface.withOpacity(0.95),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.orange, size: 16),
                      const SizedBox(width: 4),
                      Text(vm.rating.toStringAsFixed(1)),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Content
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(vm.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(vm.description, style: TextStyle(color: scheme.onSurfaceVariant)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.local_fire_department, color: Colors.orange, size: 18),
                    const SizedBox(width: 6),
                    Text('${vm.calories} calories', style: TextStyle(color: scheme.onSurfaceVariant)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text('₹${(vm.priceCents / 100).toStringAsFixed(0)}/item',
                        style: const TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.w700)),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Added ${vm.title}')),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      child: const Text('Add'),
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

class _VegBadge extends StatelessWidget {
  final bool veg;
  const _VegBadge({required this.veg});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: veg ? Colors.green : Colors.red, width: 2),
      ),
      child: Center(
        child: Icon(Icons.circle, size: 10, color: veg ? Colors.green : Colors.red),
      ),
    );
  }
}

class _NetImage extends StatelessWidget {
  final String url;
  final double height;
  const _NetImage({required this.url, required this.height});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Image.network(
      url,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        height: height,
        color: scheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: const Icon(Icons.image_not_supported, color: Colors.grey),
      ),
    );
  }
}