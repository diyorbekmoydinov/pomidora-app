import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import '../core/l10n.dart';
import '../core/sound_service.dart';
import '../core/theme.dart';
import '../providers/today_stats_provider.dart';
import '../services/leaderboard_service.dart';

class LeaderboardScreen extends ConsumerStatefulWidget {
  final bool embedded;

  const LeaderboardScreen({super.key, this.embedded = false});

  @override
  ConsumerState<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends ConsumerState<LeaderboardScreen> {
  bool _showFriends = false;
  bool _loading = true;
  bool _isCloudLive = false;
  List<LeaderboardEntry> _globalEntries = [];
  List<LeaderboardEntry> _friendEntries = [];
  late String _myCode;
  int _loadSeq = 0;

  @override
  void initState() {
    super.initState();
    _myCode = LeaderboardService.getOrCreateFriendCode();
    _loadData();
  }

  Future<void> _loadData() async {
    final seq = ++_loadSeq;
    final currentCode = LeaderboardService.getOrCreateFriendCode();
    if (mounted) {
      setState(() {
        _loading = true;
        _myCode = currentCode;
      });
    }
    final l10n = ref.read(l10nProvider);
    final globalRes = await LeaderboardService.fetchGlobalLeaderboard(
      fallbackName: l10n.leaderboardDefaultName,
    );
    final friends = await LeaderboardService.fetchFriendsLeaderboard(
      fallbackName: l10n.leaderboardDefaultName,
    );
    if (mounted && seq == _loadSeq) {
      setState(() {
        _globalEntries = globalRes.entries;
        _isCloudLive = globalRes.isCloudLive;
        _friendEntries = friends;
        _myCode = LeaderboardService.getOrCreateFriendCode();
        _loading = false;
      });
    }
  }

  Future<void> _showAddFriendDialog() async {
    final l10n = ref.read(l10nProvider);
    final controller = TextEditingController();
    bool isSubmitting = false;
    final added = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.leaderboardAddFriend),
          content: TextField(
            controller: controller,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: l10n.leaderboardAddFriendHint,
              prefixIcon: const Icon(Icons.person_add_alt_1_rounded),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting ? null : () => Navigator.pop(ctx, null),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: isSubmitting
                  ? null
                  : () async {
                      setDialogState(() => isSubmitting = true);
                      final ok = await LeaderboardService.addFriendByCode(
                          controller.text);
                      if (ctx.mounted) Navigator.pop(ctx, ok);
                    },
              child: Text(l10n.add),
            ),
          ],
        ),
      ),
    );
    Future.delayed(const Duration(milliseconds: 350), controller.dispose);

    if (!mounted || added == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added ? l10n.leaderboardFriendAdded : l10n.leaderboardFriendNotFound,
        ),
        backgroundColor: added ? AppColors.success : AppColors.warning,
        behavior: SnackBarBehavior.floating,
      ),
    );
    if (added) {
      setState(() => _showFriends = true);
      await _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(todayStatsProvider, (_, __) => _loadData());
    final l10n = ref.watch(l10nProvider);
    final entries = _showFriends ? _friendEntries : _globalEntries;

    final body = RefreshIndicator(
      onRefresh: _loadData,
      color: context.accent,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Mening do'st kodim + Do'st qo'shish kartochkasi
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: context.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: context.accent.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () async {
                              AppHaptics.selection();
                              await Clipboard.setData(
                                  ClipboardData(text: _myCode));
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.leaderboardCodeCopied),
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            },
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  l10n.leaderboardMyCode,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: context.textMuted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          _myCode,
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w800,
                                            color: context.accent,
                                            letterSpacing: 0.8,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Icon(Icons.copy_rounded,
                                        size: 15, color: context.accent),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.icon(
                          onPressed: _showAddFriendDialog,
                          icon: const Icon(Icons.person_add_rounded, size: 17),
                          label: Text(
                            l10n.leaderboardAddFriend,
                            style: const TextStyle(fontSize: 12),
                          ),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Umumiy / Do'stlar almashtirgichi
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: context.cardElevated,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        _buildSwitchTab(
                          label: l10n.leaderboardGlobalTab,
                          selected: !_showFriends,
                          onTap: () => setState(() => _showFriends = false),
                        ),
                        _buildSwitchTab(
                          label: l10n.leaderboardFriendsTab,
                          selected: _showFriends,
                          onTap: () => setState(() => _showFriends = true),
                        ),
                      ],
                    ),
                  ),

                  if (!_loading && !_isCloudLive) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: AppColors.warning.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Text('☁️', style: TextStyle(fontSize: 16)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.leaderboardGuestNotice,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: context.textPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (!_loading && entries.length >= 3) ...[
                    const SizedBox(height: 16),
                    _buildTopPodium(entries, l10n),
                  ],
                ],
              ),
            ),
          ),
          if (_loading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_showFriends && entries.length <= 1)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    if (entries.isNotEmpty)
                      _buildEntryTile(entries.first, 1, l10n),
                    const SizedBox(height: 20),
                    Text(
                      l10n.leaderboardEmptyFriends,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.textMuted,
                        fontSize: 13.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => _buildEntryTile(
                    entries[index],
                    index + 1,
                    l10n,
                  ),
                  childCount: entries.length,
                ),
              ),
            ),
        ],
      ),
    );

    if (widget.embedded) return body;

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        backgroundColor: context.bg,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.leaderboardTitle),
      ),
      body: SafeArea(child: body),
    );
  }

  Widget _buildSwitchTab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          AppHaptics.selection();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? context.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : context.textMuted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopPodium(List<LeaderboardEntry> entries, AppLocalizations l10n) {
    final first = entries[0];
    final second = entries[1];
    final third = entries[2];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: _PodiumSpot(
            entry: second,
            medal: '🥈',
            height: 108,
            color: const Color(0xFF94A3B8),
            l10n: l10n,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _PodiumSpot(
            entry: first,
            medal: '🥇',
            height: 130,
            color: AppColors.warning,
            l10n: l10n,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _PodiumSpot(
            entry: third,
            medal: '🥉',
            height: 96,
            color: const Color(0xFFD97706),
            l10n: l10n,
          ),
        ),
      ],
    );
  }

  Widget _buildEntryTile(
    LeaderboardEntry entry,
    int rank,
    AppLocalizations l10n,
  ) {
    final isMe = entry.isCurrentUser;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isMe
            ? context.accent.withValues(alpha: 0.14)
            : context.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isMe ? context.accent : context.dividerColor,
          width: isMe ? 1.5 : 0.8,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              rank == 1
                  ? '🥇'
                  : rank == 2
                      ? '🥈'
                      : rank == 3
                          ? '🥉'
                          : '#$rank',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: rank <= 3 ? 20 : 14,
                fontWeight: FontWeight.w800,
                color: isMe ? context.accent : context.textMuted,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(entry.plantEmoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        entry.name,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: context.textPrimary,
                        ),
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: context.accent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          l10n.leaderboardYouBadge,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '🔥 ${entry.currentStreak} ${l10n.statsDays} · ${entry.totalPomodoros} 🍅',
                  style: TextStyle(fontSize: 12, color: context.textMuted),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.weeklyPomodoros} 🍅',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isMe ? context.accent : context.textPrimary,
                ),
              ),
              Text(
                l10n.leaderboardWeeklySuffix,
                style: TextStyle(fontSize: 10, color: context.textMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PodiumSpot extends StatelessWidget {
  final LeaderboardEntry entry;
  final String medal;
  final double height;
  final Color color;
  final AppLocalizations l10n;

  const _PodiumSpot({
    required this.entry,
    required this.medal,
    required this.height,
    required this.color,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.22),
            context.card,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: entry.isCurrentUser
              ? context.accent
              : color.withValues(alpha: 0.45),
          width: entry.isCurrentUser ? 2 : 1.2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('$medal ${entry.plantEmoji}', style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(
            entry.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: context.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${entry.weeklyPomodoros} 🍅',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
