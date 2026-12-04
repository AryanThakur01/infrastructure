// Placeholder so Terraform can create the function before the first real
// deploy. The ask-aryan workflow replaces this with the NestJS build.
exports.handler = async () => ({
  statusCode: 503,
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    message: 'Service temporarily unavailable. Please try again later.',
  }),
});
