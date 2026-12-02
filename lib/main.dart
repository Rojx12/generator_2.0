import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const GenerApp());

// ---------------------------------------------------------------------------
// Ссылки на колоду.
// Classic: база + ID карт через ';'
// Nulls: https://royale.link.nulls.gg/ru?nullsroyale://copyDeck?deck=...&slots=...&tt=...&id=...
// ---------------------------------------------------------------------------
const String classicLinkBase = 'https://link.clashroyale.com/deck/en?deck=';
const String nullsLinkBase =
    'https://royale.link.nulls.gg/ru?nullsroyale://copyDeck?deck=';
const String nullsTt = '159000000';
const String nullsId = 'UYCC2V0V8';

String buildDeckLink(GameMode mode, List<CardInfo> deck) {
  final ids = deck.map((c) => c.id).join(';');
  if (mode == GameMode.classic) return classicLinkBase + ids;
  final slots = List.filled(deckSize, '0').join(';');
  return '$nullsLinkBase$ids&slots=$slots&tt=$nullsTt&id=$nullsId';
}

enum GameMode { classic, nulls }

/// custom — настраиваемая генерация, random — полный рандом (без баланса).
enum GenMode { custom, random }

enum Kind { tank, miniTank, winCon, champion, building, spell, support }

const Map<Kind, String> kindLabels = {
  Kind.tank: 'Танк',
  Kind.miniTank: 'Мини-танк',
  Kind.winCon: 'Вин-кондишен',
  Kind.champion: 'Чемпион',
  Kind.building: 'Здание',
  Kind.spell: 'Заклинание',
  Kind.support: 'Поддержка',
};

final Map<Kind, Color> kindColors = {
  Kind.tank: Colors.brown.shade200,
  Kind.miniTank: Colors.orange.shade200,
  Kind.winCon: Colors.red.shade200,
  Kind.champion: Colors.amber.shade300,
  Kind.building: Colors.blueGrey.shade200,
  Kind.spell: Colors.purple.shade200,
  Kind.support: Colors.green.shade200,
};

class CardInfo {
  final String name;
  final int id;
  final Kind kind;
  const CardInfo(this.name, this.id, this.kind);
}

const List<CardInfo> allCards = [
  // Танки
  CardInfo('Giant', 26000003, Kind.tank),
  CardInfo('P.E.K.K.A', 26000004, Kind.tank),
  CardInfo('Golem', 26000009, Kind.tank),
  CardInfo('Giant Skeleton', 26000020, Kind.tank),
  CardInfo('Lava Hound', 26000029, Kind.tank),
  CardInfo('Goblin Giant', 26000060, Kind.tank),
  CardInfo('Electro Giant', 26000085, Kind.tank),
  // Мини-танки
  CardInfo('Knight', 26000000, Kind.miniTank),
  CardInfo('Valkyrie', 26000011, Kind.miniTank),
  CardInfo('Prince', 26000016, Kind.miniTank),
  CardInfo('Mini P.E.K.K.A', 26000018, Kind.miniTank),
  CardInfo('Dark Prince', 26000027, Kind.miniTank),
  CardInfo('Bowler', 26000034, Kind.miniTank),
  CardInfo('Lumberjack', 26000035, Kind.miniTank),
  CardInfo('Ice Golem', 26000038, Kind.miniTank),
  CardInfo('Bandit', 26000046, Kind.miniTank),
  CardInfo('Royal Ghost', 26000050, Kind.miniTank),
  CardInfo('Mega Knight', 26000055, Kind.miniTank),
  CardInfo('Fisherman', 26000061, Kind.miniTank),
  CardInfo('Elixir Golem', 26000067, Kind.miniTank),
  // Вин-кондишены
  CardInfo('Balloon', 26000006, Kind.winCon),
  CardInfo('Hog Rider', 26000021, Kind.winCon),
  CardInfo('Royal Giant', 26000024, Kind.winCon),
  CardInfo('Miner', 26000032, Kind.winCon),
  CardInfo('Battle Ram', 26000036, Kind.winCon),
  CardInfo('Ram Rider', 26000051, Kind.winCon),
  CardInfo('Wall Breakers', 26000058, Kind.winCon),
  CardInfo('Royal Hogs', 26000059, Kind.winCon),
  CardInfo('Mortar', 27000002, Kind.winCon),
  CardInfo('X-Bow', 27000008, Kind.winCon),
  CardInfo('Goblin Drill', 27000013, Kind.winCon),
  CardInfo('Goblin Barrel', 28000004, Kind.winCon),
  CardInfo('Graveyard', 28000010, Kind.winCon),
  // Чемпионы
  CardInfo('Mighty Miner', 26000065, Kind.champion),
  CardInfo('Skeleton King', 26000069, Kind.champion),
  CardInfo('Archer Queen', 26000072, Kind.champion),
  CardInfo('Golden Knight', 26000074, Kind.champion),
  CardInfo('Monk', 26000077, Kind.champion),
  // Здания
  CardInfo('Cannon', 27000000, Kind.building),
  CardInfo('Goblin Hut', 27000001, Kind.building),
  CardInfo('Inferno Tower', 27000003, Kind.building),
  CardInfo('Bomb Tower', 27000004, Kind.building),
  CardInfo('Barbarian Hut', 27000005, Kind.building),
  CardInfo('Tesla', 27000006, Kind.building),
  CardInfo('Elixir Collector', 27000007, Kind.building),
  CardInfo('Tombstone', 27000009, Kind.building),
  CardInfo('Furnace', 27000010, Kind.building),
  CardInfo('Goblin Cage', 27000012, Kind.building),
  // Заклинания
  CardInfo('Fireball', 28000000, Kind.spell),
  CardInfo('Arrows', 28000001, Kind.spell),
  CardInfo('Rage', 28000002, Kind.spell),
  CardInfo('Rocket', 28000003, Kind.spell),
  CardInfo('Freeze', 28000005, Kind.spell),
  CardInfo('Lightning', 28000007, Kind.spell),
  CardInfo('Zap', 28000008, Kind.spell),
  CardInfo('Poison', 28000009, Kind.spell),
  CardInfo('The Log', 28000011, Kind.spell),
  CardInfo('Tornado', 28000012, Kind.spell),
  CardInfo('Clone', 28000013, Kind.spell),
  CardInfo('Earthquake', 28000014, Kind.spell),
  CardInfo('Barbarian Barrel', 28000015, Kind.spell),
  CardInfo('Giant Snowball', 28000017, Kind.spell),
  CardInfo('Royal Delivery', 28000018, Kind.spell),
  // Поддержка
  CardInfo('Archers', 26000001, Kind.support),
  CardInfo('Goblins', 26000002, Kind.support),
  CardInfo('Minions', 26000005, Kind.support),
  CardInfo('Witch', 26000007, Kind.support),
  CardInfo('Barbarians', 26000008, Kind.support),
  CardInfo('Skeletons', 26000010, Kind.support),
  CardInfo('Skeleton Army', 26000012, Kind.support),
  CardInfo('Bomber', 26000013, Kind.support),
  CardInfo('Musketeer', 26000014, Kind.support),
  CardInfo('Baby Dragon', 26000015, Kind.support),
  CardInfo('Wizard', 26000017, Kind.support),
  CardInfo('Spear Goblins', 26000019, Kind.support),
  CardInfo('Minion Horde', 26000022, Kind.support),
  CardInfo('Ice Wizard', 26000023, Kind.support),
  CardInfo('Guards', 26000025, Kind.support),
  CardInfo('Princess', 26000026, Kind.support),
  CardInfo('Three Musketeers', 26000028, Kind.support),
  CardInfo('Ice Spirit', 26000030, Kind.support),
  CardInfo('Fire Spirit', 26000031, Kind.support),
  CardInfo('Sparky', 26000033, Kind.support),
  CardInfo('Inferno Dragon', 26000037, Kind.support),
  CardInfo('Mega Minion', 26000039, Kind.support),
  CardInfo('Dart Goblin', 26000040, Kind.support),
  CardInfo('Goblin Gang', 26000041, Kind.support),
  CardInfo('Electro Wizard', 26000042, Kind.support),
  CardInfo('Elite Barbarians', 26000043, Kind.support),
  CardInfo('Hunter', 26000044, Kind.support),
  CardInfo('Executioner', 26000045, Kind.support),
  CardInfo('Royal Recruits', 26000047, Kind.support),
  CardInfo('Night Witch', 26000048, Kind.support),
  CardInfo('Bats', 26000049, Kind.support),
  CardInfo('Zappies', 26000052, Kind.support),
  CardInfo('Rascals', 26000053, Kind.support),
  CardInfo('Cannon Cart', 26000054, Kind.support),
  CardInfo('Skeleton Barrel', 26000056, Kind.support),
  CardInfo('Flying Machine', 26000057, Kind.support),
  CardInfo('Magic Archer', 26000062, Kind.support),
  CardInfo('Electro Dragon', 26000063, Kind.support),
  CardInfo('Firecracker', 26000064, Kind.support),
  CardInfo('Battle Healer', 26000068, Kind.support),
  CardInfo('Skeleton Dragons', 26000080, Kind.support),
  CardInfo('Mother Witch', 26000083, Kind.support),
  CardInfo('Electro Spirit', 26000084, Kind.support),
  CardInfo('Phoenix', 26000087, Kind.support),
  CardInfo('Mirror', 28000006, Kind.support),
  CardInfo('Heal Spirit', 28000016, Kind.support),

  // Новые карты (ID взяты из ссылки на колоду)
  CardInfo('Little Prince', 26000093, Kind.champion),
  CardInfo('Boss Bandit', 26000103, Kind.champion),
  CardInfo('Rune Giant', 26000101, Kind.tank),
  CardInfo('Ronin', 26000106, Kind.miniTank),
  CardInfo('Goblin Demolisher', 26000095, Kind.support),
  CardInfo('Suspicious Bush', 26000097, Kind.support),
  CardInfo('Berserker', 26000102, Kind.support),
  CardInfo('Spirit Empress', 28000025, Kind.support),

  CardInfo('Goblinstein', 26000099, Kind.champion),
  CardInfo('Goblin Machine', 26000096, Kind.support),
  CardInfo('Minion Giant', 26000107, Kind.winCon),
  CardInfo('Void', 28000023, Kind.spell),
  CardInfo('Goblin Curse', 28000024, Kind.spell),
  CardInfo('Vines', 28000026, Kind.spell),

  // ---------------------------------------------------------------
  // Сюда можно добавлять новые карты: CardInfo('Название', ID, Kind.тип),
  // ---------------------------------------------------------------
];

const int deckSize = 8;

/// Типы карт, количество которых настраивается пользователем.
const List<Kind> configurableKinds = [
  Kind.building,
  Kind.spell,
  Kind.tank,
  Kind.miniTank,
  Kind.winCon,
  Kind.champion,
];

const Map<Kind, String> settingLabels = {
  Kind.building: 'Количество зданий',
  Kind.spell: 'Количество заклинаний',
  Kind.tank: 'Количество танков',
  Kind.miniTank: 'Количество мини-танков',
  Kind.winCon: 'Количество вин-кондишенов',
  Kind.champion: 'Количество чемпионов',
};

List<CardInfo> generateDeck(Map<Kind, int> counts, Random rnd) {
  final deck = <CardInfo>[];

  for (final kind in configurableKinds) {
    final pool = allCards.where((c) => c.kind == kind).toList()..shuffle(rnd);
    deck.addAll(pool.take(counts[kind] ?? 0));
  }

  // Остальные слоты — карты поддержки, затем любые оставшиеся.
  final support = allCards
      .where((c) => c.kind == Kind.support && !deck.contains(c))
      .toList()
    ..shuffle(rnd);
  for (final c in support) {
    if (deck.length >= deckSize) break;
    deck.add(c);
  }
  if (deck.length < deckSize) {
    final rest = allCards.where((c) => !deck.contains(c)).toList()
      ..shuffle(rnd);
    deck.addAll(rest.take(deckSize - deck.length));
  }

  deck.shuffle(rnd);
  return deck;
}

List<CardInfo> generateRandomDeck(Random rnd) {
  final pool = allCards.toList()..shuffle(rnd);
  return pool.take(deckSize).toList();
}

class GenerApp extends StatelessWidget {
  const GenerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Генератор',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final Random _rnd = Random();
  GameMode _mode = GameMode.classic;
  GenMode _gen = GenMode.custom;
  late List<CardInfo> _deck;

  final Map<Kind, int> _counts = {
    Kind.building: 1,
    Kind.spell: 2,
    Kind.tank: 0,
    Kind.miniTank: 1,
    Kind.winCon: 1,
    Kind.champion: 0,
  };

  @override
  void initState() {
    super.initState();
    _deck = generateDeck(_counts, _rnd);
  }

  int get _total => _counts.values.fold(0, (a, b) => a + b);

  String get _link => buildDeckLink(_mode, _deck);

  void _regenerate() {
    setState(() {
      _deck = _gen == GenMode.custom
          ? generateDeck(_counts, _rnd)
          : generateRandomDeck(_rnd);
    });
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _open() async {
    try {
      final ok = await launchUrl(
        Uri.parse(_link),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) _snack('Не удалось открыть ссылку');
    } catch (_) {
      _snack('Не удалось открыть ссылку');
    }
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _link));
    _snack('Ссылка скопирована');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Генератор')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<GameMode>(
              segments: const [
                ButtonSegment(
                  value: GameMode.classic,
                  label: Text('Classic'),
                ),
                ButtonSegment(
                  value: GameMode.nulls,
                  label: Text('Nulls'),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
            const SizedBox(height: 8),
            SegmentedButton<GenMode>(
              segments: const [
                ButtonSegment(
                  value: GenMode.custom,
                  icon: Icon(Icons.tune),
                  label: Text('Настраиваемый'),
                ),
                ButtonSegment(
                  value: GenMode.random,
                  icon: Icon(Icons.shuffle),
                  label: Text('Полный рандом'),
                ),
              ],
              selected: {_gen},
              onSelectionChanged: (s) => setState(() => _gen = s.first),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.4,
              children: [for (final c in _deck) _CardTile(card: c)],
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _regenerate,
              icon: const Icon(Icons.casino),
              label: const Text('Сгенерировать'),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _open,
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Открыть в игре'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _copy,
                    icon: const Icon(Icons.copy),
                    label: const Text('Копировать'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_gen == GenMode.custom)
            Card(
              child: ExpansionTile(
                leading: const Icon(Icons.tune),
                title: const Text('Настройки'),
                subtitle: Text('Выбрано слотов: $_total из $deckSize'),
                children: [
                  for (final kind in configurableKinds)
                    _CountRow(
                      label: settingLabels[kind]!,
                      value: _counts[kind]!,
                      canAdd: _total < deckSize,
                      onAdd: () => setState(() => _counts[kind] = _counts[kind]! + 1),
                      onRemove: () => setState(() => _counts[kind] = _counts[kind]! - 1),
                    ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Text(
                      'Свободные слоты заполняются картами поддержки.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardTile extends StatelessWidget {
  final CardInfo card;
  const _CardTile({required this.card});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: kindColors[card.kind],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            card.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          Text(
            kindLabels[card.kind]!,
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _CountRow extends StatelessWidget {
  final String label;
  final int value;
  final bool canAdd;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const _CountRow({
    required this.label,
    required this.value,
    required this.canAdd,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: value > 0 ? onRemove : null,
          ),
          SizedBox(
            width: 24,
            child: Text('$value', textAlign: TextAlign.center),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: canAdd ? onAdd : null,
          ),
        ],
      ),
    );
  }
}
