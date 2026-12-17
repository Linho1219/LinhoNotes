import { imageSize } from 'image-size'
import { SVG } from 'image-size/types/svg'
import type { Token } from 'markdown-it'
import { hash } from 'node:crypto'
import { readFileSync } from 'node:fs'
import { mkdir, writeFile } from 'node:fs/promises'
import { availableParallelism } from 'node:os'
import { dirname, join, resolve } from 'node:path'
import { Tinypool } from 'tinypool'
import type { TokenHook } from './token-hooks.ts'

type Preview = { width: number; height: number; hash?: string }

const previews = new WeakMap<Token, Preview>()
const pending = new Map<string, Promise<string | undefined>>()
let pool: Tinypool | undefined

const cacheFile = resolve(import.meta.dirname, '../../cache/thumbhash-v1.json')
function readCache(): Record<string, string> {
  try {
    const data = JSON.parse(readFileSync(cacheFile, 'utf8'))
    if (data && typeof data === 'object' && !Array.isArray(data)) return data
  } catch {
    // cache miss
  }
  return {}
}
const cache = readCache()

async function thumbnail(bytes: Buffer) {
  const key = hash('sha256', bytes)
  if (typeof cache[key] === 'string') return cache[key]

  const existing = pending.get(key)
  if (existing) return existing
  pool ??= new Tinypool({
    filename: new URL('./image-thumbnail-worker.ts', import.meta.url),
    minThreads: 0,
    maxThreads: Math.min(4, Math.max(1, availableParallelism() - 1)),
    idleTimeout: 10000,
  })
  const task: Promise<string | undefined> = pool.run(bytes)
  pending.set(key, task)
  try {
    const result = await task
    if (result) cache[key] = result
    return result
  } finally {
    pending.delete(key)
  }
}

export async function finishImagePreviews() {
  if (!pool) return
  await pool.destroy()
  pool = undefined
  try {
    await mkdir(dirname(cacheFile), { recursive: true })
    await writeFile(cacheFile, JSON.stringify(cache))
  } catch (error) {
    console.warn('Failed to save thumbnail cache', error)
  }
}

export const prepareImagePreview: TokenHook = async (token, env) => {
  const src = token.attrGet('src')
  if (!src || /^(?:[a-z][\w+.-]*:|\/\/)/i.test(src)) return null
  const path = decodeURIComponent(src.split(/[?#]/, 1)[0])
  if (!/\.(?:svg|gif|webp|png|jpe?g)$/i.test(path)) return null
  const file = path.startsWith('/')
    ? join(process.cwd(), 'public', path)
    : resolve(dirname(env.realPath ?? env.path), path)
  try {
    const bytes = readFileSync(file)
    // draw.io embeds its source in the root tag, beyond image-size's 1 KB detection window.
    const { width, height, type } = /\.svg$/i.test(path) ? SVG.calculate(bytes) : imageSize(bytes)
    if (!(width > 0 && height > 0)) return null
    const preview: Preview = { width, height }
    previews.set(token, preview)
    if (type === 'png' || type === 'jpg' || type === 'webp') preview.hash = await thumbnail(bytes)
  } catch (error) {
    console.warn(`Failed to create image preview for ${file}`, error)
  }
}

export function getImagePreview(token: Token) {
  return previews.get(token)
}
