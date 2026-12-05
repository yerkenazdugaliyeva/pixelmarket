import { Link, useNavigate } from 'react-router-dom';
import { money } from '../api';
import { useCart } from '../store';

export default function Cart() {
  const { items, remove } = useCart();
  const navigate = useNavigate();
  const total = items.reduce((sum, i) => sum + i.price, 0);

  if (!items.length) return <p>Your cart is empty. <Link to="/store">Browse the store</Link></p>;
  return (
    <div className="panel">
      <h2>Cart</h2>
      {items.map((i) => (
        <div className="row" key={i.offer_id}>
          <div>
            <Link to={`/product/${i.slug}`} className="strong">{i.name}</Link>
            <div className="muted">{i.platform} · sold by {i.seller}</div>
          </div>
          <div className="row-right">
            <span className="price">{money(i.price)}</span>
            <button className="link-btn" onClick={() => remove(i.offer_id)}>Remove</button>
          </div>
        </div>
      ))}
      <div className="row total"><span>Total</span><span className="price">{money(total)}</span></div>
      {/* Checkout is protected: guests are sent to sign in first, then back here. */}
      <button className="btn" onClick={() => navigate('/checkout')}>Checkout</button>
    </div>
  );
}
