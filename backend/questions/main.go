package main

import (
	"encoding/json"

	"github.com/aws/aws-lambda-go/events"
	"github.com/aws/aws-lambda-go/lambda"
)

var questions = make([]Question, 0)

func handler(request events.APIGatewayProxyRequest) (events.APIGatewayProxyResponse, error) {
	r, err := json.Marshal(questions[0])
	if err != nil {
		return events.APIGatewayProxyResponse{
			Body:       `{"error": "Internal Server Error"}`,
			StatusCode: 500,
		}, err
	}

	h := map[string]string{
		"Access-Control-Allow-Origin":  "*",
		"Access-Control-Allow-Methods": "GET, OPTIONS",
		"Access-Control-Allow-Headers": "Content-Type",
	}

	if request.HTTPMethod == "GET" {
		return events.APIGatewayProxyResponse{
			Headers:    h,
			Body:       string(r),
			StatusCode: 200,
		}, nil
	}

	return events.APIGatewayProxyResponse{
		Headers:    h,
		Body:       `{"error": "Method Not Allowed"}`,
		StatusCode: 405,
	}, nil
}

func init() {
	q := Question{
		ID:       0,
		Question: "Négy lába van, asztal, de nem szék?",
		Answares: [4]Answare{
			{
				ID:      0,
				Answare: "kecske",
			},
			{
				ID:      1,
				Answare: "szék",
			},
			{
				ID:      2,
				Answare: "asztal",
			},
			{
				ID:      3,
				Answare: "Attila",
			},
		},
	}

	questions = append(questions, q)
}

func main() {
	lambda.Start(handler)
}
