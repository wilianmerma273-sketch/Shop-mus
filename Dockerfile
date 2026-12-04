
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /build


COPY pom.xml .
RUN mvn -B -q dependency:go-offline

COPY src ./src
RUN mvn -B -q clean package -DskipTests


FROM eclipse-temurin:17-jre
WORKDIR /app

# Usuario sin privilegios (no correr como root)
RUN groupadd --system spring && useradd --system --gid spring spring

COPY --from=build /build/target/*.jar app.jar

# Carpeta donde la app guarda las imágenes de productos (ruta relativa: uploads/productos)
RUN mkdir -p /app/uploads/productos && chown -R spring:spring /app
USER spring

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
