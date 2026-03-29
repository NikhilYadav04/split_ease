const express = require('express');
const { z } = require('zod');
const prisma = require('../lib/prisma');
const authenticate = require('../middleware/authenticate');
const splitEngine = require('../services/splitEngine');
const balanceCalculator = require('../services/balanceCalculator');
const debtSimplifier = require('../services/debtSimplifier');

async function broadcastBalances(io, roomId) {
    // Expense data changed — any previously recorded settlements are now stale
    await prisma.settlement.deleteMany({ where: { roomId } });
    const balances = await balanceCalculator.compute(roomId, prisma);
    const settlements = debtSimplifier.simplify(balances);
    io.to(roomId).emit('balance:updated', { balances, settlements });
}

const router = express.Router({ mergeParams: true });
router.use(authenticate);

const expenseSchema = z.object({
    name: z.string().min(1),
    description: z.string().optional(),
    category: z.enum(['FOOD', 'TRAVEL', 'STAY', 'ACTIVITIES', 'SHOPPING', 'OTHERS']).default('OTHERS'),
    amount: z.number().positive(),
    paidById: z.string(),
    splitType: z.enum(['EQUAL', 'CUSTOM']).default('EQUAL'),
    participants: z.array(
        z.object({
            userId: z.string(),
            customAmount: z.number().optional(),
        })
    ).min(1),
    timestamp: z.string().datetime().optional(),
});

async function assertMember(roomId, userId) {
    const member = await prisma.roomMember.findUnique({
        where: { roomId_userId: { roomId, userId } },
    });
    if (!member) throw Object.assign(new Error('Not a member'), { status: 403 });
}

// Add expense
router.post('/:id/expenses', async (req, res, next) => {
    try {
        const { id: roomId } = req.params;
        await assertMember(roomId, req.user.userId);

        const data = expenseSchema.parse(req.body);
        const splits = splitEngine.calculate({
            amount: data.amount,
            splitType: data.splitType,
            participants: data.participants,
        });

        const expense = await prisma.expense.create({
            data: {
                roomId,
                name: data.name,
                description: data.description,
                category: data.category,
                amount: data.amount,
                paidById: data.paidById,
                splitType: data.splitType,
                timestamp: data.timestamp ? new Date(data.timestamp) : undefined,
                splits: {
                    create: splits.map((s) => ({ userId: s.userId, amount: s.amount })),
                },
            },
            include: {
                splits: { include: { user: { select: { id: true, name: true } } } },
                paidBy: { select: { id: true, name: true } },
            },
        });

        const io = req.app.get('io');
        console.log(`[Socket] expense:added → roomId=${roomId} expenseId=${expense.id}`);
        io.to(roomId).emit('expense:added', { expense });
        broadcastBalances(io, roomId);

        res.status(201).json({ success: true, data: expense });
    } catch (err) {
        if (err.name === 'ZodError') return res.status(400).json({ success: false, message: err.errors });
        next(err);
    }
});

// List expenses (paginated)
router.get('/:id/expenses', async (req, res, next) => {
    try {
        const { id: roomId } = req.params;
        await assertMember(roomId, req.user.userId);

        const page = parseInt(req.query.page) || 1;
        const limit = parseInt(req.query.limit) || 20;
        const category = req.query.category;

        const where = { roomId, ...(category && { category }) };
        const [expenses, total] = await Promise.all([
            prisma.expense.findMany({
                where,
                include: {
                    splits: { include: { user: { select: { id: true, name: true } } } },
                    paidBy: { select: { id: true, name: true } },
                },
                orderBy: { timestamp: 'desc' },
                skip: (page - 1) * limit,
                take: limit,
            }),
            prisma.expense.count({ where }),
        ]);

        res.json({ success: true, data: expenses, pagination: { page, limit, total } });
    } catch (err) {
        next(err);
    }
});

// Single expense
router.get('/:id/expenses/:expId', async (req, res, next) => {
    try {
        await assertMember(req.params.id, req.user.userId);

        const expense = await prisma.expense.findUnique({
            where: { id: req.params.expId },
            include: {
                splits: { include: { user: { select: { id: true, name: true } } } },
                paidBy: { select: { id: true, name: true } },
            },
        });

        if (!expense) return res.status(404).json({ success: false, message: 'Expense not found' });
        res.json({ success: true, data: expense });
    } catch (err) {
        next(err);
    }
});

// Edit expense
router.put('/:id/expenses/:expId', async (req, res, next) => {
    try {
        await assertMember(req.params.id, req.user.userId);

        const data = expenseSchema.parse(req.body);
        const splits = splitEngine.calculate({
            amount: data.amount,
            splitType: data.splitType,
            participants: data.participants,
        });

        // Delete old splits and recreate
        await prisma.expenseSplit.deleteMany({ where: { expenseId: req.params.expId } });

        const expense = await prisma.expense.update({
            where: { id: req.params.expId },
            data: {
                name: data.name,
                description: data.description,
                category: data.category,
                amount: data.amount,
                paidById: data.paidById,
                splitType: data.splitType,
                splits: { create: splits.map((s) => ({ userId: s.userId, amount: s.amount })) },
            },
            include: {
                splits: { include: { user: { select: { id: true, name: true } } } },
                paidBy: { select: { id: true, name: true } },
            },
        });

        const io = req.app.get('io');
        console.log(`[Socket] expense:updated → roomId=${req.params.id} expenseId=${expense.id}`);
        io.to(req.params.id).emit('expense:updated', { expense });
        broadcastBalances(io, req.params.id);

        res.json({ success: true, data: expense });
    } catch (err) {
        if (err.name === 'ZodError') return res.status(400).json({ success: false, message: err.errors });
        next(err);
    }
});

// Delete expense
router.delete('/:id/expenses/:expId', async (req, res, next) => {
    try {
        await assertMember(req.params.id, req.user.userId);
        await prisma.expense.delete({ where: { id: req.params.expId } });

        const io = req.app.get('io');
        console.log(`[Socket] expense:deleted → roomId=${req.params.id} expenseId=${req.params.expId}`);
        io.to(req.params.id).emit('expense:deleted', { expenseId: req.params.expId });
        broadcastBalances(io, req.params.id);

        res.json({ success: true, message: 'Expense deleted' });
    } catch (err) {
        next(err);
    }
});

module.exports = router;
