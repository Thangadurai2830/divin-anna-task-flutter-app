import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SwipeSelect Pro',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: const HomeScreen(),
    );
  }
}

class CardItem {
  final String id = UniqueKey().toString();
  String title;
  String description;
  Color color;
  bool isSelected;
  int orderIndex;

  CardItem({
    required this.title,
    required this.description,
    required this.color,
    this.isSelected = false,
    this.orderIndex = 0,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<CardItem> cards = [];
  List<CardItem> selectedCards = [];

  @override
  void initState() {
    super.initState();
    _initCards();
  }

  void _initCards() {
    final colors = [
      const Color(0xFF4299E1),
      const Color(0xFF48BB78),
      const Color(0xFFED8936),
      const Color(0xFF9F7AEA),
      const Color(0xFFF56565),
      const Color(0xFF38B2AC),
      const Color(0xFFECC94B),
      const Color(0xFF0BC5EA),
    ];

    cards = List.generate(
      8,
      (i) => CardItem(
        title: 'Task ${i + 1}',
        description: 'Important task',
        color: colors[i],
      ),
    );
  }

  void _toggleSelect(CardItem card) {
    setState(() {
      if (!card.isSelected) {
        card.isSelected = true;
        card.orderIndex = selectedCards.length;
        selectedCards.add(card);
      } else {
        card.isSelected = false;
        selectedCards.remove(card);
        for (int i = 0; i < selectedCards.length; i++) {
          selectedCards[i].orderIndex = i;
        }
      }
    });
  }

  void _clearAll() {
    setState(() {
      for (var c in selectedCards) {
        c.isSelected = false;
      }
      selectedCards.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SwipeSelect Pro', style: TextStyle(fontSize: 16)),
        actions: [
          if (selectedCards.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear_all, size: 20),
              onPressed: _clearAll,
            )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('All Tasks',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              'Swipe → to select',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            _buildGrid(),
            if (selectedCards.isNotEmpty) ...[
              const SizedBox(height: 20),
              _buildStack()
            ]
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.small(
        onPressed: () {
          setState(() {
            cards.add(CardItem(
              title: 'Task ${cards.length + 1}',
              description: 'New task',
              color: Colors.blueGrey,
            ));
          });
        },
        child: const Icon(Icons.add, size: 18),
      ),
    );
  }

  Widget _buildGrid() {
    // Calculate card width based on screen size
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = (screenWidth - 36) / 2; // Account for padding and spacing
    
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.8, // More compact aspect ratio
      ),
      itemCount: cards.length,
      itemBuilder: (_, i) => SizedBox(
        width: cardWidth,
        height: cardWidth * 0.8,
        child: _taskCard(cards[i]),
      ),
    );
  }

  Widget _taskCard(CardItem card) {
    return Slidable(
      key: Key(card.id),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => _toggleSelect(card),
            backgroundColor: card.isSelected ? Colors.red : Colors.green,
            icon: card.isSelected ? Icons.close : Icons.check,
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(8),
              bottomRight: Radius.circular(8),
            ),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: card.color,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Icon(Icons.task_alt, color: Colors.white, size: 16),
                if (card.isSelected)
                  const Icon(Icons.check_circle,
                      color: Colors.white, size: 16),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  card.description,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            if (card.isSelected)
              Align(
                alignment: Alignment.bottomRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '#${card.orderIndex + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStack() {
    final ordered = [...selectedCards]
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Selected Stack (${ordered.length})',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: Stack(
            children: ordered.asMap().entries.map((e) {
              final i = e.key;
              final c = e.value;
              return Positioned(
                top: i * 6,
                left: i * 4,
                right: i * 4,
                child: GestureDetector(
                  onTap: () => _toggleSelect(c),
                  child: _stackCard(c, i),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _stackCard(CardItem card, int index) {
    return Transform.scale(
      scale: 1 - index * 0.04, // Less scaling for better visibility
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: card.color,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 3,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${card.orderIndex + 1}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: card.color,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    card.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    card.description,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _toggleSelect(card),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}