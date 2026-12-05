# Wishly — frontend

Lista de desejos em Flutter. A interface está em português do Brasil e é o futuro app nativo para a Play Store e a App Store (layout largo e estreito). O site para navegador agora é o `wishly-web`; o Flutter Web deixou de ser publicado e a pasta `web/` foi removida. Os projetos Android e iOS já estão neste repositório, para `flutter build apk` e `flutter build ios`.

A foto e o preço não são buscados no navegador — isso esbarraria em CORS. O app fala com a [API](https://github.com/cesarwillemberg/wishly-core-api).

## Run locally

Flutter 3.24 or newer (developed on 3.50). Start the API first, on port 47231.

```bash
cp .env.example .env        # PowerShell: Copy-Item .env.example .env
flutter pub get
flutter run --dart-define-from-file=.env
```

`API_BASE` is the origin of the API, without a trailing slash. Set it in `.env`, which git ignores; `.env.example` (empty values) is the only one committed. Empty, the app uses `http://127.0.0.1:47231`. `--dart-define=API_BASE=...` still works, and the values are compiled into the app, so never put a secret in `.env`.

| Where | `API_BASE` |
| --- | --- |
| `flutter run` talking to a separate API | `http://127.0.0.1:47231` |
| Android emulator | `http://10.0.2.2:47231` |
| Phone on the same Wi-Fi | `http://<ip-da-máquina>:47231` |
| iOS / Android release | the public URL of the API |

```bash
flutter test
flutter build apk --dart-define=API_BASE=https://seu-servidor.example
flutter build ios --dart-define=API_BASE=https://seu-servidor.example
```

`flutter build ios` needs a Mac. The `ios/` and `android/` projects are already here. Android release builds have `INTERNET`. iOS allows local network HTTP (`NSAllowsLocalNetworking`); a production API should be HTTPS.


The share button copies a short link such as `https://lista-desejos-backend.onrender.com/s/Ab12cde`, which opens the list on the new site (`https://wishly-web-sigma.vercel.app/l/Ab12cde`) or, with the app installed, the app. Older long tokens still open. On a phone, **Enviar** uses the system share sheet.

Android App Links and iOS Universal Links use `https://lista-desejos-backend.onrender.com/s/…`. The custom scheme `wishly://s/{code}` is the fallback. The Android package is `com.wishly.app`. Set `ANDROID_SHA256_FINGERPRINTS` and `IOS_APP_ID` on the API before the store builds can claim those links.

## What you can do

- Criar conta and Entrar with e-mail and password. The session stays on this device until Sair.
- Create, rename, and delete lists. Items belong to one list. Categories are optional: a list with none stays a flat grid. After you add one (Sala, Cozinha, Iluminação…), items group under those headers, with a count and subtotal. Items without a category sit in Sem categoria. Deleting a category sends its items there.
- Share a list with the public read-only link. That link is separate from collaboration. Anyone with it can look, without an account, and mark **Reservar / Já comprei**.
- **Membros** invites people who already have an account by e-mail, or copies an invite link. The owner chooses **Pode editar** or **Só pode ver** for each invite. Editors change items and categories. Viewers see the list, the total, and the reserve button, and the server refuses their edits. Lists with more than one person show **Compartilhada** and the members’ initials in Suas listas and in the sidebar. Each item can say who added it.

- On a wide screen the dark sidebar lists every wishlist (name and item count), switches list on click, and can be collapsed or resized. The width and the collapsed state stay in local storage. On a phone that sidebar is a drawer.
- **Adicionar item** sits in the Itens header and, on a phone, on a floating button. It opens a dialog (a bottom sheet on a phone) with the link, the name, and a category when the list already has one. The API still fills in the photo and the price.
- If the list request fails or the server takes too long to wake up, the items area shows the error and **Tentar de novo** instead of spinning.
- Add an item with a name and a product URL. The card shows the photo, contained (not cropped) on a light background, and the price the API found.
- See the list and a total. **Falta comprar** adds the prices still open. **Já comprado** is the rest. Amounts in BRL use `R$ 1.299,90`. Other currencies keep their own code.
- Edit the name, the image URL, the price, and whether the item is **Comprado**. Clear the price field to mark it unavailable. Purchased items move to the end and can be hidden.
- Refresh the photo and the price from the store.
- Open the product from its name or photo. Delete the item.

If the store blocks the read, the item is still saved, the photo is a placeholder, and the price says “Preço indisponível”.

## GitHub Pages

The old address `https://cesarwillemberg.github.io/wishly-mobile/` only redirects to the new site (`https://wishly-web-sigma.vercel.app`). `.github/workflows/pages.yml` publishes the `pages-redirect/` folder and nothing else; it does not build Flutter.

- `pages-redirect/redirect.js` keeps the route: `#/l/abc`, `#/c/abc`, `#/list/id`, `#/compartilhar?url=...` and the old share-target query (`?url=&text=&title=`) all reach the matching page of the new site. Test it with `node --test pages-redirect/redirect.test.mjs`.
- It also removes the old Flutter service worker and the Wishly/Flutter caches. `flutter_service_worker.js` is the one-shot cleanup for browsers stuck on the old cache-first worker.
- Short links (`/s/{code}`) stay on the API host and now open the new site.

Outfit and Fraunces are under the SIL Open Font License. See `assets/fonts/OFL-Outfit.txt` and `assets/fonts/OFL-Fraunces.txt`.
