const { PrismaClient } = require('@prisma/client');

const prisma = new PrismaClient({
  log: process.env.NODE_ENV === 'development' ? ['error', 'warn'] : ['error'],
  datasources: {
    db: {
      url: process.env.DATABASE_URL,
    },
  },
});

// Reconnect on connection errors (Supabase PgBouncer drops idle connections)
const originalQuery = prisma.$queryRaw.bind(prisma);
prisma.$use(async (params, next) => {
  try {
    return await next(params);
  } catch (err) {
    if (
      err.code === 'P1001' ||   // Can't reach DB
      err.code === 'P1002' ||   // DB timeout
      err.code === 'P2024'      // Connection pool timeout
    ) {
      await prisma.$disconnect();
      await prisma.$connect();
      return next(params);
    }
    throw err;
  }
});

module.exports = prisma;
