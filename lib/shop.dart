import 'package:flutter/material.dart';
import 'data/profile.dart';
import 'game/vista.dart';

class CampusShop extends StatefulWidget {
  const CampusShop(this.profile, this.onSaved, {super.key});
  final Profile profile;
  final VoidCallback onSaved;

  @override
  State<CampusShop> createState() => _CampusShopState();
}

class _CampusShopState extends State<CampusShop> {
  int tab = 0;
  late int preview = widget.profile.runner;
  Profile get p => widget.profile;
  bool get clothing => tab == 2;
  int get active => [p.runner, p.chaser, p.outfit][tab];
  String name(int id) => clothing ? Profile.outfits[id] : Profile.names[id];
  bool owned(int id) => (clothing ? p.wardrobe : p.owned).contains(id);
  int price(int id) => clothing ? Profile.outfitPrices[id] : Profile.prices[id];

  @override
  Widget build(BuildContext context) {
    final missing = price(preview) - p.coins;
    final canChoose = active != preview && (owned(preview) || missing <= 0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('فروشگاه', style: TextStyle(fontSize: 23)),
            ),
            const Icon(
              Icons.monetization_on_rounded,
              color: Color(gold),
              size: 18,
            ),
            Text(
              ' ${p.coins}',
              style: const TextStyle(color: Color(gold), fontSize: 18),
            ),
          ],
        ),
        const SizedBox(height: 12),
        AspectRatio(
          aspectRatio: 2,
          child: CustomPaint(
            painter: RushBanner(
              tab == 0 ? preview : p.runner,
              tab == 1 ? preview : p.chaser,
              outfit: clothing ? preview : p.outfit,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final option in ['دونده', 'تعقیب‌کننده', 'لباس'].indexed)
              Expanded(
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    backgroundColor: option.$1 == tab
                        ? const Color(mint)
                        : null,
                    foregroundColor: option.$1 == tab
                        ? const Color(ink)
                        : const Color(white),
                  ),
                  onPressed: () => setState(() {
                    tab = option.$1;
                    preview = active;
                  }),
                  child: FittedBox(child: Text(option.$2)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (final id
            in clothing
                ? List.generate(Profile.outfits.length, (i) => i)
                : [tab * 3, tab * 3 + 1, tab * 3 + 2])
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Material(
              borderRadius: BorderRadius.circular(14),
              color: Color(id == preview ? 0xff355677 : 0xff1d3251),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() => preview = id),
                child: Padding(
                  padding: const EdgeInsets.all(9),
                  child: Row(
                    children: [
                      Icon(
                        id == active
                            ? Icons.check_circle
                            : owned(id)
                            ? Icons.checkroom
                            : Icons.lock_outline,
                        color: Color(id == active ? mint : gold),
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(name(id))),
                      Text(
                        id == active
                            ? 'فعال'
                            : owned(id)
                            ? 'آزاد'
                            : '${price(id)} سکه',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(gold),
              foregroundColor: const Color(ink),
            ),
            onPressed: !canChoose
                ? null
                : () {
                    final changed = clothing
                        ? p.wear(preview)
                        : p.choose(preview);
                    if (changed) {
                      setState(() {});
                      widget.onSaved();
                    }
                  },
            child: Text(
              active == preview
                  ? 'انتخاب شده'
                  : owned(preview)
                  ? 'انتخاب ${name(preview)}'
                  : missing > 0
                  ? '$missing سکه کم داری'
                  : 'خرید و انتخاب • ${price(preview)} سکه',
            ),
          ),
        ),
      ],
    );
  }
}
