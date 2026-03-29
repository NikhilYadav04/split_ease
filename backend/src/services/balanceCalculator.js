/**
 * BalanceCalculator — computes net balance per member for a room.
 *
 * Net balance = totalPaid - totalOwed
 * Positive → others owe this person
 * Negative → this person owes others
 */
async function compute(roomId, prisma) {
    const expenses = await prisma.expense.findMany({
        where: { roomId },
        include: { splits: true },
    });

    const members = await prisma.roomMember.findMany({
        where: { roomId },
        include: { user: { select: { id: true, name: true, avatarUrl: true } } },
    });

    const balanceMap = {};
    members.forEach((m) => {
        balanceMap[m.userId] = { userId: m.userId, name: m.user.name, avatarUrl: m.user.avatarUrl, paid: 0, owed: 0, net: 0 };
    });

    expenses.forEach((expense) => {
        const amount = parseFloat(expense.amount);

        // Credit the payer
        if (balanceMap[expense.paidById]) {
            balanceMap[expense.paidById].paid += amount;
        }

        // Debit each participant their split share
        expense.splits.forEach((split) => {
            if (balanceMap[split.userId]) {
                balanceMap[split.userId].owed += parseFloat(split.amount);
            }
        });
    });

    // Compute raw net from expenses first
    const balances = Object.values(balanceMap).map((b) => ({
        ...b,
        paid: +b.paid.toFixed(2),
        owed: +b.owed.toFixed(2),
        net: +(b.paid - b.owed).toFixed(2),
    }));

    // Apply settlements as net adjustments, clamped so stale records can never
    // invert a balance (e.g. if all expenses were deleted, net stays 0)
    const settled = await prisma.settlement.findMany({ where: { roomId } });
    if (settled.length > 0) {
        const netAdj = {};
        settled.forEach((s) => {
            const amt = parseFloat(s.amount);
            netAdj[s.fromUserId] = (netAdj[s.fromUserId] || 0) + amt; // debtor's net improves
            netAdj[s.toUserId]   = (netAdj[s.toUserId]   || 0) - amt; // creditor's net decreases
        });
        balances.forEach((b) => {
            const adj = netAdj[b.userId] || 0;
            if (adj === 0) return;
            const raw = b.net + adj;
            // Clamp: a settlement can only reduce a debt/credit toward 0, never past it
            if (b.net < 0) b.net = +Math.min(raw, 0).toFixed(2);
            else if (b.net > 0) b.net = +Math.max(raw, 0).toFixed(2);
            // if b.net === 0 (no expenses), leave it at 0 — stale settlement ignored
        });
    }

    return balances;
}

module.exports = { compute };
