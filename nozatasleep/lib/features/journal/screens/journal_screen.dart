import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/widgets/app_bottom_dock.dart';
import '../../auth/data/auth_api_client.dart';
import '../../auth/data/auth_session_store.dart';
import '../models/journal_note.dart';

class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key});

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final _sessionStore = AuthSessionStore();
  final _api = AuthApiClient();

  final _titleController = TextEditingController();
  final _moodController = TextEditingController();
  final _wakeUpController = TextEditingController();
  final _dreamController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  String? _token;
  String _displayName = 'NOZATA\'S';
  String? _errorMessage;
  List<JournalNote> _notes = const <JournalNote>[];
  JournalNote? _editingNote;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _moodController.dispose();
    _wakeUpController.dispose();
    _dreamController.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    final session = await _sessionStore.read();
    if (!mounted) {
      return;
    }

    if (session == null || !session.hasValidToken) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.auth);
      return;
    }

    setState(() {
      _token = session.token;
      _displayName = _resolveDisplayName(session.userName, session.email);
    });

    await _loadNotes();
  }

  String _resolveDisplayName(String? name, String? email) {
    final cleanName = (name ?? '').trim();
    if (cleanName.isNotEmpty) {
      return cleanName;
    }
    final cleanEmail = (email ?? '').trim();
    if (cleanEmail.isNotEmpty) {
      return cleanEmail;
    }
    return 'NOZATA\'S';
  }

  Future<void> _loadNotes() async {
    final token = _token;
    if (token == null || token.isEmpty) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final json = await _api.getJournal(token: token, limit: 50);
      final notesJson = json['notes'] as List<dynamic>? ?? <dynamic>[];
      final notes = notesJson
          .whereType<Map<String, dynamic>>()
          .map(JournalNote.fromJson)
          .toList(growable: false);

      if (!mounted) {
        return;
      }

      setState(() {
        _notes = notes;
      });
    } on AuthApiException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorMessage = 'Gagal memuat journal.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _saveNote() async {
    final token = _token;
    if (token == null || token.isEmpty || _isSaving) {
      return;
    }

    final title = _titleController.text.trim();
    final mood = _moodController.text.trim();
    final wakeTime = _wakeUpController.text.trim();
    final dreamText = _dreamController.text.trim();

    if (dreamText.length < 5) {
      _showMessage('Dream note minimal 5 karakter.');
      return;
    }

    final wokeUpAt = _parseWakeTime(wakeTime);
    if (wakeTime.isNotEmpty && wokeUpAt == null) {
      _showMessage('Format wake up time harus HH:mm.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final wasEditing = _editingNote != null;
      if (!wasEditing) {
        await _api.createJournalEntry(
          token: token,
          title: title.isEmpty ? null : title,
          mood: mood.isEmpty ? null : mood,
          wokeUpAt: wokeUpAt,
          dreamText: dreamText,
        );
      } else {
        await _api.updateJournalEntry(
          token: token,
          noteId: _editingNote!.id,
          title: title,
          mood: mood,
          dreamText: dreamText,
          wokeUpAt: wokeUpAt,
          clearWokeUpAt: wakeTime.isEmpty,
        );
      }

      _clearForm();
      await _loadNotes();
      if (!mounted) {
        return;
      }
      _showMessage(
        wasEditing ? 'Journal berhasil diperbarui.' : 'Journal berhasil disimpan.',
      );
    } on AuthApiException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('Gagal menyimpan journal.');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _deleteNote(JournalNote note) async {
    final token = _token;
    if (token == null || token.isEmpty || _isSaving) {
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1F1F1F),
        title: Text(
          'Delete Note',
          style: GoogleFonts.baloo2(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Text(
          'Catatan ini akan dihapus permanen.',
          style: GoogleFonts.baloo2(color: const Color(0xFFE2E2E2)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFFD6827),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) {
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await _api.deleteJournalEntry(token: token, noteId: note.id);
      if (_editingNote?.id == note.id) {
        _clearForm();
      }
      await _loadNotes();
      if (!mounted) {
        return;
      }
      _showMessage('Journal dihapus.');
    } on AuthApiException catch (error) {
      _showMessage(error.message);
    } catch (_) {
      _showMessage('Gagal menghapus journal.');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _startEditing(JournalNote note) {
    _titleController.text = note.title ?? '';
    _moodController.text = note.mood ?? '';
    _wakeUpController.text = _formatTime(note.wokeUpAt);
    _dreamController.text = note.dreamText;
    setState(() {
      _editingNote = note;
    });
  }

  void _clearForm() {
    _titleController.clear();
    _moodController.clear();
    _wakeUpController.clear();
    _dreamController.clear();
    setState(() {
      _editingNote = null;
    });
  }

  DateTime? _parseWakeTime(String value) {
    if (!RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').hasMatch(value)) {
      return null;
    }
    final parts = value.split(':');
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  String _formatTime(DateTime? dateTime) {
    if (dateTime == null) {
      return '';
    }
    final hh = dateTime.hour.toString().padLeft(2, '0');
    final mm = dateTime.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  String _formatDate(DateTime? dateTime) {
    if (dateTime == null) {
      return 'No wake time';
    }
    final dd = dateTime.day.toString().padLeft(2, '0');
    final mm = dateTime.month.toString().padLeft(2, '0');
    final yyyy = dateTime.year.toString().padLeft(4, '0');
    final hh = dateTime.hour.toString().padLeft(2, '0');
    final min = dateTime.minute.toString().padLeft(2, '0');
    return '$dd/$mm/$yyyy • $hh:$min';
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void _goDashboard() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  void _goSleep() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.sleep);
  }

  void _goSettings() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.settings);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF171717),
      body: SafeArea(
        child: AbsorbPointer(
          absorbing: _isSaving,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _displayName,
                            style: GoogleFonts.baloo2(
                              color: const Color(0xFFC9C9C9),
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'Journal',
                            style: GoogleFonts.baloo2(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: _clearForm,
                      child: Text(
                        _editingNote == null ? '+ New' : 'Cancel Edit',
                        style: GoogleFonts.baloo2(
                          color: const Color(0xFFFD6827),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF222222),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _editingNote == null ? 'Write Dream Note' : 'Edit Dream Note',
                        style: GoogleFonts.baloo2(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _JournalInput(
                        controller: _titleController,
                        hintText: 'Title',
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _JournalInput(
                              controller: _moodController,
                              hintText: 'Mood',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _JournalInput(
                              controller: _wakeUpController,
                              hintText: 'Wake up HH:mm',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _JournalInput(
                        controller: _dreamController,
                        hintText: 'Dream notes...',
                        maxLines: 5,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _saveNote,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFFD6827),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: Text(
                            _isSaving
                                ? 'Saving...'
                                : _editingNote == null
                                    ? 'Save Journal'
                                    : 'Update Journal',
                            style: GoogleFonts.baloo2(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFFD6827),
                          ),
                        )
                      : _notes.isEmpty
                          ? _EmptyJournalState(errorMessage: _errorMessage)
                          : ListView.separated(
                              itemCount: _notes.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (_, index) {
                                final note = _notes[index];
                                return Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2C2C2C),
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              (note.title ?? 'Dream Journal').trim().isEmpty
                                                  ? 'Dream Journal'
                                                  : note.title!.trim(),
                                              style: GoogleFonts.baloo2(
                                                color: Colors.white,
                                                fontSize: 20,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            _formatDate(note.wokeUpAt ?? note.createdAt),
                                            style: GoogleFonts.baloo2(
                                              color: const Color(0xFFBFBFBF),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if ((note.mood ?? '').trim().isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          'Mood: ${note.mood!.trim()}',
                                          style: GoogleFonts.baloo2(
                                            color: const Color(0xFFFFC9B5),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 10),
                                      Text(
                                        note.dreamText,
                                        style: GoogleFonts.baloo2(
                                          color: const Color(0xFFE5E5E5),
                                          height: 1.35,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          FilledButton.tonal(
                                            onPressed: () => _startEditing(note),
                                            style: FilledButton.styleFrom(
                                              backgroundColor:
                                                  const Color(0xFF414141),
                                            ),
                                            child: const Text('Edit'),
                                          ),
                                          const SizedBox(width: 10),
                                          FilledButton.tonal(
                                            onPressed: () => _deleteNote(note),
                                            style: FilledButton.styleFrom(
                                              backgroundColor:
                                                  const Color(0xFF5B2B26),
                                              foregroundColor:
                                                  const Color(0xFFFFB1A8),
                                            ),
                                            child: const Text('Delete'),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                ),
                const SizedBox(height: 10),
                AppBottomDock(
                  selectedIndex: 1,
                  onDashboardTap: _goDashboard,
                  onJournalTap: () {},
                  onSleepTap: _goSleep,
                  onSettingsTap: _goSettings,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _JournalInput extends StatelessWidget {
  const _JournalInput({
    required this.controller,
    required this.hintText,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String hintText;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: GoogleFonts.baloo2(
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: GoogleFonts.baloo2(
          color: const Color(0xFF9D9D9D),
          fontWeight: FontWeight.w600,
        ),
        filled: true,
        fillColor: const Color(0xFF313131),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _EmptyJournalState extends StatelessWidget {
  const _EmptyJournalState({this.errorMessage});

  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          errorMessage?.trim().isNotEmpty == true
              ? errorMessage!
              : 'Belum ada catatan mimpi. Tulis yang pertama dari form di atas.',
          textAlign: TextAlign.center,
          style: GoogleFonts.baloo2(
            color: const Color(0xFFD0D0D0),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
