import { defineConfig } from 'astro/config';
import UnoCSS from 'unocss/astro';
import Icons from 'starlight-plugin-icons';
import starlightLinksValidator from 'starlight-links-validator';
import starlightCatppuccin from '@catppuccin/starlight';
import starlightLlmsTxt from 'starlight-llms-txt';
import sidebar from './src/sidebar.json' with { type: 'json' };

export default defineConfig({
  prerenderConflictBehavior: 'ignore',
  site: 'https://fish.rootiest.fyi',
  // Sections 12-18 moved down one when "12. Function Templates" was added;
  // keep the old URLs working (checked by docs/verify-manual.py).
  redirects: {
    '/12-troubleshooting': '/13-troubleshooting/',
    '/13-viewing-this-manual': '/14-viewing-this-manual/',
    '/14-testing': '/15-testing/',
    '/15-contributing': '/16-contributing/',
    '/16-agent-tooling': '/17-agent-tooling/',
    '/17-attribution': '/18-attribution/',
    '/18-license': '/19-license/',
  },
  integrations: [
    UnoCSS(),
    ...Icons({
      sidebar: true,
      codeblock: true,
      extractSafelist: true,
      starlight: {
        title: 'Rootiest Fish Config',
        description: 'Reference manual for the rootiest fish configuration.',
        // Linked from rootiest-icons' published set, like the manifest icons and
        // the link-preview card below, so it follows the icon without a copy here.
        // The header logo is drawn by the SiteTitle override for the same reason.
        favicon: 'https://pages.rootiest.fyi/icons/color/rootiest-fish-config.svg',
        social: [
          {
            icon: 'code-branch',
            label: 'Gitea',
            href: 'https://git.rootiest.dev/rootiest/fish-config',
          },
          {
            icon: 'github',
            label: 'GitHub',
            href: 'https://github.com/rootiest/fish-config',
          },
        ],
        components: {
          SiteTitle: './src/components/starlight/SiteTitle.astro',
          SocialIcons: './src/components/starlight/SocialIcons.astro',
          Footer: './src/components/starlight/Footer.astro',
        },
        head: [
          // Link-preview image: Starlight writes og:title/description/url and twitter:card
          // (summary_large_image) itself, but no image. The card is rootiest-icons'
          // icons/social/fish-config.png.
          ...[
            ['og:image', 'https://pages.rootiest.fyi/icons/social/fish-config.png'],
            ['og:image:type', 'image/png'],
            ['og:image:width', '1200'],
            ['og:image:height', '630'],
            ['og:image:alt', 'Rootiest Fish Config: reference manual for the fish configuration'],
          ].map(([property, content]) => ({ tag: 'meta', attrs: { property, content } })),
          // Installable as the "Fish config" app: public/manifest.webmanifest, with
          // rootiest-icons' rootiest-fish-config icons.
          { tag: 'link', attrs: { rel: 'manifest', href: '/manifest.webmanifest' } },
          {
            tag: 'link',
            attrs: {
              rel: 'apple-touch-icon',
              href: 'https://pages.rootiest.fyi/icons/color/raster/rootiest-fish-config/apple-touch-icon.png',
            },
          },
          ...[
            ['apple-mobile-web-app-title', 'Fish config'],
            ['application-name', 'Fish config'],
          ].map(([name, content]) => ({ tag: 'meta', attrs: { name, content } })),
          ...[
            ['#eff1f5', '(prefers-color-scheme: light)'],
            ['#1e1e2e', '(prefers-color-scheme: dark)'],
          ].map(([content, media]) => ({ tag: 'meta', attrs: { name: 'theme-color', content, media } })),
          {
            tag: 'script',
            content: 'document.addEventListener("DOMContentLoaded", () => { document.querySelectorAll("starlight-file-tree").forEach(tree => { tree.querySelectorAll("details").forEach((d, i) => { if (i !== 0) d.removeAttribute("open"); }); }); });',
          },
        ],
        plugins: [
          starlightLinksValidator(),
          starlightCatppuccin({
            dark: { flavor: "mocha", accent: "green" },
            light: { flavor: "latte", accent: "sky" },
          }),
          starlightLlmsTxt(),
        ],
        expressiveCode: {
          // Shiki ships both Catppuccin flavours; Starlight picks by the
          // reader's colour scheme, matching the palette in catppuccin.css.
          themes: ['catppuccin-mocha', 'catppuccin-latte'],
          styleOverrides: {
            borderRadius: '0.4rem',
            borderColor: 'var(--sl-color-gray-5)',
            codeFontSize: '0.875rem',
          },
        },
        sidebar,
      },
    }),
  ],
});
