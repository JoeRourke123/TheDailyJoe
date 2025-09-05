# The Daily Joe

A daily "newspaper" journal which generates markdown to produce newspaper styled PDF to be sent daily to my e-paper tablet.

## Stack

* Python 3.12
* Python FastAPI Backend
* [md-to-pdf](https://github.com/simonhaenisch/md-to-pdf?tab=readme-ov-file) command line tool for conversion from generated markdown to PDF


## Deployment & CI/CD

* Dockerize the application
* When code is merged to master on GitHub, it should trigger a redeployment on my Mac mini which will be the server
* Accessible on the internet via Tailscale
* Should have PR deployments on Mac mini too