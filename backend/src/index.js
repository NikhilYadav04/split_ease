require('dotenv').config();
const express = require('express');
const http = require('http');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');

const prisma = require('./lib/prisma');
const errorHandler = require('./middleware/errorHandler');
const authRoutes = require('./routes/auth');
const roomRoutes = require('./routes/rooms');
const expenseRoutes = require('./routes/expenses');
const balanceRoutes = require('./routes/balances');
const analyticsRoutes = require('./routes/analytics');
const exportRoutes = require('./routes/export');
const userRoutes = require('./routes/user');
const initSocket = require('./socket');

const app = express();
const server = http.createServer(app);

app.use(helmet());
app.use(cors({ origin: '*', credentials: true }));
app.use(express.json());

const limiter = rateLimit({ windowMs: 15 * 60 * 1000, max: 200 });
app.use('/api', limiter);

app.use('/api/auth', authRoutes);
app.use('/api/user', userRoutes);
app.use('/api/rooms', roomRoutes);
app.use('/api/rooms', expenseRoutes);
app.use('/api/rooms', balanceRoutes);
app.use('/api/rooms', analyticsRoutes);
app.use('/api/rooms', exportRoutes);

app.get('/health', (req, res) => res.json({ status: 'ok' }));

app.use(errorHandler);

const io = initSocket(server);
app.set('io', io);

const PORT = process.env.PORT || 3000;
server.listen(PORT, async () => {
    console.log(`Server running on port ${PORT}`);
    try {
        await prisma.$connect();
        console.log('DB connected');
    } catch (err) {
        console.error('DB connection failed:', err.message);
    }
});
