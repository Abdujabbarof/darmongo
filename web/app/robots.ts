import type { MetadataRoute } from "next";
import { SITE_URL } from "@/lib/seo";

const PRIVATE = ["/admin", "/profil", "/savat", "/rasmiylashtirish", "/buyurtma"];

export default function robots(): MetadataRoute.Robots {
  return {
    rules: { userAgent: "*", allow: "/", disallow: [...PRIVATE, ...PRIVATE.map((p) => `/ru${p}`)] },
    sitemap: `${SITE_URL}/sitemap.xml`,
  };
}
