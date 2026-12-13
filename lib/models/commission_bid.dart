class CommissionBid {
  final String id;
  final String taskId;
  final String talentId;
  final String talentName;
  final String campusName;
  final String proposal;
  final double proposedBudget;
  final String status;
  final String? conversationId;

  const CommissionBid({
    required this.id,
    required this.taskId,
    required this.talentId,
    required this.talentName,
    required this.campusName,
    required this.proposal,
    required this.proposedBudget,
    required this.status,
    this.conversationId,
  });

  factory CommissionBid.fromMap(Map<String, dynamic> data) {
    final budget = data['proposed_budget'];
    return CommissionBid(
      id: data['id'].toString(),
      taskId: data['task_id'].toString(),
      talentId: data['talent_id'].toString(),
      talentName: data['talent_name']?.toString() ?? 'Campus talent',
      campusName: data['campus_name']?.toString() ?? 'Campus not specified',
      proposal: data['proposal']?.toString() ?? '',
      proposedBudget: budget is num
          ? budget.toDouble()
          : double.tryParse('$budget') ?? 0,
      status: data['status']?.toString() ?? 'pending',
      conversationId: data['conversation_id']?.toString(),
    );
  }
}
