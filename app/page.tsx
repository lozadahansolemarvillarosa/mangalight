import Link from "next/link";
import { ArrowRight, BookOpen, Bookmark, ChevronRight, Search, ShieldCheck, ShoppingBag, PenLine, Home as HomeIcon } from "lucide-react";
import { createClient } from "@/lib/supabase/server";
import { hasEnvVars } from "@/lib/utils";

type Series = {
  id: string;
  title: string;
  cover_path: string | null;
  genre: string | null;
  synopsis: string | null;
  created_at?: string | null;
};

type Chapter = {
  id: string;
  series_id: string;
  chapter_number: number;
  title: string | null;
  created_at: string;
};

type Product = {
  id: string;
  title: string;
  format: string;
  genre: string | null;
  cover_path: string | null;
  price: number | string;
  digital_price: number | string;
};

function publicCover(supabase: Awaited<ReturnType<typeof createClient>> | null, path: string | null) {
  if (!supabase || !path) return null;
  return supabase.storage.from("manga-covers").getPublicUrl(path).data.publicUrl;
}

function peso(value: number | string | null | undefined) {
  return Number(value || 0).toLocaleString("en-PH", {
    style: "currency",
    currency: "PHP",
    maximumFractionDigits: 2,
  });
}

function genreList(value: string | null) {
  return (value || "").split(/[,|]/).map((item) => item.trim()).filter(Boolean);
}

export default async function Home() {
  const supabase = hasEnvVars ? await createClient() : null;
  let series: Series[] = [];
  let chapters: Chapter[] = [];
  let products: Product[] = [];

  if (supabase) {
    const [seriesResult, chapterResult, productResult] = await Promise.all([
      supabase.from("manga_series")
        .select("id,title,cover_path,genre,synopsis,created_at")
        .eq("publication_status", "published")
        .order("created_at", { ascending: false })
        .limit(12),
      supabase.from("chapters")
        .select("id,series_id,chapter_number,title,created_at")
        .eq("status", "published")
        .order("created_at", { ascending: false })
        .limit(12),
      supabase.from("products")
        .select("id,title,format,genre,cover_path,price,digital_price")
        .eq("status", "active")
        .order("created_at", { ascending: false })
        .limit(6),
    ]);
    series = (seriesResult.data ?? []) as Series[];
    chapters = (chapterResult.data ?? []) as Chapter[];
    products = (productResult.data ?? []) as Product[];
  }

  const featured = series[0];
  const seriesById = new Map(series.map((item) => [item.id, item]));
  const genreSet = new Set<string>();
  for (const item of series) genreList(item.genre).forEach((genre) => genreSet.add(genre));
  for (const item of products) genreList(item.genre).forEach((genre) => genreSet.add(genre));
  const genres = [...genreSet].sort((a, b) => a.localeCompare(b));

  return (
    <div className="loxada-app">
      <a className="skip-link" href="#main-content">Skip to content</a>
      <aside className="sidebar" aria-label="Main navigation">
        <div className="sidebar-head">
          <Link href="/" className="brand" aria-label="Loxada Books home">
            <span className="brand-mark">L</span>
            <span className="brand-name">Loxada<b>Books</b></span>
          </Link>
        </div>
        <nav className="side-nav">
          <div className="side-group">
            <Link className="side-main is-active" href="/"><HomeIcon /><span>Home</span></Link>
          </div>
          <div className="side-group">
            <Link className="side-main" href="/protected"><Bookmark /><span>Library</span></Link>
            <Link className="side-sub" href="/protected">My library</Link>
          </div>
          <div className="side-group">
            <Link className="side-main" href="/catalog"><BookOpen /><span>Titles</span></Link>
            <Link className="side-sub" href="/catalog">Browse titles</Link>
            <Link className="side-sub" href="/catalog">Latest updates</Link>
          </div>
          <div className="side-group">
            <Link className="side-main" href="/protected"><PenLine /><span>Creator studio</span></Link>
          </div>
          <div className="side-group">
            <Link className="side-main" href="/protected"><ShieldCheck /><span>Admin workspace</span></Link>
          </div>
        </nav>
        <div className="side-foot">A home for stories and creators.<br /><b>Loxada Books</b> · MangaLight</div>
      </aside>

      <div className="main-col">
        <header className="topbar">
          <div className="topbar-left">
            <Link href="/" className="topbar-brand brand">
              <span className="brand-mark">L</span><span className="brand-name">Loxada<b>Books</b></span>
            </Link>
            <span className="topbar-context">Discover your next story</span>
          </div>
          <div className="topbar-right">
            <form className="searchbar" action="/catalog">
              <Search aria-hidden="true" />
              <input name="q" type="search" placeholder="Search manga and light novels" aria-label="Search titles" />
            </form>
            <Link href="/catalog" className="cart-link" aria-label="Browse store"><ShoppingBag /></Link>
            <Link href="/auth/login" className="btn-ghost button-sm">Log in</Link>
            <Link href="/auth/sign-up" className="button button-sm hide-sm">Sign up</Link>
          </div>
        </header>

        <main className="wrap" id="main-content">
          {featured ? (
            <section className="banner">
              {publicCover(supabase, featured.cover_path) ? <img className="banner-bg" src={publicCover(supabase, featured.cover_path)!} alt="" /> : null}
              <div className="banner-inner">
                <Link href="/catalog" className="banner-cover">
                  {publicCover(supabase, featured.cover_path) ? <img src={publicCover(supabase, featured.cover_path)!} alt={featured.title + " cover"} /> : <div className="cover-placeholder"><BookOpen /></div>}
                </Link>
                <div className="banner-copy">
                  <span className="eyebrow">FEATURED TITLE</span>
                  <h1>{featured.title}</h1>
                  <div className="banner-tags">{genreList(featured.genre).slice(0, 4).map((genre) => <span className="tag" key={genre}>{genre}</span>)}</div>
                  <p className="banner-syn">{featured.synopsis || "Discover a new story from the Loxada Books collection."}</p>
                  <div className="banner-actions">
                    <Link href="/catalog" className="button">Explore title <ArrowRight size={16} /></Link>
                    <Link href="/catalog" className="btn-ghost">Browse catalog</Link>
                  </div>
                </div>
              </div>
            </section>
          ) : (
            <section className="banner banner-empty">
              <div className="banner-inner">
                <div className="banner-cover banner-monogram"><BookOpen size={54} /></div>
                <div className="banner-copy">
                  <span className="eyebrow">WELCOME TO LOXADA BOOKS</span>
                  <h1>Stories worth turning the page for.</h1>
                  <p className="banner-syn">Discover manga and light novels, follow your favorite series, and support independent creators.</p>
                  <div className="banner-actions"><Link href="/catalog" className="button">Browse titles <ArrowRight size={16} /></Link><Link href="/auth/sign-up" className="btn-ghost">Join the community</Link></div>
                </div>
              </div>
            </section>
          )}

          <div className="sectionhead"><h2>Latest Updates</h2><Link href="/catalog">View catalog <ChevronRight size={16} /></Link></div>
          {chapters.length ? (
            <div className="updates-grid">
              {[0, 1, 2].map((column) => (
                <div className="updates-col" key={column}>
                  {chapters.slice(column * 4, column * 4 + 4).map((chapter) => {
                    const parent = seriesById.get(chapter.series_id);
                    return (
                      <Link className="update-row" href="/catalog" key={chapter.id}>
                        <div className="update-thumb">
                          {parent && publicCover(supabase, parent.cover_path) ? <img src={publicCover(supabase, parent.cover_path)!} alt="" /> : <BookOpen />}
                        </div>
                        <div className="update-body"><strong>{parent?.title || "Manga series"}</strong><span>Chapter {chapter.chapter_number}{chapter.title ? " · " + chapter.title : ""}</span><small>Recently published</small></div>
                        <span className="update-time">{new Date(chapter.created_at).toLocaleDateString("en-PH", { month: "short", day: "numeric" })}</span>
                      </Link>
                    );
                  })}
                </div>
              ))}
            </div>
          ) : (
            <div className="empty-state"><BookOpen size={28} /><p>No chapters have been published yet.</p><span>New chapter updates will appear here.</span></div>
          )}

          {series.length > 0 ? (
            <>
              <div className="sectionhead"><h2>Recently Added</h2><Link href="/catalog">Browse all <ChevronRight size={16} /></Link></div>
              <div className="cover-row">
                {series.map((item) => {
                  const cover = publicCover(supabase, item.cover_path);
                  return (
                    <Link className="title-card" href="/catalog" key={item.id}>
                      <div className="cover">{cover ? <img src={cover} alt={item.title + " cover"} loading="lazy" /> : <div className="cover-placeholder"><BookOpen /></div>}</div>
                      <h3>{item.title}</h3><p>{genreList(item.genre).slice(0, 2).join(" · ") || "Manga & light novels"}</p>
                    </Link>
                  );
                })}
              </div>
            </>
          ) : null}

          {genres.length ? (
            <>
              <div className="sectionhead"><h2>Browse by genre</h2></div>
              <div className="genre-chips">{genres.map((genre) => <Link className="tag" href={"/catalog?genre=" + encodeURIComponent(genre)} key={genre}>{genre}</Link>)}</div>
            </>
          ) : null}

          {products.length ? (
            <>
              <div className="sectionhead"><h2>From the Store</h2><Link href="/catalog">Browse all <ChevronRight size={16} /></Link></div>
              <div className="cover-grid">
                {products.map((product) => {
                  const cover = publicCover(supabase, product.cover_path);
                  return (
                    <Link className="title-card" href="/catalog" key={product.id}>
                      <div className="cover">{cover ? <img src={cover} alt={product.title + " cover"} loading="lazy" /> : <div className="cover-placeholder"><BookOpen /></div>}<span className="fmt-badge">{product.format}</span><span className="price-badge">{peso(product.price)}</span></div>
                      <h3>{product.title}</h3><p>{product.genre || "Loxada Books edition"}</p>
                    </Link>
                  );
                })}
              </div>
            </>
          ) : null}

          <section className="join-card card">
            <div><h2>Join the Loxada community</h2><p>Create a free account to build your library, discover new releases, and connect with creators.</p></div>
            <Link href="/auth/sign-up" className="button">Create account <ArrowRight size={16} /></Link>
          </section>
        </main>
        <footer className="site-footer"><span>© {new Date().getFullYear()} Loxada Books</span><span>Powered by MangaLight · Stories for everyone.</span></footer>
      </div>
    </div>
  );
}
