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
  @override
  void initState() {
    super.initState();
    _loadEmployees();
    _selectedPersonId = widget.user.person?.id;
    _nameController.text = widget.user.name;
  }

  Future<void> _loadEmployees() async {
    final employees = await _employeeService.getByPersonList();
    if (!mounted) return;
    setState(() {
      _employees = employees;
      _loadingEmployees = false;
    });
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() ?? false) {
      await _service.updateUser(
        id: widget.user.id,
        name: _nameController.text.trim(),
        personId: _selectedPersonId,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CofiDialog(
      title: 'Editar Usuario',
      subtitle:
          'Actualiza el nombre y la persona correspondiente a este usuario.',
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
              label: 'Selecciona un empleado',
              onChanged: (id) => setState(() => _selectedPersonId = id),
            ),
          ],
        ),
      ),
    );
  }
}
