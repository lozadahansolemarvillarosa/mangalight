import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Authenticated routes read request cookies and must render per request.
  // Keep Next.js dynamic rendering enabled for the Supabase session boundary.
  cacheComponents: false,
};

export default nextConfig;
