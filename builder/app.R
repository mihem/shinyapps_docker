# The examples-only CerebroNexus Builder: visitors load the bundled examples,
# build them and download the result. Nothing can be uploaded, and nothing is
# read from or written to the server outside a per-session temporary folder.
options(CerebroNexus.builder.examples_only = TRUE)
# One visitor with all three examples needs about 2.5 GB (one background R
# process per dataset and build); 3 fit the container's memory limit. A
# further visitor is told the Builder is busy.
options(CerebroNexus.builder.examples_only_max_sessions = 3L)
shiny::shinyAppDir(system.file("builder", package = "CerebroNexus"))
