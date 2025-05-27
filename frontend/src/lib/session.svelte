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

<div class="container">
  <div class="card">
    <div class="quiz-section">
      {#if gameSession !== ""}
        <Quiz />
      {/if}
    </div>
    <div class="button-section">
      {#if gameSession === ""}
        <button onclick={generateGameID}>Start Game</button>
      {:else}
        <button onclick={cancelGame}>Exit</button>
      {/if}
    </div>
  </div>
</div>

<style>
  .container {
    display: flex;
    justify-content: center; /* Center horizontally */
    align-items: center; /* Center vertically */
    min-height: 70vh; /* Full viewport height */
    margin: 0; /* Remove default margin */
  }

  .card {
    display: flex;
    flex-direction: column; /* Stack sections vertically */
    justify-content: space-between; /* Push sections apart */
    height: 600px;
    box-shadow: 0 4px 8px 0 rgba(0, 0, 0, 0.2);
    transition: 0.3s;
    border-radius: 5px;
    width: 90%;
    max-width: 700px;
    margin: auto; /* Center the card horizontally */
  }

  .quiz-section {
    flex-grow: 1; /* Allow quiz section to take available space */
    display: flex;
    justify-content: center; /* Center quiz content horizontally */
    align-items: center; /* Center quiz content vertically */
  }

  .button-section {
    display: flex;
    justify-content: center; /* Center buttons horizontally */
    margin-bottom: 120px; /* Push buttons up from the bottom edge */
  }
</style>
