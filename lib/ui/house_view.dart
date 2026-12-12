import 'package:flutter/material.dart';

import '../app_state.dart';
import '../logic/companion.dart';
import 'common.dart';
import 'ghost.dart';
import 'palette_picker.dart';
import 'room_scene.dart';
import 'word_details.dart';

const _glazes = [
  Pigment.cobalt,
  Pigment.turquoise,
  Pigment.bole,
  Pigment.green,
  Pigment.ochre,
];

/// Her kelimenin çinisi kendi rengini taşır (kelimeden türetilir).
Color tileGlaze(String wordId) =>
    _glazes[wordId.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0x7fffffff) %
        _glazes.length];

IconData roomIcon(int i) => switch (i) {
  0 => Icons.door_front_door_outlined,
  1 => Icons.soup_kitchen_outlined,
  2 => Icons.weekend_outlined,
  3 => Icons.bed_outlined,
  4 => Icons.chair_outlined,
  _ => Icons.balcony_outlined,
};

/// Bir odanın çini duvarı: 5 x 3 yuva. Dolu çiniye dokununca kelimesi açılır.
class RoomView extends StatelessWidget {
  final int room;
  final List<String> tiles;
  final bool current;
  const RoomView({
    super.key,
    required this.room,
    required this.tiles,
    this.current = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = Theme.of(context);
    final c = Cini.of(context);
    const cols = 5;
    return LayoutBuilder(
      builder: (context, box) {
        final cell = ((box.maxWidth - (cols - 1) * 6) / cols).clamp(24.0, 64.0);
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (var i = 0; i < HouseRules.tilesPerRoom; i++)
              if (i < tiles.length)
                Semantics(
                  button: true,
                  label: 'Çini: ${s.wordById(tiles[i])?.en ?? ''}',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(4),
                    onTap: () {
                      final w = s.wordById(tiles[i]);
                      if (w == null) return;
                      if (s.isSentence(w.id)) {
                        // Görev cümlesi: kelime ayrıntısı yerine cümle ve çevirisi.
                        showDialog<void>(
                          context: context,
                          builder: (c) => AlertDialog(
                            title: Text(w.en),
                            content: Text(w.tr),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(c),
                                child: const Text('Tamam'),
                              ),
                            ],
                          ),
                        );
                      } else {
                        showWordDetails(context, w);
                      }
                    },
                    child: Tile(size: cell, glaze: tileGlaze(tiles[i])),
                  ),
                )
              else
                Container(
                  width: cell,
                  height: cell,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: current && i == tiles.length
                          ? c.turquoise
                          : t.colorScheme.outlineVariant,
                      width: current && i == tiles.length ? 2 : 1,
                    ),
                  ),
                ),
          ],
        );
      },
    );
  }
}

/// Ana sayfadaki "Bubu'nun evi" kartı: şu anki oda + oda sırası.
class HouseCard extends StatelessWidget {
  const HouseCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final h = s.house;
    final t = Theme.of(context);
    final c = Cini.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const HouseScreen())),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(roomIcon(h.roomIndex), color: c.turquoise),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      h.complete
                          ? '$ghostName\'nun evi tamam!'
                          : '$ghostName\'nun evi · ${h.roomName}',
                      style: t.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Text(
                    h.complete
                        ? 'Sandıkta ${h.stored}'
                        : '${h.tilesInRoom} / ${HouseRules.tilesPerRoom}',
                    style: t.textTheme.labelLarge?.copyWith(
                      color: t.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (h.complete)
                Text(
                  'Bütün odalar döşendi. Yeni katlar yakında! O zamana kadar '
                  'kazandığın çiniler sandıkta birikiyor.',
                  style: t.textTheme.bodyMedium,
                )
              else
                RoomScene(
                  room: h.roomIndex,
                  tiles: h.roomTiles(h.roomIndex),
                  current: true,
                  onBackgroundTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const HouseScreen()),
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (var i = 0; i < HouseRules.rooms.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: Tooltip(
                        message: HouseRules.rooms[i],
                        child: Container(
                          height: 30,
                          decoration: BoxDecoration(
                            color: i < h.roomIndex
                                ? c.green.withValues(alpha: 0.18)
                                : i == h.roomIndex
                                ? c.turquoise.withValues(alpha: 0.18)
                                : t.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            i < h.roomIndex || h.complete
                                ? Icons.check_rounded
                                : roomIcon(i),
                            size: 16,
                            color: i < h.roomIndex
                                ? c.green
                                : i == h.roomIndex
                                ? c.turquoise
                                : t.colorScheme.onSurfaceVariant.withValues(
                                    alpha: 0.5,
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  // Salon ve Balkon yakında: şimdilik yalnızca kilitli şerit.
                  for (final n in const ['Salon', 'Balkon']) ...[
                    const SizedBox(width: 6),
                    Expanded(
                      child: Tooltip(
                        message: '$n: devamı gelecek',
                        child: Container(
                          height: 30,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: t.colorScheme.outlineVariant,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            Icons.lock_outline_rounded,
                            size: 14,
                            color: t.colorScheme.onSurfaceVariant.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Görevde bir kelimeyi ${HouseRules.correctNeeded} kez bil, o kelime bir çini olsun.',
                style: t.textTheme.bodySmall?.copyWith(
                  color: t.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Evin tüm odaları.
class HouseScreen extends StatelessWidget {
  const HouseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final h = s.house;
    final t = Theme.of(context);
    final c = Cini.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('$ghostName\'nun evi')),
      body: Readable(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            GhostSays(
              h.tiles.isEmpty
                  ? 'Burası henüz bomboş. Günün görevinde her kelimeyi ${HouseRules.correctNeeded} kez bilince duvara bir çini koyacağız.'
                  : h.complete
                  ? 'Evimizi tamamladık! Yeni katlar gelene kadar çinileri sandıkta '
                        'biriktiriyorum: şu an ${h.stored} çini bekliyor.'
                  : 'Toplam ${h.placed} çini, ${h.roomsDone} oda bitti. '
                        'Her çini öğrendiğin bir kelime; dokunursan hatırlatırım.',
              size: 64,
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < HouseRules.rooms.length; i++) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Opacity(
                    opacity: i > h.roomIndex ? 0.5 : 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              i < h.roomIndex || h.complete
                                  ? Icons.check_circle_rounded
                                  : roomIcon(i),
                              color: i < h.roomIndex || h.complete
                                  ? c.green
                                  : c.turquoise,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                HouseRules.rooms[i],
                                style: t.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              i > h.roomIndex
                                  ? 'Kilitli'
                                  : '${h.roomTiles(i).length} / ${HouseRules.tilesPerRoom}',
                              style: t.textTheme.labelLarge,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        RoomScene(
                          room: i,
                          tiles: h.roomTiles(i),
                          current: !h.complete && i == h.roomIndex,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Çini rengi',
                      style: t.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Duvardaki çinilerin rengini seç. Karışık: her kelimenin kendi rengi.',
                      style: t.textTheme.bodySmall?.copyWith(
                        color: t.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (var i = 0; i < tileColorNames.length; i++)
                          ChoiceChip(
                            avatar: i == 0
                                ? const Icon(Icons.auto_awesome_rounded, size: 16)
                                : CircleAvatar(
                                    radius: 8,
                                    backgroundColor: tileColorSwatch(i),
                                  ),
                            label: Text(tileColorNames[i]),
                            selected: AppScope.of(context).settings.tileColor == i,
                            onSelected: (_) => AppScope.read(
                              context,
                            ).updateSettings((x) => x.tileColor = i),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.palette_outlined, color: c.turquoise),
                        const SizedBox(width: 8),
                        Text(
                          'Çini renkleri',
                          style: t.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Odalar bittikçe yeni renkler açılır. Seçtiğin renk uygulamaya ve ana ekran widget'ına geçer.",
                      style: t.textTheme.bodySmall?.copyWith(
                        color: t.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const PalettePicker(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            const _ComingSoon(),
            const SizedBox(height: 16),
            Text(
              'Girmediğin günlerde $ghostName solar ama çinilerin asla kaybolmaz.',
              textAlign: TextAlign.center,
              style: t.textTheme.bodySmall?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Evin sonunda "devamı gelecek" kartı: ev büyümeye devam eder.
class _ComingSoon extends StatelessWidget {
  const _ComingSoon();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = Cini.of(context);
    Widget mystery(IconData icon, String label) => Expanded(
      child: Column(
        children: [
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: t.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  icon,
                  size: 26,
                  color: t.colorScheme.onSurfaceVariant.withValues(alpha: 0.35),
                ),
                Text(
                  '?',
                  style: t.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: c.turquoise,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: t.textTheme.labelSmall?.copyWith(
              color: t.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.add_home_outlined, color: c.turquoise),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Devamı gelecek...',
                    style: t.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: c.turquoise.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Yakında',
                    style: t.textTheme.labelSmall?.copyWith(
                      color: c.turquoise,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Ev seninle birlikte büyüyecek. Yeni katlar, yeni odalar ve '
              '$ghostName için sürprizler yolda. Ev bitse bile yeni çinilerin '
              'sandıkta birikir, yeni kat gelince oraya yerleşir.',
              style: t.textTheme.bodyMedium?.copyWith(
                color: t.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                mystery(Icons.stairs_outlined, 'Yeni kat'),
                const SizedBox(width: 8),
                mystery(Icons.roofing_outlined, 'Çatı katı'),
                const SizedBox(width: 8),
                mystery(Icons.castle_outlined, 'Kule'),
                const SizedBox(width: 8),
                mystery(Icons.card_giftcard_outlined, 'Sürpriz'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
