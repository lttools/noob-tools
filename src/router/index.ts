import { createRouter, createWebHistory } from 'vue-router'
import HomeView from '../views/HomeView.vue'

const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    {
      path: '/',
      name: 'home',
      component: HomeView,
    },
    {
      path: '/tools',
      name: 'tools',
      component: () => import('../views/ToolsView.vue'),
    },
    {
      path: '/about',
      name: 'about',
      // route level code-splitting
      // this generates a separate chunk (About.[hash].js) for this route
      // which is lazy-loaded when the route is visited.
      component: () => import('../views/AboutView.vue'),
    },
    {
      path: '/heic-converter',
      name: 'heic-converter',
      component: () => import('../modules/heic-converter/HeicConverter.vue'),
    },
    {
      path: '/image-to-base64',
      name: 'image-to-base64',
      component: () => import('../modules/image-to-base64/ImageToBase64.vue'),
    },
    {
      path: '/image-compressor',
      name: 'image-compressor',
      component: () => import('../modules/image-compressor/ImageCompressor.vue'),
    },
    {
      path: '/json-formatter',
      name: 'json-formatter',
      component: () => import('../modules/json-formatter/JsonFormatter.vue'),
    },
    {
      path: '/text-compare',
      name: 'text-compare',
      component: () => import('../modules/text-compare/TextCompare.vue'),
    },
  ],
})

export default router
