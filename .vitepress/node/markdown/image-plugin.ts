import type MarkdownIt from 'markdown-it'

// see also: private.scss
const imageSizeKeywords = ['huge', 'large', 'medium', 'small', 'smaller', 'tiny'] as const
const imageSizePattern = new RegExp(`&(${imageSizeKeywords.join('|')})\\b`)

export default function mdImageViewer(md: MarkdownIt) {
  const origImageRule = md.renderer.rules.image!
  const origHtmlBlockRule = md.renderer.rules.html_block!
  const origHtmlInlineRule = md.renderer.rules.html_inline!
  function putErr(str: string) {
    if (process.env.NODE_ENV === 'production') throw new Error(str)
    console.error(str)
  }

  md.renderer.rules.image = (tokens, idx, options, env, slf) => {
    const token = tokens[idx]

    for (const [attr, value] of token.attrs ?? []) {
      if (attr !== 'src') continue
      const src = decodeURI(value)
      if (src.match(/[A-Za-z]:\\/))
        putErr(`Bad image URI: Use relative path instead\n  Src: ${src}`)
      if (src.includes('\\')) putErr(`Bad image URI: Please use "/" instead of "\\"\n  Src:${src}`)
      break
    }
    token.attrSet('data-image-viewer', 'image')

    const contentToken = token.children?.find((t) => t.type === 'text') ?? token
    if (/&keep-color\b/.test(contentToken.content))
      contentToken.content = contentToken.content.replace(/&keep-color\b/, '').trim()
    else token.attrSet('data-image-filterable', 'true')
    const sizeMatch = contentToken.content.match(imageSizePattern)
    if (sizeMatch) {
      token.attrSet('data-image-size', sizeMatch[1])
      contentToken.content = contentToken.content.replace(imageSizePattern, '').trim()
    }

    const isInline = tokens[idx - 1]?.type === 'text' || tokens[idx + 1]?.type === 'text'
    token.attrSet('data-image-type', isInline ? 'inline' : 'block')
    return origImageRule(tokens, idx, options, env, slf)
  }

  const htmlImgRule =
    (inline: boolean): typeof origHtmlBlockRule =>
    (tokens, idx, options, env, slf) => {
      const origRule = inline ? origHtmlInlineRule : origHtmlBlockRule
      const rendered = origRule(tokens, idx, options, env, slf).trim()
      if (!/^<img[^>]*\/>$/.test(rendered)) return rendered
      const tagged = rendered.replace(
        /^<img/,
        `<img data-image-viewer="image" data-image-type="${inline ? 'inline' : 'block'}"`,
      )
      if (inline) return tagged
      else return `<p>${tagged}</p>`
    }

  md.renderer.rules.html_block = htmlImgRule(false)
  md.renderer.rules.html_inline = htmlImgRule(true)
}
