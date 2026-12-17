import { useEffect, useState } from 'react';
import { TABS } from './tabs/registry';

export default function App() {
  const [id, setId] = useState(() => decodeURIComponent(location.hash.slice(1)) || TABS[0].id);
  useEffect(() => {
    history.replaceState(null, '', '#' + id);
  }, [id]);
  const tab = TABS.find((t) => t.id === id) ?? TABS[0];
  const Comp = tab.Comp;
  return (
    <div className="app">
      <header className="top">
        <h1>1.2 Equalities, Inequalities, Arithmetic &amp; Absolute Value</h1>
        <span className="sub">Polyanin &amp; Manzhirov, Handbook of Mathematics · one tested solver, ten ways to see it</span>
      </header>
      <nav className="tabs" role="tablist" aria-label="Designs">
        {TABS.map((t) => (
          <button key={t.id} role="tab" aria-selected={t.id === tab.id} className={t.id === tab.id ? 'on' : ''} onClick={() => setId(t.id)} title={t.blurb}>
            {t.title}
            {!t.Comp && <i> · soon</i>}
          </button>
        ))}
      </nav>
      <main className="stage">
        {Comp ? <Comp /> : <div className="soon"><h2>{tab.title}</h2><p>{tab.blurb}</p><p>Queued: built after the tabs before it, on the same solver.</p></div>}
      </main>
    </div>
  );
}
