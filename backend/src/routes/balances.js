const express = require('express');
const prisma = require('../lib/prisma');
const authenticate = require('../middleware/authenticate');
const balanceCalculator = require('../services/balanceCalculator');
const debtSimplifier = require('../services/debtSimplifier');

const router = express.Router({ mergeParams: true });
router.use(authenticate);

async function assertMember(roomId, userId) {
    const member = await prisma.roomMember.findUnique({
        where: { roomId_userId: { roomId, userId } },
    });
    if (!member) throw Object.assign(new Error('Not a member'), { status: 403 });
}

// Per-member net balances
router.get('/:id/balances', async (req, res, next) => {
    try {
        await assertMember(req.params.id, req.user.userId);
        const balances = await balanceCalculator.compute(req.params.id, prisma);
        res.json({ success: true, data: balances });
    } catch (err) {
        next(err);
    }
});

// Simplified settlement list
router.get('/:id/settlements', async (req, res, next) => {
    try {
        await assertMember(req.params.id, req.user.userId);
        const balances = await balanceCalculator.compute(req.params.id, prisma);
        const settlements = debtSimplifier.simplify(balances);
        res.json({ success: true, data: settlements });
    } catch (err) {
        next(err);
    }
});

// Mark a settlement as paid (persisted)
router.post('/:id/settlements', async (req, res, next) => {
    try {
        const roomId = req.params.id;
        await assertMember(roomId, req.user.userId);
        const { fromUserId, toUserId, amount } = req.body;

        const settlement = await prisma.settlement.create({
            data: {
                roomId,
                fromUserId,
                toUserId,
                amount,
                settledAt: new Date(),
            },
        });

        // Notify all room members so their balance screens refresh
        const io = req.app.get('io');
        const balances = await balanceCalculator.compute(roomId, prisma);
        const settlements = debtSimplifier.simplify(balances);
        console.log(`[Socket] balance:updated → roomId=${roomId} (settlement recorded)`);
        io.to(roomId).emit('balance:updated', { balances, settlements });

        res.status(201).json({ success: true, data: settlement });
    } catch (err) {
        next(err);
    }
});

module.exports = router;
