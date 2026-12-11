import Link from "next/link";
import { ArrowUpRight, BookOpen, LibraryBig, ShieldCheck } from "lucide-react";

const foundations = [
  {
    icon: BookOpen,
    title: "Read and discover",
    description: "A focused home for manga and light novels, with digital reading at its core.",
  },
  {
    icon: LibraryBig,
    title: "Publish and manage",
    description: "Tools for creators and administrators to organize titles, volumes, and chapters.",
  },
  {
    icon: ShieldCheck,
    title: "Built with care",
    description: "Account access is powered by Supabase authentication and protected routes.",
  },
];

export default function Home() {
  return (
    <main className="min-h-screen overflow-hidden">
      <header className="border-b border-border/70">
        <nav className="mx-auto flex h-20 max-w-6xl items-center justify-between px-6">
          <Link href="/" className="flex items-center gap-3 font-semibold tracking-tight">
            <span className="grid size-10 place-items-center rounded-xl bg-primary text-primary-foreground">
              <BookOpen size={21} />
            </span>
            <span className="text-xl">MangaLight</span>
          </Link>
          <div className="flex items-center gap-3">
            <Link href="/catalog" className="rounded-lg px-4 py-2 text-sm font-medium text-muted-foreground transition hover:bg-muted hover:text-foreground">
              Browse catalog
            </Link>
            <Link href="/auth/login" className="rounded-lg px-4 py-2 text-sm font-medium text-muted-foreground transition hover:bg-muted hover:text-foreground">
              Sign in
            </Link>
            <Link href="/auth/sign-up" className="rounded-lg bg-primary px-4 py-2.5 text-sm font-semibold text-primary-foreground transition hover:opacity-90">
              Create account
            </Link>
          </div>
        </nav>
      </header>

      <section className="relative mx-auto grid min-h-[640px] max-w-6xl items-center gap-14 px-6 py-24 lg:grid-cols-[1.15fr_0.85fr]">
        <div className="pointer-events-none absolute -left-40 top-20 size-[420px] rounded-full bg-primary/5 blur-3xl" />
        <div className="relative">
          <span className="inline-flex items-center gap-2 rounded-full border border-border bg-card px-3 py-1.5 text-xs font-semibold uppercase tracking-[0.18em] text-muted-foreground">
            The MangaLight platform
          </span>
          <h1 className="mt-8 max-w-3xl text-5xl font-bold leading-[1.08] tracking-tight sm:text-6xl">
            Stories worth
            <span className="block text-primary">turning the page for.</span>
          </h1>
          <p className="mt-7 max-w-xl text-lg leading-8 text-muted-foreground">
            A home for manga readers, independent creators, and publishers.
            MangaLight is being prepared for a complete reading and publishing experience.
          </p>
          <div className="mt-10 flex flex-wrap items-center gap-4">
            <Link href="/auth/sign-up" className="inline-flex items-center gap-2 rounded-xl bg-primary px-6 py-3.5 text-sm font-semibold text-primary-foreground shadow-sm transition hover:opacity-90">
              Get started <ArrowUpRight size={17} />
            </Link>
            <Link href="/catalog" className="rounded-xl border border-border bg-card px-6 py-3.5 text-sm font-semibold transition hover:bg-muted">
              Browse the catalog
            </Link>
          </div>
          <p className="mt-8 text-xs text-muted-foreground">
            A fresh foundation for the next chapter of MangaLight.
          </p>
        </div>

        <div className="relative mx-auto w-full max-w-md">
          <div className="absolute -inset-5 rounded-[2rem] bg-primary/5 blur-2xl" />
          <div className="relative rounded-[2rem] border border-border bg-card p-5 shadow-xl shadow-black/5">
            <div className="flex items-center justify-between border-b border-border pb-4">
              <div>
                <p className="text-xs font-semibold uppercase tracking-[0.2em] text-muted-foreground">Workspace preview</p>
                <p className="mt-1 text-lg font-semibold">Your story hub</p>
              </div>
              <span className="rounded-full bg-muted px-3 py-1 text-xs font-medium text-muted-foreground">Preparing</span>
            </div>
            <div className="mt-5 grid grid-cols-2 gap-3">
              <div className="rounded-2xl bg-muted/70 p-5">
                <BookOpen className="text-primary" size={22} />
                <p className="mt-8 text-sm font-semibold">Reader</p>
                <p className="mt-1 text-xs text-muted-foreground">Discover and read</p>
              </div>
              <div className="rounded-2xl bg-muted/70 p-5">
                <LibraryBig className="text-primary" size={22} />
                <p className="mt-8 text-sm font-semibold">Library</p>
                <p className="mt-1 text-xs text-muted-foreground">Your collections</p>
              </div>
              <div className="col-span-2 rounded-2xl border border-dashed border-border p-5">
                <div className="flex items-center justify-between">
                  <div>
                    <p className="text-sm font-semibold">Creator workspace</p>
                    <p className="mt-1 text-xs text-muted-foreground">Publishing tools will live here.</p>
                  </div>
                  <ArrowUpRight className="text-muted-foreground" size={18} />
                </div>
              </div>
            </div>
            <div className="mt-5 flex items-center gap-3 rounded-xl bg-primary/5 p-4">
              <span className="size-2 rounded-full bg-primary" />
              <p className="text-xs text-muted-foreground">Connected foundation · Next.js + Supabase</p>
            </div>
          </div>
        </div>
      </section>

      <section className="border-y border-border/70 bg-muted/30">
        <div className="mx-auto grid max-w-6xl gap-8 px-6 py-14 md:grid-cols-3">
          {foundations.map(({ icon: Icon, title, description }) => (
            <div key={title} className="flex gap-4">
              <span className="grid size-11 shrink-0 place-items-center rounded-xl border border-border bg-card text-primary">
                <Icon size={21} />
              </span>
              <div>
                <h2 className="font-semibold">{title}</h2>
                <p className="mt-2 text-sm leading-6 text-muted-foreground">{description}</p>
              </div>
            </div>
          ))}
        </div>
      </section>

      <footer className="mx-auto flex max-w-6xl flex-col gap-2 px-6 py-8 text-xs text-muted-foreground sm:flex-row sm:items-center sm:justify-between">
        <span>© MangaLight</span>
        <span>Made for stories and the people who create them.</span>
      </footer>
    </main>
  );
}
