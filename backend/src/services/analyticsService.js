const prisma = require('../lib/prisma');

async function getRoomAnalytics(roomId) {
    const [expenses, members] = await Promise.all([
        prisma.expense.findMany({
            where: { roomId },
            include: { splits: true },
        }),
        prisma.roomMember.findMany({
            where: { roomId },
            include: { user: { select: { id: true, name: true, avatarUrl: true } } },
        }),
    ]);

    const totalCost = expenses.reduce((sum, e) => sum + parseFloat(e.amount), 0);
    const memberCount = members.length;
    const perPersonCost = memberCount > 0 ? +(totalCost / memberCount).toFixed(2) : 0;

    // Category breakdown
    const categoryBreakdown = {};
    expenses.forEach((e) => {
        const cat = e.category;
        categoryBreakdown[cat] = +((categoryBreakdown[cat] || 0) + parseFloat(e.amount)).toFixed(2);
    });

    // Per-person paid
    const paidMap = {};
    members.forEach((m) => { paidMap[m.userId] = { userId: m.userId, name: m.user.name, avatarUrl: m.user.avatarUrl, paid: 0 }; });
    expenses.forEach((e) => {
        if (paidMap[e.paidById]) paidMap[e.paidById].paid += parseFloat(e.amount);
    });

    const perPersonContribution = Object.values(paidMap).map((p) => ({
        ...p,
        paid: +p.paid.toFixed(2),
    }));

    const topPayer = perPersonContribution.reduce(
        (max, p) => (p.paid > (max?.paid || 0) ? p : max),
        null
    );

    return { totalCost: +totalCost.toFixed(2), perPersonCost, memberCount, topPayer, categoryBreakdown, perPersonContribution };
}

async function getDailyTrend(roomId) {
    const expenses = await prisma.expense.findMany({
        where: { roomId },
        select: { timestamp: true, amount: true },
        orderBy: { timestamp: 'asc' },
    });

    const dayMap = {};
    expenses.forEach((e) => {
        const date = e.timestamp.toISOString().split('T')[0];
        dayMap[date] = +((dayMap[date] || 0) + parseFloat(e.amount)).toFixed(2);
    });

    return Object.entries(dayMap).map(([date, total]) => ({ date, total }));
}

module.exports = { getRoomAnalytics, getDailyTrend };
