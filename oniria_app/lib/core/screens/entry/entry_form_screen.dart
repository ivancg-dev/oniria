import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:oniria_app/l10n/app_localizations.dart';

import '../../models/entry.dart';
import '../../models/entry_draft.dart';
import '../../services/api_exception.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../state/entry_store.dart';
import '../../theme/app_colors.dart';
import '../../utils/inspiration_prompts.dart';
import '../../utils/localization_utils.dart';
import '../../widgets/authenticated_image.dart';

/// Formulario de alta y edicion de entradas, con borrador e imagen opcional.
class EntryFormScreen extends StatefulWidget {
  final EntryStore store;
  final Entry? entry;

  const EntryFormScreen({super.key, required this.store, this.entry});

  @override
  State<EntryFormScreen> createState() => _EntryFormScreenState();
}

class _EntryFormScreenState extends State<EntryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _textController = TextEditingController();
  final _tagsController = TextEditingController();
  final _imagePicker = ImagePicker();

  Timer? _draftTimer;
  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;
  int? _selectedGenreId;
  bool _removeCurrentImage = false;
  bool _isSaving = false;
  bool _isDirty = false;
  bool _allowPop = false;
  bool _suppressChanges = false;
  String? _inspirationPrompt;

  bool get _isEditing => widget.entry != null;

  @override
  void initState() {
    super.initState();
    _populateEntry();
    _titleController.addListener(_markDirty);
    _textController.addListener(_markDirty);
    _tagsController.addListener(_markDirty);
    _prepareForm();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _inspirationPrompt ??= InspirationPrompts.random(
      Localizations.localeOf(context).languageCode,
    );
  }

  @override
  void dispose() {
    _draftTimer?.cancel();
    _titleController.removeListener(_markDirty);
    _textController.removeListener(_markDirty);
    _tagsController.removeListener(_markDirty);
    _titleController.dispose();
    _textController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  void _populateEntry() {
    final entry = widget.entry;
    if (entry == null) {
      return;
    }

    _titleController.text = entry.title;
    _textController.text = entry.text;
    _tagsController.text = entry.tags.map((tag) => tag.name).join(', ');
    _selectedGenreId = entry.genre.id;
  }

  Future<void> _prepareForm() async {
    if (widget.store.genres.isEmpty && !widget.store.isLoadingGenres) {
      await widget.store.loadGenres();
    }

    EntryDraft? draft;
    if (!_isEditing) {
      draft = await SessionService.getEntryDraft();
    }

    if (!mounted) {
      return;
    }

    _suppressChanges = true;
    if (draft != null && !draft.isEmpty) {
      _titleController.text = draft.title;
      _textController.text = draft.text;
      _tagsController.text = draft.tags;
      _selectedGenreId = draft.genreId;
      _isDirty = true;
    }

    if (_selectedGenreId == null && widget.store.genres.isNotEmpty) {
      _selectedGenreId = widget.store.genres.first.id;
    }
    _suppressChanges = false;

    setState(() {});

    if (draft != null && !draft.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.draftRestored)),
      );
    }
  }

  void _markDirty() {
    if (_suppressChanges) {
      return;
    }

    if (!_isDirty && mounted) {
      setState(() {
        _isDirty = true;
      });
    }

    if (!_isEditing) {
      _draftTimer?.cancel();
      _draftTimer = Timer(const Duration(milliseconds: 600), _saveDraft);
    }
  }

  Future<void> _saveDraft() async {
    await SessionService.saveEntryDraft(
      EntryDraft(
        title: _titleController.text,
        text: _textController.text,
        tags: _tagsController.text,
        genreId: _selectedGenreId,
      ),
    );
  }

  Future<void> _pickImage() async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image == null) {
      return;
    }

    if (await image.length() > 10 * 1024 * 1024) {
      if (!mounted) {
        return;
      }

      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.imageTooLarge)));
      return;
    }

    final bytes = await image.readAsBytes();
    if (!mounted) {
      return;
    }

    setState(() {
      _selectedImage = image;
      _selectedImageBytes = bytes;
      _removeCurrentImage = false;
      _isDirty = true;
    });
  }

  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _selectedImageBytes = null;
      _removeCurrentImage = true;
      _isDirty = true;
    });
  }

  void _refreshPrompt() {
    setState(() {
      _inspirationPrompt = InspirationPrompts.random(
        Localizations.localeOf(context).languageCode,
      );
    });
  }

  List<String> _parseTags() {
    final seen = <String>{};
    return _tagsController.text
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .where((tag) => seen.add(tag.toLowerCase()))
        .toList(growable: false);
  }

  String? _validateTitle(String? value) {
    final l10n = AppLocalizations.of(context)!;
    final title = value?.trim() ?? '';
    if (title.isEmpty) {
      return l10n.requiredField;
    }
    if (title.length > 255) {
      return l10n.titleTooLong;
    }
    return null;
  }

  String? _validateText(String? value) {
    final l10n = AppLocalizations.of(context)!;
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return l10n.requiredField;
    }
    if (text.length > 100000) {
      return l10n.textTooLong;
    }
    return null;
  }

  String? _validateTags(String? _) {
    final l10n = AppLocalizations.of(context)!;
    final tags = _parseTags();
    if (tags.length > 20) {
      return l10n.tooManyTags;
    }
    if (tags.any((tag) => tag.length > 50)) {
      return l10n.tagTooLong;
    }
    return null;
  }

  Future<void> _saveEntry() async {
    if (_isSaving || !_formKey.currentState!.validate()) {
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    if (_selectedGenreId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.selectGenre)));
      return;
    }

    setState(() {
      _isSaving = true;
    });

    String? uploadedImageUrl;
    final oldImageUrl = widget.entry?.imageUrl;
    String? imageUrl = _removeCurrentImage ? null : oldImageUrl;

    try {
      if (_selectedImage != null) {
        uploadedImageUrl = await ApiService.instance.uploadImage(
          _selectedImage!,
        );
        imageUrl = uploadedImageUrl;
      }

      final entry = _isEditing
          ? await widget.store.updateEntry(
              entryId: widget.entry!.id,
              title: _titleController.text.trim(),
              text: _textController.text,
              genreId: _selectedGenreId!,
              tags: _parseTags(),
              imageUrl: imageUrl,
            )
          : await widget.store.createEntry(
              title: _titleController.text.trim(),
              text: _textController.text,
              genreId: _selectedGenreId!,
              tags: _parseTags(),
              imageUrl: imageUrl,
            );

      if (!_isEditing) {
        await SessionService.clearEntryDraft();
      }

      if (_isEditing && oldImageUrl != null && oldImageUrl != imageUrl) {
        await _deleteImageSilently(oldImageUrl);
      }

      if (!mounted) {
        return;
      }

      _allowPop = true;
      _isDirty = false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEditing ? l10n.entryUpdated : l10n.entrySaved),
        ),
      );
      Navigator.pop(context, entry);
    } on ApiException catch (exception) {
      if (uploadedImageUrl != null) {
        await _deleteImageSilently(uploadedImageUrl);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizedApiError(context, exception))),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _deleteImageSilently(String imageUrl) async {
    try {
      await ApiService.instance.deleteImage(imageUrl);
    } on ApiException {
      // Image cleanup is best effort and must not hide a successful save.
    }
  }

  Future<void> _handlePopAttempt(bool didPop) async {
    if (didPop || !_isDirty || _isSaving) {
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(l10n.unsavedChanges),
          content: Text(l10n.unsavedChangesMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.keepEditing),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.discard),
            ),
          ],
        );
      },
    );

    if (discard == true && mounted) {
      if (!_isEditing) {
        await SessionService.clearEntryDraft();
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _allowPop = true;
      });
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: _allowPop || !_isDirty,
      onPopInvokedWithResult: (didPop, _) => _handlePopAttempt(didPop),
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? l10n.editEntry : l10n.newEntry),
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.gold,
        ),
        body: SafeArea(
          child: AnimatedBuilder(
            animation: widget.store,
            builder: (context, _) {
              return Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: ListView(
                  padding: const EdgeInsets.all(26),
                  children: [
                    if (!_isEditing) ...[
                      _buildInspirationPrompt(l10n),
                      const SizedBox(height: 18),
                    ],
                    TextFormField(
                      controller: _titleController,
                      enabled: !_isSaving,
                      maxLength: 255,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: l10n.title),
                      validator: _validateTitle,
                    ),
                    const SizedBox(height: 10),
                    _buildGenreField(l10n),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _tagsController,
                      enabled: !_isSaving,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: l10n.tags,
                        hintText: l10n.tagsHint,
                      ),
                      validator: _validateTags,
                    ),
                    const SizedBox(height: 18),
                    _buildImagePicker(l10n),
                    const SizedBox(height: 18),
                    TextFormField(
                      controller: _textController,
                      enabled: !_isSaving,
                      minLines: 10,
                      maxLines: null,
                      keyboardType: TextInputType.multiline,
                      decoration: InputDecoration(
                        labelText: l10n.writeYourDream,
                      ),
                      validator: _validateText,
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveEntry,
                        child: _isSaving
                            ? const SizedBox.square(
                                dimension: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(_isEditing ? l10n.update : l10n.save),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildGenreField(AppLocalizations l10n) {
    final store = widget.store;

    if (store.isLoadingGenres && store.genres.isEmpty) {
      return const LinearProgressIndicator();
    }

    if (store.genresError != null && store.genres.isEmpty) {
      return Row(
        children: [
          Expanded(
            child: Text(
              l10n.genresUnavailable,
              style: const TextStyle(color: AppColors.mutedText),
            ),
          ),
          TextButton(onPressed: store.loadGenres, child: Text(l10n.retry)),
        ],
      );
    }

    final validSelectedGenre = store.genres.any(
      (genre) => genre.id == _selectedGenreId,
    );

    return DropdownButtonFormField<int>(
      key: ValueKey(_selectedGenreId),
      initialValue: validSelectedGenre ? _selectedGenreId : null,
      dropdownColor: AppColors.card,
      decoration: InputDecoration(labelText: l10n.genre),
      items: store.genres
          .map((genre) {
            return DropdownMenuItem(
              value: genre.id,
              child: Text(genreDisplayName(l10n, genre.name)),
            );
          })
          .toList(growable: false),
      onChanged: _isSaving
          ? null
          : (value) {
              setState(() {
                _selectedGenreId = value;
                _isDirty = true;
              });
              _markDirty();
            },
      validator: (value) => value == null ? l10n.selectGenre : null,
    );
  }

  Widget _buildInspirationPrompt(AppLocalizations l10n) {
    final prompt = _inspirationPrompt;

    if (prompt == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.16)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome_outlined, color: AppColors.gold),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.inspirationPrompt,
                  style: const TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  prompt,
                  style: const TextStyle(color: AppColors.text, fontSize: 16),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.anotherPrompt,
            onPressed: _refreshPrompt,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePicker(AppLocalizations l10n) {
    final currentImageUrl = _removeCurrentImage ? null : widget.entry?.imageUrl;
    final hasImage = _selectedImageBytes != null || currentImageUrl != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: l10n.chooseImage,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _isSaving ? null : _pickImage,
            child: Container(
              height: 180,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.15),
                ),
              ),
              child: _selectedImageBytes != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.memory(
                        _selectedImageBytes!,
                        fit: BoxFit.cover,
                      ),
                    )
                  : currentImageUrl != null
                  ? AuthenticatedImage(
                      path: currentImageUrl,
                      fit: BoxFit.cover,
                      borderRadius: BorderRadius.circular(20),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.image_outlined,
                          size: 48,
                          color: AppColors.gold,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.chooseImage,
                          style: const TextStyle(color: AppColors.mutedText),
                        ),
                      ],
                    ),
            ),
          ),
        ),
        if (hasImage) ...[
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _isSaving ? null : _removeImage,
              icon: const Icon(Icons.delete_outline),
              label: Text(l10n.removeImage),
            ),
          ),
        ],
      ],
    );
  }
}
