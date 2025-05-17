import type { Quiz } from "./model";
import type { Solution } from "./model";

export const getQuestionURL = import.meta.env.VITE_GET_URL;
export const questionApiToken = import.meta.env.VITE_QUESTION_API_TOKEN;

export const getSolutionURL = import.meta.env.VITE_SOLUTION_URL;
export const solutionApiToken = import.meta.env.VITE_SOLUTION_API_TOKEN;
export const solutionProjectID = import.meta.env.VITE_SOLUTION_PROJECT_ID;

export async function getQuestion(): Promise<Quiz> {
  const response = await fetch(getQuestionURL, {
    method: "GET",
    headers: {
      "X-Api-Key": questionApiToken,
    },
  });

  if (!response.ok) {
    throw new Error(`HTTP error! Status: ${response.status}`);
  }
  let data = await response.json();

  return data as Quiz;
}

export async function getSolution(tippID: number): Promise<Solution> {
  const response = await fetch(getSolutionURL, {
    method: "POST",
    headers: {
      "X-Api-Key": solutionApiToken,
      "X-Project-Id": solutionProjectID,
      "Content-Type": "application/json",
    },
    body: JSON.stringify({
      tippid: tippID,
    }),
  });

  if (!response.ok) {
    throw new Error(`HTTP error! Status: ${response.status}`);
  }
  let data = await response.json();

  return data as Solution;
}
