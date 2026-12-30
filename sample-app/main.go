package main

import (
	"fmt"
	"log"
	"net/http"
	"os"
)

func main() {
	port := getPort()
	http.HandleFunc("/", handler)
	log.Printf("Server starting on port %s", port)
	log.Fatal(http.ListenAndServe(":"+port, nil))
}

func handler(w http.ResponseWriter, r *http.Request) {
	fmt.Fprintf(w, "Hello from Cloud Native Buildpacks!")
}

func getPort() string {
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}
	return port
}
