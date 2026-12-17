import type { Token } from 'markdown-it'
import type { MarkdownEnv, MarkdownRenderer } from 'vitepress'

/** 返回 null 表示交给同类型的下一个处理器，否则当前 token 已处理 */
export type TokenHook = (token: Token, env: MarkdownEnv) => void | null | Promise<void | null>

async function runHooks(hooks: readonly TokenHook[], token: Token, env: MarkdownEnv) {
  for (const hook of hooks) {
    if ((await hook(token, env)) !== null) return
  }
}

/** 通过 VitePress preConfig 注册，提供在解析后、同步渲染前时并行 token 能力 */
export function createTokenHooks(hooks: Record<string, readonly TokenHook[]>) {
  const byType = new Map(Object.entries(hooks))

  function collectTasks(tokens: Token[], env: MarkdownEnv, tasks: Promise<void>[]) {
    for (const token of tokens) {
      const handlers = byType.get(token.type)
      if (handlers) tasks.push(runHooks(handlers, token, env))
      if (token.children) collectTasks(token.children, env, tasks)
    }
  }

  return (md: MarkdownRenderer) => {
    const render = md.render.bind(md)
    const renderAsync = md.renderAsync.bind(md)
    const prepared = new WeakMap<MarkdownEnv, Token[]>()

    // MarkdownItAsync 内部调用 render，再处理 Shiki 占位符。复用已处理的 token，避免重复解析。
    md.render = (src, env) => {
      const tokens = env && prepared.get(env)
      if (!tokens) return render(src, env)
      prepared.delete(env)
      return md.renderer.render(tokens, md.options, env)
    }

    md.renderAsync = async (src, env) => {
      env ??= {}
      const tokens = md.parse(src, env)
      const tasks: Promise<void>[] = []
      collectTasks(tokens, env, tasks)
      if (tasks.length) await Promise.all(tasks)

      prepared.set(env, tokens)
      return renderAsync(src, env)
    }
  }
}
