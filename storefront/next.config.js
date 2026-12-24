/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  output: 'standalone',
  images: {
    remotePatterns: [
      {
        hostname: 'api.yas.local',
      },
      {
        protocol: 'https',
        hostname: 'api.emirhanari.com',
      },
    ],
  },
};

module.exports = nextConfig;
