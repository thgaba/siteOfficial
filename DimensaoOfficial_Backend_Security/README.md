# Dimensão Hadouken DimensãoOfficial

## Publicação de demonstração
Crie um repositório público `siteOfficial` na conta desejada. Envie o conteúdo deste ZIP (não o ZIP em si). Em Settings > Pages, selecione Deploy from a branch, main, / (root). A página raiz redireciona para B&G/. URL proposta: https://dimensaohadouken.github.io/siteOfficial/B&G/ (depende da conta).

## Atualizações
Edite B&G/index.html e faça commit. assets/themes.css contém os ajustes DimensãoOfficial e assets/themes.js contém os ícones temáticos. Não inclua segredos no GitHub.

## Antes de lançar para usuários reais
O HTML herdado é uma demonstração local: login ADM demo, dados localStorage e permissões client-side NÃO são segurança. Não use dados pessoais reais. Implementar autenticação Twitch via backend, autorização por RLS, storage, realtime, moderação, denúncias e bloqueios, convites privados e chamadas WebRTC com sinalização autenticada. Sorteios sincronizados precisam de resultado e horário autoritativos no servidor. Configurar links sociais oficiais, termos e privacidade reais. Testar todos os temas, dispositivos e fluxos. GitHub Pages hospeda apenas frontend.


A página B&G/index.html é autocontida. O CSS de correção final está identificado por official-component-fixes. Não duplicar os estilos externos no HTML. Antes de produção, substituir ADM Demo e localStorage por autenticação e autorização no servidor.

## Backend & Security — preparação
O frontend continua sendo uma demonstração local. Não publicar como serviço real nem usar dados pessoais reais. Os scripts clássicos foram separados mantendo ordem e escopo global; não são módulos ES independentes. A migração SQL é inicial e não foi executada. O adaptador de serviços ainda não está ligado à interface. Configure um projeto Supabase de teste, Twitch OAuth e URL de retorno, valide RLS com contas distintas e implemente RPCs de edição, cargos, convites, limites de publicação, sorteio atômico, notificações, moderação, storage, automações e tokens LiveKit no servidor antes de liberar produção. Remova o ADM demo no build de produção. Não envie segredos ao GitHub. Teste também acessibilidade, temas e dispositivos. A CI valida sintaxe e referências, não comportamento ou segurança.
