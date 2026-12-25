import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/app_failure.dart';
import '../../core/auth_scope.dart';
import '../../core/location.dart';
import '../../core/resident_scope.dart';
import '../../core/validators.dart';
import '../../shared/run_action.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/motion.dart';
import '../../shared/widgets/street_map.dart';

/// Dipakai untuk pendaftaran baru dan untuk mengubah titik rumah dari profil.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, this.isEditing = false});

  final bool isEditing;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _landmark = TextEditingController();
  final _map = MapController();
  LatLng? _point;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (!widget.isEditing) return;
    final resident = ResidentScope.read(context).resident;
    _name.text = resident.name;
    _address.text = resident.address;
    _landmark.text = resident.landmark;
    _point = resident.point;
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _landmark.dispose();
    _map.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final controller = ResidentScope.read(context);
    final saved = await _run(() {
      final point = _point;
      if (point == null) {
        throw const AppFailure('Tandai rumah kamu di peta dulu.');
      }
      return controller.saveHome(
        name: _name.text,
        address: _address.text,
        landmark: _landmark.text,
        point: point,
      );
    });
    if (!saved || !mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);
  }

  Future<void> _useCurrentLocation() => _run(() async {
    final point = await currentLocation();
    if (!mounted) return;
    setState(() => _point = point);
    _map.move(point, 18);
  });

  Future<bool> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    final succeeded = await runAction(context, action);
    if (mounted) setState(() => _busy = false);
    return succeeded;
  }

  Future<void> _signOut() async {
    final auth = AuthScope.read(context);
    if (!await _run(auth.signOut) || !mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: 330 + top,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: HomePointMap(
                      controller: _map,
                      point: _point,
                      onPointChanged: (point) => setState(() => _point = point),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    top: top + 12,
                    child: Row(
                      spacing: 10,
                      children: [
                        if (widget.isEditing) const HeaderBackButton(),
                        Flexible(
                          child: IgnorePointer(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.ink,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Ketuk sampai dekat, lalu tandai',
                                style: text.labelLarge!.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14,
                    children: staggered([
                      Text('Di mana rumah kamu?', style: text.headlineLarge),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _useCurrentLocation,
                        icon: const Icon(Icons.my_location),
                        label: const Text('Pakai lokasi saya sekarang'),
                      ),
                      TextFormField(
                        key: const Key('name'),
                        controller: _name,
                        textInputAction: TextInputAction.next,
                        validator: (value) => validateRequired(value, 'Nama'),
                        decoration: const InputDecoration(labelText: 'Nama'),
                      ),
                      TextFormField(
                        key: const Key('address'),
                        controller: _address,
                        textInputAction: TextInputAction.next,
                        validator: (value) => validateRequired(value, 'Alamat'),
                        decoration: const InputDecoration(labelText: 'Alamat'),
                      ),
                      TextFormField(
                        controller: _landmark,
                        decoration: const InputDecoration(
                          labelText: 'Patokan untuk petugas (opsional)',
                          hintText: 'Contoh: pagar hijau, sebelah warung',
                        ),
                      ),
                      FilledButton(
                        onPressed: _busy ? null : _save,
                        child: const Text('Simpan titik rumah'),
                      ),
                      if (!widget.isEditing)
                        TextButton(
                          onPressed: _busy ? null : _signOut,
                          child: const Text('Keluar'),
                        ),
                    ]),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
