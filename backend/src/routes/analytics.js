const express = require('express');
const authenticate = require('../middleware/authenticate');
const prisma = require('../lib/prisma');
const { getRoomAnalytics, getDailyTrend } = require('../services/analyticsService');

const router = express.Router({ mergeParams: true });
router.use(authenticate);

async function assertMember(roomId, userId) {
    const member = await prisma.roomMember.findUnique({
        where: { roomId_userId: { roomId, userId } },
    });
    if (!member) throw Object.assign(new Error('Not a member'), { status: 403 });
}

// Trip dashboard analytics
router.get('/:id/analytics', async (req, res, next) => {
    try {
        await assertMember(req.params.id, req.user.userId);
        const data = await getRoomAnalytics(req.params.id);
        res.json({ success: true, data });
    } catch (err) {
        next(err);
    }
});

// Daily spending trend
router.get('/:id/analytics/daily', async (req, res, next) => {
    try {
        await assertMember(req.params.id, req.user.userId);
        const data = await getDailyTrend(req.params.id);
        res.json({ success: true, data });
    } catch (err) {
        next(err);
    }
});

module.exports = router;
