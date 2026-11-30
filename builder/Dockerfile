# The examples-only CerebroNexus Builder: the Shiny image plus CerebroNexus.
# The base is a numbered (immutable) tag, so a rebuild of the main image does
# not change the Builder.
FROM mihem/shinyapps_3838:v18

# CerebroNexus 8.5.14 or later (examples-only mode). pak installs only what
# the base image lacks; zip writes the download.
ARG CEREBRONEXUS=github::mihem/CerebroNexus@v8.5.14

# The container runs read-only, so the Builder must find everything at start:
# - The package leaves out the larger examples and downloads them on first
#   use into the user cache. They are downloaded here instead, into a cache
#   folder in the image, and checked against their MD5 sums.
# - The Builder's list of build folders to clean up after a crash goes to
#   /tmp (tmpfs) instead of the user cache.
# Renviron.site, because Shiny Server does not pass container variables to R.
RUN R -e "pak::pkg_install(c('${CEREBRONEXUS}', 'zip'))" \
  && R -e 'stopifnot(requireNamespace("CerebroNexus"), requireNamespace("zip"))' \
  && R_USER_CACHE_DIR=/opt/cerebronexus-cache R -e 'files <- CerebroNexus:::.demo_data_files$path; \
           CerebroNexus:::.demoDataFetch(grep("^builder/", files, value = TRUE))' \
  && chmod -R a+rX /opt/cerebronexus-cache \
  && echo 'R_USER_CACHE_DIR=/opt/cerebronexus-cache' >> "$(R RHOME)/etc/Renviron.site" \
  && echo 'CEREBRO_BUILDER_STATE_DIR=/tmp/cerebronexus-builder' >> "$(R RHOME)/etc/Renviron.site" \
  && rm -rf /tmp/* /root/.cache
