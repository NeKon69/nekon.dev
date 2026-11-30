# Site plan and learning path

## Goal

Build a personal blog with Astro, publish static files to the server, and keep the source in the public `NeKon69/nekon.dev` GitHub repository.

The current server setup already serves a staging site at `https://next.nekon.dev`. The Astro source lives in `src/`; the built site goes into `dist/`.

## Astro file map

- `src/pages/` — pages; each file becomes a URL.
- `src/components/` — reusable pieces of page markup. A component is just another `.astro` file.
- `src/layouts/` — shared page wrappers, if a page needs a common HTML shell.
- `src/content/posts/` — blog posts written as Markdown.
- `src/content.config.ts` — tells Astro how to load and validate posts.
- `src/styles/` — CSS files.
- `public/` — static files copied unchanged, such as images or a favicon.

Don't create a component for every element. Keep markup in a page until a piece is useful on multiple pages or is large enough to deserve its own file.

## Pages we expect to need

| File | URL | Purpose |
|---|---|---|
| `src/pages/index.astro` | `/` | Home page and latest-post links |
| `src/pages/about.astro` | `/about/` | About page |
| `src/pages/blog/index.astro` | `/blog/` | List of published posts |
| `src/pages/blog/[slug].astro` | `/blog/post-name/` | One generated page per Markdown post |
| `src/pages/404.astro` | `/404.html` | Site-specific not-found page |

## Components we may want

| Component | What it does | When to add it |
|---|---|---|
| `src/components/SiteHeader.astro` | Site title and navigation links | When the same header is needed on multiple pages |
| `src/components/SiteFooter.astro` | Footer links or copyright | When multiple pages share a footer |
| `src/layouts/BaseLayout.astro` | Shared HTML shell, `<head>`, global CSS, header/footer, and a `<slot />` for page content | When the second page is added |
| `src/components/PostCard.astro` | A post preview: title, date, and excerpt/link | When the home and blog pages both list posts |
| `src/layouts/BlogPostLayout.astro` | Consistent title/date/body layout for a post | When individual post pages are added |
| `src/components/TagList.astro` | Links for a post's tags | Optional; only if posts use tags |
| `src/components/GiscusComments.astro` | GitHub Discussions comments embed | Later, after the basic blog works |

These are candidates, not a checklist to implement all at once. Astro pages and components can contain HTML directly; no JavaScript is required for the basic site.

## Learning/build order

1. Edit `src/pages/index.astro`: title, headings, paragraphs, links, and lists. Learn the HTML structure and the existing Astro frontmatter (`--- ... ---`).
2. Add `src/styles/global.css` and import it from the page. Learn selectors, spacing, colors, and responsive CSS.
3. Add a second page, `src/pages/about.astro`, and link to it. Learn file-based routing.
4. Extract repeated markup into `SiteHeader.astro` and `SiteFooter.astro`; import them into pages. Learn component imports and slots.
5. Add one Markdown post, then make `/blog/` and `/blog/[slug].astro`. Learn content collections and generated routes.
6. Build with `npm run build`, inspect `dist/`, then deploy to `next.nekon.dev`.
7. Only after the blog works, add the editing dashboard (Sveltia CMS), comments (Giscus), and analytics.

## Later integrations

- **Sveltia CMS** — browser-based editor backed by the public GitHub repo; draft content in a public repo is also public.
- **GitHub OAuth** — login for the CMS; the client secret must stay out of the repository.
- **Giscus** — comments stored as GitHub Discussions; commenters need GitHub accounts.
- **Cloudflare Web Analytics** — optional lightweight analytics snippet.
- **RSS and sitemap** — generated feeds/discovery files; add when there are posts to publish.

## Keep the first version small

The current `src/pages/index.astro` is enough to begin. First make that page look and read the way you want. Add files and abstractions only when the next page or feature gives you a reason.
