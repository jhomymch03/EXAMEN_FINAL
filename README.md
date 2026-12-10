# TDC-13-EX · React, GitHub Actions y Docker Hub

Página React con contador, tres tests de interacción, imagen Nginx y Docker Compose.
El despliegue a OCI queda pendiente hasta acordar los datos de la instancia con el usuario.
Todavía no hay una IP pública ni se afirma que el despliegue esté realizado.

## Ejecutar localmente

Se requiere Node.js 24 y Docker con Compose.

~~~sh
npm ci
npm test
npm run build
npm run dev
~~~

Con contenedor:

~~~sh
docker compose up -d --build --wait
~~~

Abrir http://localhost:8080. Salud: http://localhost:8080/health.
Detener con `docker compose down`.

## Ramas y automatización

- Trabajar en `dev` y abrir un pull request hacia `main`.
- Los push a `dev` y `main` ejecutan tests, build, prueba HTTP del contenedor y publicación.
- Los pull requests a ambas ramas ejecutan las comprobaciones sin publicar ni usar credenciales.
- `dev` publica `usuario/tdc-13-react:dev`.
- `main` publica `usuario/tdc-13-react:main` y `:latest`.
- Cada publicación también incluye `:sha-<commit completo>`, para identificar la versión.
- Las imágenes publicadas soportan AMD64 y ARM64.
- El resumen de cada ejecución en GitHub Actions muestra el resultado y los enlaces.
- Ningún workflow crea recursos o despliega a OCI todavía.

## Configuración de GitHub y Docker Hub

Crear o seleccionar el repositorio GitHub y un repositorio Docker Hub.
En GitHub, Settings → Secrets and variables → Actions:

| Tipo | Nombre | Valor |
| --- | --- | --- |
| Variable | DOCKERHUB_USERNAME | Usuario de Docker Hub |
| Variable | DOCKERHUB_REPOSITORY | Nombre del repositorio; por defecto tdc-13-react |
| Secret | DOCKERHUB_TOKEN | Token de Docker Hub con permiso de escritura para el repositorio |

No guardar tokens en el código, .env ni el chat. Configurar el token directamente como secret.
Una vez conectado el remoto:

~~~sh
git push -u origin main
git push -u origin dev
~~~

Para probar una publicación local desde Bash, definiendo los valores reales:

~~~sh
export DOCKER_IMAGE=usuario/tdc-13-react
export IMAGE_TAG=dev
export COMMIT_SHA=$(git rev-parse HEAD)
docker login
docker buildx create --name tdc13-builder --driver docker-container --use
docker compose -f compose.yaml -f compose.publish.yaml build --push
~~~

## Etapa final: OCI (pendiente)

Al terminar CI y la publicación, solicitar al usuario la instancia, IP pública,
usuario SSH, acceso mediante clave y autorización para desplegar. Confirmar también
si el repositorio Docker Hub es público o privado. No se necesita compartir la
clave privada ni tokens por chat.

`compose.deploy.yaml` está separado para descargar la imagen publicada sin compilar
en el servidor. En OCI se usará una etiqueta del commit aprobado y puerto 80.
Antes de ejecutar habrá que configurar Docker, acceso SSH y las reglas de red.
No ejecutar todavía ni crear recursos de pago.

La evidencia final será:
1. La URL pública `http://<IP_PUBLICA>` respondiendo con la página.
2. El enlace al workflow exitoso y la imagen del mismo commit.

## Referencias

- https://docs.docker.com/build/ci/github-actions/
- https://docs.docker.com/reference/cli/docker/compose/push/
- https://vite.dev/guide/
