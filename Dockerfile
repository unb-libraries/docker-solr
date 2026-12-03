FROM mirror.gcr.io/library/solr:8.11

USER root

# The upstream tag picks up the distribution's security fixes only when it is rebuilt. Install
# them now. Solr and Java are installed from tarballs, so the upgrade cannot change them.
#
# The upgrade must leave every user and group as it was, and solr must keep 8983:8983,
# the IDs that own what it writes to its volumes. A package that adds a system user shifts the
# IDs of every user created after it, so the build fails if the user list changes.
RUN ids_before="$(cat /etc/passwd /etc/group | cksum)" && \
  apt-get update && \
  DEBIAN_FRONTEND=noninteractive apt-get -y upgrade && \
  rm -rf /var/lib/apt/lists/* && \
  [ "$(cat /etc/passwd /etc/group | cksum)" = "$ids_before" ] && \
  [ "$(id -u solr):$(id -g solr)" = "8983:8983" ] && \
  case "$(readlink -f /opt/solr)" in /opt/solr-8.11.*) ;; *) exit 1 ;; esac

USER 8983

ARG BUILD_DATE
ARG VCS_REF
ARG VERSION
LABEL org.opencontainers.image.authors="UNB Libraries <libsupport@unb.ca>" \
  org.opencontainers.image.created="$BUILD_DATE" \
  org.opencontainers.image.description="solr:8.11 with the distribution's current security updates." \
  org.opencontainers.image.licenses="Apache-2.0" \
  org.opencontainers.image.revision="$VCS_REF" \
  org.opencontainers.image.source="https://github.com/unb-libraries/docker-solr" \
  org.opencontainers.image.title="solr" \
  org.opencontainers.image.url="https://github.com/unb-libraries/docker-solr" \
  org.opencontainers.image.vendor="University of New Brunswick Libraries" \
  org.opencontainers.image.version="$VERSION"
