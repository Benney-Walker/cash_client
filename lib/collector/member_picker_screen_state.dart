part of 'member_picker_screen.dart';

class _MemberPickerScreenState extends State<MemberPickerScreen> {
  final _search = TextEditingController();

  SavedMembers? _list;
  bool _loading = true;
  String? _refreshError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final saved = await widget.directory.saved();
    if (!mounted) {
      return;
    }
    setState(() => _list = saved);
    await _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _refreshError = null;
    });
    try {
      final fresh = await widget.directory.refresh();
      if (!mounted) {
        return;
      }
      setState(() => _list = fresh);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _refreshError = collectorErrorMessage(
          error,
          networkMessage: "Couldn't update the list. Check your connection.",
        );
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _list;

    return Scaffold(
      appBar: AppBar(title: const Text('Choose member')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              key: const Key('picker.search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Name or account number',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          if (_refreshError != null && list != null)
            _StaleBanner(message: _refreshError!, savedAt: list.savedAt),
          Expanded(child: _buildBody(context, list)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, SavedMembers? list) {
    if (list == null) {
      if (_loading) {
        return const Center(child: CircularProgressIndicator());
      }
      return _Message(
        icon: Icons.cloud_off_outlined,
        title: "Couldn't load your branch's members",
        body: _refreshError ?? 'Try again.',
        action: OutlinedButton.icon(
          key: const Key('picker.retry'),
          onPressed: _refresh,
          icon: const Icon(Icons.refresh),
          label: const Text('Try again'),
        ),
      );
    }
    if (list.members.isEmpty) {
      return const _Message(
        icon: Icons.groups_outlined,
        title: 'No members in your branch yet',
        body: 'Members appear here once the office has registered and '
            'activated them.',
      );
    }

    final matches = searchMembers(list.members, _search.text);
    // Two members can share a name; only then show account numbers, so the
    // collector can tell them apart.
    final nameCounts = <String, int>{};
    for (final m in list.members) {
      nameCounts.update(m.name.toLowerCase(), (n) => n + 1, ifAbsent: () => 1);
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        key: const Key('picker.list'),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: matches.length + 1,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          if (index == matches.length) {
            return _SavedFooter(savedAt: list.savedAt, empty: matches.isEmpty);
          }
          final member = matches[index];
          final duplicate = (nameCounts[member.name.toLowerCase()] ?? 0) > 1;
          return ListTile(
            key: Key('picker.member.$index'),
            minVerticalPadding: 12,
            title: Text(member.name),
            subtitle: Text(_accountsLine(member, showNumbers: duplicate)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => widget.onMemberChosen(context, member),
          );
        },
      ),
    );
  }

  static String _accountsLine(CollectorMember member, {required bool showNumbers}) {
    return member.paymentTypes.map((type) {
      final label = type.label;
      if (!showNumbers) {
        return label;
      }
      return '$label ${member.accountFor(type)!.accountNumber}';
    }).join(' · ');
  }
}
