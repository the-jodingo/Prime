# Build stage
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
# The libraries get their own layer, so a code change does not download them again.
COPY pom.xml .
RUN mvn -B dependency:go-offline
COPY src ./src
RUN mvn -B clean package -DskipTests

# Runtime stage
FROM tomcat:9.0-jdk21-temurin-jammy
LABEL maintainer="kastrov"
LABEL version="2.0.0"
LABEL description="Amazon Prime Video Clone Application"

# Remove default Tomcat applications
RUN rm -rf /usr/local/tomcat/webapps/*

# Copy WAR file from build stage
COPY --from=build /app/target/amazon-prime-clone.war /usr/local/tomcat/webapps/ROOT.war

# Create non-root user for security
RUN groupadd -r -g 10001 tomcat && useradd -r -u 10001 -g tomcat tomcat
# Tomcat only needs to write to these folders. The rest stays owned by root.
RUN mkdir -p /usr/local/tomcat/conf/Catalina && cd /usr/local/tomcat && chown -R tomcat:tomcat conf/Catalina logs temp webapps work
USER 10001:10001

# Expose Tomcat port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=60s --retries=3 \
  CMD ["curl", "-fsS", "-o", "/dev/null", "http://localhost:8080/home"]

# Set environment variables
ENV CATALINA_OPTS="-Xms512m -Xmx1024m -XX:+UseG1GC -Djava.security.egd=file:/dev/./urandom"
ENV JAVA_OPTS="-Djava.awt.headless=true -Dfile.encoding=UTF-8"

# Start Tomcat
CMD ["catalina.sh", "run"]
