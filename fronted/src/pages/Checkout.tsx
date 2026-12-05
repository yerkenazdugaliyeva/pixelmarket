import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { money, post } from '../api';
import { useCart } from '../store';

export default function Checkout() {
  const { items, clear } = useCart();
  const navigate = useNavigate();
  const [card, setCard] = useState('4242 4242 4242 4242');
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);
  const total = items.reduce((sum, i) => sum + i.price, 0);

  if (!items.length) return <p>Your cart is empty. <Link to="/store">Browse the store</Link></p>;

  const pay = async (e: React.SyntheticEvent) => {
    e.preventDefault();
    setError(''); setBusy(true);
    try {
      await post('/api/checkout.php', { offer_ids: items.map((i) => i.offer_id), card_number: card });
      clear();
      navigate('/orders', { replace: true });
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Payment failed');
    } finally {
      setBusy(false);
    }
  };

  return (
    <form className="panel narrow" onSubmit={pay}>
      <h2>Payment</h2>
      <p className="muted">{items.length} item(s) · total <b className="price">{money(total)}</b></p>
      <label className="muted">Card number (test mode, no real money)
        <input value={card} onChange={(e) => setCard(e.target.value)} inputMode="numeric" />
      </label>
      <div className="row-inputs">
        <input placeholder="MM/YY" defaultValue="12/30" />
        <input placeholder="CVC" defaultValue="123" />
      </div>
      {error && <p className="error">{error}</p>}
      <button className="btn" disabled={busy}>{busy ? 'Processing...' : `Pay ${money(total)}`}</button>
    </form>
  );
}
