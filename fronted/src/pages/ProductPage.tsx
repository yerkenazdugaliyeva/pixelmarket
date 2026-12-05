import { useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import { api, money, type Offer, type Product } from '../api';
import { useCart } from '../store';
import Cover from '../components/Cover';

interface Detail { product: Product & { description: string }; offers: Offer[] }

export default function ProductPage() {
  const { slug } = useParams();
  const [data, setData] = useState<Detail | null>(null);
  const [error, setError] = useState(false);
  const { items, add } = useCart();

  useEffect(() => {
    setData(null); setError(false);
    api<Detail>(`/api/product.php?slug=${encodeURIComponent(slug ?? '')}`).then(setData).catch(() => setError(true));
  }, [slug]);

  if (error) return <p>Product not found. <Link to="/store">Back to store</Link></p>;
  if (!data) return <p>Loading...</p>;
  const { product: p, offers } = data;

  return (
    <div className="product">
      <div className="product-head">
        <div className="product-cover"><Cover name={p.name} src={p.cover_url} /></div>
        <div>
          <h1>{p.name}</h1>
          <div className="card-tags">{p.platform} · {p.region} · {p.genre} · ★ {p.rating}</div>
          <p className="desc">{p.description}</p>
          <div className="card-price big">
            <span className="from">From</span> {money(p.price)}
            {p.old_price && <s>{money(p.old_price)}</s>}
          </div>
        </div>
      </div>

      <h2>Offers from {offers.length} sellers</h2>
      <table className="offers">
        <thead><tr><th>Seller</th><th>Rating</th><th>In stock</th><th>Price</th><th /></tr></thead>
        <tbody>
          {offers.map((o, i) => (
            <tr key={o.id}>
              <td>{o.seller} {i === 0 && <span className="pill">Best price</span>}</td>
              <td>★ {o.seller_rating} <small>({o.sales_count.toLocaleString()} sales)</small></td>
              <td>{o.stock > 0 ? o.stock : 'Sold out'}</td>
              <td className="price">{money(o.price)}</td>
              <td>
                <button className="btn" disabled={o.stock === 0 || items.some((c) => c.offer_id === o.id)}
                  onClick={() => add({ offer_id: o.id, slug: p.slug, name: p.name, platform: p.platform, seller: o.seller, price: o.price })}>
                  {items.some((c) => c.offer_id === o.id) ? 'In cart' : 'Add to cart'}
                </button>
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  );
}
