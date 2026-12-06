"use client";

import { FormEvent, useState } from "react";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";

export default function LoginPage() {
  const router = useRouter();
  const [email,setEmail]=useState("");
  const [password,setPassword]=useState("");
  const [busy,setBusy]=useState(false);
  const [error,setError]=useState("");
  async function submit(event: FormEvent) {
    event.preventDefault(); setBusy(true); setError("");
    try {
      const supabase=createClient();
      const {error}=await supabase.auth.signInWithPassword({email,password});
      if(error) throw error;
      router.replace("/dashboard"); router.refresh();
    } catch(e) { setError(e instanceof Error ? e.message : "Não foi possível entrar."); }
    finally { setBusy(false); }
  }
  return <main className="shell" style={{maxWidth:560}}>
    <header className="topbar"><Link className="brand" href="/">DITEO<span>.</span></Link><span className="muted">Área segura</span></header>
    <section className="panel">
      <div className="eyebrow">Acesso à plataforma</div><h1>Entrar no escritório</h1>
      <p className="muted">Use o e-mail e a senha cadastrados na plataforma.</p>
      <form onSubmit={submit}>
        <label className="field">E-mail<input type="email" autoComplete="email" required value={email} onChange={e=>setEmail(e.target.value)}/></label>
        <label className="field">Senha<input type="password" autoComplete="current-password" required value={password} onChange={e=>setPassword(e.target.value)}/></label>
        {error&&<p className="error" role="alert">{error}</p>}
        <button className="button" disabled={busy} style={{width:"100%",marginTop:8}}>{busy?"Validando...":"Entrar"}</button>
      </form>
    </section>
    <p className="muted" style={{fontSize:13,marginTop:18}}>O cadastro público e a recuperação de senha serão habilitados após a configuração do projeto Supabase.</p>
  </main>;
}
