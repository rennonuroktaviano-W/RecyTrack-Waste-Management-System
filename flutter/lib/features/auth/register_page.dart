import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../core/resident_scope.dart';
import '../../core/validators.dart';
import '../../shared/models/resident_models.dart';
import '../../shared/widgets/color_header.dart';
import '../../shared/widgets/neighborhood_map.dart';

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
  HomePin _pin = const HomePin(0.5, 0.55);

  @override
  void initState() {
    super.initState();
    if (!widget.isEditing) return;
    final resident = ResidentScope.read(context).resident;
    _name.text = resident.name;
    _address.text = resident.address;
    _landmark.text = resident.landmark;
    _pin = resident.pin;
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _landmark.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    ResidentScope.read(context).saveHome(
      name: _name.text,
      address: _address.text,
      landmark: _landmark.text,
      pin: _pin,
    );
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);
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
                    child: NeighborhoodMap(
                      pin: _pin,
                      onPinMoved: (pin) => setState(() => _pin = pin),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    top: top + 12,
                    child: Row(
                      spacing: 10,
                      children: [
                        const HeaderBackButton(),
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
                                'Ketuk peta untuk geser titik',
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
                    children: [
                      Text('Di mana rumah kamu?', style: text.headlineLarge),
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
                        onPressed: _save,
                        child: const Text('Simpan titik rumah'),
                      ),
                    ],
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
