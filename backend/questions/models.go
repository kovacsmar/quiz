package main

type Answare struct {
	ID      int    `json:"id"`
	Answare string `json:"answare"`
}

type Question struct {
	Question   string    `json:"question"`
	Answares   []Answare `json:"answares"`
	SolutionID int       `json:"solutionid"`
}

type QuestionResponse struct {
	ID       int       `json:"id"`
	Question string    `json:"question"`
	Answares []Answare `json:"answares"`
}

type Questions struct {
	Questions []Question `json:"questions"`
}

type Solution struct {
	TippID     int `json:"tippid"`
	SolutionID int `json:"solutionid"`
}

type Tipp struct {
	TippID int `json:"tippid"`
}
