import { thumbHashToDataURL } from 'thumbhash'
import { onContentUpdated } from 'vitepress'
import { onUnmounted } from 'vue'

export function useImagePreviews() {
  let observer: IntersectionObserver | undefined
  const fading = new WeakSet<HTMLImageElement>()

  function clear(img: HTMLImageElement) {
    fading.delete(img)
    img.removeAttribute('data-image-placeholder')
    img.parentElement?.style.removeProperty('--image-thumbnail')
  }

  function finish(img: HTMLImageElement) {
    observer?.unobserve(img)
    img.removeEventListener('load', onFinish)
    img.removeEventListener('error', onFinish)
    const overlay = img.nextElementSibling
    // SSR skeletons can already be visible when the image finishes before hydration.
    const hasPreview =
      img.dataset.imagePlaceholder === 'skeleton' ||
      img.parentElement?.style.getPropertyValue('--image-thumbnail')
    if (
      !img.naturalWidth ||
      !hasPreview ||
      !overlay ||
      window.matchMedia('(prefers-reduced-motion: reduce)').matches
    )
      return clear(img)

    fading.add(img)
    const animation = overlay.animate({ opacity: [0.5, 0] }, { duration: 240, easing: 'ease-out' })
    animation.onfinish = animation.oncancel = () => clear(img)
  }

  function onFinish(event: Event) {
    finish(event.currentTarget as HTMLImageElement)
  }

  // Decode only nearby thumbnails, and skip images already loaded before hydration.
  onContentUpdated(() => {
    observer ??= new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (!entry.isIntersecting) continue
          const img = entry.target as HTMLImageElement
          observer?.unobserve(img)
          const hash = img.dataset.imagePlaceholder
          if (!hash || img.complete) continue
          const bytes = Uint8Array.from(atob(hash), (char) => char.charCodeAt(0))
          img.parentElement?.style.setProperty(
            '--image-thumbnail',
            `url("${thumbHashToDataURL(bytes)}")`,
          )
        }
      },
      { rootMargin: '400px' },
    )
    observer.disconnect()
    document
      .querySelectorAll<HTMLImageElement>('.vp-doc img[data-image-placeholder]')
      .forEach((img) => {
        if (fading.has(img)) return
        if (img.complete) return finish(img)
        img.addEventListener('load', onFinish)
        img.addEventListener('error', onFinish)
        if (img.dataset.imagePlaceholder !== 'skeleton') observer?.observe(img)
      })
  })
  onUnmounted(() => observer?.disconnect())
}
