"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";

type Directory={companies?:unknown[];customers?:unknown[];suppliers?:unknown[];quotes?:unknown[]};

export default function PlatformAdminPage(){
  const router=useRouter();
  const [data,setData]=useState<Directory|null>(null);
  const [busy,setBusy]=useState(true);
  const [error,setError]=useState("");
  useEffect(()=>{(async()=>{
    const supabase=createClient();
    const {data:{user}}=await supabase.auth.getUser();
    if(!user){router.replace("/login");return;}
    const {data:admin,error:adminError}=await supabase.rpc("is_platform_admin");
    if(adminError||admin!==true){setError("Esta conta não possui autorização de administração central DITEO.");setBusy(false);return;}
    const {data:directory,error:directoryError}=await supabase.rpc("platform_admin_directory");
    if(directoryError)setError(directoryError.message);else setData(directory as Directory);
    setBusy(false);
  })();},[router]);
  const counts=[["Empresas",data?.companies],["Clientes",data?.customers],["Fornecedores",data?.suppliers],["Orçamentos",data?.quotes]];
  return <main className="shell">
    <header className="topbar"><div className="brand">DITEO<span>.</span> <span style={{color:"var(--muted)",fontSize:12,letterSpacing:0}}>ADMINISTRAÇÃO CENTRAL</span></div><button className="button secondary" onClick={()=>router.push("/dashboard")}>Voltar</button></header>
    <div className="eyebrow">Painel reservado</div><h1>Administração da plataforma</h1>
    <p className="muted">Diretórios globais e inteligência operacional da rede DITEO.</p>
    {busy?<p className="muted">Validando autorização...</p>:error?<div className="notice">{error}</div>:<><section className="grid">{counts.map(([label,items])=><article className="panel" key={label as string}><div className="muted">{label as string}</div><div className="stat">{Array.isArray(items)?items.length:"—"}</div></article>)}</section><section className="panel"><h2>Diretório central</h2><p className="muted">A consulta foi autorizada pelo banco. A apresentação detalhada, filtros e auditoria de visualizações/exportações ainda serão implementados.</p></section></>}
  </main>;
}
