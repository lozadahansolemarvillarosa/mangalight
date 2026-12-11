import Link from "next/link";
import { BookOpen, Search } from "lucide-react";
import { createClient } from "@/lib/supabase/server";
import { hasEnvVars } from "@/lib/utils";

function peso(value: number | string) {
  return Number(value || 0).toLocaleString("en-PH", {
    style: "currency",
    currency: "PHP",
    maximumFractionDigits: 2,
  });
}

export default async function CatalogPage() {
  let products: Array<{
    id: string;
    title: string;
    slug: string | null;
    author: string | null;
    format: string;
    genre: string | null;
    synopsis: string | null;
    cover_path: string | null;
    price: number;
    digital_price: number;
  }> = [];
  let message = "";

  if (!hasEnvVars) {
    message = "Connect the Supabase project to load the live catalog.";
  } else {
    const supabase = await createClient();
    const { data, error } = await supabase
      .from("products")
      .select("id,title,slug,author,format,genre,synopsis,cover_path,price,digital_price")
      .eq("status", "active")
      .order("created_at", { ascending: false });

    if (error) message = "The catalog could not be loaded. Check the database connection and policies.";
    else products = data ?? [];
  }

  const supabase = hasEnvVars ? await createClient() : null;

  return (
    <main className="min-h-screen bg-background">
      <header className="border-b border-border/70">
        <nav className="mx-auto flex h-20 max-w-6xl items-center justify-between px-6">
          <Link href="/" className="flex items-center gap-3 font-semibold tracking-tight">
            <span className="grid size-10 place-items-center rounded-xl bg-primary text-primary-foreground"><BookOpen size={21} /></span>
            <span className="text-xl">MangaLight</span>
          </Link>
          <div className="flex items-center gap-3 text-sm">
            <Link href="/" className="rounded-lg px-3 py-2 text-muted-foreground hover:bg-muted">Home</Link>
            <Link href="/auth/login" className="rounded-lg bg-primary px-4 py-2.5 font-semibold text-primary-foreground">Sign in</Link>
          </div>
        </nav>
      </header>

      <section className="mx-auto max-w-6xl px-6 py-14">
        <div className="flex flex-col justify-between gap-5 sm:flex-row sm:items-end">
          <div>
            <p className="text-sm font-semibold uppercase tracking-[0.18em] text-primary">Discover stories</p>
            <h1 className="mt-3 text-4xl font-bold tracking-tight">Manga and light novels</h1>
            <p className="mt-3 max-w-2xl text-sm leading-6 text-muted-foreground">Browse published titles from the MangaLight catalog.</p>
          </div>
          <div className="inline-flex items-center gap-2 rounded-xl border border-border bg-card px-4 py-3 text-sm text-muted-foreground"><Search size={16} /> Live catalog</div>
        </div>

        {message ? (
          <div className="mt-10 rounded-2xl border border-dashed border-border bg-muted/20 p-8 text-sm text-muted-foreground">{message}</div>
        ) : products.length === 0 ? (
          <div className="mt-10 rounded-2xl border border-dashed border-border bg-muted/20 p-10 text-center">
            <BookOpen className="mx-auto text-primary" size={28} />
            <h2 className="mt-4 text-lg font-semibold">The shelves are ready</h2>
            <p className="mx-auto mt-2 max-w-md text-sm leading-6 text-muted-foreground">No published titles yet. Once an administrator publishes a manga or light novel, it will appear here.</p>
          </div>
        ) : (
          <div className="mt-10 grid gap-5 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
            {products.map((product) => {
              const coverUrl = product.cover_path && supabase
                ? supabase.storage.from("manga-covers").getPublicUrl(product.cover_path).data.publicUrl
                : null;
              return (
                <article key={product.id} className="overflow-hidden rounded-2xl border border-border bg-card transition hover:-translate-y-0.5 hover:shadow-lg">
                  <div className="aspect-[3/4] bg-muted/70">
                    {coverUrl ? <img src={coverUrl} alt={product.title} className="h-full w-full object-cover" /> : <div className="grid h-full place-items-center text-muted-foreground"><BookOpen size={36} /></div>}
                  </div>
                  <div className="space-y-3 p-4">
                    <div className="flex flex-wrap gap-2 text-[11px] font-semibold uppercase tracking-wide text-muted-foreground"><span>{product.format}</span>{product.genre ? <span>· {product.genre}</span> : null}</div>
                    <h2 className="line-clamp-2 font-semibold">{product.title}</h2>
                    <p className="line-clamp-2 min-h-10 text-xs leading-5 text-muted-foreground">{product.synopsis || "A new story is waiting to be discovered."}</p>
                    <div className="flex items-center justify-between border-t border-border pt-3 text-sm">
                      <span className="font-semibold">{peso(product.price)}</span>
                      <span className="text-xs text-muted-foreground">Digital {peso(product.digital_price)}</span>
                    </div>
                  </div>
                </article>
              );
            })}
          </div>
        )}
      </section>
    </main>
  );
}
