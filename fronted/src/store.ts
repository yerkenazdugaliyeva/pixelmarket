import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import { api, post, type User } from './api';

export interface CartItem {
  offer_id: number;
  slug: string;
  name: string;
  platform: string;
  seller: string;
  price: number;
}

interface CartState {
  items: CartItem[];
  add: (item: CartItem) => void;
  remove: (offerId: number) => void;
  clear: () => void;
}

// One key per offer, so each offer can be in the cart once. Cart survives refresh.
export const useCart = create<CartState>()(
  persist(
    (set) => ({
      items: [],
      add: (item) => set((s) => (s.items.some((i) => i.offer_id === item.offer_id) ? s : { items: [...s.items, item] })),
      remove: (offerId) => set((s) => ({ items: s.items.filter((i) => i.offer_id !== offerId) })),
      clear: () => set({ items: [] }),
    }),
    { name: 'pixelmarket-cart' },
  ),
);

interface AuthState {
  user: User | null;
  ready: boolean;
  load: () => Promise<void>;
  setUser: (u: User | null) => void;
  logout: () => Promise<void>;
}

export const useAuth = create<AuthState>()((set) => ({
  user: null,
  ready: false,
  load: async () => {
    try {
      const r = await api<{ user: User | null }>('/api/auth/me.php');
      set({ user: r.user, ready: true });
    } catch {
      set({ user: null, ready: true });
    }
  },
  setUser: (user) => set({ user }),
  logout: async () => {
    await post('/api/auth/logout.php', {}).catch(() => {});
    set({ user: null });
  },
}));
