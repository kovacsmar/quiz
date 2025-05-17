export interface Quiz {
  id: number;
  question: string;
  answares: { id: number; answare: string }[];
}
export interface Solution {
  tippid: number;
  solutionid: number;
  score: number;
}
