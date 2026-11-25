# Guía de trabajo colaborativo con Git y GitHub (Windows)

## 1. Instalar Git

Descargar Git for Windows desde:

https://git-scm.com/downloads/win

Durante la instalación se pueden mantener las opciones predeterminadas.

Una vez instalado, abrir **Git Bash** desde el menú de inicio de Windows.

Comprobar la instalación:

```bash
git --version
```

## 2. Configurar la identidad de Git

Cada integrante debe configurar su nombre y correo electrónico:

```bash
git config --global user.name "Nombre Apellido"
git config --global user.email "correo@ejemplo.com"
```

Comprobar la configuración:

```bash
git config --global --list
```

## 3. Configurar SSH para GitHub

Cada integrante debe generar su propia clave SSH.

### 3.1. Generar una clave SSH

En Git Bash ejecutar:

```bash
ssh-keygen -t ed25519 -C "correo@ejemplo.com"
```

Cuando pregunte dónde guardar la clave, presionar `Enter` para aceptar la ubicación predeterminada.

Se recomienda establecer una contraseña (*passphrase*) para proteger la clave privada.

Se generarán dos archivos:

- `id_ed25519`: clave privada.
- `id_ed25519.pub`: clave pública.

### 3.2. Iniciar el agente SSH

```bash
eval "$(ssh-agent -s)"
```

Agregar la clave privada:

```bash
ssh-add ~/.ssh/id_ed25519
```

### 3.3. Registrar la clave pública en GitHub

Ejecutar:

```bash
cat ~/.ssh/id_ed25519.pub
```

Copiar toda la línea que aparece.

Ingresar a:

https://github.com/settings/ssh/new

Registrar la clave con los siguientes datos:

- **Title:** Nombre del computador.
- **Key type:** Authentication Key.
- **Key:** Contenido de `id_ed25519.pub`.

**Importante:** nunca compartir la clave privada `id_ed25519`. Solamente se registra la clave pública `.pub`.

### 3.4. Configurar SSH para la red de la universidad

Como la red de la universidad restringe las conexiones SSH por el puerto 22, utilizaremos el puerto 443.

En Git Bash ejecutar:

```bash
nano ~/.ssh/config
```

Agregar:

```sshconfig
Host github.com
    HostName ssh.github.com
    User git
    Port 443
    IdentityFile ~/.ssh/id_ed25519
    IdentitiesOnly yes
```

Guardar con `Ctrl + O`, presionar `Enter` y salir con `Ctrl + X`.

Si `nano` no está disponible, se puede crear el archivo desde el Bloc de notas:

```bash
notepad ~/.ssh/config
```

### 3.5. Comprobar la conexión

```bash
ssh -T git@github.com
```

Si todo está correctamente configurado, aparecerá:

```text
Hi USUARIO! You've successfully authenticated,
but GitHub does not provide shell access.
```

## 4. Descargar el proyecto

Cada integrante debe clonar el repositorio una sola vez.

Primero, ubicarse en la carpeta donde desea guardar el proyecto. Por ejemplo:

```bash
cd ~/Documents
```

Clonar el repositorio:

```bash
git clone git@github.com:juvasquezo/impurity-binding-energy-heterojunctions.git
```

Ingresar al directorio:

```bash
cd impurity-binding-energy-heterojunctions
```

Comprobar la conexión remota:

```bash
git remote -v
```

## 5. Flujo de trabajo diario

Se utilizarán ramas independientes para evitar modificar directamente la versión principal del proyecto.

### 5.1. Actualizar el proyecto

Antes de comenzar cada sesión:

```bash
git switch main
git pull origin main
```

### 5.2. Crear una rama de trabajo

Cada integrante debe crear una rama para desarrollar una tarea específica:

```bash
git switch -c nombre-de-la-rama
```

Ejemplos:

```bash
git switch -c calculo-energia
git switch -c modelo-fisico
git switch -c graficas
git switch -c documentacion
```

### 5.3. Guardar los cambios

Consultar el estado del repositorio:

```bash
git status
```

Preparar los archivos modificados:

```bash
git add .
```

Guardar los cambios:

```bash
git commit -m "Descripcion de los cambios realizados"
```

### 5.4. Subir los cambios a GitHub

Primera vez que se sube una rama:

```bash
git push -u origin nombre-de-la-rama
```

En los siguientes envíos:

```bash
git push
```

### 5.5. Integrar los cambios

Una vez subidos los cambios:

1. Entrar al repositorio en GitHub.
2. Abrir **Pull requests**.
3. Seleccionar **New pull request**.
4. Elegir `main` como rama de destino.
5. Elegir la rama donde se realizaron los cambios.
6. Crear el Pull Request.
7. Esperar la revisión y aprobación del administrador.

Una vez aprobado, los cambios se integrarán a `main`.

## 6. Comandos útiles

| Comando | Función |
|---|---|
| `git status` | Consultar el estado del repositorio. |
| `git branch` | Mostrar ramas locales. |
| `git branch -a` | Mostrar todas las ramas. |
| `git switch main` | Cambiar a la rama principal. |
| `git switch nombre-rama` | Cambiar de rama. |
| `git pull origin main` | Descargar cambios de main. |
| `git log --oneline` | Consultar el historial. |
| `git diff` | Consultar modificaciones. |
| `git remote -v` | Consultar repositorios remotos. |

## 7. Reglas de trabajo

1. No modificar directamente la rama `main`.
2. Actualizar el proyecto antes de comenzar a trabajar.
3. Cada integrante debe trabajar en su propia rama.
4. Realizar commits con mensajes descriptivos.
5. Subir los cambios mediante `git push`.
6. Integrar los cambios mediante Pull Requests.
7. No subir archivos temporales, ejecutables innecesarios ni entornos virtuales.
8. No compartir claves privadas ni credenciales.

## 8. Resumen del flujo habitual

```bash
# Actualizar la rama principal
git switch main
git pull origin main

# Cambiar a la rama de trabajo
git switch nombre-de-la-rama

# Realizar modificaciones en el código

# Preparar cambios
git add .

# Crear commit
git commit -m "Descripcion de los cambios"

# Subir cambios
git push
```

Después de subir los cambios, crear un Pull Request en GitHub para solicitar su integración a `main`.

---

**Repositorio:** impurity-binding-energy-heterojunctions

**Plataforma:** GitHub

**Sistema operativo:** Windows

**Terminal:** Git Bash

**Autenticación:** SSH mediante puerto 443

**Rama principal:** `main`
