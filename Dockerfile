FROM tomcat:10.1-jdk21-temurin

# Remove default Tomcat applications
RUN rm -rf /usr/local/tomcat/webapps/*

# Copy JSP, CSS, JavaScript and WEB-INF files
COPY web/ /usr/local/tomcat/webapps/CampusConnect/

# Copy compiled Java servlet classes
COPY build/classes/ /usr/local/tomcat/webapps/CampusConnect/WEB-INF/classes/

# Expose application port
EXPOSE 8080

# Start Tomcat using Render's assigned port
COPY docker-entrypoint.sh /usr/local/tomcat/bin/
RUN chmod +x /usr/local/tomcat/bin/docker-entrypoint.sh

CMD ["/usr/local/tomcat/bin/docker-entrypoint.sh"]