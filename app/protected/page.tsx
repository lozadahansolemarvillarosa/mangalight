import { redirect } from "next/navigation";
import { BookOpen, ChartNoAxesCombined, PenLine, ShoppingBag } from "lucide-react";
import { createClient } from "@/lib/supabase/server";

const modules = [
  {
    icon: BookOpen,
    title: "Manga catalog",
    description: "Titles, series, volumes, chapters, genres, and reader discovery.",
    status: "Foundation pending",
  },
  {
    icon: PenLine,
    title: "Publishing studio",
    description: "Creator submissions, editorial review, and chapter management.",
    status: "Foundation pending",
  },
  {
    icon: ShoppingBag,
    title: "Store and orders",
    description: "Digital editions, physical copies, carts, checkout, and order tracking.",
    status: "Foundation pending",
  },
  {
    icon: ChartNoAxesCombined,
    title: "Analytics",
    description: "Sales, readership, publishing activity, and operational reporting.",
    status: "Foundation pending",
  },
];

export default async function ProtectedPage() {
  const supabase = await createClient();
  const { data, error } = await supabase.auth.getClaims();

  if (error || !data?.claims) {
    redirect("/auth/login");
  }

  return (
    <div className="space-y-10">
      <section>
        <p className="text-sm font-medium text-primary">MangaLight workspace</p>
        <h1 className="mt-2 text-3xl font-bold tracking-tight">Welcome to your workspace</h1>
        <p className="mt-3 max-w-2xl text-sm leading-6 text-muted-foreground">
          The starter demo has been cleared. This is the clean workspace foundation
          where the catalog, reading, publishing, commerce, and analytics modules will be implemented.
        </p>
      </section>

      <section className="grid gap-4 sm:grid-cols-2">
        {modules.map(({ icon: Icon, title, description, status }) => (
          <article key={title} className="rounded-2xl border border-border bg-card p-6">
            <div className="flex items-start justify-between gap-4">
              <span className="grid size-11 place-items-center rounded-xl bg-primary/10 text-primary">
                <Icon size={21} />
              </span>
              <span className="rounded-full bg-muted px-3 py-1 text-xs font-medium text-muted-foreground">
                {status}
              </span>
            </div>
            <h2 className="mt-5 font-semibold">{title}</h2>
            <p className="mt-2 text-sm leading-6 text-muted-foreground">{description}</p>
          </article>
        ))}
      </section>

      <section className="rounded-2xl border border-dashed border-border bg-muted/20 p-6">
        <h2 className="font-semibold">Clean implementation baseline</h2>
        <p className="mt-2 text-sm leading-6 text-muted-foreground">
          Authentication remains enabled. No application schema or demo records have
          been added to Supabase. The next step is to define the production data model
          and implement each module against it.
        </p>
      </section>
    </div>
  );
}
