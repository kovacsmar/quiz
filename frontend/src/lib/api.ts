import type { Quiz } from "./model";
import type { Solution } from "./model";

export const baseURL = import.meta.env.VITE_GET_URL;

export async function getQuestion(): Promise<Quiz> {
  const response = await fetch(`${baseURL}/questions`, {
    method: "GET",
  });

  if (!response.ok) {
    throw new Error(`HTTP error! Status: ${response.status}`);
  }
  let data = await response.json();

  return data as Quiz;
}

export async function getSolution(questionID: number): Promise<Solution> {
  const response = await fetch(`${baseURL}/questions/answer/${questionID}`, {
    method: "GET",
  });

  if (!response.ok) {
    throw new Error(`HTTP error! Status: ${response.status}`);
  }
  let data = await response.json();

  return data as Solution;
}
