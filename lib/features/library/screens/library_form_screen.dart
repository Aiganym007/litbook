import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../catalogue/models/book.dart';
import '../models/book_key.dart';
import '../models/library_item.dart';
import '../state/library_notifier.dart';

class LibraryFormScreen extends StatefulWidget {
  final LibraryItem? item;
  final Book? catalogueBook;

  const LibraryFormScreen({super.key, this.item, this.catalogueBook})
    : assert(item == null || catalogueBook == null);

  @override
  State<LibraryFormScreen> createState() => _LibraryFormScreenState();
}

class _LibraryFormScreenState extends State<LibraryFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _authorController;
  late final TextEditingController _totalPagesController;
  late final TextEditingController _pagesReadController;
  late final TextEditingController _notesController;

  late String _status;
  late DateTime _createdAt;

  int? _rating;

  bool _isSaving = false;
  bool _isDirty = false;
  bool _allowPop = false;
  bool _discardDialogOpen = false;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();

    final item = widget.item;
    final book = widget.catalogueBook;

    _titleController = TextEditingController(
      text: item?.title ?? book?.title ?? '',
    );

    _authorController = TextEditingController(
      text: item?.author ?? book?.authorText ?? '',
    );

    _totalPagesController = TextEditingController(
      text: item?.totalPages.toString() ?? '',
    );

    _pagesReadController = TextEditingController(
      text: item?.pagesRead.toString() ?? '0',
    );

    _notesController = TextEditingController(text: item?.notes ?? '');

    _status = item?.status ?? 'planned';
    _rating = item?.rating;
    _createdAt = item?.createdAt ?? DateTime.now();
  }

  void _markDirty() {
    if (!_isDirty) {
      setState(() => _isDirty = true);
    }
  }

  String? _requiredText(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required.';
    }

    return null;
  }

  String? _validateTotalPages(String? value) {
    final pages = int.tryParse(value?.trim() ?? '');

    if (pages == null || pages <= 0) {
      return 'Enter a positive whole number.';
    }

    return null;
  }

  String? _validatePagesRead(String? value) {
    final pages = int.tryParse(value?.trim() ?? '');

    final total = int.tryParse(_totalPagesController.text.trim());

    if (pages == null || pages < 0) {
      return 'Enter a non-negative whole number.';
    }

    if (total != null && pages > total) {
      return 'Pages read cannot exceed total pages.';
    }

    return null;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(1900);

    var initialDate = _createdAt.toLocal();

    if (initialDate.isAfter(now)) {
      initialDate = now;
    }

    if (initialDate.isBefore(firstDate)) {
      initialDate = firstDate;
    }

    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: now,
    );

    if (selected == null || !mounted) return;

    setState(() {
      _createdAt = selected;
      _isDirty = true;
    });
  }

  String get _dateLabel {
    final date = _createdAt.toLocal();

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  Future<void> _confirmDiscard() async {
    if (_isSaving || _discardDialogOpen || _allowPop) {
      return;
    }

    if (!_isDirty) {
      _close();
      return;
    }

    _discardDialogOpen = true;

    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Discard changes?'),
          content: const Text('Your unsaved changes will be lost.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Keep Editing'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Discard'),
            ),
          ],
        );
      },
    );

    _discardDialogOpen = false;

    if (discard == true && mounted) {
      _close();
    }
  }

  void _close({bool saved = false}) {
    if (_allowPop) return;

    setState(() {
      _allowPop = true;
      _isDirty = false;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(context).pop(saved);
      }
    });
  }

  Future<void> _save() async {
    if (_isSaving || _allowPop) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final notifier = context.read<LibraryNotifier>();

    setState(() => _isSaving = true);

    final item = LibraryItem(
      id: widget.item?.id ?? '',
      bookKey: normalizeBookKey(
        widget.item?.bookKey ?? widget.catalogueBook?.id ?? '',
      ),
      title: _titleController.text.trim(),
      author: _authorController.text.trim(),
      coverUrl: widget.item?.coverUrl ?? widget.catalogueBook?.coverUrl,
      status: _status,
      totalPages: int.parse(_totalPagesController.text.trim()),
      pagesRead: int.parse(_pagesReadController.text.trim()),
      rating: _rating,
      notes: _notesController.text.trim(),
      createdAt: _createdAt,
    );

    final saved = _isEditing
        ? await notifier.updateItem(item)
        : await notifier.addItem(item);

    if (!mounted) return;

    setState(() => _isSaving = false);

    if (saved == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            notifier.errorMessage ??
                'Unable to save the book. Please try again.',
          ),
        ),
      );

      return;
    }

    _close(saved: true);
  }

  @override
  Widget build(BuildContext context) {
    final busy = _isSaving || _allowPop;

    return PopScope<bool>(
      canPop: _allowPop || (!_isDirty && !_isSaving),
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || _isSaving) return;

        await _confirmDiscard();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(_isEditing ? 'Edit Book' : 'Add Book')),
        body: SafeArea(
          child: Form(
            key: _formKey,
            onChanged: _markDirty,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (widget.catalogueBook != null) ...[
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Book information was imported '
                        'from the catalogue. Complete '
                        'your reading details below.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _titleController,
                  enabled: !busy,
                  maxLength: 200,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Book Title',
                    prefixIcon: Icon(Icons.menu_book),
                    border: OutlineInputBorder(),
                  ),
                  validator: _requiredText,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _authorController,
                  enabled: !busy,
                  maxLength: 120,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Author',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: _requiredText,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _status,
                  decoration: const InputDecoration(
                    labelText: 'Reading Status',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'planned',
                      child: Text('Want to Read'),
                    ),
                    DropdownMenuItem(
                      value: 'reading',
                      child: Text('Currently Reading'),
                    ),
                    DropdownMenuItem(
                      value: 'completed',
                      child: Text('Finished'),
                    ),
                  ],
                  onChanged: busy
                      ? null
                      : (value) {
                          if (value == null) return;

                          setState(() {
                            _status = value;
                            _isDirty = true;
                          });
                        },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _totalPagesController,
                  enabled: !busy,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Total Pages',
                    border: OutlineInputBorder(),
                  ),
                  validator: _validateTotalPages,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _pagesReadController,
                  enabled: !busy,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Pages Read',
                    border: OutlineInputBorder(),
                  ),
                  validator: _validatePagesRead,
                ),
                const SizedBox(height: 24),
                Text('Rating', style: Theme.of(context).textTheme.titleMedium),
                Wrap(
                  children: List.generate(5, (index) {
                    final value = index + 1;

                    return IconButton(
                      tooltip: 'Rate $value out of 5',
                      onPressed: busy
                          ? null
                          : () {
                              setState(() {
                                _rating = value;
                                _isDirty = true;
                              });
                            },
                      icon: Icon(
                        value <= (_rating ?? 0)
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: Colors.amber,
                        size: 32,
                      ),
                    );
                  }),
                ),
                TextButton(
                  onPressed: busy || _rating == null
                      ? null
                      : () {
                          setState(() {
                            _rating = null;
                            _isDirty = true;
                          });
                        },
                  child: const Text('Clear Rating'),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: busy ? null : _pickDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text('Date Added: $_dateLabel'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  enabled: !busy,
                  maxLines: 4,
                  maxLength: 1000,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: busy ? null : _save,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(
                    _isSaving
                        ? 'Saving...'
                        : _isEditing
                        ? 'Save Changes'
                        : 'Add Book',
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: busy ? null : _confirmDiscard,
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _totalPagesController.dispose();
    _pagesReadController.dispose();
    _notesController.dispose();

    super.dispose();
  }
}
