import { exactRegex } from '@rolldown/pluginutils'
import { normalizePath, type Plugin } from 'vite'
import { groupIconVitePlugin } from 'vitepress-plugin-group-icons'
import materialCodeIcons from '../site/code-icons.ts'

// 插件在 Markdown transform 中收集标题
// 所以在解析虚拟 CSS 前，等待已有的 Markdown 入口完成转换
// 打包器会自动去重，不会重复加载

// 否则打包器默认并行加载，会发生时序竞争，导致图标加载不全
// 按说这个应该属于 vitepress-plugin-group-icons 的 bug

export default function groupIcons(): Plugin[] {
  return [
    {
      name: 'linho-notes:wait-for-code-titles',
      apply: 'build',
      resolveId: {
        filter: { id: exactRegex('virtual:group-icons.css') },
        async handler() {
          if (this.environment.config.build.ssr) return
          const { input } = this.environment.config.build.rolldownOptions
          const pages = Object.values(input ?? {}).filter((id) => id.endsWith('.md'))
          await Promise.all(pages.map((id) => this.load({ id: normalizePath(id) })))
        },
      },
    },
    groupIconVitePlugin({ customIcon: materialCodeIcons }),
  ]
}
