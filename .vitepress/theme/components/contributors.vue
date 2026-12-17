<template>
  <h4 v-if="displayEnabled" id="contributor-title">本文贡献者</h4>
  <div
    id="contributors"
    v-if="displayEnabled"
    :class="{
      'row-2': contributorList.length % 3 && !(contributorList.length % 2),
    }"
  >
    <div v-for="person in contributorList" class="contributor">
      <img :src="person.avatar" class="avatar" />
      <span class="name">{{ person.name }}</span>
      <span class="login">{{ person.login }}</span>
      <a
        class="github-link vpi-social-github"
        :href="`https://github.com/${person.login}/`"
        aria-label="github"
        target="_blank"
      ></a>
    </div>
  </div>
  <div class="doc-source">
    <p class="VPDocSource">
      文章源网址：<a :href="link" class="VPDocSourceLink">{{ link }}</a
      >，采用 知识共享署名 4.0 许可协议 进行许可，若转载请标明出处。
    </p>
  </div>
</template>

<script lang="ts" setup>
import { createShareUrl } from '#shared/short-url'
import site from '#shared/site.json'
import { useData } from 'vitepress'
import { ref, watchEffect } from 'vue'

type Contributor = {
  login: string
  name: string
  avatar: string
}

const { page, frontmatter } = useData()
const displayEnabled = ref(true)
const contributorList = ref<Contributor[]>([])
const link = ref('')

watchEffect(() => {
  if (typeof frontmatter.value.contributorList !== 'string') {
    displayEnabled.value = false
    return
  }
  contributorList.value = (
    JSON.parse(frontmatter.value.contributorList) as { name: string; login: string }[]
  ).map(({ name, login }) => ({ name, login, avatar: `/avatars/${login}.png` }))
})
watchEffect(() => {
  link.value = createShareUrl(site.baseUrl, page.value.filePath)
})
</script>

<style lang="scss" scoped>
#contributor-title {
  font-size: 20px;
  font-weight: bold;
  margin: 0;
  border-top: 1px solid var(--vp-c-divider);
  padding-top: 20px;
}

#contributors {
  display: flex;
  flex-wrap: wrap;
  justify-content: space-between;
  align-items: stretch;
  gap: 16px;
  margin: 15px 0;
}

.contributor {
  position: relative;
  padding: 15px 37px 15px 65px;
  width: max-content;
  height: 70px;
  background-color: var(--vp-c-bg-soft);
  border-radius: 8px;
  line-height: 20px;
  flex-grow: 1;
  flex-basis: 200px;

  @media (min-width: 640px) {
    max-width: calc(50% - 8px);
    #contributors.row-2 & {
      min-width: calc(50% - 8px);
    }
  }

  @media (max-width: 640px) {
    flex-basis: 100% !important;
  }

  .avatar {
    position: absolute;
    margin-right: 10px;
    border-radius: 50%;
    top: 15px;
    left: 15px;
    height: 40px;
  }

  .name {
    font-weight: bold;
    display: block;
  }

  .login {
    color: var(--vp-c-text-2);
    font-size: 14px;
  }

  .github-link {
    display: block;
    position: absolute;
    right: 17px;
    top: 50%;
    transform: translateY(-50%);
    width: 20px;
    height: 20px;
    --icon: url('https://api.iconify.design/simple-icons/github.svg');
    color: var(--vp-c-text-3);
    transition: background-color 0.2s;

    &:hover {
      background-color: var(--vp-c-text-2);
    }
    &:active {
      opacity: 0.5;
    }
  }
}

.VPDocSource {
  font-weight: bold;
}
.VPDocSourceLink {
  color: var(--vp-c-brand);
  text-decoration: underline;
  text-underline-offset: 2px;
}
.doc-source {
  display: none;
}
</style>
