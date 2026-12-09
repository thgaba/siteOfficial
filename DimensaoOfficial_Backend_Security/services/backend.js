// Adapter for a Supabase JS v2 client supplied by the future production entrypoint.
export function backend(client, redirectUrl) {
 return {
 login:()=>client.auth.signInWithOAuth({provider:'twitch',options:{redirectTo:redirectUrl}}),
 logout:()=>client.auth.signOut(),
 session:()=>client.auth.getSession(),
 publications:()=>client.from('publications').select('*').order('created_at',{ascending:false}),
 publish:(kind,payload)=>client.from('publications').insert({kind,payload}).select().single(),
 remove:id=>client.from('publications').delete().eq('id',id),
 subscribe:(callback)=>{const channel=client.channel('publications').on('postgres_changes',{event:'*',schema:'public',table:'publications'},callback).subscribe();return ()=>client.removeChannel(channel)},
 messages:group=>client.from('messages').select('*').eq('group_id',group).order('created_at').limit(100),
 send:(group,body)=>client.from('messages').insert({group_id:group,body})
 };
}
