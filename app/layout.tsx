import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "DITEO Orçamentos IA",
  description: "Plataforma de gestão e orçamentos empresariais DITEO."
};

export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  return <html lang="pt-BR"><body>{children}</body></html>;
}
