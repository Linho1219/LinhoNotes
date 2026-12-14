import type MarkdownIt from 'markdown-it'
import type { PluginWithParams } from 'markdown-it'
import container from 'markdown-it-container'

interface TreeEntry {
  path: string
  children?: TreeEntry[]
  slot?: string
  icon?: string
}

export default function codeTree(md: MarkdownIt) {
  md.use(container as unknown as PluginWithParams, 'code-tree')
  md.core.ruler.push('code-tree', ({ tokens, env }) => {
    for (let i = 0; i < tokens.length; i++) {
      const open = tokens[i]
      if (open.type !== 'container_code-tree_open') continue
      const tree: TreeEntry[] = []
      let first = ''
      let selected = ''
      const fail = (message: string): never => {
        throw new Error(
          `${env?.path ?? 'Markdown'}:${(tokens[i].map?.[0] ?? 0) + 1} code-tree: ${message}`,
        )
      }
      while (tokens[++i].type !== 'container_code-tree_close') {
        const token = tokens[i]
        const title = token.info.match(/\s*\[([^\]]+)\]\s*$/)
        if (token.type !== 'fence' || !title) fail('每个代码块都需要 [文件路径]')
        const path = title![1].replace(/~.+?~/g, '').trim()
        const icon = title![1].match(/~(.+?)~/)?.[1].trim()
        const parts = path.split('/')
        if (parts.some((part) => !part || part === '.' || part === '..')) fail('需要相对文件路径')
        token.info = token.info
          .slice(0, title!.index)
          .replace(/(?:^|\s):default(?=\s|$)/g, () => {
            if (!selected) selected = path
            return ''
          })
          .trim()
        first ||= path
        let entries = tree
        let key = ''
        for (const [index, part] of parts.entries()) {
          key = key ? key + '/' + part : part
          let entry = entries.find((item) => item.path === key)
          if (index === parts.length - 1) {
            if (entry) fail('路径冲突：' + key)
            const slot = 'file' + i
            entries.push({ path: key, slot, icon })
            token.meta = { ...token.meta, codeTree: { slot, path, icon } }
          } else {
            if (!entry) {
              entry = { path: key, children: [] }
              entries.push(entry)
            }
            if (!entry.children) fail('路径冲突：' + key)
            entries = entry.children!
          }
        }
      }
      if (!first) fail('至少需要一个文件')
      open.meta = { tree, selected: selected || first }
    }
  })

  const escape = md.utils.escapeHtml
  md.renderer.rules['container_code-tree_open'] = (tokens, i) => {
    const { tree, selected } = tokens[i].meta
    return /* html */ `<CodeTree :items="${escape(JSON.stringify(tree))}" initial="${escape(selected)}">\n`
  }
  md.renderer.rules['container_code-tree_close'] = () => /* html */ `</CodeTree>\n`
  const fence = md.renderer.rules.fence!
  md.renderer.rules.fence = (...args) => {
    const file = args[0][args[1]].meta?.codeTree
    const html = fence(...args)
    if (!file) return html
    const path = escape(file.path)
    return /* html */ `<template #${file.slot}><div class="code-tree-title" data-title="${path}${file.icon ? ` ~${file.icon}~` : ''}" v-pre>${path}</div>${html}</template>\n`
  }
}
