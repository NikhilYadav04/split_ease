const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { z } = require('zod');
const prisma = require('../lib/prisma');

const router = express.Router();

const registerSchema = z.object({
    name: z.string().min(2),
    email: z.string().email(),
    password: z.string().min(6),
});

const loginSchema = z.object({
    email: z.string().email(),
    password: z.string().min(1),
});

function generateTokens(userId) {
    const accessToken = jwt.sign({ userId }, process.env.JWT_SECRET, {
        expiresIn: process.env.JWT_EXPIRES_IN || '15m',
    });
    const refreshToken = jwt.sign({ userId }, process.env.JWT_REFRESH_SECRET, {
        expiresIn: process.env.JWT_REFRESH_EXPIRES_IN || '7d',
    });
    return { accessToken, refreshToken };
}

router.post('/register', async (req, res, next) => {
    try {
        const { name, email, password } = registerSchema.parse(req.body);

        const exists = await prisma.user.findUnique({ where: { email } });
        if (exists) return res.status(409).json({ success: false, message: 'Email already registered' });

        const passwordHash = await bcrypt.hash(password, 10);
        const user = await prisma.user.create({
            data: { name, email, passwordHash },
            select: { id: true, name: true, email: true, createdAt: true },
        });

        const tokens = generateTokens(user.id);
        res.status(201).json({ success: true, data: { user, ...tokens } });
    } catch (err) {
        if (err.name === 'ZodError') return res.status(400).json({ success: false, message: err.errors });
        next(err);
    }
});

router.post('/login', async (req, res, next) => {
    try {
        const { email, password } = loginSchema.parse(req.body);

        const user = await prisma.user.findUnique({ where: { email } });
        if (!user) return res.status(401).json({ success: false, message: 'Invalid credentials' });

        const valid = await bcrypt.compare(password, user.passwordHash);
        if (!valid) return res.status(401).json({ success: false, message: 'Invalid credentials' });

        const tokens = generateTokens(user.id);
        const { passwordHash, ...safeUser } = user;
        res.json({ success: true, data: { user: safeUser, ...tokens } });
    } catch (err) {
        if (err.name === 'ZodError') return res.status(400).json({ success: false, message: err.errors });
        next(err);
    }
});

router.post('/refresh', async (req, res, next) => {
    try {
        const { refreshToken } = req.body;
        if (!refreshToken) return res.status(400).json({ success: false, message: 'Refresh token required' });

        const decoded = jwt.verify(refreshToken, process.env.JWT_REFRESH_SECRET);
        const tokens = generateTokens(decoded.userId);
        res.json({ success: true, data: tokens });
    } catch {
        res.status(401).json({ success: false, message: 'Invalid refresh token' });
    }
});

router.post('/logout', (req, res) => {
    // Client-side token removal; stateless JWT — no server action needed
    res.json({ success: true, message: 'Logged out' });
});

module.exports = router;
