package main

import (
	"encoding/json" // Paquete para trabajar con JSON
	"fmt"
	"log"
	"net/http" // Paquete para crear servidores HTTP
	"os"
	"strings"
	"time" // Paquete para obtener la fecha y hora
)

// Definimos una estructura para nuestra respuesta JSON.
type GreetingResponse struct {
	Message   string `json:"message"`
	Timestamp string `json:"timestamp"`
}

// El manejador principal de nuestra API
func greetHandler(w http.ResponseWriter, r *http.Request) {
	log.Printf("Recibida petición a: %s", r.URL.Path)

	// Extraemos el nombre desde la URL.
	name := strings.TrimPrefix(r.URL.Path, "/api/greet/")
	if name == "" {
		name = "Mundo" // Usamos un nombre por defecto
	}

	// Leemos el saludo base desde la variable de entorno
	greeting := os.Getenv("GREETING_MESSAGE")
	if greeting == "" {
		greeting = "Hola,"
	}

	// Creamos el mensaje final
	finalMessage := fmt.Sprintf("%s %s!", greeting, name)

	// Creamos la estructura de la respuesta
	response := GreetingResponse{
		Message:   finalMessage,
		Timestamp: time.Now().UTC().Format(time.RFC3339),
	}

	// Establecemos la cabecera para indicar que la respuesta es JSON
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusOK)

	// Codificamos nuestra estructura a JSON y la enviamos como respuesta
	json.NewEncoder(w).Encode(response)
}

func healthHandler(w http.ResponseWriter, r *http.Request) {
	w.WriteHeader(http.StatusOK)
	fmt.Fprintln(w, "OK")
}

func main() {
	// Registramos nuestras rutas
	http.HandleFunc("/api/greet/", greetHandler)
	http.HandleFunc("/health", healthHandler)

	log.Println("Servidor API JSON iniciado en el puerto 8080...")
	if err := http.ListenAndServe(":8080", nil); err != nil {
		log.Fatal(err)
	}
}