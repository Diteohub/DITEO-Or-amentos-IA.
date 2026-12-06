"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { createClient } from "@/lib/supabase/client";

type Membership={company_id:string;role:string;active:boolean};
type Company={id:string;name:string;trade_name:string|null};

export default function DashboardPage(){
  const router=useRouter();
  const [email,setEmail]=useState("");
  const [companies,setCompanies]=useState<Company[]>([]);
  const [memberships,setMemberships]=useState<Membership[]>([]);
  const [loading,setLoading]=useState(true);
  const [error,setError]=useState("");
  useEffect(()=>{(async()=>{
    const supabase=createClient();
    const {data:{user},error:userError}=await supabase.auth.getUser();
    if(userError||!user){router.replace("/login");return;}
    setEmail(user.email??"");
    const {data:memberRows,error:memberError}=await supabase.from("company_members").select("company_id,role,active").eq("user_id",user.id).eq("active",true);
    if(memberError){setError(memberError.message);setLoading(false);return;}
    const rows=(memberRows??[]) as Membership[];setMemberships(rows);
    if(rows.length){
      const {data:companyRows,error:companyError}=await supabase.from("companies").select("id,name,trade_name").in("id",rows.map(x=>x.company_id));
      if(companyError)setError(companyError.message);else setCompanies((companyRows??[]) as Company[]);
    }
    setLoading(false);
  })();},[router]);
  async function signOut(){const supabase=createClient();await supabase.auth.signOut();router.replace("/login");}
  return <main className="shell">
    <header className="topbar"><div className="brand">DITEO<span>.</span></div><div style={{display:"flex",gap:14,alignItems:"center"}}><span className="muted">{email}</span><button className="button secondary" onClick={signOut}>Sair</button></div></header>
    <div className="eyebrow">Área de trabalho</div><h1>Seus escritórios</h1><p className="muted">Selecione uma empresa para acessar seu ambiente de trabalho.</p>
    {loading?<p className="muted">Carregando seus acessos...</p>:error?<div className="notice">{error}</div>:companies.length===0?<section className="panel"><h2>Nenhuma empresa vinculada</h2><p className="muted">Sua conta foi autenticada, mas ainda não possui vínculo ativo com uma empresa. Solicite um convite ao administrador.</p></section>:<section className="grid">{companies.map(company=><article className="panel" key={company.id}><div className="eyebrow">ESCRITÓRIO VIRTUAL</div><h2>{company.trade_name||company.name}</h2><p className="muted">Papel: {memberships.find(m=>m.company_id===company.id)?.role}</p><span className="button secondary" aria-disabled="true">Ambiente em construção</span></article>)}</section>}
    <footer className="footer">Acesso aos dados protegido por políticas de segurança no banco de dados.</footer>
  </main>;
}
