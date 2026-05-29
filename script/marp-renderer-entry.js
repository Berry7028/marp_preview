import { Marp } from '@marp-team/marp-core'

const supportedThemes = new Set(['default', 'gaia', 'uncover'])

function normalizeTheme(theme) {
  return supportedThemes.has(theme) ? theme : 'default'
}

function withSelectedTheme(markdown, theme) {
  const normalized = markdown.replace(/\r\n?/g, '\n')
  const themeName = normalizeTheme(theme)
  const lines = normalized.split('\n')

  if (lines[0]?.trim() === '---') {
    const end = lines.findIndex((line, index) => index > 0 && line.trim() === '---')

    if (end > 0) {
      const frontMatter = lines.slice(1, end)
      const marpIndex = frontMatter.findIndex((line) => /^\s*marp\s*:/.test(line))
      const themeIndex = frontMatter.findIndex((line) => /^\s*theme\s*:/.test(line))

      if (marpIndex >= 0) {
        frontMatter[marpIndex] = 'marp: true'
      } else {
        frontMatter.push('marp: true')
      }

      if (themeIndex >= 0) {
        frontMatter[themeIndex] = `theme: ${themeName}`
      } else {
        frontMatter.push(`theme: ${themeName}`)
      }

      return ['---', ...frontMatter, '---', ...lines.slice(end + 1)].join('\n')
    }
  }

  return ['---', 'marp: true', `theme: ${themeName}`, '---', '', normalized].join('\n')
}

function hasMarpDirective(markdown) {
  return /^---\n[\s\S]*?\n---/.test(markdown)
    ? /^---\n[\s\S]*?^\s*marp\s*:\s*true\s*$/im.test(markdown)
    : /^\s*marp\s*:\s*true\s*$/im.test(markdown)
}

function extractSlideMarkdown(markdown) {
  const normalized = markdown.replace(/\r\n?/g, '\n')
  const lines = normalized.split('\n')
  let body = normalized

  if (lines[0]?.trim() === '---') {
    const end = lines.findIndex((line, index) => index > 0 && line.trim() === '---')
    if (end > 0) body = lines.slice(end + 1).join('\n')
  }

  return body
    .split(/^---\s*$/m)
    .map((slide) => slide.trim())
    .filter(Boolean)
}

function titleFromElement(element, index) {
  const heading = element.querySelector('h1, h2, h3, h4, h5, h6')
  const text = heading?.textContent?.trim() || element.textContent?.trim()
  return text || `Slide ${index + 1}`
}

function renderDeck(markdown, theme) {
  const source = withSelectedTheme(markdown, theme)
  const marp = new Marp({
    html: true,
    minifyCSS: false,
    script: false,
  })
  const result = marp.render(source)
  const template = document.createElement('template')
  template.innerHTML = result.html
  const slideElements = [...template.content.querySelectorAll('svg[data-marpit-svg]')]
  const slideMarkdown = extractSlideMarkdown(source)

  return JSON.stringify({
    css: result.css,
    comments: result.comments ?? [],
    source,
    warning: hasMarpDirective(markdown)
      ? null
      : 'This file does not declare `marp: true`; official Marp Core rendered it with an injected directive.',
    slides: slideElements.map((element, index) => ({
      index,
      rawMarkdown: slideMarkdown[index] ?? '',
      html: element.outerHTML,
      title: titleFromElement(element, index),
      plainText: element.textContent?.trim() ?? '',
      speakerNotes: (result.comments?.[index] ?? []).join('\n\n'),
    })),
  })
}

window.MarpPreviewRenderer = { renderDeck }
