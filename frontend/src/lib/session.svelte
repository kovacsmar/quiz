<script lang="ts">
  import Quiz from "./quiz.svelte";

  let asd = localStorage.getItem("gameSession");
  console.log(asd);
  let gameSession = $state(asd ? asd : "");

  $effect(() => {
    localStorage.setItem("gameSession", gameSession);
  });

  function generateGameID(): void {
    gameSession = crypto.randomUUID();
  }
  function cancelGame(): void {
    gameSession = "";
  }
</script>

<div>
  {#if gameSession === ""}
    <button onclick={generateGameID}>Start Game</button>
  {:else}
    <Quiz />
    <button onclick={cancelGame}>Exit</button>
  {/if}
</div>

<style>
  div {
    display: flex;
    justify-content: space-around; /* aligns the items horizontally */
    align-items: center; /* aligns the items vertically */
    height: 100px;
  }
</style>
