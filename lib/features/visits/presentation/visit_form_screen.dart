import 'dart:io';

import 'package:field_agent/features/visits/domain/use_cases/visit_use_cases.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
import '../domain/entities/visit.dart';
import 'visit_form_cubit.dart';

class VisitFormScreen extends StatefulWidget {
  const VisitFormScreen({super.key, this.visit});

  final Visit? visit;

  @override
  State<VisitFormScreen> createState() => _VisitFormScreenState();
}

class _VisitFormScreenState extends State<VisitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _shopController;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _shopController = TextEditingController(text: widget.visit?.shopName ?? '');
    _noteController = TextEditingController(text: widget.visit?.note ?? '');
  }

  @override
  void dispose() {
    _shopController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => VisitFormCubit(
          getIt<CaptureShopFrontPhoto>(),
          initialOutcome: widget.visit?.outcome ?? VisitOutcome.sale,
          initialPhotoPath: widget.visit?.photoPath,
        ),
        child: Builder(
          builder: (context) => Scaffold(
            appBar: AppBar(
              title: Text(widget.visit == null ? 'Log a visit' : 'Edit visit'),
            ),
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
                  const SizedBox(height: 20),
                  BlocBuilder<VisitFormCubit, VisitFormState>(
                    builder: (context, state) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (state.photoPath != null) ...[
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.file(
                              File(state.photoPath!),
                              width: double.infinity,
                              height: 190,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                height: 100,
                                alignment: Alignment.center,
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                                child: const Text('Photo could not be opened'),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        OutlinedButton.icon(
                          onPressed: state.isCapturingPhoto
                              ? null
                              : () => context
                                  .read<VisitFormCubit>()
                                  .capturePhoto(),
                          icon: state.isCapturingPhoto
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2),
                                )
                              : const Icon(Icons.camera_alt_outlined),
                          label: Text(state.photoPath == null
                              ? 'Take shop-front photo'
                              : 'Retake photo'),
                        ),
                        if (state.photoPath != null)
                          TextButton.icon(
                            onPressed: () => context
                                .read<VisitFormCubit>()
                                .removePhoto(),
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Remove photo'),
                          ),
                        if (state.photoError != null)
                          Text(
                            state.photoError!,
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.error),
                          ),
                      ],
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
                          photoPath:
                              context.read<VisitFormCubit>().state.photoPath,
                        ),
                      );
                    },
                    icon: const Icon(Icons.check),
                    label: Text(
                      widget.visit == null ? 'Save visit' : 'Save changes',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}
