/**
 * 构建时把 Git 主作者和联合作者映射到 GitHub 账户，将昵称和用户名写入
 * Markdown 的 contributorList，并把头像下载到 public/avatars/
 * 完整介绍见 <https://notes.linho.cc/eqlk7m7o>
 */
import site from '#shared/site.json' with { type: 'json' }
import { Octokit } from '@octokit/rest'
import 'dotenv/config'
import { mkdir, writeFile } from 'node:fs/promises'
import path from 'node:path'
import { normalizePath, type Plugin } from 'vite'
import { getContributorHistory } from './contributor-history.ts'

type User = { login: string; name: string | null; avatarUrl: string }
type Author = { email: string | null; user: User | null }
type Commit = { authors: { nodes: (Author | null)[] } }

/** 一个提交可以对应多个邮箱，用 GraphQL 别名批量查询，直接取回展示所需的字段 */
async function queryUsers(firstCommit: Map<string, string>) {
  const octokit = new Octokit({ auth: process.env.GITHUB_TOKEN })
  const commits = [...new Set(firstCommit.values())]
  const users = new Map<string, User>()
  const batchSize = 25
  for (let i = 0; i < commits.length; i += batchSize) {
    const batch = commits.slice(i, i + batchSize)
    const fields = batch.map(
      (sha) => `
        c${sha}: object(oid: "${sha}") {
          ... on Commit {
            authors(first: 100) {
              nodes { email user { login name avatarUrl } }
            }
          }
        }`,
    )
    const { repository } = await octokit.graphql<{ repository: Record<string, Commit | null> }>(
      `query ($owner: String!, $repo: String!) {
        repository(owner: $owner, name: $repo) { ${fields.join('\n')} }
      }`,
      { owner: site.repo.owner, repo: site.repo.repo },
    )
    for (const sha of batch) {
      for (const author of repository[`c${sha}`]?.authors.nodes ?? []) {
        const email = author?.email?.toLowerCase()
        if (email && author?.user && firstCommit.get(email) === sha) users.set(email, author.user)
      }
    }
  }
  for (const [email, sha] of firstCommit) {
    if (!users.has(email)) throw new Error(`GitHub user not found for ${email} in commit ${sha}`)
  }
  return users
}

async function downloadAvatars(users: Map<string, User>) {
  const avatars = new Map<string, string>()
  for (const { login, avatarUrl } of users.values()) avatars.set(login, avatarUrl)
  await mkdir('./public/avatars', { recursive: true })
  await Promise.all(
    Array.from(avatars, async ([login, url]) => {
      const response = await fetch(url)
      if (!response.ok) throw new Error(`Download ${url} failed with status ${response.status}`)
      await writeFile(`./public/avatars/${login}.png`, new Uint8Array(await response.arrayBuffer()))
    }),
  )
}

function getContributorPlugin(): Plugin {
  // 与 Vite 初始化并行，客户端和 SSR 构建共用同一份数据
  const data = getContributorHistory().then(async ({ firstCommit, files }) => ({
    files,
    users: await queryUsers(firstCommit),
  }))
  const avatars = data
    .then(({ users }) => downloadAvatars(users))
    .catch((error: unknown) => ({ error }))

  return {
    name: 'linho-notes:add-contributors',
    enforce: 'pre',
    async transform(code, id) {
      if (!id.endsWith('.md')) return
      const content = code.trimStart()
      if (!content) return
      const { files, users } = await data
      const file = normalizePath(path.relative(process.cwd(), id))
      const contributors = new Map<string, { name: string; login: string }>()
      for (const email of files.get(file) ?? []) {
        const { name, login } = users.get(email)!
        contributors.set(login, { name: name ?? login, login })
      }
      const yamlStr = `contributorList: ${JSON.stringify(JSON.stringify([...contributors.values()]))}`
      if (/^---\r?\n/.test(content)) return content.replace(/^---\r?\n/, `---\n${yamlStr}\n`)
      return `---\n${yamlStr}\n---\n\n` + code
    },
    // 转换 Markdown 时无需等待头像，但 Vite 复制 public 前必须完成下载
    async buildEnd() {
      const result = await avatars
      if (result) throw result.error
    },
  }
}

export default getContributorPlugin
