import { useEffect, useState, type ReactNode } from 'react';
import { Link, Navigate, Route, Routes, useLocation, useNavigate } from 'react-router-dom';
import Home from './pages/Home';
import Store from './pages/Store';
import ProductPage from './pages/ProductPage';
import AuthPage from './pages/AuthPage';
import Cart from './pages/Cart';
import Checkout from './pages/Checkout';
import Orders from './pages/Orders';
import { api, type Filters } from './api';
import { useAuth, useCart } from './store';
import './extra.css';
import './theme.css';

function Header() {
  const [q, setQ] = useState('');
  const [platforms, setPlatforms] = useState<Filters['platforms']>([]);
  const navigate = useNavigate();
  const { user, logout } = useAuth();
  const count = useCart((s) => s.items.length);

  // Category links come from the backend, like the store filters.
  useEffect(() => { api<Filters>('/api/filters.php').then((f) => setPlatforms(f.platforms)).catch(() => {}); }, []);

  // Search works from every page: it just navigates to the store with ?q=
  const submit = (e: React.SyntheticEvent) => {
    e.preventDefault();
    navigate(q.trim() ? `/store?q=${encodeURIComponent(q.trim())}` : '/store');
  };

  return (
    <header className="header">
      <div className="container header-inner">
        <Link to="/" className="logo">PIXELMARKET</Link>
        <form className="search" onSubmit={submit}>
          <input value={q} onChange={(e) => setQ(e.target.value)} placeholder="Search games, gift cards..." aria-label="Search" />
        </form>
        <nav className="nav">
          <Link to="/cart">Cart{count > 0 && <span className="count">{count}</span>}</Link>
          {user ? (
            <>
              <Link to="/orders">My orders</Link>
              <button className="link-btn" onClick={() => { logout(); navigate('/'); }}>Sign out ({user.name})</button>
            </>
          ) : (
            <>
              <Link to="/login">Log in</Link>
              <Link to="/register" className="btn small">Register</Link>
            </>
          )}
        </nav>
      </div>
      <div className="subnav">
        <div className="container subnav-inner">
          <Link to="/store">Categories</Link>
          {platforms.map((p) => <Link key={p.slug} to={`/store?platform=${p.slug}`}>{p.name}</Link>)}
          <Link to="/store?sort=price_asc">Cheap games</Link>
        </div>
      </div>
    </header>
  );
}

function Footer() {
  return (
    <footer className="footer">
      <div className="container footer-inner">
        <div>
          <div className="logo">PIXELMARKET</div>
          <p className="muted">A demo marketplace for digital game keys. Payments are simulated, no real money is involved.</p>
        </div>
        <div>
          <h4>Buy</h4>
          <Link to="/store">All offers</Link>
          <Link to="/store?sort=price_asc">Cheap games</Link>
          <Link to="/orders">My orders</Link>
        </div>
        <div>
          <h4>Account</h4>
          <Link to="/login">Log in</Link>
          <Link to="/register">Register</Link>
          <Link to="/cart">Cart</Link>
        </div>
      </div>
      <div className="container footer-bottom muted">Copyright © 2026 PixelMarket. Internship project.</div>
    </footer>
  );
}

// Checkout and order history are only for signed-in users.
function RequireAuth({ children }: { children: ReactNode }) {
  const { user, ready } = useAuth();
  const location = useLocation();
  if (!ready) return <p>Loading...</p>;
  if (!user) return <Navigate to="/login" state={{ from: location.pathname }} replace />;
  return <>{children}</>;
}

export default function App() {
  const load = useAuth((s) => s.load);
  useEffect(() => { load(); }, [load]);

  return (
    <>
      <Header />
      <main className="container page">
        <Routes>
          <Route path="/" element={<Home />} />
          <Route path="/store" element={<Store />} />
          <Route path="/product/:slug" element={<ProductPage />} />
          <Route path="/login" element={<AuthPage mode="login" />} />
          <Route path="/register" element={<AuthPage mode="register" />} />
          <Route path="/cart" element={<Cart />} />
          <Route path="/checkout" element={<RequireAuth><Checkout /></RequireAuth>} />
          <Route path="/orders" element={<RequireAuth><Orders /></RequireAuth>} />
          <Route path="*" element={<p>Page not found.</p>} />
        </Routes>
      </main>
      <Footer />
    </>
  );
}
