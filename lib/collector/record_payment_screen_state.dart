part of 'record_payment_screen.dart';

class _RecordPaymentScreenState extends State<RecordPaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _amount = TextEditingController(
    text: widget.initialAmount?.toDecimalString(),
  );
  final _note = TextEditingController();
  late PaymentType? _type =
      widget.member.paymentTypes.contains(widget.initialType)
          ? widget.initialType
          : widget.member.paymentTypes.firstOrNull;

  // The backend stores notes up to 500 characters.
  static const _maxNote = 500;
  static const _amountFontSize = 40.0;
  static const _amountFieldWidth = 190.0;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _continue() {
    final type = _type;
    if (type == null || !_formKey.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    final note = _note.text.trim();
    widget.onContinue(
      context,
      PaymentDraft(
        member: widget.member,
        account: widget.member.accountFor(type)!,
        amount: Cedis.tryParse(_amount.text)!,
        note: note.isEmpty ? null : note,
      ),
    );
  }

  static String? _validateAmount(String? text) {
    if (text == null || text.trim().isEmpty) {
      return 'Enter the amount';
    }
    final amount = Cedis.tryParse(text);
    if (amount == null) {
      return 'Enter an amount like 50 or 50.50';
    }
    if (!amount.isPositive) {
      return 'The amount must be more than GH₵ 0.00';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final types = widget.member.paymentTypes;
    final banner = widget.banner;

    return Scaffold(
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ScreenHeader(
              title: widget.title,
              below: MemberHeaderLine(
                name: widget.member.name,
                nameKey: const Key('record.memberName'),
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  AppTheme.pagePadding,
                  20,
                  AppTheme.pagePadding,
                  // Without the button bar, end above the phone's bar.
                  16 +
                      (types.isEmpty
                          ? MediaQuery.paddingOf(context).bottom
                          : 0),
                ),
                children: [
                  if (types.isEmpty)
                    Text(
                      "This member has no savings or shares account you can "
                      'pay into. Ask the office.',
                      style: textTheme.bodyMedium?.copyWith(color: scheme.error),
                    )
                  else ...[
                    _buildTypeCards(types),
                    const SizedBox(height: 18),
                    _buildAmount(context),
                    if (banner != null) ...[
                      const SizedBox(height: 18),
                      banner,
                    ],
                    if (widget.showNote) ...[
                      const SizedBox(height: 18),
                      Text(
                        'Note (optional)',
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        key: const Key('record.note'),
                        controller: _note,
                        maxLength: _maxNote,
                        maxLines: 2,
                        minLines: 1,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ],
                  ],
                ],
              ),
            ),
            if (types.isNotEmpty)
              SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(
                  AppTheme.pagePadding,
                  0,
                  AppTheme.pagePadding,
                  20,
                ),
                child: PrimaryButton(
                  key: const Key('record.continue'),
                  onPressed: _continue,
                  child: Text(widget.actionLabel),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeCards(List<PaymentType> types) {
    return Row(
      key: const Key('record.type'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < types.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: _TypeCard(
              key: Key('record.type.${types[i].wireName.toLowerCase()}'),
              title: types[i].description,
              account: widget.member.accountFor(types[i])!.accountNumber,
              selected: types[i] == _type,
              onTap: () => setState(() => _type = types[i]),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAmount(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final amountStyle = textTheme.displaySmall?.copyWith(
      color: scheme.onSurface,
      fontSize: _amountFontSize,
      fontWeight: FontWeight.w800,
      letterSpacing: -1,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    const noEdge = InputBorder.none;

    return Container(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: scheme.primary, width: 2)),
      ),
      child: Column(
        children: [
          Text(
            'Amount',
            style: textTheme.labelLarge?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'GH₵',
                style: textTheme.titleLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: _amountFieldWidth,
                child: TextFormField(
                  key: const Key('record.amount'),
                  controller: _amount,
                  autofocus: widget.initialAmount == null,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  // Cedis and pesewas only: up to 9 digits, a point, 2 more.
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d{0,9}(\.\d{0,2})?'),
                    ),
                  ],
                  style: amountStyle,
                  decoration: InputDecoration(
                    hintText: '0.00',
                    hintStyle: amountStyle?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                    filled: false,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: noEdge,
                    enabledBorder: noEdge,
                    focusedBorder: noEdge,
                    errorBorder: noEdge,
                    focusedErrorBorder: noEdge,
                    errorMaxLines: 2,
                  ),
                  validator: _validateAmount,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
