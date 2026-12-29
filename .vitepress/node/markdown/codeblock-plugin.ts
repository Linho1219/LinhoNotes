import JSON5 from 'json5'
import type MarkdownIt from 'markdown-it'
import path from 'node:path'
import { encodeHtmlAttr } from './utils.ts'
import base64 from 'base-64'
import utf8 from 'utf8'
import site from '#shared/site.json' with { type: 'json' }
import { Token } from 'markdown-it'
import fs from 'node:fs'

interface CodeWidgetDescriptor {
  match: RegExp
  rule: (content: string, idx: number) => string
}
interface FileWidgetDescriptor {
  kind: string
}

const codeWidgets: CodeWidgetDescriptor[] = [
  {
    match: /^mermaid\b/,
    rule: (content, idx) =>
      /* html */ `<ClientOnly><Mermaid id="mermaid-${idx}" code="${encodeHtmlAttr(
        content,
      )}" /></ClientOnly>`,
  },
  {
    match: /^(?:markmap|mindmap)\b/,
    rule: (content, idx) =>
      /* html */ `<ClientOnly><Markmap id="markmap-${idx}" code="${encodeHtmlAttr(
        content,
      )}" /></ClientOnly>`,
  },
  {
    match: /^(?:function-plot|fp|graph)\b/,
    rule: (content, idx) => {
      try {
        const parsed = JSON5.parse(content)
        const minified = JSON5.stringify(parsed)
        const shareQuery = base64.encode(utf8.encode(minified)).replace(/=+$/g, '')
        const shareLink = site.externalGraphBase + shareQuery
        return /* html */ `<ClientOnly><Plot id="funcion-${idx}" json5="${encodeHtmlAttr(
          minified,
        )}" externalLink="${encodeHtmlAttr(shareLink)}" /></ClientOnly>`
      } catch (e) {
        if (process.env.NODE_ENV === 'production') throw e
        else console.error('\nGraph parse error:\n  ' + String(e))
        return ''
      }
    },
  },
]

const fileWidgets = new Map<string, FileWidgetDescriptor>([
  ['.ggb', { kind: 'geogebra' }],
  ['.geojson', { kind: 'geojson' }],
])

function getAssetUrl(src: string, env: any, useReleative: boolean): string {
  env.includes?.push(src)
  const importer = (env.realPath ?? env.path) as string | undefined
  if (!importer) throw new Error(`Cannot resolve widget asset from ${src}`)
  if (useReleative) {
    let relativePath = path.relative(path.dirname(importer), src).replaceAll('\\', '/')
    if (!relativePath.startsWith('.')) relativePath = `./${relativePath}`
    return `${relativePath}?no-inline`
  } else return src
}

export default function mdPlot(md: MarkdownIt): void {
  const fence = md.renderer.rules.fence!.bind(md.renderer.rules)!
  md.renderer.rules.fence = (tokens, idx, options, env, self) => {
    const token = tokens[idx]
    const language = token.info.trim()
    const src = token.meta?.src as string | undefined
    for (const codeWidget of codeWidgets) {
      if (!language.match(codeWidget.match)) continue
      let content = token.content
      if (src) {
        content = fs.readFileSync(getAssetUrl(src, env, false), { encoding: 'utf8' })
        env.includes?.push(src)
      }
      return codeWidget.rule(content, idx)
    }
    const widget = src && fileWidgets.get(path.extname(src).toLowerCase())
    if (src && widget) {
      const assetUrl = md.utils.escapeHtml(getAssetUrl(src, env, true))
      const mode = token.meta?.region
      const modeAttribute = mode ? ` mode="${md.utils.escapeHtml(String(mode))}"` : ''
      return /* html */ `<ClientOnly><FileWidget kind="${widget.kind}" src="${assetUrl}"${modeAttribute} /></ClientOnly>`
    }
    const info = tokens[idx].info
    const extraClasses: string[] = ['code-block']
    if (/:wrap\b/.test(info)) extraClasses.push('code-block-wrap')
    return fence(tokens, idx, options, env, self).replace(
      /(?<=class=")/,
      extraClasses.join(' ') + ' ',
    )
  }
}
