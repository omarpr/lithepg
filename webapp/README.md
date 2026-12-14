# LithePG website

Vite + React promotional one-pager for
[www.lithepg.app](https://www.lithepg.app). MUI supplies accessible controls and
icons under a custom theme that preserves the LithePG visual direction.

## Develop locally

From `webapp/`:

```sh
npm install
npm run dev
```

Vite prints the local preview URL. Create and verify the production bundle with:

```sh
npm test
```

The generated static site is written to `webapp/dist/`. `npm run build` also renders the React page to HTML
(`scripts/prerender.mjs`), so `dist/index.html` carries the full page text for
search engines and link previews. The browser then hydrates that markup.

## Deploy to Cloudflare Pages

The site is static, so it is served from the `lithepg-web` Cloudflare Pages
project. `wrangler.jsonc` names the project and the `dist/` output folder, and
`public/_headers` sets the security headers and cache rules. Pages serves
`404.html` for unknown paths.

1. Sign in once with `npx wrangler login`.
2. Build and deploy to production from this directory:

   ```sh
   cd webapp
   npm run deploy
   ```

   This runs the build, then `wrangler pages deploy --branch main`. The first
   deploy creates the project if it does not exist yet.

3. Check the site at `https://lithepg-web.pages.dev`. The `pages.dev` hosts send
   `X-Robots-Tag: noindex`, so only the custom domain is indexed.
4. In the Cloudflare dashboard, open Workers & Pages, then `lithepg-web`, then
   Custom domains, and add `www.lithepg.app`. At the DNS provider, point `www` at
   `lithepg-web.pages.dev` with a CNAME (and remove any A/AAAA records for `www`).
5. The apex `lithepg.app` should redirect to `www`. With DNS at Cloudflare, add a
   redirect rule for the zone. With DNS elsewhere, use the provider's domain
   forwarding (permanent 301 to `https://www.lithepg.app`).

References: [Pages direct upload](https://developers.cloudflare.com/pages/get-started/direct-upload/),
[headers](https://developers.cloudflare.com/pages/configuration/headers/) and
[custom domains](https://developers.cloudflare.com/pages/configuration/custom-domains/).

## Homebrew copy

The hero and install section present the Homebrew cask as live. The command is
`brew install --cask omarpr/tap/lithepg` and needs no version pin: Homebrew
installs and upgrades to the latest published release.
