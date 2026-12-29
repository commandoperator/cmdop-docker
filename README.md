# CMDOP for Docker

A container as one more computer in your [CMDOP](https://cmdop.ai) account. Your AI agents and your code run commands and
move files in it, under the access you give them. It connects out, so it needs no open port.

> **Two images, two jobs**
>
> - `ghcr.io/commandoperator/cmdop`, this one: a **computer** in a container, for your agents to work in.
> - [`ghcr.io/commandoperator/cmdop-server`](https://github.com/commandoperator/cmdop-server): a **server** of your own that computers connect to. It needs a name of yours and
>   port 443.
>
> Not sure? Take this one. CMDOP already runs a server for you.

```sh
docker run -it --name cmdop --hostname my-container --restart unless-stopped \
  -e CMDOP_RESTARTED_BY_CONTAINER=1 -v cmdop-home:/home/cmdop ghcr.io/commandoperator/cmdop
```

It asks for your email and the code from the letter, then it runs. A mistake in the email? Ctrl-C asks for it
again. Ctrl-P and Ctrl-Q give your terminal back.

`my-container` now shows under **Computers** on your page. [More about the image](reference/machine/README.md): Compose, more
tools, your own image, updates.

### With a server of your own

If you run [your own CMDOP server](https://github.com/commandoperator/cmdop-server), do not type your email: it signs in to ours. Start the container without a question and
give it your server's name:

```sh
docker run -d --name cmdop --hostname my-container --restart unless-stopped \
  -e CMDOP_RESTARTED_BY_CONTAINER=1 -v cmdop-home:/home/cmdop ghcr.io/commandoperator/cmdop
docker exec -it cmdop cmdop setup --server wss://cmdop.example.com/ws/machine
```

Then let it in on your server's page, under **Computers**.

## A sample application with CMDOP inside

It has a local MCP server with a build report, a Python SDK caller and the CMDOP client.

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
In a hosted Linux arm64 run, the signed-in container returned this report through
the MCP connector and the SDK examples.

For an offline check, upgrades and the SDK caller, see the
[reference application guide](reference/report-app/README.md).

## The earlier image

The Docker Hub image `markolofsen/cmdop`, its sidecar and its demo belong to the
earlier CMDOP and are no longer maintained. Do not use their install command: the
address it fetched from is retired. The old files stay in the
[history of this repository](https://github.com/commandoperator/cmdop-docker/tree/5d857ea3a384d36bc14c4ae2bc09427922cd7439).

[CMDOP](https://cmdop.ai) · [Docker in the documentation](https://docs.cmdop.ai/reference/sdk/docker)

[![SPONSORED BY E2B FOR STARTUPS](https://img.shields.io/badge/SPONSORED%20BY-E2B%20FOR%20STARTUPS-ff8800?style=for-the-badge)](https://e2b.dev/startups)
