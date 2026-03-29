const { Server } = require('socket.io');
const jwt = require('jsonwebtoken');
const prisma = require('../lib/prisma');

/** Broadcast current online count using in-memory socket room — no DB query needed. */
function broadcastOnlineCount(io, roomId) {
    const count = io.sockets.adapter.rooms.get(roomId)?.size ?? 0;
    console.log(`[Socket] room:online_members → roomId=${roomId} online=${count}`);
    io.to(roomId).emit('room:online_members', { count });
}

function initSocket(server) {
    const io = new Server(server, {
        cors: { origin: '*', credentials: true },
    });

    // JWT auth handshake
    io.use((socket, next) => {
        const token = socket.handshake.auth?.token;
        if (!token) return next(new Error('Unauthorized'));
        try {
            socket.user = jwt.verify(token, process.env.JWT_SECRET);
            next();
        } catch {
            next(new Error('Invalid token'));
        }
    });

    io.on('connection', (socket) => {
        const userId = socket.user.userId;
        console.log(`[Socket] connected   userId=${userId} socketId=${socket.id}`);

        socket.on('join_room', async ({ roomId } = {}) => {
            if (!roomId) return console.warn(`[Socket] join_room missing roomId from userId=${userId}`);
            console.log(`[Socket] join_room   userId=${userId} roomId=${roomId}`);
            try {
                const member = await prisma.roomMember.findUnique({
                    where: { roomId_userId: { roomId, userId } },
                    include: { user: { select: { id: true, name: true, avatarUrl: true } } },
                });
                if (!member) {
                    console.warn(`[Socket] join_room rejected — not a member userId=${userId} roomId=${roomId}`);
                    return socket.emit('error', { message: 'Not a member' });
                }

                socket.join(roomId);
                socket.currentRoom = roomId;

                // Broadcast updated online count to ALL members in the room
                await broadcastOnlineCount(io, roomId);

                // Notify others that this user joined
                console.log(`[Socket] room:member_joined → roomId=${roomId} name=${member.user.name}`);
                socket.to(roomId).emit('room:member_joined', { user: member.user });
            } catch (err) {
                console.error(`[Socket] join_room error:`, err.message);
                socket.emit('error', { message: err.message });
            }
        });

        socket.on('leave_room', ({ roomId } = {}) => {
            if (!roomId) return;
            console.log(`[Socket] leave_room  userId=${userId} roomId=${roomId}`);
            socket.leave(roomId);
            socket.to(roomId).emit('room:member_left', { userId });
            // Broadcast updated online count after leaving
            broadcastOnlineCount(io, roomId);
        });

        socket.on('disconnect', () => {
            console.log(`[Socket] disconnected userId=${userId} socketId=${socket.id}`);
            if (socket.currentRoom) {
                console.log(`[Socket] room:member_left → roomId=${socket.currentRoom} userId=${userId}`);
                socket.to(socket.currentRoom).emit('room:member_left', { userId });
                broadcastOnlineCount(io, socket.currentRoom);
            }
        });
    });

    // Expose io instance for route handlers to emit events
    return io;
}

module.exports = initSocket;
