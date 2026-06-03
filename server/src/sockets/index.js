import { Server } from 'socket.io';

export const initSocket = (httpServer) => {
  const io = new Server(httpServer, {
    cors: { origin: '*', methods: ['GET', 'POST'] },
  });

  io.on('connection', (socket) => {
    socket.on('driver:join', ({ busId }) => {
      if (busId) {
        socket.join(`bus:${busId}`);
      }
    });

    socket.on('driver:locationUpdate', (payload) => {
      const { busId, routeId } = payload || {};
      if (busId) {
        io.to(`bus:${busId}`).emit('bus:locationUpdated', payload);
      }
      if (routeId) {
        io.to(`route:${routeId}`).emit('bus:locationUpdated', payload);
      }
    });

    socket.on('trip:start', (payload) => {
      const { routeId } = payload || {};
      if (routeId) {
        io.to(`route:${routeId}`).emit('trip:started', payload);
      }
    });

    socket.on('trip:end', (payload) => {
      const { routeId } = payload || {};
      if (routeId) {
        io.to(`route:${routeId}`).emit('trip:ended', payload);
      }
    });

    socket.on('passenger:subscribeRoute', ({ routeId }) => {
      if (routeId) {
        socket.join(`route:${routeId}`);
      }
    });

    socket.on('passenger:unsubscribeRoute', ({ routeId }) => {
      if (routeId) {
        socket.leave(`route:${routeId}`);
      }
    });
  });

  return io;
};
