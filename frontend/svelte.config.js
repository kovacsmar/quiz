import adapter from "@sveltejs/adapter-static";
import { vitePreprocess } from "@sveltejs/vite-plugin-svelte";

const config = {
  preprocess: vitePreprocess(),
  kit: {
    adapter: adapter({
      spa: true, // Enable SPA mode
      fallback: "index.html", // Specify the fallback file
    }),
  },
};

export default config;
