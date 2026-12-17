/** @type {import('next').NextConfig} */
const api = process.env.API_URL || 'http://localhost:3001';

const nextConfig = {
  output: 'standalone',
  async rewrites() {
    return [{ source: '/api/v1/:path*', destination: `${api}/api/v1/:path*` }];
  },
};

module.exports = nextConfig;
