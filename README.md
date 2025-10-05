# Proyecto: Servidor Web en Go Containerizado con Docker

El objetivo es demostrar la containerización de una aplicación escrita en un lenguaje compilado (Go), creando un servidor web API que responde con JSON.

---

## Tecnologías Utilizadas

* **Go (Golang)**: Lenguaje de programación compilado para crear el servidor web.
* **Go Modules**: Herramienta para la gestión de dependencias del proyecto.
* **net/http (Librería Estándar)**: Paquete nativo de Go para la creación de servicios HTTP.
* **Docker**: Plataforma para la containerización de la aplicación.

---

## Estructura del Proyecto

```
/
├── main.go          # Código fuente del servidor web JSON
├── go.mod           # Define el módulo y las dependencias del proyecto Go
├── Dockerfile       # Instrucciones para la construcción multi-etapa
└── README.md        # Este archivo
```

---

## Cómo Ejecutar el Proyecto Localmente

Para ejecutar este proyecto, necesitas tener **Docker Desktop** instalado y en ejecución.

### 1. Clonar el Repositorio

```bash
git clone [https://github.com/luissanmartinwlf/go-app.git](https://github.com/luissanmartinwlf/go-app.git)
cd NOMBRE_DEL_REPO/go-app
```

### 2. Construir la Imagen de Docker

Desde la carpeta del proyecto (`go-app`), ejecuta el siguiente comando. Reemplaza `tu-usuario-dockerhub` por tu nombre de usuario.

```bash
docker build -t tu-usuario-dockerhub/go-app:3.0 .
```

### 3. Ejecutar el Contenedor

Una vez construida la imagen, iníciala con el siguiente comando:

```bash
docker run --rm -p 8080:8080 tu-usuario-dockerhub/go-app:3.0
```

---

## Cómo Usar la API

Con el contenedor en ejecución, puedes usar una herramienta como `curl` o tu navegador para interactuar con la API.

* **Obtener el saludo por defecto:**
    * URL: `http://localhost:8080/api/greet/`
    * Comando: `curl http://localhost:8080/api/greet/`
    * Respuesta: `{"message":"Hola desde Go, Mundo!","timestamp":"..."}`

* **Obtener un saludo personalizado:**
    * URL: `http://localhost:8080/api/greet/Docker`
    * Comando: `curl http://localhost:8080/api/greet/Docker`
    * Respuesta: `{"message":"Hola desde Go, Docker!","timestamp":"..."}`

* **Verificar el estado de salud:**
    * URL: `http://localhost:8080/health`
    * Comando: `curl http://localhost:8080/health`
    * Respuesta: `OK`

---

## Imagen en Docker Hub

Una imagen pre-construida de este proyecto está disponible públicamente en Docker Hub. Puedes ejecutarla directamente:

```bash
docker run --rm -p 8080:8080 lonewolff1/go-app:3.0
```

---

## Explicación del `Dockerfile`

Este `Dockerfile` utiliza una construcción multi-etapa para optimizar el tamaño y la seguridad de la imagen final.

| Comando/Concepto | Descripción |
| :--- | :--- |
| **Etapa 1 (`builder`)** | Se usa una imagen completa de `golang` para compilar el código fuente en un único archivo binario estático. |
| `COPY go.mod ./` | **(Dependencias)** Copia el archivo que define el módulo de Go. |
| `RUN go mod download` | **(Cache)** Descarga las dependencias. Al hacerlo antes de copiar el resto del código, Docker puede reutilizar esta capa cacheada si solo cambiamos el código fuente. |
| `RUN CGO_ENABLED=0 go build ...` | Compila la aplicación, generando un ejecutable que no tiene dependencias externas del sistema operativo. |
| **Etapa 2 (`release`)** | Se usa una imagen base minimalista (`alpine`) para la imagen final. Esto reduce drásticamente el tamaño y la superficie de ataque. |
| `COPY --from=builder ...` | Copia **únicamente** el binario compilado desde la etapa `builder` a la etapa final. |
| `HEALTHCHECK ...` | Define un comando que Docker ejecuta periódicamente para verificar que la aplicación dentro del contenedor está respondiendo correctamente. |
| `USER appuser` | La aplicación se ejecuta con un usuario sin privilegios para minimizar los riesgos de seguridad. |