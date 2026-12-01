import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/design_system/components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/l10n.dart';
import '../../core/utils/arabic.dart';
import '../../data/egypt_cities.dart';
import '../../data/models/settings.dart';
import '../../services/location_service.dart';
import '../../state/app_state.dart';

/// Manual city picker: all Egyptian governorates + custom coordinates.
class CityPickerScreen extends StatefulWidget {
  const CityPickerScreen({super.key});

  @override
  State<CityPickerScreen> createState() => _CityPickerScreenState();
}

class _CityPickerScreenState extends State<CityPickerScreen> {
  String _q = '';

  Future<void> _pick(SavedPlace p) async {
    await context.read<SettingsController>().update((s) => s.copyWith(location: p));
    if (mounted) Navigator.pop(context);
  }

  Future<void> _custom() async {
    final l = context.l;
    final name = TextEditingController();
    final lat = TextEditingController();
    final lng = TextEditingController();
    final place = await showDialog<SavedPlace>(
      context: context,
      builder: (ctx) {
        String? err;
        return StatefulBuilder(
          builder: (ctx, setD) => AlertDialog(
            title: Text(l.customCity),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: name, decoration: InputDecoration(labelText: l.cityName)),
                TextField(
                  controller: lat,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: InputDecoration(labelText: l.latitude),
                ),
                TextField(
                  controller: lng,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: InputDecoration(labelText: l.longitude, errorText: err),
                ),
              ],
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
              FilledButton(
                onPressed: () {
                  final a = double.tryParse(lat.text.trim());
                  final b = double.tryParse(lng.text.trim());
                  if (a == null || b == null || a.abs() > 90 || b.abs() > 180) {
                    setD(() => err = l.invalidCoords);
                    return;
                  }
                  Navigator.pop(ctx, SavedPlace(lat: a, lng: b, name: name.text.trim().isEmpty ? '$a, $b' : name.text.trim()));
                },
                child: Text(l.save),
              ),
            ],
          ),
        );
      },
    );
    if (place != null) await _pick(place);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final lang = context.lang;
    final q = Arabic.normalize(_q);
    final cities = egyptCities
        .where((c) => q.isEmpty || Arabic.normalize(c.ar).contains(q) || c.en.toLowerCase().contains(_q.toLowerCase()))
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text(l.cityPickerTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(Space.md),
            child: TextField(
              onChanged: (v) => setState(() => _q = v),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l.searchCity,
                filled: true,
                border: OutlineInputBorder(borderRadius: Radii.chip, borderSide: BorderSide.none),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.md),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final (r, place) = await LocationService.currentPlace(lang);
                      if (place != null) {
                        await _pick(place);
                      } else {
                        messenger.showSnackBar(SnackBar(
                            content: Text(r == LocationResult.serviceOff ? l.locationServiceOff : l.locationDenied)));
                      }
                    },
                    icon: const Icon(Icons.my_location),
                    label: Text(l.useGps, overflow: TextOverflow.ellipsis),
                  ),
                ),
                const SizedBox(width: Space.xs),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _custom,
                    icon: const Icon(Icons.edit_location_alt_outlined),
                    label: Text(l.customCity, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(Space.md),
              itemCount: cities.length,
              itemBuilder: (context, i) {
                final c = cities[i];
                return GlassCard(
                  margin: const EdgeInsets.only(bottom: Space.xs),
                  padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
                  onTap: () => _pick(SavedPlace(lat: c.lat, lng: c.lng, name: c.name(lang))),
                  child: Row(
                    children: [
                      const Icon(Icons.location_city_outlined, size: 20),
                      const SizedBox(width: Space.sm),
                      Expanded(child: Text(c.name(lang))),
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
