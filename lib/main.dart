import 'dart:async';
import 'dart:math' as math;
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color ink = Color(0xFF101522);
const Color panel = Color(0xE91B2638);
const Color gold = Color(0xFFFFD27A);
const Color jade = Color(0xFF62D6B0);
const String adminPin = '246810'; // Ganti sebelum membagikan game.

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ImmortalApp());
}

class ImmortalApp extends StatelessWidget {
  const ImmortalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Legend of Immortal Realms',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: ink,
        colorScheme: ColorScheme.fromSeed(seedColor: gold, brightness: Brightness.dark),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final ImmortalGame game;
  Timer? refreshTimer;
  bool panelOpen = false;
  String activePanel = 'Karakter';
  bool loaded = false;

  @override
  void initState() {
    super.initState();
    game = ImmortalGame(onChanged: () {
      if (mounted) setState(() {});
    });
    _load();
    refreshTimer = Timer.periodic(const Duration(seconds: 8), (_) => _save());
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    game.loadFrom(prefs);
    if (mounted) setState(() => loaded = true);
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await game.saveTo(prefs);
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    _save();
    super.dispose();
  }

  void showPanel(String name) {
    setState(() {
      activePanel = name;
      panelOpen = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(child: GameWidget<ImmortalGame>(game: game)),
            Positioned(left: 12, right: 12, top: 10, child: _topHud()),
            Positioned(left: 14, bottom: 18, child: _joystick()),
            Positioned(right: 14, bottom: 18, child: _actionButtons()),
            Positioned(left: 12, top: 84, child: _questChip()),
            if (panelOpen) _panelOverlay(),
            if (!loaded)
              const Positioned.fill(
                child: ColoredBox(
                  color: Color(0xAA101522),
                  child: Center(child: CircularProgressIndicator(color: gold)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _topHud() {
    return Row(
      children: [
        _glass(
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const CircleAvatar(radius: 17, backgroundColor: Color(0xFF7256A8), child: Icon(Icons.person, color: Colors.white, size: 20)),
            const SizedBox(width: 8),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Pengembara', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              Text('Lv. ${game.level} • ${game.realm}', style: const TextStyle(fontSize: 10, color: gold)),
            ]),
          ]),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _glass(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('HP ${game.hp}/${game.maxHp}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                Text('QI ${game.qi}/${game.maxQi}', style: const TextStyle(fontSize: 10, color: jade)),
              ]),
              const SizedBox(height: 4),
              ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: game.hp / game.maxHp, minHeight: 6, color: const Color(0xFFE86C78), backgroundColor: Colors.white12)),
              const SizedBox(height: 3),
              ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: game.qi / game.maxQi, minHeight: 5, color: jade, backgroundColor: Colors.white12)),
            ]),
          ),
        ),
        const SizedBox(width: 8),
        _iconButton(Icons.backpack_outlined, 'Tas', () => showPanel('Inventory')),
        const SizedBox(width: 5),
        _iconButton(Icons.menu_book_rounded, 'Menu', () => showPanel('Menu')),
      ],
    );
  }

  Widget _questChip() => _glass(
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('MISI AWAL', style: TextStyle(color: gold, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
      const SizedBox(height: 3),
      Text('Kalahkan monster: ${game.kills}/5', style: const TextStyle(fontSize: 11)),
      Text('Koin: ${game.coins}  •  EXP: ${game.exp}/${game.expNeed}', style: const TextStyle(fontSize: 10, color: Colors.white70)),
    ]),
  );

  Widget _joystick() {
    return GestureDetector(
      onPanUpdate: (d) {
        final v = Offset(d.localPosition.dx - 48, d.localPosition.dy - 48);
        final n = v.distance > 1 ? v / v.distance : Offset.zero;
        game.setMove(n.dx, n.dy);
      },
      onPanEnd: (_) => game.setMove(0, 0),
      onPanCancel: () => game.setMove(0, 0),
      child: Container(
        width: 96, height: 96,
        decoration: BoxDecoration(color: const Color(0x99303C50), shape: BoxShape.circle, border: Border.all(color: Colors.white24, width: 2)),
        child: const Center(child: Icon(Icons.control_camera, size: 42, color: Colors.white70)),
      ),
    );
  }

  Widget _actionButtons() {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
        _roundAction(Icons.flash_on, 'Skill', const Color(0xFF7457C5), game.castSkill),
        const SizedBox(width: 10),
        _roundAction(Icons.auto_awesome, 'Serang', const Color(0xFFB84D55), game.attack),
      ]),
      const SizedBox(height: 9),
      Row(mainAxisSize: MainAxisSize.min, children: [
        _smallAction(Icons.local_drink, 'Pil', game.usePotion),
        const SizedBox(width: 7),
        _smallAction(Icons.door_sliding_outlined, game.inDungeon ? 'Keluar' : 'Dungeon', () {
          game.toggleDungeon();
          _save();
        }),
        const SizedBox(width: 7),
        _smallAction(Icons.savings_outlined, 'Simpan', _save),
      ]),
    ]);
  }

  Widget _panelOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        alignment: Alignment.center,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 430),
          child: Container(
            margin: const EdgeInsets.all(18),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF182337), borderRadius: BorderRadius.circular(22), border: Border.all(color: gold.withOpacity(.55))),
            child: Column(
              children: [
                Row(children: [
                  Expanded(child: Text(activePanel.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.4, color: gold))),
                  IconButton(onPressed: () => setState(() => panelOpen = false), icon: const Icon(Icons.close)),
                ]),
                const Divider(color: Colors.white24),
                Expanded(child: _panelContent()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _panelContent() {
    if (activePanel == 'Menu') {
      return GridView.count(
        crossAxisCount: 3, childAspectRatio: 1.25, children: [
          _menuTile(Icons.person, 'Karakter', () => showPanel('Karakter')),
          _menuTile(Icons.backpack, 'Inventory', () => showPanel('Inventory')),
          _menuTile(Icons.inventory_2, 'Gudang', () => showPanel('Gudang')),
          _menuTile(Icons.auto_awesome, 'Kultivasi', () => showPanel('Kultivasi')),
          _menuTile(Icons.build, 'Upgrade', () => showPanel('Upgrade')),
          _menuTile(Icons.storefront, 'Toko khusus', () => _adminShop()),
          _menuTile(Icons.map, 'Wilayah', () => showPanel('Wilayah')),
          _menuTile(Icons.save, 'Simpan', () { _save(); setState(() => panelOpen = false); }),
        ],
      );
    }
    if (activePanel == 'Karakter') {
      return ListView(children: [
        _info('Tingkat kultivasi', game.realm),
        _info('Level karakter', '${game.level}'),
        _info('HP maksimum', '${game.maxHp}'),
        _info('Serangan', '${game.damage}'),
        _info('Koin spiritual', '${game.coins}'),
        _info('Monster dikalahkan', '${game.kills}'),
        const SizedBox(height: 12),
        _wideButton('Buka Kultivasi', () => showPanel('Kultivasi')),
      ]);
    }
    if (activePanel == 'Inventory' || activePanel == 'Gudang') {
      final items = activePanel == 'Inventory' ? game.inventory : game.storage;
      return Column(children: [
        Text(activePanel == 'Inventory' ? 'Barang yang dibawa: ${items.length}' : 'Barang tersimpan: ${items.length}', style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 8),
        Expanded(child: items.isEmpty
          ? const Center(child: Text('Belum ada item. Jelajahi dunia dan kalahkan monster.'))
          : ListView.builder(itemCount: items.length, itemBuilder: (_, i) => Card(
              color: const Color(0xFF25344B),
              child: ListTile(
                leading: const Icon(Icons.diamond_outlined, color: gold),
                title: Text(items[i]),
                trailing: TextButton(
                  onPressed: () { setState(() { if (activePanel == 'Inventory') { game.inventory.removeAt(i); game.storage.add(items[i]); } else { game.storage.removeAt(i); game.inventory.add(items[i]); } }); _save(); },
                  child: Text(activePanel == 'Inventory' ? 'Simpan' : 'Ambil'),
                ),
              ),
            ))),
      ]);
    }
    if (activePanel == 'Kultivasi') {
      return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.blur_circular, size: 54, color: jade),
        const SizedBox(height: 10),
        Text(game.realm, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: gold)),
        Text('Energi Qi: ${game.qi}/${game.maxQi}'),
        const SizedBox(height: 18),
        _wideButton('Serap Qi • ${game.level * 20} EXP', () { setState(() { game.gainExp(game.level * 20); game.qi = game.maxQi; }); _save(); }),
        const SizedBox(height: 8),
        const Text('Kumpulkan EXP dari pertempuran untuk menembus tingkat berikutnya.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 12)),
      ]);
    }
    if (activePanel == 'Upgrade') {
      return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.swords, size: 48, color: gold),
        const SizedBox(height: 10),
        Text('Senjata spiritual • +${game.weaponLevel}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text('Serangan saat ini: ${game.damage}'),
        const SizedBox(height: 18),
        _wideButton('Upgrade • ${game.weaponLevel * 40} koin', () {
          final cost = game.weaponLevel * 40;
          if (game.coins >= cost) { setState(() { game.coins -= cost; game.weaponLevel++; }); _save(); }
          else _toast('Koin belum cukup.');
        }),
      ]);
    }
    if (activePanel == 'Toko khusus') {
      const specialItems = [
        'Pedang Naga Purba',
        'Jubah Kaisar Langit',
        'Pil Terobosan Abadi',
        'Telur Naga Ilahi',
        'Artefak Segel Langit',
        'Batu Spiritual Agung',
      ];
      return ListView(
        children: [
          const Text('Hadiah khusus admin • tidak memakai uang sungguhan', style: TextStyle(color: Colors.white60, fontSize: 12)),
          const SizedBox(height: 8),
          for (final item in specialItems)
            Card(
              color: const Color(0xFF26364D),
              child: ListTile(
                leading: const Icon(Icons.auto_awesome, color: gold),
                title: Text(item),
                trailing: FilledButton(
                  onPressed: () {
                    setState(() => game.inventory.add(item));
                    _save();
                    _toast('$item ditambahkan ke Inventory.');
                  },
                  child: const Text('Ambil'),
                ),
              ),
            ),
        ],
      );
    }
    if (activePanel == 'Wilayah') {
      return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Text('Hutan Roh Kuno', style: TextStyle(fontSize: 18, color: jade, fontWeight: FontWeight.bold)),
        const Text('Wilayah awal • Monster tingkat rendah'),
        const SizedBox(height: 14),
        _wideButton(game.inDungeon ? 'Kembali ke Hutan' : 'Masuk Dungeon', () { game.toggleDungeon(); setState(() => panelOpen = false); _save(); }),
        const SizedBox(height: 8),
        const Text('Dungeon memiliki musuh lebih kuat dan peluang hadiah lebih baik.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 12)),
      ]);
    }
    return const Center(child: Text('Panel belum tersedia.'));
  }

  Future<void> _adminShop() async {
    final controller = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF202D43),
        title: const Text('Akses Toko Khusus', style: TextStyle(color: gold)),
        content: TextField(controller: controller, obscureText: true, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'PIN Admin', hintText: 'Masukkan PIN')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, controller.text == adminPin), child: const Text('Buka')),
        ],
      ),
    );
    if (!mounted) return;
    if (ok == true) {
      setState(() { activePanel = 'Toko khusus'; panelOpen = true; });
    } else if (ok == false) {
      _toast('PIN salah atau akses dibatalkan.');
    }
  }


  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));
  }

  Widget _menuTile(IconData icon, String label, VoidCallback onTap) => InkWell(
    onTap: onTap, borderRadius: BorderRadius.circular(14),
    child: Container(
      margin: const EdgeInsets.all(5), decoration: BoxDecoration(color: const Color(0xFF26364D), borderRadius: BorderRadius.circular(14)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(icon, color: gold, size: 25), const SizedBox(height: 5), Text(label, style: const TextStyle(fontSize: 11))]),
    ),
  );

  Widget _info(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [Expanded(child: Text(label, style: const TextStyle(color: Colors.white60))), Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: gold))]),
  );

  Widget _wideButton(String label, VoidCallback onTap) => SizedBox(width: double.infinity, child: FilledButton(onPressed: onTap, child: Text(label)));

  Widget _glass({required Widget child}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
    decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.white12)),
    child: child,
  );

  Widget _iconButton(IconData icon, String tooltip, VoidCallback onTap) => Material(
    color: panel, borderRadius: BorderRadius.circular(13),
    child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(13), child: Padding(padding: const EdgeInsets.all(10), child: Icon(icon, size: 21, color: gold))),
  );

  Widget _roundAction(IconData icon, String label, Color color, VoidCallback onTap) => Column(children: [
    Material(color: color, shape: const CircleBorder(), elevation: 5, child: InkWell(customBorder: const CircleBorder(), onTap: onTap, child: SizedBox(width: 58, height: 58, child: Icon(icon, size: 28)))),
    const SizedBox(height: 3), Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
  ]);

  Widget _smallAction(IconData icon, String label, VoidCallback onTap) => Column(children: [
    Material(color: const Color(0xCC25364D), borderRadius: BorderRadius.circular(12), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(12), child: SizedBox(width: 43, height: 39, child: Icon(icon, size: 19, color: gold)))),
    const SizedBox(height: 2), Text(label, style: const TextStyle(fontSize: 9)),
  ]);
}

class ImmortalGame extends FlameGame {
  ImmortalGame({required this.onChanged});
  final VoidCallback onChanged;

  double px = 900, py = 620;
  double moveX = 0, moveY = 0;
  double hp = 100, qi = 60;
  int level = 1, exp = 0, coins = 0, kills = 0, weaponLevel = 1;
  int maxHp = 100, maxQi = 60, damage = 18;
  bool inDungeon = false;
  double attackCooldown = 0;
  final List<String> inventory = ['Pil Pemulihan x2'];
  final List<String> storage = [];
  final List<Enemy> enemies = [];
  final List<Loot> loot = [];
  final math.Random random = math.Random(7);

  String get realm {
    const names = ['Body Tempering', 'Qi Condensation', 'Foundation Establishment', 'Golden Core', 'Nascent Soul', 'Soul Transformation', 'Void Refinement', 'Immortal Ascension'];
    return names[math.min((level - 1) ~/ 5, names.length - 1)];
  }
  int get expNeed => 100 + (level - 1) * 45;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _spawnInitial();
  }

  void _spawnInitial() {
    if (enemies.isNotEmpty) return;
    for (int i = 0; i < 9; i++) {
      enemies.add(Enemy(610 + (i % 3) * 190, 400 + (i ~/ 3) * 180, i % 4 == 0));
    }
  }

  void loadFrom(SharedPreferences p) {
    px = p.getDouble('px') ?? px; py = p.getDouble('py') ?? py;
    hp = p.getDouble('hp') ?? hp; qi = p.getDouble('qi') ?? qi;
    level = p.getInt('level') ?? level; exp = p.getInt('exp') ?? exp;
    coins = p.getInt('coins') ?? coins; kills = p.getInt('kills') ?? kills;
    weaponLevel = p.getInt('weapon') ?? weaponLevel;
    inDungeon = p.getBool('dungeon') ?? false;
    maxHp = 100 + (level - 1) * 12; maxQi = 60 + (level - 1) * 5; damage = 18 + (weaponLevel - 1) * 7;
    inventory
      ..clear()
      ..addAll(p.getStringList('inventory') ?? ['Pil Pemulihan x2']);
    storage
      ..clear()
      ..addAll(p.getStringList('storage') ?? []);
    onChanged();
  }

  Future<void> saveTo(SharedPreferences p) async {
    await p.setDouble('px', px); await p.setDouble('py', py);
    await p.setDouble('hp', hp); await p.setDouble('qi', qi);
    await p.setInt('level', level); await p.setInt('exp', exp);
    await p.setInt('coins', coins); await p.setInt('kills', kills);
    await p.setInt('weapon', weaponLevel); await p.setBool('dungeon', inDungeon);
    await p.setStringList('inventory', inventory); await p.setStringList('storage', storage);
  }

  void setMove(double x, double y) { moveX = x; moveY = y; }

  @override
  void update(double dt) {
    super.update(dt);
    attackCooldown = math.max(0.0, attackCooldown - dt).toDouble();
    final speed = 175.0 * dt;
    px = (px + moveX * speed).clamp(70, 1730).toDouble();
    py = (py + moveY * speed).clamp(70, 1130).toDouble();
    for (final e in enemies) {
      if (!e.alive) continue;
      final dx = px - e.x, dy = py - e.y;
      final d = math.sqrt(dx * dx + dy * dy);
      if (d < 330 && d > 30) {
        e.x += dx / d * (inDungeon ? 34 : 24) * dt;
        e.y += dy / d * (inDungeon ? 34 : 24) * dt;
      }
      if (d < 36) hp = math.max(0.0, hp - (inDungeon ? 10 : 6) * dt).toDouble();
    }
    for (final l in loot) {
      if (!l.collected && math.sqrt(math.pow(px-l.x,2)+math.pow(py-l.y,2)) < 34) {
        l.collected = true;
        if (l.item == 'Koin Spiritual') { coins += 8; }
        else { inventory.add(l.item); }
        onChanged();
      }
    }
    if (hp <= 0) { hp = maxHp; px = 900; py = 620; coins = math.max(0, coins - 10); onChanged(); }
  }

  void attack() {
    if (attackCooldown > 0) return;
    attackCooldown = .38;
    Enemy? target;
    double best = 115;
    for (final e in enemies.where((e) => e.alive)) {
      final d = math.sqrt(math.pow(px-e.x,2)+math.pow(py-e.y,2));
      if (d < best) { best = d; target = e; }
    }
    if (target != null) {
      target!.hp -= damage;
      if (target!.hp <= 0) {
        target!.alive = false; kills++; coins += inDungeon ? 20 : 8; gainExp(inDungeon ? 65 : 30);
        loot.add(Loot(target!.x, target!.y, random.nextBool() ? 'Herba Roh' : 'Koin Spiritual'));
      }
    }
    onChanged();
  }

  void castSkill() {
    if (qi < 18) return;
    qi -= 18;
    for (final e in enemies.where((e) => e.alive)) {
      final d = math.sqrt(math.pow(px-e.x,2)+math.pow(py-e.y,2));
      if (d < 170) {
        e.hp -= damage * 2.2;
        if (e.hp <= 0) {
          e.alive = false; kills++; coins += 12; gainExp(45);
          loot.add(Loot(e.x, e.y, 'Inti Monster'));
        }
      }
    }
    onChanged();
  }

  void usePotion() {
    final i = inventory.indexWhere((s) => s.startsWith('Pil Pemulihan'));
    if (i >= 0) {
      inventory.removeAt(i); hp = math.min(maxHp.toDouble(), hp + 45).toDouble(); onChanged();
    }
  }

  void gainExp(int amount) {
    exp += amount;
    while (exp >= expNeed) {
      exp -= expNeed; level++; maxHp += 12; maxQi += 5; hp = maxHp; qi = maxQi; damage += 2;
    }
  }

  void toggleDungeon() {
    inDungeon = !inDungeon;
    px = 900; py = 620;
    if (inDungeon) {
      for (final e in enemies) { e.alive = false; }
      enemies.add(Enemy(1110, 620, true, boss: true));
      enemies.add(Enemy(720, 540, true));
      enemies.add(Enemy(800, 760, true));
    } else {
      enemies.clear(); loot.clear(); _spawnInitial();
    }
    onChanged();
  }

  @override
  void render(Canvas canvas) {
    final w = size.x, h = size.y;
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), Paint()..color = inDungeon ? const Color(0xFF171C2B) : const Color(0xFF244C43));
    canvas.save();
    canvas.translate(w / 2 - px, h / 2 - py);
    final bg = Paint()..color = inDungeon ? const Color(0xFF24283A) : const Color(0xFF315D4C);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 1800, 1200), bg);
    final tile = Paint()..color = Colors.white.withOpacity(.035);
    for (int x = 0; x < 1800; x += 80) {
      for (int y = 0; y < 1200; y += 80) {
        canvas.drawRect(Rect.fromLTWH(x, y, 78, 78), tile);
      }
    }
    _drawEnvironment(canvas);
    for (final l in loot.where((e) => !e.collected)) {
      canvas.drawCircle(Offset(l.x, l.y), 9, Paint()..color = gold);
      canvas.drawCircle(Offset(l.x, l.y), 15, Paint()..color = gold.withOpacity(.18));
    }
    for (final e in enemies.where((e) => e.alive)) { _drawEnemy(canvas, e); }
    _drawPlayer(canvas);
    canvas.restore();
    _drawVignette(canvas, w, h);
    _drawText(canvas, inDungeon ? 'DUNGEON • RUANG UJIAN' : 'HUTAN ROH KUNO', Offset(18, h - 28), 12, gold);
  }

  void _drawEnvironment(Canvas c) {
    final p = Paint();
    for (int i = 0; i < 24; i++) {
      final x = 100.0 + (i * 173) % 1600, y = 90.0 + (i * 97) % 1000;
      if (inDungeon) {
        p.color = const Color(0xFF4A5068);
        c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x,y), width: 48, height: 42), const Radius.circular(8)), p);
        c.drawCircle(Offset(x,y-8), 6, Paint()..color = const Color(0xFF9B80D6).withOpacity(.55));
      } else {
        p.color = const Color(0xFF193F39);
        c.drawCircle(Offset(x,y), 27, p);
        c.drawCircle(Offset(x-7,y-7), 17, Paint()..color = const Color(0xFF3D8061));
        c.drawRect(Rect.fromLTWH(x-4,y+15,8,15), Paint()..color = const Color(0xFF725A43));
      }
    }
    if (inDungeon) {
      final r = Rect.fromCenter(center: const Offset(900, 620), width: 270, height: 210);
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(18)), Paint()..color = const Color(0xFF111827));
      c.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(18)), Paint()..color = const Color(0xFFB48AE8).withOpacity(.5)..style = PaintingStyle.stroke..strokeWidth = 4);
    }
  }

  void _drawPlayer(Canvas c) {
    final x = px, y = py;
    c.drawOval(Rect.fromCenter(center: Offset(x,y+19), width: 38, height: 13), Paint()..color = Colors.black38);
    c.drawCircle(Offset(x,y+4), 15, Paint()..color = const Color(0xFF26334B));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x,y+8), width: 25, height: 29), const Radius.circular(8)), Paint()..color = const Color(0xFF4B83C5));
    c.drawCircle(Offset(x,y-13), 11, Paint()..color = const Color(0xFFFFD5B7));
    c.drawArc(Rect.fromCenter(center: Offset(x,y-18), width: 24, height: 15), math.pi, math.pi, false, Paint()..color = const Color(0xFF20243A)..style = PaintingStyle.stroke..strokeWidth = 6);
    c.drawLine(Offset(x+13,y+3), Offset(x+28,y-16), Paint()..color = gold..strokeWidth = 4..strokeCap = StrokeCap.round);
    c.drawCircle(Offset(x,y-13), 18, Paint()..color = jade.withOpacity(.12)..style = PaintingStyle.stroke..strokeWidth = 2);
  }

  void _drawEnemy(Canvas c, Enemy e) {
    final x=e.x, y=e.y;
    c.drawOval(Rect.fromCenter(center: Offset(x,y+16), width: 39, height: 12), Paint()..color=Colors.black38);
    final color = e.boss ? const Color(0xFFB34E62) : e.elite ? const Color(0xFF9A65B8) : const Color(0xFF8C6251);
    c.drawCircle(Offset(x,y), e.boss ? 23 : 16, Paint()..color=color);
    c.drawCircle(Offset(x-5,y-4), 3, Paint()..color=const Color(0xFFFFE6A0));
    c.drawCircle(Offset(x+5,y-4), 3, Paint()..color=const Color(0xFFFFE6A0));
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x-19,y-29,38,5), const Radius.circular(4)), Paint()..color=Colors.black54);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x-19,y-29,38*(e.hp/e.maxHp).clamp(0,1),5), const Radius.circular(4)), Paint()..color=const Color(0xFFE96B70));
    if (e.boss) _drawText(c, 'NAGA PURBA', Offset(x-32,y-48), 9, gold);
  }

  void _drawVignette(Canvas c, double w, double h) {
    final p = Paint()..shader = RadialGradient(colors: [Colors.transparent, Colors.black.withOpacity(.28)], stops: const [0.55,1]).createShader(Rect.fromLTWH(0,0,w,h));
    c.drawRect(Rect.fromLTWH(0,0,w,h), p);
  }

  void _drawText(Canvas c, String text, Offset pos, double size, Color color) {
    final tp = TextPainter(text: TextSpan(text:text, style: TextStyle(color:color,fontSize:size,fontWeight:FontWeight.bold,shadows:[const Shadow(color:Colors.black,blurRadius:4)])), textDirection: TextDirection.ltr)..layout();
    tp.paint(c,pos);
  }
}

class Enemy {
  Enemy(this.x, this.y, this.elite, {this.boss = false}) : hp = boss ? 260 : elite ? 75 : 42, maxHp = boss ? 260 : elite ? 75 : 42;
  double x, y, hp;
  final double maxHp;
  bool alive = true;
  final bool elite, boss;
}
class Loot {
  Loot(this.x, this.y, this.item);
  final double x, y;
  final String item;
  bool collected = false;
}
