package main

type Answare struct {
	ID      int    `json:"id"`
	Answare string `json:"answare"`
}

type Question struct {
	ID       int        `json:"id"`
	Question string     `json:"question"`
	Answares [4]Answare `json:"answares"`
}

type Solution struct {
	TippID     int `json:"tippid"`
	SolutionID int `json:"solutionid"`
	Score      int `json:"score"`
}
