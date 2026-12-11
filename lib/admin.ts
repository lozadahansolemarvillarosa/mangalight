import { createClient } from "@/lib/supabase/server";
export async function getAdminContext() {
 const supabase=await createClient();
 const {data:{user},error}=await supabase.auth.getUser();
 if(error||!user)return null;
 const {data:profile}=await supabase.from("profiles").select("id,display_name,email,role,status").eq("id",user.id).maybeSingle();
 if(!profile||profile.status!=="active"||profile.role!=="admin")return null;
 return {supabase,user,profile};
}
