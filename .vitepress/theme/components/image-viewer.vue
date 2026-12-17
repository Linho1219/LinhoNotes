<template>
  <transition name="viewer-fade">
    <div
      v-if="isShown"
      class="viewer-wrapper"
      @wheel.passive="handleScroll"
      @touchstart.passive="handleTouch"
    >
      <div class="viewer-overlay" @click="close()"></div>
      <div
        class="viewer-img"
        :class="{
          filter: filterEnabled,
          darkcheckboard: darkCheckboard,
          transition: transitionEnabled,
        }"
        :style="style"
        @mousedown="handleDrag"
      >
        <img
          v-if="current.src"
          class="viewer-img-inner image"
          :src="current.src"
          :alt="current.alt"
          draggable="false"
        />
        <div v-if="current.svg" class="viewer-img-inner svg" v-html="current.svg"></div>
      </div>
      <div class="viewer-toolbar" @touchstart.stop.passive="null">
        {{ Math.round(scale * 100) }}%
        <button
          v-if="isDark && !escapeFilter"
          class="viewer-filter-button"
          :class="{ enabled: filterEnabled && isDark }"
          @click="filterEnabled = !filterEnabled"
        >
          <svg height="22" viewBox="0 0 24 24">
            <path
              fill="currentColor"
              d="m19 19l-7-8v8H5l7-8V5h7m0-2H5a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V5a2 2 0 0 0-2-2"
            />
          </svg>
        </button>
      </div>
    </div>
  </transition>
</template>

<script setup lang="ts">
import { useData } from 'vitepress'
import { computed, onMounted, onUnmounted, reactive, ref } from 'vue'
import type { StyleValue } from 'vue'

const { isDark } = useData()
const close = () => (isShown.value = false)

const isShown = ref(false)
const current = reactive({
  src: '',
  svg: '',
  alt: '',
  initWidth: 0,
  initHeight: 0,
})

interface Range {
  min: number
  max: number
}
/** 缩放比例范围 */
const MIN_ZOOM = 0.2
const MAX_ZOOM = 2.5
const zoomRange: Range = {
  min: MIN_ZOOM,
  max: MAX_ZOOM,
}
/** 双击缩放系数 */
const DOUBLETAP_RATIO = 2.5
/** 双击时间间隔阈值 */
const DOUBLETAP_TIME = 200
/** 触摸判断为点击时间长度阈值 */
const TAP_DURATION = 100
/** 双击距离阈值 */
const DOUBLETAP_DISTANCE = 50

/** 窗口宽高 */
const frame = reactive({
  width: 0,
  height: 0,
})
/** 图片中心点坐标 */
const position = reactive({
  x: 0,
  y: 0,
})
/** 缩放系数 */
const scale = ref(1)

const limitRange = (input: number, { min, max } = zoomRange) =>
  input > max ? max : input < min ? min : input
const convertRatio = (delta: number) => (delta > 0 ? 1 + delta : 1 / (1 - delta))

/** CSS 属性 */
const style = computed<StyleValue>(() => ({
  width: current.initWidth + 'px',
  height: current.initHeight + 'px',
  transform: `translate(${position.x - current.initWidth / 2}px,${position.y - current.initHeight / 2}px) scale(${scale.value})`,
}))
const transitionEnabled = ref(false)
const filterEnabled = ref(false)
const escapeFilter = ref(false)
const darkCheckboard = computed(() => isDark.value && (escapeFilter.value || filterEnabled.value))

// 维护窗口大小信息
const getWindowResize = () =>
  ([frame.width, frame.height] = [window.innerWidth, window.innerHeight])
const getLimitRatio = (
  ...limitValues: {
    value: number
    limit: number
  }[]
) => Math.min(1, ...limitValues.map(({ value, limit }) => limit / value))

const open = (payload: {
  src?: string
  svg?: string
  alt: string
  initWidth: number
  initHeight: number
  escapeFilter?: boolean
}) => {
  current.src = payload.src ?? ''
  current.svg = payload.svg ?? ''
  current.alt = payload.alt
  current.initWidth = payload.initWidth
  current.initHeight = payload.initHeight
  getWindowResize()
  ;[position.x, position.y] = [frame.width / 2, frame.height / 2]
  scale.value = getLimitRatio(
    { value: current.initHeight, limit: frame.height },
    { value: current.initWidth, limit: frame.width },
  )
  zoomRange.min = Math.min(MIN_ZOOM, scale.value)
  transitionEnabled.value = false
  filterEnabled.value = Boolean(isDark.value && !payload.escapeFilter)
  escapeFilter.value = Boolean(payload.escapeFilter)
  isShown.value = true
}

const parseSize = (value: string | undefined) => {
  const size = Number(value)
  return Number.isFinite(size) && size > 0 ? size : 0
}

const openImage = (img: HTMLImageElement) => {
  const initWidth = img.naturalWidth || img.width
  const initHeight = img.naturalHeight || img.height
  if (!initWidth || !initHeight) return
  open({
    src: img.currentSrc || img.src,
    alt: img.alt,
    initWidth,
    initHeight,
    escapeFilter: img.dataset.imageFilterable !== 'true',
  })
}

const openSvg = (container: HTMLElement) => {
  const svg = container.querySelector('svg')
  if (!svg) return
  const initWidth =
    parseSize(container.dataset.imageViewerWidth) ||
    parseSize(svg.getAttribute('width') ?? undefined) ||
    svg.getBoundingClientRect().width
  const initHeight =
    parseSize(container.dataset.imageViewerHeight) ||
    parseSize(svg.getAttribute('height') ?? undefined) ||
    svg.getBoundingClientRect().height
  if (!initWidth || !initHeight) return
  open({
    svg: svg.outerHTML,
    alt: '',
    initWidth,
    initHeight,
    escapeFilter: true,
  })
}

const handleGlobalClick = (event: MouseEvent) => {
  const target = event.target
  if (!(target instanceof Element)) return
  if (target.closest('a[href]')) return
  const trigger = target.closest<HTMLElement>('.vp-doc [data-image-viewer]')
  if (!trigger) return
  event.preventDefault()
  const type = trigger.dataset.imageViewer
  if (type === 'image' && trigger instanceof HTMLImageElement) {
    openImage(trigger)
  } else if (type === 'svg') {
    openSvg(trigger)
  }
}

onMounted(() => document.addEventListener('click', handleGlobalClick))
onUnmounted(() => document.removeEventListener('click', handleGlobalClick))

/** 滚轮缩放 */
const handleScroll = (event: WheelEvent) => {
  const newScale = limitRange(scale.value * convertRatio(-event.deltaY / 500))
  transitionEnabled.value = Math.abs(event.deltaY) > 50
  position.x = event.x - ((event.x - position.x) / scale.value) * newScale
  position.y = event.y - ((event.y - position.y) / scale.value) * newScale
  scale.value = newScale
}

/** 鼠标拖拽 */
const handleDrag = (event: MouseEvent | PointerEvent) => {
  if ('pointerType' in event && event.pointerType === 'touch') return
  const begin = {
    x: event.x - position.x,
    y: event.y - position.y,
  }
  const onMouseMove = (event: MouseEvent) => {
    position.x = event.clientX - begin.x
    position.y = event.clientY - begin.y
  }
  const onMouseUp = () => {
    transitionEnabled.value = true
    document.removeEventListener('mousemove', onMouseMove)
    document.removeEventListener('mouseup', onMouseUp)
  }
  transitionEnabled.value = false
  document.addEventListener('mousemove', onMouseMove, { passive: true })
  document.addEventListener('mouseup', onMouseUp, { passive: true })
}

// 触屏处理
type TouchDataDrag = {
  type: 'drag'
  x: number
  y: number
}
type TouchDataZoom = {
  type: 'zoom'
  x: number
  y: number
  distance: number
}
const getDistance = (dx: number, dy: number) => (dx ** 2 + dy ** 2) ** 0.5
const initTouchObj = (touches: TouchList): TouchData => {
  const t0 = {
    x: touches[0].clientX,
    y: touches[0].clientY,
  }
  if (touches.length === 1)
    return {
      type: 'drag',
      x: t0.x - position.x,
      y: t0.y - position.y,
    }
  else {
    const t1 = {
      x: touches[1].clientX,
      y: touches[1].clientY,
    }
    return {
      type: 'zoom',
      x: (t0.x + t1.x) / 2 - position.x,
      y: (t0.y + t1.y) / 2 - position.y,
      distance: getDistance(t1.x - t0.x, t1.y - t0.y),
    }
  }
}
type TouchData = TouchDataDrag | TouchDataZoom
let onTouching: null | symbol = null
let lastTap = {
    timeStamp: 0,
    position: { x: 0, y: 0 },
  },
  closeTimer: NodeJS.Timeout
/** 触屏 */
const handleTouch = ({ touches }: TouchEvent) => {
  if (onTouching) return
  const currentTouch = Symbol()
  let lastScale = scale.value
  const timeStamp = Date.now()
  const originalPosition = { x: position.x, y: position.y }
  let begin = initTouchObj(touches)
  if (begin.type === 'zoom') lastScale = scale.value

  if (begin.type === 'drag' && timeStamp - lastTap.timeStamp < DOUBLETAP_TIME) {
    // 判定为双击
    transitionEnabled.value = true
    clearTimeout(closeTimer)
    const newScale = limitRange(
      scale.value * DOUBLETAP_RATIO > zoomRange.max
        ? scale.value / DOUBLETAP_RATIO
        : scale.value * DOUBLETAP_RATIO,
    )
    position.x += begin.x - (begin.x / scale.value) * newScale
    position.y += begin.y - (begin.y / scale.value) * newScale
    scale.value = newScale
    return
  }

  transitionEnabled.value = false
  onTouching = currentTouch
  const onTouchMove = ({ touches }: TouchEvent) => {
    if (!begin || onTouching !== currentTouch) return
    if (touches.length === 1) {
      if (begin.type !== 'drag') {
        begin = initTouchObj(touches)
        return
      }
      position.x = touches[0].clientX - begin.x
      position.y = touches[0].clientY - begin.y
    } else if (touches.length === 2) {
      if (begin.type !== 'zoom') {
        begin = initTouchObj(touches)
        return
      }
      const dx = touches[1].clientX - touches[0].clientX
      const dy = touches[1].clientY - touches[0].clientY
      const newScale = limitRange((lastScale * getDistance(dx, dy)) / begin.distance)
      const newPosition = {
        x: (touches[0].clientX + touches[1].clientX) / 2,
        y: (touches[0].clientY + touches[1].clientY) / 2,
      }
      position.x = newPosition.x - begin.x * (newScale / lastScale)
      position.y = newPosition.y - begin.y * (newScale / lastScale)
      scale.value = newScale
    }
  }
  const onTouchEnd = ({ touches }: TouchEvent) => {
    if (touches.length !== 0 || onTouching !== currentTouch) return
    onTouching = null
    document.removeEventListener('touchmove', onTouchMove)
    document.removeEventListener('touchend', onTouchEnd)
    if (
      begin.type === 'drag' &&
      Date.now() - timeStamp < TAP_DURATION &&
      getDistance(originalPosition.x - position.x, originalPosition.y - position.y) <
        DOUBLETAP_DISTANCE
    ) {
      // 判定为点击而非拖动
      if (!lastTap || timeStamp - lastTap.timeStamp > DOUBLETAP_TIME) {
        // 判断为单击
        closeTimer = setTimeout(() => {
          close()
        }, DOUBLETAP_TIME + TAP_DURATION)
        lastTap = {
          timeStamp: Date.now(),
          position: { x: position.x, y: position.y },
        }
      }
    }
  }
  document.addEventListener('touchmove', onTouchMove, { passive: true })
  document.addEventListener('touchend', onTouchEnd, { passive: true })
}

function escapeListener(event: KeyboardEvent) {
  if (event.key === 'Escape' || event.key === ' ') close()
}
onMounted(() => document.addEventListener('keydown', escapeListener))
onUnmounted(() => document.removeEventListener('keydown', escapeListener))
</script>

<style>
body:has(.viewer-wrapper) {
  overflow: hidden;
  touch-action: none;
}
</style>

<style lang="scss" scoped>
.viewer-wrapper {
  position: fixed;
  top: 0;
  right: 0;
  bottom: 0;
  left: 0;
  z-index: 1750;
  user-select: none;
}
.viewer-overlay {
  position: absolute;
  top: 0;
  right: 0;
  bottom: 0;
  left: 0;
  background-color: #000e;
  opacity: 0.4;
}

.viewer-img {
  position: absolute;
  max-width: unset;
  --white: white;
  --gray: #f3f3f3;
  --size: 15px;
  background-color: var(--white);
  background-image:
    linear-gradient(45deg, var(--gray) 25%, transparent 0, transparent 75%, var(--gray) 0),
    linear-gradient(45deg, var(--gray) 25%, transparent 0, transparent 75%, var(--gray) 0);
  background-position:
    0 0,
    var(--size) var(--size);
  background-size: calc(var(--size) * 2) calc(var(--size) * 2);
  background-attachment: fixed;
  cursor: grab;
  &.transition {
    transition: transform 0.1s;
  }
  &:active {
    cursor: grabbing;
  }

  &.filter {
    .viewer-img-inner {
      filter: var(--image-invert-filter) !important;
    }
  }
  &.darkcheckboard {
    --white: black;
    --gray: #141417;
  }
}

.viewer-img-inner,
.viewer-img-inner svg {
  width: 100%;
  height: 100%;
  max-width: unset !important;
  max-height: unset !important;
}

.viewer-toolbar {
  position: absolute;
  bottom: 15px;
  left: 0;
  right: 0;
  height: 40px;
  margin: 0 auto;
  width: max-content;
  line-height: 40px;
  font-size: 18px;
  padding: 0 10px 0 12px;
  border-radius: 5px;
  background: #2b2b2fa0;
  color: white;
  border: #8885 1px solid;
  box-shadow: #0005 0 0 15px;
  transition: transform 0.2s cubic-bezier(0.08, 0.61, 0.45, 1);

  .viewer-filter-button {
    vertical-align: text-bottom;
    padding-left: 10px;
    margin-left: 6px;
    border-left: 1px solid #fff6;
    transition: color 0.1s;
    &.enabled {
      color: var(--vp-c-brand);
    }
  }
}

.viewer-wrapper {
  transition: opacity 0.2s;
}
.viewer-fade {
  &-enter-from .viewer-toolbar {
    transform: translateY(15px);
  }
  &-enter-active,
  &-leave-to {
    opacity: 0;
  }
  &-enter-to {
    opacity: 1;
  }
}
</style>
