# CMDOP for Docker

Ask your agent for the latest build report from a container. The reference
application includes the CMDOP machine client, a Python SDK caller and a local
MCP server with a sample build report.

## Connect the reference application

From this checkout, with Docker Compose running and an existing CMDOP account:

```sh
cd reference
./connect --name my-product-demo
```

The command builds the latest stable CMDOP client into the image, guides you
through account sign-in and waits for the machine to come online. Compose keeps
the machine identity in a named volume. Once online, try this prompt in an agent
connected to the same contour with command execution permission:

> On my-product-demo, run `/usr/local/bin/python /opt/report/read_report.py`.
> Which build ran, and how many tests passed?

The packaged sample returns `demo-build`, three tests passed and zero failed.
The local report call has been verified in Docker. Hosted sign-in and the
external agent call are pending end-to-end verification.

For an offline check, upgrades and the SDK caller, see the
[reference application guide](reference/report-app/README.md).

## The earlier image

The Docker Hub image `markolofsen/cmdop`, its sidecar and its demo belong to the
earlier CMDOP and are no longer maintained. Do not use their install command: the
address it fetched from is retired. The old files stay in the
[history of this repository](https://github.com/commandoperator/cmdop-docker/tree/5d857ea3a384d36bc14c4ae2bc09427922cd7439).

[CMDOP](https://cmdop.ai) · [Docker in the documentation](https://docs.cmdop.ai/reference/sdk/docker)

[![SPONSORED BY E2B FOR STARTUPS](https://img.shields.io/badge/SPONSORED%20BY-E2B%20FOR%20STARTUPS-ff8800?style=for-the-badge)](https://e2b.dev/startups)
