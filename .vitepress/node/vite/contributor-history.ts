import { simpleGit } from 'simple-git'

/** 按提交顺序建立文件作者索引，同时为每个邮箱保留一次用于 GitHub 查询的提交。 */
export async function getContributorHistory() {
  const log = await simpleGit().raw([
    'log',
    '--reverse',
    '--topo-order',
    '--no-diff-merges', // 保留仓库作者，但不把合并提交计入文章署名
    '--name-status',
    '--find-copies',
    '-z',
    '--format=%x00%H%n%ae%n%(trailers:key=Co-authored-by,valueonly)',
  ])

  const firstCommit = new Map<string, string>()
  const files = new Map<string, Set<string>>()

  // -z 用 NUL 分隔字段，格式串再给每个提交加一个前导 NUL。
  // 只在提交头内按行拆分，路径中的中文、空格和换行均原样保留。
  for (const entry of log.slice(1, -1).split('\0\0')) {
    const [header, ...changes] = entry.split('\0')
    const [sha, author, ...trailers] = header.split('\n')
    const emails = [author, ...trailers.map((line) => line.match(/<([^<>]+)>\s*$/)?.[1])]
      .map((email) => email?.trim().toLowerCase() ?? '')
      .filter(Boolean)
    for (const email of emails) {
      if (!firstCommit.has(email)) firstCommit.set(email, sha)
    }

    for (let i = 0; i < changes.length;) {
      const status = changes[i++].trim()[0]
      const from = changes[i++]
      if (status === 'D') {
        files.delete(from)
        continue
      }

      // 改名和复制都带有两个路径。复制后两份文件的作者集合要独立更新。
      const to = status === 'R' || status === 'C' ? changes[i++] : from
      const authors = new Set(status === 'A' ? undefined : files.get(from))
      if (status === 'R') files.delete(from)
      for (const email of emails) authors.add(email)
      files.set(to, authors)
    }
  }
  return { firstCommit, files }
}
