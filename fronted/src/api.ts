// Single place that knows where the backend lives.
export const API_BASE: string =
  import.meta.env.VITE_API_URL ?? 'http://localhost/pixelmarket/backend';

export async function api<T>(path: string): Promise<T> {
  const res = await fetch(API_BASE + path, { credentials: 'include' });
  if (!res.ok) throw new Error(`Request failed: ${res.status}`);
  return res.json() as Promise<T>;
}

export interface Product {
  id: number;
  name: string;
  slug: string;
  cover_url: string | null;
  genre: string;
  rating: number;
  release_year: number;
  platform: string;
  platform_slug: string;
  region: string;
  region_slug: string;
  price: number;
  old_price: number | null;
  discount_percent: number;
  offers_count: number;
}

export interface Offer {
  id: number;
  price: number;
  old_price: number | null;
  seller_id: number;
  seller: string;
  seller_rating: number;
  sales_count: number;
  stock: number;
}

export interface Banner {
  id: number;
  title: string;
  subtitle: string | null;
  image_url: string | null;
  link_url: string;
}

export interface HomeBlock {
  slug: string;
  title: string;
  type: 'banner' | 'product_row';
  endpoint: string;
}

export interface Filters {
  platforms: { name: string; slug: string }[];
  regions: { name: string; slug: string }[];
  price: { min: number; max: number };
  sorts: { value: string; label: string }[];
}

export const money = (n: number) => `€${n.toFixed(2)}`;

export async function post<T>(path: string, body: unknown): Promise<T> {
  const res = await fetch(API_BASE + path, {
    method: 'POST',
    credentials: 'include',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  const data = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error((data as { error?: string }).error ?? `Request failed: ${res.status}`);
  return data as T;
}

export interface User { id: number; name: string; email: string }

export interface Order {
  id: number;
  total: number;
  status: string;
  payment_method: string;
  created_at: string;
  items: { name: string; slug: string; platform: string; seller: string; unit_price: number; key_code: string | null }[];
}
