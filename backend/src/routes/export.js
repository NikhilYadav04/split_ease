const express = require('express');
const puppeteer = require('puppeteer');
const prisma = require('../lib/prisma');
const authenticate = require('../middleware/authenticate');
const balanceCalculator = require('../services/balanceCalculator');
const debtSimplifier = require('../services/debtSimplifier');

const router = express.Router({ mergeParams: true });
router.use(authenticate);

function buildHtml(room, members, expenses, balances, settlements) {
    const fmt = (n) => `₹${parseFloat(n).toFixed(2)}`;

    const memberRows = members.map((m) => `<li>${m.user.name} (${m.user.email})</li>`).join('');

    const expenseRows = expenses
        .map(
            (e) => `
      <tr>
        <td>${e.name}</td>
        <td>${e.category}</td>
        <td>${fmt(e.amount)}</td>
        <td>${e.paidBy.name}</td>
        <td>${e.splitType}</td>
        <td>${e.splits.map((s) => `${s.user.name}: ${fmt(s.amount)}`).join(', ')}</td>
        <td>${new Date(e.timestamp).toLocaleDateString('en-IN')}</td>
      </tr>`
        )
        .join('');

    const settlementRows = settlements
        .map((s) => `<tr><td>${s.fromName}</td><td>${s.toName}</td><td>${fmt(s.amount)}</td></tr>`)
        .join('');

    const balanceRows = balances
        .map((b) => `<tr><td>${b.name}</td><td>${fmt(b.paid)}</td><td>${fmt(b.owed)}</td><td class="${b.net >= 0 ? 'pos' : 'neg'}">${fmt(b.net)}</td></tr>`)
        .join('');

    return `<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <title>Expense Report — ${room.name}</title>
  <style>
    body { font-family: Arial, sans-serif; padding: 32px; color: #222; }
    h1 { color: #4f46e5; } h2 { margin-top: 28px; border-bottom: 1px solid #ddd; padding-bottom: 6px; }
    table { width: 100%; border-collapse: collapse; margin-top: 12px; font-size: 13px; }
    th { background: #4f46e5; color: #fff; padding: 8px; text-align:left; }
    td { padding: 7px 8px; border-bottom: 1px solid #eee; }
    .pos { color: #16a34a; font-weight: bold; }
    .neg { color: #dc2626; font-weight: bold; }
    ul { margin: 8px 0 0 16px; }
  </style>
</head>
<body>
  <h1>Expense Report — ${room.name}</h1>
  ${room.description ? `<p>${room.description}</p>` : ''}
  <p>Generated: ${new Date().toLocaleString('en-IN')}</p>

  <h2>Members</h2>
  <ul>${memberRows}</ul>

  <h2>Expenses</h2>
  <table>
    <thead><tr><th>Name</th><th>Category</th><th>Amount</th><th>Paid By</th><th>Split</th><th>Split Detail</th><th>Date</th></tr></thead>
    <tbody>${expenseRows}</tbody>
  </table>

  <h2>Member Balances</h2>
  <table>
    <thead><tr><th>Member</th><th>Total Paid</th><th>Total Owed</th><th>Net</th></tr></thead>
    <tbody>${balanceRows}</tbody>
  </table>

  <h2>Final Settlements</h2>
  ${settlements.length === 0
            ? '<p>All settled up! ✓</p>'
            : `<table>
           <thead><tr><th>From</th><th>To</th><th>Amount</th></tr></thead>
           <tbody>${settlementRows}</tbody>
         </table>`
        }
</body>
</html>`;
}

router.get('/:id/export/pdf', async (req, res, next) => {
    try {
        const roomId = req.params.id;

        const isMember = await prisma.roomMember.findUnique({
            where: { roomId_userId: { roomId, userId: req.user.userId } },
        });
        if (!isMember) return res.status(403).json({ success: false, message: 'Not a member' });

        const [room, members, expenses, balances] = await Promise.all([
            prisma.room.findUnique({ where: { id: roomId } }),
            prisma.roomMember.findMany({ where: { roomId }, include: { user: { select: { id: true, name: true, email: true } } } }),
            prisma.expense.findMany({
                where: { roomId },
                include: {
                    splits: { include: { user: { select: { id: true, name: true } } } },
                    paidBy: { select: { id: true, name: true } },
                },
                orderBy: { timestamp: 'asc' },
            }),
            balanceCalculator.compute(roomId, prisma),
        ]);

        const settlements = debtSimplifier.simplify(balances);
        const html = buildHtml(room, members, expenses, balances, settlements);

        const browser = await puppeteer.launch({ headless: 'new', args: ['--no-sandbox'] });
        const page = await browser.newPage();
        await page.setContent(html, { waitUntil: 'networkidle0' });
        const pdfBuffer = await page.pdf({ format: 'A4', printBackground: true, margin: { top: '20px', bottom: '20px', left: '20px', right: '20px' } });
        await browser.close();

        res.set({
            'Content-Type': 'application/pdf',
            'Content-Disposition': `attachment; filename="expense-report-${room.name.replace(/\s+/g, '-')}.pdf"`,
        });
        res.send(pdfBuffer);
    } catch (err) {
        next(err);
    }
});

module.exports = router;
