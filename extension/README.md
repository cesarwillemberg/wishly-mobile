# Extensão Wishly

Popup para o Chrome, o Edge e o Firefox. Você entra com a mesma conta da Wishly, escolhe a lista e guarda a aba aberta. A publicação na Chrome Web Store fica para quando você quiser; aqui dá para carregar a pasta direto.

## Instalar sem a loja

1. Abra `chrome://extensions` (ou `edge://extensions`).
2. Ative o **Modo do desenvolvedor**.
3. Clique em **Carregar sem compactação** e escolha esta pasta `extension`.

No Firefox: `about:debugging` → **Este Firefox** → **Carregar extra temporário** → selecione `manifest.json`.

A API em produção precisa estar no ar. O endereço padrão do popup é `https://lista-desejos-backend.onrender.com`. O backend aceita origens `chrome-extension://` e `moz-extension://`.

## Pacote

```bash
bash build.sh
```

Isso cria `wishly-extension.zip` nesta pasta.

## iPhone

O iOS não instala esta extensão. No site novo (`https://wishly-web-sigma.vercel.app/compartilhar`, **Adicionar da web**), há um código para colar como endereço de um favorito. Ele abre a Wishly com o link da página atual. Os favoritos antigos, criados na versão do GitHub Pages, continuam funcionando enquanto o site antigo existir e depois redirecionam para o site novo.

No Android, o site novo também aparece na folha de compartilhar depois de instalado como app.

## O que a extensão usa

A extensão fala direto com a API (`/api/auth/login`, `/api/lists`, `/api/lists/{id}/items`) e não depende do site. Mudar o endereço do site não exige atualizá-la; só uma mudança no endereço da API exige, em `popup.html` e em `host_permissions` no `manifest.json`.
