const express = require('express');
const prisma = require('../lib/prisma');
const authenticate = require('../middleware/authenticate');
const balanceCalculator = require('../services/balanceCalculator');

const router = express.Router();
router.use(authenticate);

// GET /api/user/stats
// Returns settled count (recorded settlements) and pending count (rooms with non-zero net balance)
router.get('/stats', async (req, res, next) => {
    try {
        const userId = req.user.userId;

        const settledCount = await prisma.settlement.count({
            where: { OR: [{ fromUserId: userId }, { toUserId: userId }] },
        });

        const rooms = await prisma.room.findMany({
            where: { members: { some: { userId } } },
            select: { id: true },
        });

        let pendingCount = 0;
        for (const room of rooms) {
            const balances = await balanceCalculator.compute(room.id, prisma);
            const mine = balances.find((b) => b.userId === userId);
            if (mine && Math.abs(mine.net) > 0.01) pendingCount++;
        }

        res.json({ success: true, data: { settledCount, pendingCount } });
    } catch (err) {
        next(err);
    }
});

module.exports = router;
