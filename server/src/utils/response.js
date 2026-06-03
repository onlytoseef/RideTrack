export const sendResponse = (res, status, data, message = 'ok') => {
  res.status(status).json({ message, data });
};
