import 'package:flutter/material.dart';

final List<String> imageList = [
  "https://th.bing.com/th/id/OIP.zFBpO9lzOXuFVLxPkxC75AHaE4?w=264&h=180&c=7&r=0&o=7&dpr=1.3&pid=1.7&rm=3",
  "https://static.vecteezy.com/system/resources/thumbnails/015/605/606/small_2x/flat-lay-of-thai-food-with-fried-pork-chili-paste-with-fermented-fish-and-fresh-vegetable-papaya-salad-boiled-egg-spicy-grilled-pork-neck-salad-and-sticky-rice-in-banana-leaf-on-wooden-table-free-photo.jpg",
  "https://tse1.mm.bing.net/th/id/OIP.HT_BD2tAgkGVZ732BJYf_QHaE8?r=0&w=1200&h=800&rs=1&pid=ImgDetMain&o=7&rm=3",
  "https://tb-static.uber.com/prod/image-proc/processed_images/cc10e04fae6babffdef553fcf8e24e7b/5e48b5818af0117f322d7c4ae77977a8.jpeg",
  "https://tse3.mm.bing.net/th/id/OIP.dGTmEZBhr7-DDp0rjhubxAHaEO?r=0&rs=1&pid=ImgDetMain&o=7&rm=3",
  "https://tse4.mm.bing.net/th/id/OIP.YSjGEtz06Vk-QAc5kXfukQHaFj?r=0&rs=1&pid=ImgDetMain&o=7&rm=3",
  "https://th.bing.com/th/id/OIP.1MmWDi_p5P13C5uwSsqFBwHaFj?r=0&o=7rm=3&rs=1&pid=ImgDetMain&o=7&rm=3",
  "https://tse2.mm.bing.net/th/id/OIP.KYod1WS8LJVfNyRhmzJCaQHaE8?r=0&rs=1&pid=ImgDetMain&o=7&rm=3",
];

class LayoutScreen extends StatelessWidget {
  const LayoutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomAppBar(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text("Layout Screen"),
      centerTitle: false,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(48),
        child: _buildAppMenu(),
      ),
    );
  }

  Widget _buildAppMenu() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      physics: const BouncingScrollPhysics(),
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilledButton(onPressed: () {}, child: const Text("All Products")),
          const SizedBox(width: 10),
          FilledButton(onPressed: () {}, child: const Text("Phones & Tablets")),
          const SizedBox(width: 10),
          FilledButton(onPressed: () {}, child: const Text("Computer & Laptop")),
          const SizedBox(width: 10),
          FilledButton(onPressed: () {}, child: const Text("Accessories")),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(milliseconds: 600));
      },
      child: ListView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        children: [
          const SizedBox(height: 12),
          _buildHorizontalCardRow(width: 310, height: 270),
          _buildTitle("Top Foods"),
          _buildCircularRow(size: 165),
          const SizedBox(height: 16),
          _buildWideBanner(imageList[1], height: 95),
          _buildTitle("Best Khmer Foods"),
          _buildHorizontalCardRow(width: 280, height: 210),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildTitle(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
      child: Text(
        text,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildHorizontalCardRow({required double width, required double height}) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: imageList.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          return ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: width,
              height: height,
              child: _buildNetworkImage(imageList[index]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCircularRow({required double size}) {
    return SizedBox(
      height: size,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: imageList.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          return ClipOval(
            child: SizedBox(
              width: size,
              height: size,
              child: _buildNetworkImage(imageList[index]),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWideBanner(String url, {required double height}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          width: double.infinity,
          height: height,
          child: _buildNetworkImage(url),
        ),
      ),
    );
  }

  Widget _buildNetworkImage(String url) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const Center(child: CircularProgressIndicator());
      },
      errorBuilder: (context, error, stackTrace) {
        return const Center(
          child: Icon(Icons.broken_image, size: 40),
        );
      },
    );
  }

  Widget _buildBottomAppBar() {
    return BottomAppBar(
      child: _buildBottomMenu(),
    );
  }

  Widget _buildBottomMenu() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilledButton.icon(
            onPressed: () {},
            label: const Text("Home"),
            icon: const Icon(Icons.home),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: () {},
            label: const Text("Search"),
            icon: const Icon(Icons.search),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: () {},
            label: const Text("Bookmarks"),
            icon: const Icon(Icons.bookmark),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: () {},
            label: const Text("Carts"),
            icon: const Icon(Icons.shopping_cart),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: () {},
            label: const Text("Wishlists"),
            icon: const Icon(Icons.favorite),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: () {},
            label: const Text("Menu"),
            icon: const Icon(Icons.menu),
          ),
        ],
      ),
    );
  }
}