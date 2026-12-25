# Prime: Amazon Prime Video Clone

A Java web app that recreates the look of a video streaming site. It is packaged as a WAR file and runs on Apache Tomcat 9, either directly or in Docker.

This is a learning project for practicing Java builds and deployment. It is not affiliated with Amazon, and it has no real accounts, payments, or video catalog.

![Animated architecture diagram: Prime: Video Streaming Clone](docs/images/architecture.svg)

## Contents

- [What the app does](#what-the-app-does)
- [How it works](#how-it-works)
- [Requirements](#requirements)
- [Get the code](#get-the-code)
- [Option A: Docker](#option-a-docker)
- [Option B: Tomcat 9](#option-b-tomcat-9)
- [Verify the deployment](#verify-the-deployment)
- [Build with Jenkins](#build-with-jenkins)
- [Troubleshooting](#troubleshooting)
- [Known issues](#known-issues)

## What the app does

| Page | URL | What it shows |
|---|---|---|
| Welcome | `/` | Loading screen that redirects to `/home` |
| Home | `/home` | Featured title and content rows |
| Browse | `/browse` | Nine genres with sample movies |
| Details | `/details?id=1` | Description, cast, and episodes |
| Watch | `/watch?id=1` | Video player and episode list |
| Search | `/search?q=reacher` | Title search over eight sample shows and movies |
| Profile | `/profile` | Sample account, watch history, and watchlist |

All content is sample data written into the Java code and JSP pages. There is no database, login, or saved data: for example, watchlist changes disappear when the page reloads. The Details and Watch pages show the same title whatever `id` you use.

## How it works

| Part | Technology |
|---|---|
| Language | Java 21 |
| Backend | Java Servlets 4.0 (`javax.servlet`) |
| Pages | JSP and JSTL 1.2 |
| Frontend | HTML, CSS, JavaScript |
| Build | Maven, producing `target/amazon-prime-clone.war` |
| Server | Apache Tomcat 9 |

```
Prime/
├── Dockerfile                  Builds the WAR and runs it on Tomcat
├── Jenkinsfile                 Builds the WAR and the image, then checks every page
├── pom.xml                     Maven dependencies and build settings
└── src/main/
    ├── java/.../servlets/      One servlet per page
    ├── resources/movies.json   Sample data (not used by the app yet)
    └── webapp/
        ├── WEB-INF/web.xml     Maps URLs to servlets
        ├── index.jsp           Welcome page
        ├── views/              Main pages
        ├── partials/           Shared header and footer
        └── assets/             CSS and JavaScript
```

## Requirements

| Requirement | Option A: Docker | Option B: Tomcat |
|---|---|---|
| Git | Yes | Yes |
| Docker, running | Yes | No |
| JDK 21 or newer | No | Yes |
| Maven 3.9 or newer | No | Yes |
| **Tomcat 9.0.x** (not 10 or 11) | Included in the image | Yes |
| Memory | About 2 GB free (Java can use up to 1 GB) | About 1 GB free |
| Free port | 8080, or another you choose | 8080, or another you choose |

You also need:

- **Access to this repository.** It is private, so sign in first with `gh auth login`.
- **Internet access on the server** to download dependencies during the build.
- **Internet access in the browser.** Images, icons, and video load from Unsplash, cdnjs, and Google Storage.
- **An open firewall port** if other people will visit the app. On AWS EC2, allow the port in the instance's security group.

No environment variables, passwords, or database setup are needed.

**Why Tomcat 9?** Tomcat 10 renamed Java's web packages from `javax.*` to `jakarta.*`. This app uses the `javax.*` names, so its servlets cannot load on Tomcat 10 or newer.

## Get the code

```bash
gh repo clone the-jodingo/Prime
cd Prime
```

## Option A: Docker

Recommended for most deployments, because you don't need to install Java, Maven, or Tomcat.

**1. Build the image:**

```bash
docker build -t prime-app .
```

**2. Start the app:**

```bash
docker run -d --name prime --restart unless-stopped -p 8080:8080 prime-app
```

If port 8080 is taken (Jenkins uses it by default), change the **first** number, such as `-p 8081:8080`.

**3. Open** <http://localhost:8080>, then [verify the deployment](#verify-the-deployment).

Useful commands:

```bash
docker logs -f prime     # watch the logs
docker stop prime        # stop the app
docker rm -f prime       # remove the container, e.g. before running a new version
```

## Option B: Tomcat 9

Set `CATALINA_HOME` to your Tomcat folder first:

```bash
export CATALINA_HOME=/path/to/apache-tomcat-9
```

**1. Build the WAR:**

```bash
mvn clean package
```

**2. Copy it to Tomcat:**

```bash
cp target/amazon-prime-clone.war "$CATALINA_HOME/webapps/"
```

**3. Start Tomcat** (if it is already running, it deploys the WAR automatically):

```bash
"$CATALINA_HOME/bin/startup.sh"
```

**4. Open** <http://localhost:8080/amazon-prime-clone/>

The WAR's filename becomes part of the URL. To serve the app from `/` instead, copy the WAR as `ROOT.war`. This replaces any app Tomcat already serves there.

To change the port, edit `<Connector port="8080"` in `$CATALINA_HOME/conf/server.xml` and restart Tomcat.

To stop Tomcat:

```bash
"$CATALINA_HOME/bin/shutdown.sh"
```

## Verify the deployment

Check `/home`, **not `/`**. The welcome page loads even when the rest of the app is broken. The Docker health check has the same blind spot, so a "healthy" container is not proof that the app works.

```bash
BASE=http://localhost:8080    # Option B: http://localhost:8080/amazon-prime-clone

for page in home browse "search?q=reacher" "watch?id=1" profile; do
  curl -s -o /dev/null -w "%{http_code}  $page\n" "$BASE/$page"
done
```

Every line should start with `200`.

## Build with Jenkins

1. Install the Pipeline, Git, Timestamper and Workspace Cleanup plugins. The agent needs Docker.
2. In **Manage Jenkins > Tools**, add a JDK named `jdk21` and a Maven named `maven3`.
3. Create a Pipeline job: *Pipeline script from SCM*, Git, this repository's URL, branch `*/master`.
4. Select **Build Now**. The pipeline builds the WAR and the image, then loads every page once.

## Troubleshooting

| Problem | Likely cause | Fix |
|---|---|---|
| `/` loads, but other pages return 500 with `ClassNotFoundException` | Running on Tomcat 10 or newer | Use Tomcat 9 |
| `port is already allocated` or `Address already in use` | Another program, often Jenkins, has the port | Use another port |
| 404 on Tomcat | The app name is missing from the URL | Add `/amazon-prime-clone/`, or deploy as `ROOT.war` |
| `release version 21 not supported` | Maven is using an older JDK | Install JDK 21 or newer and point `JAVA_HOME` to it |
| `Cannot connect to the Docker daemon` | Docker isn't running | Start Docker Desktop, or the Docker service on Linux |
| Works on the server but not from elsewhere | The port is blocked | Open it in the firewall or security group |
| Images or icons are missing | The browser can't reach external sites | Check internet access and content blockers |

## Known issues

- **Video doesn't play:** the sample video's host returned `403 Forbidden` when tested.
- **Empty Home rows:** the Movies and TV Shows rows have no content yet.
- **No unit tests:** the Jenkins pipeline only checks that every page loads completely.
