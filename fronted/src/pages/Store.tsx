import { useEffect, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import { api, type Filters, type Product } from '../api';
import ProductCard from '../components/ProductCard';

interface Result { items: Product[]; total: number; page: number; pages: number }

export default function Store() {
  const [params, setParams] = useSearchParams();
  const [filters, setFilters] = useState<Filters | null>(null);
  const [data, setData] = useState<Result | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => { api<Filters>('/api/filters.php').then(setFilters).catch(() => {}); }, []);

  // The URL is the single source of truth, so filters survive refresh and sharing.
  const query = params.toString();
  useEffect(() => {
    setLoading(true);
    api<Result>('/api/products.php?' + query)
      .then(setData)
      .catch(() => setData({ items: [], total: 0, page: 1, pages: 0 }))
      .finally(() => setLoading(false));
  }, [query]);

  const set = (key: string, value: string) => {
    const next = new URLSearchParams(params);
    if (value) next.set(key, value); else next.delete(key);
    if (key !== 'page') next.delete('page');
    setParams(next);
  };
  const page = Number(params.get('page') ?? 1);

  return (
    <div className="store">
      <aside className="filters">
        <h3>Filters</h3>
        <label>Platform
          <select value={params.get('platform') ?? ''} onChange={(e) => set('platform', e.target.value)}>
            <option value="">All</option>
            {filters?.platforms.map((p) => <option key={p.slug} value={p.slug}>{p.name}</option>)}
          </select>
        </label>
        <label>Region
          <select value={params.get('region') ?? ''} onChange={(e) => set('region', e.target.value)}>
            <option value="">All</option>
            {filters?.regions.map((r) => <option key={r.slug} value={r.slug}>{r.name}</option>)}
          </select>
        </label>
        <label>Price (€)
          <div className="range">
            <input type="number" min={0} placeholder={String(Math.floor(filters?.price.min ?? 0))}
              value={params.get('min_price') ?? ''} onChange={(e) => set('min_price', e.target.value)} />
            <input type="number" min={0} placeholder={String(Math.ceil(filters?.price.max ?? 100))}
              value={params.get('max_price') ?? ''} onChange={(e) => set('max_price', e.target.value)} />
          </div>
        </label>
        <button className="btn ghost" onClick={() => setParams(new URLSearchParams())}>Reset</button>
      </aside>

      <section className="results">
        <div className="results-bar">
          <span>
            {params.get('q') ? `Results for "${params.get('q')}" · ` : ''}
            {data ? `${data.total} products` : ''}
          </span>
          <select value={params.get('sort') ?? 'popular'} onChange={(e) => set('sort', e.target.value)}>
            {filters?.sorts.map((s) => <option key={s.value} value={s.value}>{s.label}</option>)}
          </select>
        </div>

        {loading && !data ? <p>Loading...</p> : data && data.items.length === 0 ? (
          <p>No products found. Try another name or reset the filters.</p>
        ) : (
          <div className="grid">{data?.items.map((p) => <ProductCard key={p.id} p={p} />)}</div>
        )}

        {data && data.pages > 1 && (
          <div className="pager">
            <button className="btn ghost" disabled={page <= 1} onClick={() => set('page', String(page - 1))}>Prev</button>
            <span>{page} / {data.pages}</span>
            <button className="btn ghost" disabled={page >= data.pages} onClick={() => set('page', String(page + 1))}>Next</button>
          </div>
        )}
      </section>
    </div>
  );
}
