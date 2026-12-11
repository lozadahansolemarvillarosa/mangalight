import {redirect} from "next/navigation";
import {createClient} from "@/lib/supabase/server";
export default async function ProtectedPage(){const s=await createClient();const {data:{user}}=await s.auth.getUser();if(!user)redirect("/auth/login");const {data:p}=await s.from("profiles").select("role,status").eq("id",user.id).maybeSingle();if(p?.status!=="active")redirect("/auth/login");if(p.role==="admin")redirect("/admin");if(p.role==="author")redirect("/publishing");redirect("/library");}
