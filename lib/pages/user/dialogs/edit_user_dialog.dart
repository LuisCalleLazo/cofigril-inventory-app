import 'package:cofigril_app/models/user/user_model.dart';
import 'package:cofigril_app/services/business/employee_service.dart';
import 'package:cofigril_app/services/security/user_service.dart';
import 'package:cofigril_app/utils/cofi_validators.dart';
import 'package:cofigril_app/widgets/dialog/cofi_dialog.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_base.dart';
import 'package:cofigril_app/widgets/input/cofi_dropdown_input.dart';
import 'package:cofigril_app/widgets/input/cofi_text_input.dart';
import 'package:flutter/material.dart';

class EditUserDialog extends StatefulWidget {
  final UserModel user;
  const EditUserDialog({super.key, required this.user});

  @override
  State<EditUserDialog> createState() => _EditUserDialogState();
}

class _EditUserDialogState extends State<EditUserDialog> {
  final UserService _service = UserService();
  final EmployeeService _employeeService = EmployeeService();
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.user.name);

  int? _selectedPersonId;
  List<CofiDropdownItem> _employees = [];
  bool _loadingEmployees = true;
  bool _loading = false;
  String? _errorMessage;
  String? _employeesError;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
    _selectedPersonId = widget.user.person?.id;
    _nameController.text = widget.user.name;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadEmployees() async {
    setState(() {
      _loadingEmployees = true;
      _employeesError = null;
    });
    try {
      final employees = await _employeeService.getByPersonList();
      if (mounted) setState(() => _employees = employees);
    } catch (error) {
      if (mounted) setState(() => _employeesError = error.toString());
    } finally {
      if (mounted) setState(() => _loadingEmployees = false);
    }
  }

  Future<void> _submit() async {
    if (_loading || !(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      await _service.updateUser(
        id: widget.user.id,
        name: _nameController.text.trim(),
        personId: _selectedPersonId,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(
          () => _errorMessage = 'No se pudo actualizar el usuario: $error',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Editar Usuario',
      subtitle:
          'Actualiza el nombre y la persona correspondiente a este usuario.',
      showCloseButton: !_loading,
      barrierDismissible: !_loading,
      onCancel: _loading ? null : () => Navigator.pop(context, false),
      onConfirm: _loading ? null : _submit,
      confirmText: _loading ? 'Guardando...' : 'Guardar',
      confirmLoading: _loading,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          children: [
            CofiTextInput(
              labelText: 'Nombre',
              hintText: 'Ej: Encargado',
              prefixIcon: Icons.badge_outlined,
              controller: _nameController,
              textInputAction: TextInputAction.next,
              validator: (v) => CofiValidators.compose(v, [
                (v) => CofiValidators.required(v),
                (v) => CofiValidators.minLength(v, 2),
                (v) => CofiValidators.maxLength(v, 50),
              ]),
            ),
            const SizedBox(height: 16),

            CofiDropdownInput(
              items: [
                ..._employees,
                if (widget.user.person != null)
                  CofiDropdownItem(
                    id: widget.user.person!.id,
                    label:
                        '${widget.user.person!.firstNameDad} ${widget.user.person!.lastNameDad}',
                  ),
              ],
              initialValue: _selectedPersonId,
              prefixIcon: Icons.badge_outlined,
              isLoading: _loadingEmployees,
              label: 'Empleado (opcional)',
              onChanged: (id) => setState(() => _selectedPersonId = id),
            ),
            if (_employeesError != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'No se pudieron cargar los empleados: $_employeesError',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
              TextButton.icon(
                onPressed: _loadingEmployees || _loading
                    ? null
                    : _loadEmployees,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
