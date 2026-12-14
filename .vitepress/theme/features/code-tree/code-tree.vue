<script setup lang="ts">
import { TreeRoot, TreeItem } from 'reka-ui'
import { computed, ref } from 'vue'

interface Entry {
  path: string
  children?: Entry[]
  slot?: string
  icon?: string
}
const props = defineProps<{ items: Entry[]; initial: string }>()
const current = ref(props.initial)

const dataTitle = (item: Entry) => {
  return item.path + (item.icon ? ` ~${item.icon}~` : '')
}

const allFolders = computed(() => {
  const folders: string[] = []
  const collectFolders = (entries: Entry[]) =>
    entries.forEach((entry) => {
      if (!entry.children) return
      folders.push(entry.path)
      collectFolders(entry.children)
    })
  collectFolders(props.items)
  return folders
})

const ancestors = (path: string) =>
  path
    .split('/')
    .slice(0, -1)
    .map((_, i, parts) => parts.slice(0, i + 1).join('/'))

const selected = computed(() => {
  let entries = props.items
  for (const path of ancestors(current.value))
    entries = entries.find((entry) => entry.path === path)!.children!
  return entries.find((entry) => entry.path === current.value)!
})
</script>

<template>
  <div class="code-tree">
    <TreeRoot
      v-slot="{ flattenItems }"
      class="code-tree-files"
      aria-label="项目文件"
      :items="items"
      :get-key="(entry) => entry.path"
      :model-value="selected"
      :default-expanded="allFolders"
    >
      <TreeItem
        v-for="item in flattenItems"
        :key="item._id"
        v-bind="item.bind"
        class="code-tree-entry"
        :style="{ '--indent-level': item.level - 1 }"
        @select.prevent="item.value.slot && (current = item.value.path)"
      >
        <span v-if="item.value.children" class="code-tree-folder" aria-hidden="true"></span
        ><span v-else class="code-tree-file" :data-title="dataTitle(item.value)" aria-hidden="true"></span
        ><span class="code-tree-label">{{ item.value.path.split('/').at(-1) }}</span>
      </TreeItem>
    </TreeRoot>
    <div class="code-tree-preview"><slot :name="selected.slot" /></div>
  </div>
</template>

<style lang="scss" scoped>
.code-tree {
  --height-control: 35rem;
  height: var(--height-control);
  display: grid;
  grid-template-columns: minmax(9em, 30%) minmax(0, 1fr);
  margin-block: 1rem;
  overflow: hidden;
  border: 1px solid var(--vp-c-divider);
  background-color: var(--vp-c-bg);
  border-radius: 8px;
  --indent-size: 1.25em;
}

.code-tree-files {
  height: var(--height-control);
  box-sizing: border-box;
  overflow: auto;
  margin: 0 !important;
  padding: 0.5em;
  border-inline-end: 1px solid var(--vp-c-divider);
  user-select: none;
}

.code-tree-entry {
  align-items: center;
  margin: 0;
  margin-inline-start: calc(var(--indent-level) * var(--indent-size));
  padding: 0.3em 0.6em;
  display: grid;
  align-items: center;
  grid-template-columns: auto 1fr;
  gap: 0.32em;
  cursor: pointer;
  transition: background-color 0.2s;
  border-radius: 0.3rem;
  font-size: 0.9rem;

  & + & {
    margin-top: 0.2rem;
  }
  &:hover {
    background-color: var(--vp-c-default-soft);
  }
  &[data-selected] {
    background-color: var(--vp-c-brand-soft);
  }
  &:focus-visible {
    outline: 2px solid var(--vp-c-brand-1);
    outline-offset: -2px;
  }

  .code-tree-label {
    white-space: nowrap;
    overflow: hidden;
    word-break: break-all;
    text-overflow: ellipsis;
  }
}

.code-tree-folder::before,
.code-tree-file::before,
.code-tree-preview :deep(.code-tree-title)::before {
  content: '';
  display: inline-block;
  width: 1rem;
  height: 1rem;
  font-size: 1rem;
  vertical-align: -0.18em;
  background: var(--icon, var(--default-icon)) center / contain no-repeat;
}

.code-tree-folder {
  --default-icon: url('./assets/folder-light.svg');
  .dark & {
    --default-icon: url('./assets/folder-dark.svg');
  }
  .code-tree-entry[data-expanded] & {
    --default-icon: url('./assets/folder-open-light.svg');
    .dark & {
      --default-icon: url('./assets/folder-open-dark.svg');
    }
  }
}

.code-tree-file,
.code-tree-preview :deep(.code-tree-title) {
  --default-icon: url('./assets/file-light.svg');
  .dark & {
    --default-icon: url('./assets/file-dark.svg');
  }
}

.code-tree-preview {
  height: var(--height-control);
  display: grid;
  grid-template-rows: auto 1fr;
  :deep(.code-tree-title) {
    padding: 0.7rem 1rem;
    font-weight: bold;
    border-bottom: 1px solid var(--vp-c-divider);
    display: grid;
    align-items: center;
    grid-template-columns: auto 1fr;
    gap: 0.4em;
    text-overflow: ellipsis;
    white-space: nowrap;
    overflow: hidden;
  }
  :deep(.code-block.code-block) {
    margin: 0 !important;
    border-radius: 0 !important;
    pre.shiki {
      padding: 1rem 0;
      height: 100%;
      code {
        padding: 0 1rem;
      }
    }
  }
}

@media (max-width: 640px) {
  .code-tree {
    grid-template-columns: minmax(0, 1fr);
    --height-control: auto;
  }
  .code-tree-files {
    border-inline-end: 0;
    border-bottom: 1px solid var(--vp-c-divider);
  }
}
</style>
