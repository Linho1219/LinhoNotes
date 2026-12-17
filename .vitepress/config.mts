import codeTree from './node/markdown/code-tree.ts'
import site from '#shared/site.json' with { type: 'json' }
import { miscI18n, searchI18n, themeI18n } from './node/i18n.ts'
import mdPlot from './node/markdown/codeblock-plugin.ts'
import { createContainer } from './node/markdown/custom-container-plugin.ts'
import mdLinkClass from './node/markdown/custom-link-classname-plugin.ts'
import mdWrapper from './node/markdown/custom-wrapper-plugin.ts'
import mdFootNotePlus from './node/markdown/footnote-plugin.ts'
import { formatCode } from './node/markdown/format-code.ts'
import mdGfmAlertPlugin from './node/markdown/gfm-alert-plugin.ts'
import mdImageViewer from './node/markdown/image-plugin.ts'
import { finishImagePreviews, prepareImagePreview } from './node/markdown/image-preview.ts'
import mdMath from './node/markdown/math-plugin.ts'
import mdAutoSpacing from './node/markdown/spacing-plugin.ts'
import { createTokenHooks } from './node/markdown/token-hooks.ts'
import autolisp from './node/markdown/shiki/autolisp.tmLanguage.json' with { type: 'json' }
import gdb from './node/markdown/shiki/gdb.tmLanguage.json' with { type: 'json' }
import wkt from './node/markdown/shiki/wkt.tmLanguage.json' with { type: 'json' }
import iconHeader from './node/site/favicon-header.ts'
import nav from './node/site/nav.ts'
import sidebar from './node/site/sidebar.ts'
import getContributorPlugin from './node/vite/add-contributors.ts'
import mapShortUrl, {
  collectShortUrlPageData,
  generateShortUrlRedirects,
} from './node/vite/map-short-url.ts'
import paletteCSS from './node/vite/palette-virtual-css.ts'
import genreateSitemap from './node/vite/sitemap.ts'
import tsconfigApp from './tsconfig.app.json' with { type: 'json' }
import mdSub from 'markdown-it-sub'
import mdSup from 'markdown-it-sup'
import mdCheckbox from 'markdown-it-task-lists'
import { resolve } from 'node:path'
import { fileURLToPath } from 'node:url'
import type { DefaultTheme, UserConfig } from 'vitepress'
import { groupIconMdPlugin, groupIconVitePlugin } from 'vitepress-plugin-group-icons'
import materialCodeIcons from './node/site/code-icons.ts'

const alias = Object.entries(tsconfigApp.compilerOptions.paths).map(([key, value]) => ({
  find: key.replace(/\/\*$/, ''),
  replacement: resolve(import.meta.dirname, value[0].replace(/\/\*$/, '')),
}))

const { title, description, baseUrl } = site
// https://vitepress.dev/reference/site-config
export default {
  title,
  description,
  lang: 'zh-CN',
  head: [
    [
      'meta',
      {
        name: 'viewport',
        content: 'width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=0',
      },
    ],
    ['meta', { name: 'darkreader-lock' }],
    ['meta', { name: 'color-scheme', content: 'dark light' }],
    ...iconHeader,
  ],
  themeConfig: {
    // https://vitepress.dev/reference/default-theme-config
    logo: '/title_logo.svg',
    nav,
    socialLinks: [{ icon: 'github', link: site.repo.url }],
    search: {
      provider: 'algolia',
      options: {
        appId: 'VZX3XG9QDI',
        apiKey: '5f1b16068879fe196235e0b2bf6a607a',
        indexName: 'linho',
        placeholder: miscI18n.searchPlaceHolder,
        buttonText: miscI18n.searchBtnText,
        translations: searchI18n,
        disableUserPersonalization: true,
        maxResultsPerGroup: 6,
      },
    },
    sidebar: sidebar(),
    editLink: {
      pattern: 'https://github.com/Linho1219/LinhoNotes/blob/main/:path?plain=1',
      text: miscI18n.editLink,
    },
    outline: {
      level: [2, 3],
      label: miscI18n.outline,
    },
    lastUpdated:
      process.env.NODE_ENV === 'production'
        ? {
            text: miscI18n.lastUpdated,
            formatOptions: { dateStyle: 'short', timeStyle: 'short' },
          }
        : false,
    ...themeI18n,
  },
  markdown: {
    languages: [autolisp, gdb, wkt],
    languageAlias: { bas: 'vb' },
    preConfig: createTokenHooks({
      fence: [formatCode],
      image: [prepareImagePreview],
    }),
    config: (md) => {
      md.use(groupIconMdPlugin)
        .use(mdFootNotePlus)
        .use(mdCheckbox)
        .use(mdSup)
        .use(mdSub)
        .use(mdWrapper, { marker: '%', tag: 'Cloze' })
        .use(mdWrapper, { marker: '=', tag: 'mark' })
        .use(mdLinkClass, { className: 'animated-link' })
        .use(mdMath)
        .use(mdImageViewer)
        .use(...createContainer('example', '例', { numbered: true, themeAlias: ['note'] }, md))
        .use(mdGfmAlertPlugin)
        .use(mdPlot)
        .use(codeTree)
        .use(mdAutoSpacing)
    },
  },
  cleanUrls: true,
  buildConcurrency: 8,
  rewrites: { 'short-url.md': 's.md' },
  srcExclude: ['CODE_OF_CONDUCT.md', 'CONTRIBUTING.md'],
  metaChunk: true,
  sitemap: { hostname: baseUrl },
  transformPageData: collectShortUrlPageData,
  buildEnd: async (siteConfig) => {
    await Promise.all([
      genreateSitemap(siteConfig),
      generateShortUrlRedirects(siteConfig),
      finishImagePreviews(),
    ])
  },
  vue: {
    template: {
      transformAssetUrls: {
        // Providing a custom tag table replaces Vue's defaults, so keep the
        // built-in asset-bearing tags alongside FileWidget.
        tags: {
          video: ['src', 'poster'],
          source: ['src'],
          img: ['src'],
          image: ['xlink:href', 'href'],
          use: ['xlink:href', 'href'],
          FileWidget: ['src'],
        },
      },
      compilerOptions: { isCustomElement: (tag) => tag.startsWith('punc-') },
    },
  },
  vite: {
    assetsInclude: ['**/*.ggb', '**/*.geojson'],
    build: { chunkSizeWarningLimit: 8192 },
    plugins: [
      groupIconVitePlugin({ customIcon: materialCodeIcons }),
      paletteCSS(),
      mapShortUrl(),
      ...(process.env.NODE_ENV === 'production' && !process.env.DISABLE_CONTRIBUTORS
        ? [getContributorPlugin()]
        : []),
    ],
    ssr: { noExternal: ['@nolebase/vitepress-plugin-highlight-targeted-heading'] },
    resolve: {
      alias: [
        ...alias,
        {
          find: /^.*\/VPFeatures\.vue$/,
          replacement: fileURLToPath(
            new URL('./theme/components/rewrites/VPFeatures.vue', import.meta.url),
          ),
        },
      ],
    },
  },
} as UserConfig<DefaultTheme.Config>
