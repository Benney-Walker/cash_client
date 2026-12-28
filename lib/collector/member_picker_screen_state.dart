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

    final scheme = Theme.of(context).colorScheme;
    final noEdge = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTheme.controlRadius),
      borderSide: BorderSide.none,
    );

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(
            title: 'Choose member',
            below: TextField(
              key: const Key('picker.search'),
              controller: _search,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              style: TextStyle(color: scheme.onSurface),
              decoration: InputDecoration(
                hintText: 'Name or account number',
                prefixIcon: const Icon(Icons.search),
                border: noEdge,
                enabledBorder: noEdge,
                focusedBorder: noEdge.copyWith(
                  borderSide: BorderSide(color: scheme.primary, width: 2),
                ),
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

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        key: const Key('picker.list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          top: 6,
          bottom: MediaQuery.paddingOf(context).bottom,
        ),
        itemCount: matches.length + 1,
        separatorBuilder: (_, _) => const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppTheme.pagePadding),
          child: Divider(height: 1),
        ),
        itemBuilder: (context, index) {
          if (index == matches.length) {
            return _SavedFooter(savedAt: list.savedAt, empty: matches.isEmpty);
          }
          final member = matches[index];
          return _MemberRow(
            key: Key('picker.member.$index'),
            member: member,
            onTap: () => widget.onMemberChosen(context, member),
          );
        },
      ),
    );
  }
}
