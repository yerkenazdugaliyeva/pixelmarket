import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { api, type Banner, type HomeBlock, type Product } from '../api';
import ProductCard from '../components/ProductCard';

// Backend endpoints look like "/api/home/deals.php"; strip the leading "/".
const path = (endpoint: string) => '/' + endpoint.replace(/^\//, '');

function BannerBlock({ endpoint }: { endpoint: string }) {
  const [items, setItems] = useState<Banner[]>([]);
  const [i, setI] = useState(0);
  useEffect(() => { api<Banner[]>(path(endpoint)).then(setItems).catch(() => {}); }, [endpoint]);
  useEffect(() => {
    if (items.length < 2) return;
    const t = setInterval(() => setI((x) => (x + 1) % items.length), 5000);
    return () => clearInterval(t);
  }, [items]);
  const b = items[i];
  if (!b) return null;
  return (
    <Link to={b.link_url} className="banner">
      {b.image_url && (
        <img key={b.id} className="banner-img" src={b.image_url} alt=""
          onError={(e) => { e.currentTarget.style.display = 'none'; }} />
      )}
      <div className="banner-text">
        <h2>{b.title}</h2>
        {b.subtitle && <p>{b.subtitle}</p>}
        <span className="btn">Shop now</span>
      </div>
      <div className="dots">
        {items.map((x, n) => <i key={x.id} className={n === i ? 'on' : ''} />)}
      </div>
    </Link>
  );
}

// Where each block's "Show all" link leads in the store.
const SHOW_ALL: Record<string, string> = {
  bestsellers: '/store?sort=popular',
  deals: '/store?sort=price_asc',
  new: '/store?sort=newest',
};

function ProductRowBlock({ block }: { block: HomeBlock }) {
  const [items, setItems] = useState<Product[]>([]);
  useEffect(() => { api<Product[]>(path(block.endpoint)).then(setItems).catch(() => {}); }, [block.endpoint]);
  if (!items.length) return null;
  return (
    <section className="block">
      <div className="block-head">
        <h2>{block.title}</h2>
        <Link to={SHOW_ALL[block.slug] ?? '/store'}>Show all</Link>
      </div>
      <div className="grid">{items.map((p) => <ProductCard key={p.id} p={p} />)}</div>
    </section>
  );
}

export default function Home() {
  const [blocks, setBlocks] = useState<HomeBlock[] | null>(null);
  const [error, setError] = useState(false);
  useEffect(() => { api<HomeBlock[]>('/api/home/blocks.php').then(setBlocks).catch(() => setError(true)); }, []);

  if (error) return <p>Could not load the homepage. Is the backend running?</p>;
  if (!blocks) return <p>Loading...</p>;
  return (
    <>
      {blocks.map((b) =>
        b.type === 'banner'
          ? <BannerBlock key={b.slug} endpoint={b.endpoint} />
          : <ProductRowBlock key={b.slug} block={b} />,
      )}
    </>
  );
}
