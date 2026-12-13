import 'package:flutter/material.dart';

import '../../models/commission_bid.dart';
import '../../models/commission_item.dart';
import '../../services/app_data_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/photo_placeholder.dart';

class TaskBidsScreen extends StatefulWidget {
  final CommissionItem task;
  final AppDataService dataService;

  const TaskBidsScreen({
    super.key,
    required this.task,
    required this.dataService,
  });

  @override
  State<TaskBidsScreen> createState() => _TaskBidsScreenState();
}

class _TaskBidsScreenState extends State<TaskBidsScreen> {
  late Stream<List<CommissionBid>> _bids;
  bool _hasReviewed = false;

  @override
  void initState() {
    super.initState();
    _bids = widget.dataService.watchBids(widget.task.id);
    _checkReview();
  }

  Future<void> _checkReview() async {
    try {
      final reviewed = await widget.dataService.hasReviewedTask(widget.task.id);
      if (mounted) setState(() => _hasReviewed = reviewed);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Review status could not be loaded: $error')),
        );
      }
    }
  }

  Future<void> _setStatus(CommissionBid bid, String status) async {
    try {
      await widget.dataService.updateBidStatus(bid, status);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'accepted'
                ? 'Bid accepted. A private chat is ready.'
                : 'Bid declined.',
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not update this bid: $error'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  Future<void> _completeProject(CommissionBid bid) async {
    try {
      await widget.dataService.markBidCompleted(bid);
      if (!mounted) return;
      await _writeReview(bid);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not mark the project complete: $error'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  Future<void> _writeReview(CommissionBid bid) async {
    var rating = 5;
    final controller = TextEditingController();
    final review = await showDialog<(int, String)>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('How did the project go?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your review helps verified campus talent build a trusted reputation.',
              ),
              const SizedBox(height: 14),
              Row(
                children: List.generate(5, (index) {
                  final value = index + 1;
                  return IconButton(
                    visualDensity: VisualDensity.compact,
                    onPressed: () => setDialogState(() => rating = value),
                    icon: Icon(
                      value <= rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: const Color(0xFFFFAD42),
                      size: 30,
                    ),
                  );
                }),
              ),
              TextField(
                controller: controller,
                maxLines: 3,
                maxLength: 400,
                decoration: const InputDecoration(
                  hintText: 'Share a helpful note (optional)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Later'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(context, (rating, controller.text.trim())),
              child: const Text('Post review'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    if (review == null) return;
    try {
      await widget.dataService.submitReview(
        taskId: bid.taskId,
        revieweeId: bid.talentId,
        rating: review.$1,
        comment: review.$2,
      );
      if (mounted) setState(() => _hasReviewed = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Review posted. Thanks for sharing!')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not post this review: $error'),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(title: const Text('Proposals')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryBlue, Color(0xFF8A65F5)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR PROJECT',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.task.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '₱${widget.task.budget.toStringAsFixed(0)} budget',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 0, 18, 10),
            child: Text(
              'Incoming talent',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<CommissionBid>>(
              stream: _bids,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Could not load proposals: ${snapshot.error}'),
                  );
                }
                if (!snapshot.hasData)
                  return const Center(child: CircularProgressIndicator());
                final bids = snapshot.data!;
                if (bids.isEmpty) {
                  return const Center(
                    child: Text(
                      'No proposals yet. New bids will show up here.',
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                  itemCount: bids.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final bid = bids[index];
                    return _BidCard(
                      bid: bid,
                      onAccept: () => _setStatus(bid, 'accepted'),
                      onDecline: () => _setStatus(bid, 'declined'),
                      onComplete: () => _completeProject(bid),
                      onReview: () => _writeReview(bid),
                      hasReviewed: _hasReviewed,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BidCard extends StatelessWidget {
  final CommissionBid bid;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  final VoidCallback onComplete;
  final VoidCallback onReview;
  final bool hasReviewed;

  const _BidCard({
    required this.bid,
    required this.onAccept,
    required this.onDecline,
    required this.onComplete,
    required this.onReview,
    required this.hasReviewed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9E6F2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PhotoPlaceholder.avatar(radius: 22, icon: Icons.person_outline),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      bid.talentName,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      bid.campusName,
                      style: const TextStyle(
                        color: AppTheme.textMedium,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '₱${bid.proposedBudget.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(bid.proposal, style: const TextStyle(height: 1.4)),
          const SizedBox(height: 14),
          if (bid.status == 'pending')
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onDecline,
                    child: const Text('Decline'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: onAccept,
                    child: const Text('Accept talent'),
                  ),
                ),
              ],
            )
          else if (bid.status == 'accepted')
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onComplete,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Mark project complete'),
              ),
            )
          else
            Row(
              children: [
                Chip(
                  label: Text(
                    bid.status == 'completed'
                        ? 'Project completed'
                        : 'Declined',
                  ),
                  avatar: Icon(
                    bid.status == 'completed'
                        ? Icons.check_circle
                        : Icons.block,
                    size: 16,
                  ),
                ),
                if (bid.status == 'completed' && !hasReviewed)
                  TextButton(
                    onPressed: onReview,
                    child: const Text('Leave review'),
                  ),
                if (bid.status == 'completed' && hasReviewed)
                  const Text(
                    'Review submitted',
                    style: TextStyle(
                      color: AppTheme.campusVerifiedGreen,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
