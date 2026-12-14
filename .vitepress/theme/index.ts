import './fonts/HarmonyOSSans/index.css'
import './fonts/JetBrainsMono/index.css'
import './fonts/PunctuationSC/index.css'
import Layout from './layout.vue'
import './styles/animation.scss'
import './styles/beautify.scss'
import './styles/fix.scss'
import './styles/home.scss'
import './styles/mojikumi.css'
import './styles/print.scss'
import './styles/private.scss'
import Cadpa from '@components/cadpa.vue'
import Cloze from '@components/cloze.vue'
import Mermaid from '@components/mermaid.vue'
import Markmap from './components/markmap.vue'
import NavDivider from '@components/nav-divider.vue'
import Tag from '@components/tag.vue'
import Baseline from '@features/baseline/baseline.vue'
import FileWidget from '@features/file-widget/file-widget.vue'
import FootnoteRef from '@features/footnote/footnote-ref.vue'
import Footnote from '@features/footnote/footnote.vue'
import Plot from '@features/plot/plot.vue'
import Share from '@features/short-url/share.vue'
import 'katex/dist/katex.css'
import 'virtual:group-icons.css'
import 'virtual:palette.css'
import type { Theme } from 'vitepress'
import DefaultTheme from 'vitepress/theme-without-fonts'
import { defineAsyncComponent } from 'vue'

const Formula = defineAsyncComponent({
  loader: () => import('@components/formula.vue'),
  // Formulas are static after SSR. Client-side navigations mount normally,
  // while the initial server-rendered DOM is kept without running KaTeX again.
  hydrate: () => {},
})

export default {
  extends: DefaultTheme,
  Layout,
  enhanceApp: async ({ app }) => {
    app.component('CodeTree', defineAsyncComponent(() => import('@theme/features/code-tree/code-tree.vue')))
    app.component('Mermaid', Mermaid)
    app.component('Markmap', Markmap)
    app.component('Plot', Plot)
    app.component('T', Tag)
    app.component('Tag', Tag)
    app.component('NavDivider', NavDivider)
    app.component('Share', Share)
    app.component('Footnote', Footnote)
    app.component('FootnoteRef', FootnoteRef)
    app.component('CADPA', Cadpa)
    app.component('Cloze', Cloze)
    app.component('Baseline', Baseline)
    app.component('FileWidget', FileWidget)
    app.component('Formula', Formula)
  },
} satisfies Theme
