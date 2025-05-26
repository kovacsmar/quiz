package main

import (
	"context"
	"encoding/json"
	"log/slog"
	"math/rand/v2"
	"net/http"
	"os"
	"regexp"
	"strconv"
	"strings"

	"github.com/aws/aws-lambda-go/events"
	"github.com/aws/aws-lambda-go/lambda"
	"github.com/aws/aws-sdk-go-v2/config"
	"github.com/aws/aws-sdk-go-v2/service/s3"
)

var (
	questions       Questions
	questionsLength int
)

const corsAllowOrigin = "*"

func init() {
	// Load AWS configuration
	cfg, err := config.LoadDefaultConfig(context.Background())
	if err != nil {
		slog.Error("Error loading AWS configuration", "message", err)
		return
	}

	client := s3.NewFromConfig(cfg)
	bucket := os.Getenv("BUCKET_NAME")
	key := "data.json"

	result, err := client.GetObject(context.Background(), &s3.GetObjectInput{
		Bucket: &bucket,
		Key:    &key,
	})
	if err != nil {
		slog.Error("Failed to get object from S3", "message", err)
		return
	}
	defer result.Body.Close()

	if err := json.NewDecoder(result.Body).Decode(&questions); err != nil {
		slog.Error("Failed to parse JSON", "message", err)
		return
	}

	questionsLength = len(questions.Questions)
}

func main() {
	lambda.Start(routes)
}

func routes(request events.APIGatewayProxyRequest) (events.APIGatewayProxyResponse, error) {
	path := strings.TrimSuffix(request.Path, "/")

	answerRegex := regexp.MustCompile(`/questions/answer/\d+/{0,1}$`)

	if path == "/questions" || path == "/questions/" {
		return questionsHandler(request)
	}

	if answerRegex.Match([]byte(path)) {
		return answerHandler(request)
	}

	return events.APIGatewayProxyResponse{
		Body:       `{"error": "Route not found"}`,
		StatusCode: http.StatusNotFound,
	}, nil
}

func randomQuestion() (Question, int) {
	i := rand.IntN(questionsLength)

	q := questions.Questions[i]

	rand.Shuffle(len(q.Answares), func(i, j int) {
		q.Answares[i], q.Answares[j] = q.Answares[j], q.Answares[i]
	})

	return q, i
}

func questionsHandler(request events.APIGatewayProxyRequest) (events.APIGatewayProxyResponse, error) {
	q, i := randomQuestion()

	res := QuestionResponse{
		ID:       i,
		Question: q.Question,
		Answares: q.Answares,
	}

	r, err := json.Marshal(res)
	if err != nil {
		slog.Error("Error marshalling json", "message", err)
		return events.APIGatewayProxyResponse{
			Body:       `{"error": "Internal Server Error"}`,
			StatusCode: 500,
		}, err
	}

	h := map[string]string{
		"Access-Control-Allow-Origin":  corsAllowOrigin,
		"Access-Control-Allow-Methods": "GET",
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

func answerHandler(request events.APIGatewayProxyRequest) (events.APIGatewayProxyResponse, error) {
	id, exists := request.PathParameters["id"]
	if !exists {
		return events.APIGatewayProxyResponse{
			StatusCode: 400,
			Body:       `{"error": "Missing id in path"}`,
		}, nil
	}

	qID, err := strconv.Atoi(id)
	if err != nil {
		return events.APIGatewayProxyResponse{
			StatusCode: 500,
			Body:       `{ "error": "Internal server error"}`,
		}, err
	}

	var tip Tipp

	if err := json.Unmarshal([]byte(request.Body), &tip); err != nil {
		return events.APIGatewayProxyResponse{
			StatusCode: 500,
			Body:       `{ "error": "Internal server error"`,
		}, nil
	}

	res := Solution{
		TippID:     tip.TippID,
		SolutionID: questions.Questions[qID].SolutionID,
	}

	r, err := json.Marshal(res)
	if err != nil {
		slog.Error("Error marshalling json", "message", err)
		return events.APIGatewayProxyResponse{
			Body:       `{"error": "Internal Server Error"}`,
			StatusCode: 500,
		}, err
	}

	h := map[string]string{
		"Access-Control-Allow-Origin":  corsAllowOrigin,
		"Access-Control-Allow-Methods": "POST",
		"Access-Control-Allow-Headers": "Content-Type",
	}

	if request.HTTPMethod == "POST" {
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
