FROM alpine:3.25.1
RUN apk add --no-cache \
  file=5.48-r0 \
  git=2.56.1-r0 \
  shellcheck=0.11.0-r2 \
  xmlstarlet=1.7.0-r0
COPY checkstyle2junit.xslt /usr/local/share/
COPY shellcheck.bash /usr/local/bin/
COPY shellcheck2junit.bash /usr/local/bin/
RUN chmod +x /usr/local/bin/*.bash
CMD ["/usr/bin/shellcheck"]
