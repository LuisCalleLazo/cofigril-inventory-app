import 'package:cofigril_app/services/business/employee_service.dart';
import 'package:cofigril_app/services/security/rol_permission_service.dart';
import 'package:cofigril_app/services/security/user_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class CreateSingleUserDialog extends StatefulWidget {
  const CreateSingleUserDialog({super.key});

  @override
  State<CreateSingleUserDialog> createState() => _CreateSingleUserDialogState();
}

class _CreateSingleUserDialogState extends State<CreateSingleUserDialog> {
  final UserService _userService = UserService();
  final EmployeeService _employeeService = EmployeeService();
  final RolPermissionService _rolService = RolPermissionService();

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ipController = TextEditingController(text: '127.0.0.1');
  final _passwordController = TextEditingController();

  int? _selectedPersonId;
  List<CofiDropdownItem> _employees = [];
  bool _loadingEmployees = true;

  List<CofiDropdownItem> _roles = [];
  bool _loadingRoles = true;
  final Set<int> _selectedRoleIds = {};

  @override
  void initState() {
    super.initState();
    _loadEmployees();
    _loadRoles();
  }

  Future<void> _loadEmployees() async {
    final employees = await _employeeService.getByPersonList();
    if (!mounted) return;
    setState(() {
      _employees = employees;
      _loadingEmployees = false;
    });
  }

  Future<void> _loadRoles() async {
    final roles = await _rolService.getList();
    if (!mounted) return;
    setState(() {
      _roles = roles;
      _loadingRoles = false;
    });
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedPersonId == null) return;

    await _userService.createSingle(
      name: _nameController.text.trim(),
      ip: _ipController.text.trim(),
      password: _passwordController.text,
      personId: _selectedPersonId!,
      roles: _selectedRoleIds.toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Nuevo Usuario',
      subtitle: 'Selecciona un empleado existente y asígnale un usuario.',
      showCloseButton: true,
      onCancel: () => Navigator.pop(context, false),
      onConfirm: () {
        _submit();
        Navigator.pop(context, true);
      },
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CofiDropdownInput(
              items: _employees,
              prefixIcon: Icons.badge_outlined,
              isLoading: _loadingEmployees,
              label: 'Selecciona un empleado',
              validator: (v) => v == null ? 'Campo requerido' : null,
              onChanged: (id) => setState(() => _selectedPersonId = id),
            ),
            const SizedBox(height: 16),
            CofiTextInput(
              labelText: 'Nombre de usuario',
              hintText: 'Ej: jperez',
              prefixIcon: Icons.person_outline,
              controller: _nameController,
              textInputAction: TextInputAction.next,
              validator: (v) => CofiValidators.compose(v, [
                (v) => CofiValidators.required(v),
                (v) => CofiValidators.minLength(v, 3),
                (v) => CofiValidators.maxLength(v, 30),
              ]),
            ),
            // const SizedBox(height: 16),
            // CofiTextInput(
            //   labelText: 'IP',
            //   hintText: 'Ej: 192.168.1.10',
            //   prefixIcon: Icons.lan_outlined,
            //   controller: _ipController,
            //   textInputAction: TextInputAction.next,
            //   validator: (v) => CofiValidators.compose(v, [
            //     (v) => CofiValidators.required(v),
            //   ]),
            // ),
            const SizedBox(height: 16),
            CofiTextInput(
              labelText: 'Contraseña',
              hintText: 'Mínimo 6 caracteres',
              prefixIcon: Icons.lock_outline,
              controller: _passwordController,
              obscureText: true,
              textInputAction: TextInputAction.done,
              validator: (v) => CofiValidators.compose(v, [
                (v) => CofiValidators.required(v),
                (v) => CofiValidators.minLength(v, 6),
              ]),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Roles',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            const Divider(),
            if (_loadingRoles)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              Wrap(
                children: _roles.map((rol) {
                  final selected = _selectedRoleIds.contains(rol.id);
                  return SizedBox(
                    width: 220,
                    child: CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: selected,
                      title: Text(rol.label),
                      onChanged: (v) {
                        setState(() {
                          v == true
                              ? _selectedRoleIds.add(rol.id)
                              : _selectedRoleIds.remove(rol.id);
                        });
                      },
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
