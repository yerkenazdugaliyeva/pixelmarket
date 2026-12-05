import { useState } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { post, type User } from '../api';
import { useAuth } from '../store';

export default function AuthPage({ mode }: { mode: 'login' | 'register' }) {
  const [name, setName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);
  const setUser = useAuth((s) => s.setUser);
  const navigate = useNavigate();
  const from = (useLocation().state as { from?: string } | null)?.from ?? '/';
  const isLogin = mode === 'login';

  const submit = async (e: React.SyntheticEvent) => {
    e.preventDefault();
    setError(''); setBusy(true);
    try {
      const r = await post<{ user: User }>(isLogin ? '/api/auth/login.php' : '/api/auth/register.php',
        isLogin ? { email, password } : { name, email, password });
      setUser(r.user);
      navigate(from, { replace: true });
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Something went wrong');
    } finally {
      setBusy(false);
    }
  };

  return (
    <form className="panel narrow" onSubmit={submit}>
      <h2>{isLogin ? 'Sign in' : 'Create account'}</h2>
      {!isLogin && <input placeholder="Name" value={name} onChange={(e) => setName(e.target.value)} required />}
      <input type="email" placeholder="Email" value={email} onChange={(e) => setEmail(e.target.value)} required />
      <input type="password" placeholder="Password (min 6 characters)" value={password} onChange={(e) => setPassword(e.target.value)} required />
      {error && <p className="error">{error}</p>}
      <button className="btn" disabled={busy}>{isLogin ? 'Sign in' : 'Sign up'}</button>
      <p className="muted">
        {isLogin ? <>No account? <Link to="/register" state={{ from }}>Create one</Link></>
                 : <>Already registered? <Link to="/login" state={{ from }}>Sign in</Link></>}
      </p>
    </form>
  );
}
