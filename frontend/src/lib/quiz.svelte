<script lang="ts">
  import { getQuestion } from "./api";
  import { getSolution } from "./api";

  import type { Quiz, Solution } from "./model";

  let data: Promise<Quiz> | null = $state(null);
  let solution: Promise<Solution> | null = $state(null);

  let tipp: number | null = $state(null);

  let isSolution: boolean = $state(false);

  async function fetchQuestion() {
    isSolution = false;
    tipp = null;
    data = getQuestion();
  }

  async function findSolution(tippid: number, questionID: number) {
    isSolution = true;
    tipp = tippid;
    solution = getSolution(questionID);
  }

  fetchQuestion();
</script>

{#if isSolution}
  {#if solution && data}
    {#await data}
      <p>Loading...</p>
    {:then quiz}
      {#if quiz}
        <div>
          <p>{quiz.question}</p>
          {#await solution then sol}
            {#each quiz.answares as answares}
              {#if answares.id === sol.solutionid}
                <button disabled class="correct">{answares.answare}</button>
              {:else if answares.id === tipp}
                <button disabled class="dang">{answares.answare}</button>
              {:else}
                <button disabled>{answares.answare}</button>
              {/if}
            {/each}
            {#if tipp && sol.solutionid && tipp === sol.solutionid}
              <p>Helyes válasz!</p>
            {:else}
              <p>Sanjos nem jó válasz...</p>
            {/if}
          {/await}
        </div>
      {/if}
    {:catch error}
      <p>Error: {error.message}</p>
    {/await}
  {/if}

  <div>
    <button onclick={fetchQuestion}>Next</button>
  </div>
{:else if data}
  {#await data}
    <p>Loading...</p>
  {:then quiz}
    {#if quiz}
      <div>
        <p>{quiz.question}</p>
        {#each quiz.answares as answares}
          <button onclick={() => findSolution(answares.id, quiz.id)}
            >{answares.answare}</button
          >
        {/each}
      </div>
    {/if}
  {:catch error}
    <p>Error: {error.message}</p>
  {/await}
{/if}

<style>
  .correct {
    color: green;
  }
  .dang {
    color: red;
  }
</style>
