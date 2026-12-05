import { Link } from 'react-router-dom';
import { money, type Product } from '../api';
import Cover from './Cover';

export default function ProductCard({ p }: { p: Product }) {
  return (
    <Link to={`/product/${p.slug}`} className="card">
      <div className="card-cover">
        <Cover name={p.name} src={p.cover_url} />
        {p.discount_percent > 0 && <span className="badge">-{p.discount_percent}%</span>}
      </div>
      <div className="card-body">
        <div className="card-tags">{p.platform} · {p.region}</div>
        <div className="card-title">{p.name}</div>
        <div className="card-price">
          <span className="from">From</span> {money(p.price)}
          {p.old_price && <s>{money(p.old_price)}</s>}
        </div>
      </div>
    </Link>
  );
}
