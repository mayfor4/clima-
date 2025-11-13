#Proyecto Flutter - Consumo Seguro de API REST (OpenWeatherMap)

## Descripción
Aplicación Flutter que **consume la API REST de OpenWeatherMap** para consultar el clima por ciudad.  
Incluye **manejo seguro de la API key**, **validación de entrada**, **manejo de errores**, **reintentos (retry exponencial)** y **cache defensiva**.  
Cumple con las prácticas recomendadas por **OWASP** y los **criterios técnicos** del laboratorio.

---

##  Características principales
-Consumo de API REST (OpenWeatherMap)  
-Manejo seguro de secretos (`.env`)  
-HTTPS, timeouts y retry exponencial  
-Validación y sanitización de la entrada (seguridad OWASP)  
-Cache defensiva para reducir peticiones  
-Manejo de estados: cargando / error / éxito / vacío  
-Interfaz moderna y responsive  

---

## Instalación y configuración

### 1️ Clonar el repositorio
```bash
git clone https://github.com/mayfor4/flutter_weather_app.git
