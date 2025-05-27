import type { Quiz } from "./model";
import type { Solution } from "./model";

export const getQuestionURL = import.meta.env.VITE_GET_URL;

export const getSolutionURL = import.meta.env.VITE_SOLUTION_URL;

export async function getQuestion(): Promise<Quiz> {
  const response = await fetch(getQuestionURL, {
    method: "GET",
  });

  if (!response.ok) {
    throw new Error(`HTTP error! Status: ${response.status}`);
  }
  let data = await response.json();

  return data as Quiz;
}

export async function getSolution(questionID: number): Promise<Solution> {
  const response = await fetch(`${getSolutionURL}/${questionID}`, {
    method: "GET",
  });

  if (!response.ok) {
    throw new Error(`HTTP error! Status: ${response.status}`);
  }
  let data = await response.json();

  return data as Solution;
}
