const express = require('express');
const { z } = require('zod');
const { nanoid } = require('nanoid');
const prisma = require('../lib/prisma');
const authenticate = require('../middleware/authenticate');

const router = express.Router();

router.use(authenticate);

const createRoomSchema = z.object({
    name: z.string().min(2),
    description: z.string().optional(),
    isTrip: z.boolean().optional().default(false),
});

// Create room
router.post('/', async (req, res, next) => {
    try {
        const { name, description, isTrip } = createRoomSchema.parse(req.body);
        const code = nanoid(6).toUpperCase();

        const room = await prisma.room.create({
            data: {
                name,
                description,
                isTrip,
                code,
                createdBy: req.user.userId,
                members: {
                    create: { userId: req.user.userId, role: 'ADMIN' },
                },
            },
            include: { members: { include: { user: { select: { id: true, name: true, email: true, avatarUrl: true } } } } },
        });

        res.status(201).json({ success: true, data: room });
    } catch (err) {
        if (err.name === 'ZodError') return res.status(400).json({ success: false, message: err.errors });
        next(err);
    }
});

// My rooms
router.get('/', async (req, res, next) => {
    try {
        const rooms = await prisma.room.findMany({
            where: { members: { some: { userId: req.user.userId } } },
            include: {
                members: { include: { user: { select: { id: true, name: true, avatarUrl: true } } } },
                _count: { select: { expenses: true } },
            },
            orderBy: { createdAt: 'desc' },
        });
        res.json({ success: true, data: rooms });
    } catch (err) {
        next(err);
    }
});

// Room detail
router.get('/:id', async (req, res, next) => {
    try {
        const room = await prisma.room.findUnique({
            where: { id: req.params.id },
            include: {
                members: { include: { user: { select: { id: true, name: true, email: true, avatarUrl: true } } } },
                _count: { select: { expenses: true } },
            },
        });

        if (!room) return res.status(404).json({ success: false, message: 'Room not found' });

        const isMember = room.members.some((m) => m.userId === req.user.userId);
        if (!isMember) return res.status(403).json({ success: false, message: 'Not a member' });

        res.json({ success: true, data: room });
    } catch (err) {
        next(err);
    }
});

// Join via room code
router.post('/join', async (req, res, next) => {
    try {
        const { code } = z.object({ code: z.string().length(6) }).parse(req.body);

        const room = await prisma.room.findUnique({ where: { code: code.toUpperCase() } });
        if (!room) return res.status(404).json({ success: false, message: 'Invalid room code' });

        const existing = await prisma.roomMember.findUnique({
            where: { roomId_userId: { roomId: room.id, userId: req.user.userId } },
        });
        if (existing) return res.status(409).json({ success: false, message: 'Already a member' });

        await prisma.roomMember.create({ data: { roomId: room.id, userId: req.user.userId } });

        const updatedRoom = await prisma.room.findUnique({
            where: { id: room.id },
            include: { members: { include: { user: { select: { id: true, name: true, avatarUrl: true } } } } },
        });

        res.json({ success: true, data: updatedRoom });
    } catch (err) {
        if (err.name === 'ZodError') return res.status(400).json({ success: false, message: err.errors });
        next(err);
    }
});

// Join via invite link token
router.get('/join/:token', async (req, res, next) => {
    try {
        const room = await prisma.room.findUnique({ where: { inviteToken: req.params.token } });
        if (!room) return res.status(404).json({ success: false, message: 'Invalid invite link' });

        const existing = await prisma.roomMember.findUnique({
            where: { roomId_userId: { roomId: room.id, userId: req.user.userId } },
        });
        if (!existing) {
            await prisma.roomMember.create({ data: { roomId: room.id, userId: req.user.userId } });
        }

        res.json({ success: true, data: { roomId: room.id } });
    } catch (err) {
        next(err);
    }
});

// Members list
router.get('/:id/members', async (req, res, next) => {
    try {
        const members = await prisma.roomMember.findMany({
            where: { roomId: req.params.id },
            include: { user: { select: { id: true, name: true, email: true, avatarUrl: true } } },
        });
        res.json({ success: true, data: members });
    } catch (err) {
        next(err);
    }
});

// Remove member (admin only)
router.delete('/:id/members/:userId', async (req, res, next) => {
    try {
        const caller = await prisma.roomMember.findUnique({
            where: { roomId_userId: { roomId: req.params.id, userId: req.user.userId } },
        });
        if (caller?.role !== 'ADMIN') return res.status(403).json({ success: false, message: 'Admin only' });

        await prisma.roomMember.delete({
            where: { roomId_userId: { roomId: req.params.id, userId: req.params.userId } },
        });

        const io = req.app.get('io');
        io.to(req.params.id).emit('room:member_removed', { userId: req.params.userId });

        res.json({ success: true, message: 'Member removed' });
    } catch (err) {
        next(err);
    }
});

module.exports = router;
