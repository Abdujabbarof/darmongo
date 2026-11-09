import type { NextConfig } from "next";
import createNextIntlPlugin from "next-intl/plugin";

const withNextIntl = createNextIntlPlugin("./i18n/request.ts");

// cacheComponents o‘chiq: deyarli har bir sahifa tanlangan filial cookie’siga (dg_branch) bog‘liq,
// shuning uchun sahifalar har so‘rovda serverda yig‘iladi; ochiq ma’lumotnomalar fetch darajasida keshlanadi.
const nextConfig: NextConfig = {
  output: "standalone",
  poweredByHeader: false,
  devIndicators: false,
};

export default withNextIntl(nextConfig);
