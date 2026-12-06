package main

import (
	"crypto/rand"
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"os"
	"strconv"
	"strings"
	"time"
)

type PriceResponse struct {
	Currency string  `json:"currency"`
	Price    float64 `json:"price"`
}

func envFloat(name string, fallback float64) float64 {
	value, err := strconv.ParseFloat(os.Getenv(name), 64)
	if err != nil {
		return fallback
	}
	return value
}

func randomPercent(percent float64) bool {
	if percent <= 0 {
		return false
	}
	if percent >= 100 {
		return true
	}
	var value [1]byte
	_, err := rand.Read(value[:])
	if err != nil {
		return false
	}
	return float64(value[0])/255.0*100.0 < percent
}

func busyLoop(duration time.Duration) {
	end := time.Now().Add(duration)
	for time.Now().Before(end) {
	}
}

func main() {
	cpuDelayMs, _ := strconv.Atoi(os.Getenv("CPU_DELAY_MS"))
	errorPercent := envFloat("ERROR_PERCENT", 0)
	slowPercent := envFloat("SLOW_PERCENT", 0)
	slowDelayMs, _ := strconv.Atoi(os.Getenv("SLOW_DELAY_MS"))
	if cpuDelayMs > 0 {
		log.Printf("CPU injection enabled: %dms", cpuDelayMs)
	}

	mux := http.NewServeMux()
	mux.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
		w.Header().Set("Content-Type", "application/json")
		fmt.Fprint(w, `{"status":"ok"}`)
	})
	mux.HandleFunc("/price", func(w http.ResponseWriter, r *http.Request) {
		if cpuDelayMs > 0 {
			busyLoop(time.Duration(cpuDelayMs) * time.Millisecond)
		}
		if randomPercent(slowPercent) && slowDelayMs > 0 {
			time.Sleep(time.Duration(slowDelayMs) * time.Millisecond)
		}
		if randomPercent(errorPercent) {
			http.Error(w, "injected pricing error", http.StatusInternalServerError)
			return
		}

		w.Header().Set("Content-Type", "application/json")
		json.NewEncoder(w).Encode(PriceResponse{
			Currency: "EUR",
			Price: 99.90,
		})
	})

	address := os.Getenv("LISTEN_ADDR")
	if strings.TrimSpace(address) == "" {
		address = ":8080"
	}
	log.Printf("pricing-engine listening on %s", address)
	log.Fatal(http.ListenAndServe(address, mux))
}
