import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { api, money, type Order } from '../api';

export default function Orders() {
  const [orders, setOrders] = useState<Order[] | null>(null);
  const [copied, setCopied] = useState('');

  useEffect(() => { api<Order[]>('/api/orders.php').then(setOrders).catch(() => setOrders([])); }, []);

  const copy = (key: string) => {
    navigator.clipboard?.writeText(key);
    setCopied(key);
  };

  if (!orders) return <p>Loading...</p>;
  if (!orders.length) return <p>No orders yet. <Link to="/store">Browse the store</Link></p>;
  return (
    <div>
      <h2>My orders</h2>
      {orders.map((o) => (
        <div className="panel" key={o.id}>
          <div className="row">
            <b>Order #{o.id}</b>
            <span className="muted">{new Date(o.created_at.replace(' ', 'T')).toLocaleString()} · {o.status}</span>
            <span className="price">{money(o.total)}</span>
          </div>
          {o.items.map((it, n) => (
            <div className="row" key={n}>
              <div>
                <Link to={`/product/${it.slug}`} className="strong">{it.name}</Link>
                <div className="muted">{it.platform} · sold by {it.seller}</div>
              </div>
              <div className="keybox">
                <code>{it.key_code ?? '—'}</code>
                {it.key_code && <button className="link-btn" onClick={() => copy(it.key_code!)}>{copied === it.key_code ? 'Copied' : 'Copy'}</button>}
              </div>
            </div>
          ))}
        </div>
      ))}
    </div>
  );
}
