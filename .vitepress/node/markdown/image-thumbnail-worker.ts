import CanvasKitInit from 'canvaskit-wasm'
import { rgbaToThumbHash } from 'thumbhash'

const kit = await CanvasKitInit()

export default function encodeThumbnail(bytes: Uint8Array) {
  const image = kit.MakeImageFromEncoded(bytes)
  if (!image) return
  const scale = Math.min(1, 100 / Math.max(image.width(), image.height()))
  const width = Math.max(1, Math.round(image.width() * scale))
  const height = Math.max(1, Math.round(image.height() * scale))
  const surface = kit.MakeSurface(width, height)
  try {
    if (!surface) return
    const canvas = surface.getCanvas()
    canvas.drawImageRectOptions(
      image,
      [0, 0, image.width(), image.height()],
      [0, 0, width, height],
      kit.FilterMode.Linear,
      kit.MipmapMode.None,
    )
    const pixels = canvas.readPixels(0, 0, {
      width,
      height,
      colorSpace: kit.ColorSpace.SRGB,
      colorType: kit.ColorType.RGBA_8888,
      alphaType: kit.AlphaType.Unpremul,
    })
    if (pixels) return Buffer.from(rgbaToThumbHash(width, height, pixels)).toString('base64')
  } finally {
    surface?.dispose()
    image.delete()
  }
}
