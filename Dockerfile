FROM tomcat:10.1-jdk21-temurin

# Remove default Tomcat applications
RUN rm -rf /usr/local/tomcat/webapps/*

# Copy web application files
COPY web/ /usr/local/tomcat/webapps/CampusConnect/

# Copy Java source files
COPY src/java/ /tmp/java-src/

# Compile Java Servlets
RUN mkdir -p /usr/local/tomcat/webapps/CampusConnect/WEB-INF/classes \
    && find /tmp/java-src -name "*.java" > /tmp/sources.txt \
    && javac -cp "/usr/local/tomcat/lib/*:/usr/local/tomcat/webapps/CampusConnect/WEB-INF/lib/*" \
    -d /usr/local/tomcat/webapps/CampusConnect/WEB-INF/classes \
    @/tmp/sources.txt

# Expose port
EXPOSE 8080

# Copy startup script
COPY docker-entrypoint.sh /usr/local/tomcat/bin/

RUN chmod +x /usr/local/tomcat/bin/docker-entrypoint.sh

# Start Tomcat
CMD ["/usr/local/tomcat/bin/docker-entrypoint.sh"]