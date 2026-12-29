part of 'member_picker_screen.dart';

class _MemberPickerScreenState extends State<MemberPickerScreen> {
  final _search = TextEditingController();

  SavedMembers? _list;
  bool _loading = true;
  String? _refreshError;

  /// A manager's branch choice: every branch, their own, and the one shown.
  /// [_chosen] null means their own branch.
  List<Branch>? _branches;
  Branch? _own;
  Branch? _chosen;

  @override
  void initState() {
    super.initState();
    _load();
    if (widget.canChooseBranch) {
      _loadBranches();
    }
  }

  Future<void> _loadBranches() async {
    try {
      final own = await widget.directory.ownBranch();
      final branches = await widget.directory.branches();
      if (!mounted) {
        return;
      }
      setState(() {
        _own = own;
        _branches = branches;
      });
    } catch (_) {
      // The chip stays on the own branch; opening it tries again.
    }
  }

  /// The branch being shown: the chosen one, else the manager's own.
  Branch? get _shown => _chosen ?? _own;

  String get _branchLabel {
    final name = _shown?.name ?? '';
    if (name.isEmpty) {
      return 'Your branch';
    }
    return name.toLowerCase().contains('branch') ? name : '$name branch';
  }

  Future<void> _chooseBranch() async {
    if (_branches == null) {
      await _loadBranches();
    }
    final branches = _branches;
    if (!mounted) {
      return;
    }
    if (branches == null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text("Couldn't load the branches. Check your connection."),
          ),
        );
      return;
    }
    final picked = await showModalBottomSheet<Branch>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _BranchSheet(
        branches: branches,
        own: _own,
        current: _shown,
      ),
    );
    if (picked == null || picked == _shown || !mounted) {
      return;
    }
    final isOwn = picked == _own;
    setState(() {
      _chosen = isOwn ? null : picked;
      _list = null;
    });
    if (isOwn) {
      // The own branch's list is the one kept on the phone.
      await _load();
      return;
    }
    await _refresh();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final saved = await widget.directory.saved();
    // A manager may have chosen another branch meanwhile.
    if (!mounted || _chosen != null) {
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
    final branchId = _chosen?.id;
    try {
      final fresh = await widget.directory.refresh(branchId: branchId);
      // A list for a branch no longer chosen is dropped.
      if (!mounted || branchId != _chosen?.id) {
        return;
      }
      setState(() => _list = fresh);
    } catch (error) {
      if (!mounted || branchId != _chosen?.id) {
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
            below: _searchAndBranch(
              TextField(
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
          ),
          if (_loading) const LinearProgressIndicator(minHeight: 2),
          if (_refreshError != null && list != null)
            _StaleBanner(message: _refreshError!, savedAt: list.savedAt),
          Expanded(child: _buildBody(context, list)),
        ],
      ),
    );
  }

  /// The search, with the branch chip under it for a manager.
  Widget _searchAndBranch(Widget search) {
    if (!widget.canChooseBranch) {
      return search;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        search,
        const SizedBox(height: 10),
        _BranchChip(label: _branchLabel, onTap: _chooseBranch),
      ],
    );
  }

  Widget _buildBody(BuildContext context, SavedMembers? list) {
    if (list == null) {
      if (_loading) {
        return const Center(child: CircularProgressIndicator());
      }
      return _Message(
        icon: Icons.cloud_off_outlined,
        title: _chosen == null
            ? "Couldn't load your branch's members"
            : "Couldn't load this branch's members",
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
      return _Message(
        icon: Icons.groups_outlined,
        title: _chosen == null
            ? 'No members in your branch yet'
            : 'No members in this branch yet',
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
