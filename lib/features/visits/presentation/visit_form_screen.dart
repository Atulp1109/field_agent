import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/visit.dart';
import 'visit_form_cubit.dart';

class VisitFormScreen extends StatefulWidget {
  const VisitFormScreen({super.key});

  @override
  State<VisitFormScreen> createState() => _VisitFormScreenState();
}

class _VisitFormScreenState extends State<VisitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shopController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _shopController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => VisitFormCubit(),
        child: Builder(
          builder: (context) => Scaffold(
            appBar: AppBar(title: const Text('Log a visit')),
            body: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text('Shop details',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _shopController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Shop name',
                      hintText: 'e.g. Green Corner Store',
                    ),
                    validator: (value) =>
                        value == null || value.trim().isEmpty
                            ? 'Enter a shop name'
                            : null,
                  ),
                  const SizedBox(height: 20),
                  BlocBuilder<VisitFormCubit, VisitFormState>(
                    builder: (context, state) =>
                        DropdownButtonFormField<VisitOutcome>(
                      initialValue: state.outcome,
                      decoration: const InputDecoration(labelText: 'Outcome'),
                      items: const [
                        DropdownMenuItem(
                          value: VisitOutcome.sale,
                          child: Text('Order placed'),
                        ),
                        DropdownMenuItem(
                          value: VisitOutcome.followUp,
                          child: Text('Follow up needed'),
                        ),
                        DropdownMenuItem(
                          value: VisitOutcome.noOrder,
                          child: Text('No order'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          context
                              .read<VisitFormCubit>()
                              .selectOutcome(value);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _noteController,
                    minLines: 3,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Note (optional)',
                      hintText: 'What should you remember?',
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;
                      final outcome =
                          context.read<VisitFormCubit>().state.outcome;
                      Navigator.pop(
                        context,
                        (
                          shopName: _shopController.text,
                          outcome: outcome,
                          note: _noteController.text,
                        ),
                      );
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Save visit'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
