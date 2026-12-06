import Link from "next/link";

export default function Home() {
  return <main className="shell">
    <header className="topbar"><div className="brand">DITEO<span>.</span></div><Link className="button" href="/login">Acessar plataforma</Link></header>
    <section className="hero">
      <div className="eyebrow">Gestão inteligente de negócios</div>
      <h1 style={{fontSize:"clamp(38px,7vw,68px)",lineHeight:1.04,maxWidth:850,margin:"18px 0"}}>Orçamentos, clientes e operações em um só lugar.</h1>
      <p className="muted" style={{fontSize:18,maxWidth:700,lineHeight:1.7}}>Um escritório virtual para cada empresa, com dados isolados, gestão comercial e ferramentas para construir propostas com consistência.</p>
      <div style={{marginTop:28}}><Link className="button" href="/login">Entrar no meu escritório</Link></div>
    </section>
    <section className="grid">
      {[
        ["Escritório virtual","Clientes, fornecedores, catálogo e configurações da sua empresa."],
        ["Orçamentos","Propostas comerciais com histórico e controle de versões."],
        ["Administração central","Operação e inteligência da plataforma sob controle exclusivo da DITEO."]
      ].map(([title,desc])=><article className="panel" key={title}><div className="eyebrow">DITEO ORÇAMENTOS IA</div><h2>{title}</h2><p className="muted">{desc}</p></article>)}
    </section>
    <footer className="footer">DITEO LTDA · Plataforma em desenvolvimento para homologação.</footer>
  </main>;
}
