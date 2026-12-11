import { AuthButton } from "@/components/auth-button";
import { ThemeSwitcher } from "@/components/theme-switcher";
import Link from "next/link";
import { BookOpen } from "lucide-react";
import { Suspense } from "react";

export default function ProtectedLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <main className="min-h-screen">
      <header className="border-b border-border/70">
        <nav className="mx-auto flex h-16 max-w-6xl items-center justify-between px-6">
          <Link href="/" className="flex items-center gap-3 font-semibold tracking-tight">
            <span className="grid size-9 place-items-center rounded-lg bg-primary text-primary-foreground">
              <BookOpen size={19} />
            </span>
            <span className="text-lg">MangaLight</span>
          </Link>
          <div className="flex items-center gap-4">
            <ThemeSwitcher />
            <Suspense fallback={<span className="text-sm text-muted-foreground">Loading account…</span>}>
              <AuthButton />
            </Suspense>
          </div>
        </nav>
      </header>
      <div className="mx-auto w-full max-w-6xl px-6 py-10">{children}</div>
      <footer className="mx-auto max-w-6xl px-6 py-8 text-xs text-muted-foreground">
        MangaLight workspace
      </footer>
    </main>
  );
}
