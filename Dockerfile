# --- Etapa 1: Compilación (Builder) ---
# Se define un argumento para poder cambiar la versión de Go fácilmente.
ARG GO_VERSION=1.22
# Se inicia la primera etapa usando una imagen de Go sobre Alpine Linux.
# Se le da el alias 'builder' para poder referenciarla más tarde.
FROM golang:${GO_VERSION}-alpine AS builder

# Se añaden metadatos a la imagen para documentarla.
LABEL maintainer="tu.nombre@email.com" \
      version="3.0" \
      description="Servidor web JSON interactivo en Go."

# Se establece el directorio de trabajo dentro del contenedor.
WORKDIR /app

# ---- INICIO DE LA CORRECCIÓN ----
# Se copia primero el archivo de módulos.
COPY go.mod ./

# Se descargan las dependencias (buena práctica para la caché).
RUN go mod download
# ---- FIN DE LA CORRECCIÓN ----

# Se copia el código fuente de Go al directorio de trabajo.
COPY main.go .

# Se compila la aplicación.
# CGO_ENABLED=0 asegura que se cree un binario estático, sin dependencias externas.
# -o /app/main nombra al archivo ejecutable de salida como 'main'.
RUN CGO_ENABLED=0 go build -o /app/main .


# --- Etapa 2: Imagen Final (Release) ---
# Se inicia la segunda etapa usando una imagen base de Alpine Linux.
FROM alpine:latest

# Se instala el paquete 'curl' dentro de la imagen.
# Es necesario para que el comando del HEALTHCHECK pueda funcionar.
RUN apk --no-cache add curl

# Se establece una variable de entorno con un valor por defecto que la aplicación podrá leer al iniciarse.
ENV GREETING_MESSAGE="Hola desde Go,"

# Se copia ÚNICAMENTE el binario compilado desde la etapa 'builder' a la imagen final.
COPY --from=builder /app/main .

# Se crea un grupo y un usuario sin privilegios para ejecutar la aplicación.
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Se cambia al usuario sin privilegios.
USER appuser

# Se documenta que la aplicación dentro del contenedor usará el puerto 8080.
EXPOSE 8080

# Se define un chequeo de salud. Docker ejecutará este comando periódicamente para asegurarse de que la aplicación sigue funcionando correctamente.
HEALTHCHECK --interval=15s --timeout=3s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:8080/health || exit 1

# Se define el comando que se ejecutará cuando el contenedor inicie, en este caso, el binario de nuestra aplicación.
CMD ["./main"]