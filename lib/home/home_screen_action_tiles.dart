part of 'home_screen.dart';

/// The two square action tiles: Record deposit (the screen's one main
/// button) and Submit today, or for a manager or agent, who submit no day,
/// the Outbox with how many payments are on the phone. While location is
/// off, the first one turns it on instead (design H-B).
class _ActionTiles extends StatelessWidget {
  const _ActionTiles({
    required this.locationOff,
    required this.onRecordDeposit,
    required this.onTurnOnLocation,
    required this.onSubmitDay,
    this.submitsDay = true,
    this.outboxCount = 0,
    this.outboxRefused = 0,
    this.onOpenOutbox,
  });

  /// The height they have with normal text. Larger text (the phone's text
  /// size) makes both taller, together, instead of spilling out (Ben's
  /// phone, 29 Dec 2026: "Record deposit" overflowed by 8 pixels).
  static const _tileMinHeight = 92.0;
  static const _tilePadding = EdgeInsets.all(14);

  final bool locationOff;
  final VoidCallback onRecordDeposit;
  final VoidCallback? onTurnOnLocation;
  final VoidCallback onSubmitDay;
  final bool submitsDay;
  final int outboxCount;
  final int outboxRefused;
  final VoidCallback? onOpenOutbox;

  @override
  Widget build(BuildContext context) {
    // IntrinsicHeight lets the taller tile set the height of both.
    return IntrinsicHeight(
      child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _tileMinHeight),
            child: locationOff
                ? PrimaryButton(
                    key: const Key('home.turnOnLocation'),
                    onPressed: onTurnOnLocation,
                    padding: _tilePadding,
                    child: const _TileContent(
                      icon: Icons.location_on_outlined,
                      label: 'Turn on location to record',
                    ),
                  )
                : PrimaryButton(
                    key: const Key('home.recordDeposit'),
                    onPressed: onRecordDeposit,
                    padding: _tilePadding,
                    child: const _TileContent(
                      icon: Icons.add,
                      label: 'Record deposit',
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _tileMinHeight),
            child: submitsDay
                ? OutlinedButton(
                    key: const Key('home.submitDay'),
                    onPressed: onSubmitDay,
                    style: OutlinedButton.styleFrom(padding: _tilePadding),
                    child: const _TileContent(
                      icon: Icons.send_outlined,
                      label: 'Submit today',
                      semanticsLabel: "Submit today's collections",
                    ),
                  )
                : OutlinedButton(
                    key: const Key('home.outboxTile'),
                    onPressed: onOpenOutbox,
                    style: OutlinedButton.styleFrom(
                      padding: _tilePadding,
                      foregroundColor: outboxRefused > 0
                          ? AppStatusColors.of(context).danger
                          : null,
                    ),
                    child: _TileContent(
                      icon: Icons.outbox_outlined,
                      label: 'Outbox · $outboxCount',
                      semanticsLabel: outboxCount == 0
                          ? 'Outbox, nothing waiting'
                          : 'Outbox, $outboxCount on this phone',
                    ),
                  ),
          ),
        ),
      ],
      ),
    );
  }
}
