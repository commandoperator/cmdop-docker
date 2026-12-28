# The CMDOP image

`ghcr.io/commandoperator/cmdop`: a container as one more computer in your CMDOP account. Your AI agents and your code
run commands and move files in it, under the access you give them. It connects out, so it needs no open port.

Linux, amd64 and arm64. Debian with the CMDOP client and nothing else; it runs as the user `cmdop` (10001), not as root.

## Start

Sign in once. Your email and the code from the letter; a new address makes an account:

```sh
docker run --rm -it -v cmdop-home:/home/cmdop ghcr.io/commandoperator/cmdop setup --name my-container
```

Setup ends with "Service not started": a container has no service manager. Docker starts the client instead:

```sh
docker run -d --name cmdop --restart unless-stopped -e CMDOP_RESTARTED_BY_CONTAINER=1 \
  -v cmdop-home:/home/cmdop ghcr.io/commandoperator/cmdop
```

`my-container` now shows under **Computers** on your page. Ask your agent, for example: *On my-container, which Linux is it,
and how much disk is free?*

The volume `cmdop-home` holds the key of this computer and its sign-in. Keep it private, and give every container its own.

## Put it into your own image

The client is one file. Copy it into the image of your application, and agents work beside your program:

```dockerfile
FROM python:3.13-slim
COPY --from=ghcr.io/commandoperator/cmdop /opt/cmdop/bin/cmdop /usr/local/bin/cmdop
```

The image needs root certificates (`ca-certificates`), which `python`, `node` in their full size and most others have. Run
`cmdop setup` once with a volume for the home folder of its user, then `cmdop run`.

## Updates

With `CMDOP_RESTARTED_BY_CONTAINER=1` and a restart policy the client updates itself, and Docker starts the new version. A new
container starts with the version of its image, so pull now and then:

```sh
docker pull ghcr.io/commandoperator/cmdop && docker rm -f cmdop
```

Then start it as above. The volume keeps the computer the same one, without another sign-in.

`latest` follows the stable client within a day. A version has its own name, `ghcr.io/commandoperator/cmdop:<version>`.

## Stop and remove

`docker stop cmdop` takes it offline. To take it out of your account:

```sh
docker rm -f cmdop
docker run --rm -it -v cmdop-home:/home/cmdop ghcr.io/commandoperator/cmdop signout
docker volume rm cmdop-home
```

## Build it yourself

The image is built in the open from the [Dockerfile](Dockerfile) here, on GitHub's own amd64 and arm64 machines. Its
[workflow](../../.github/workflows/image.yml) compares the client with the SHA-256 of the signed release and
[tests](../tests/image.sh) the image before it is published.

```sh
docker build -t cmdop reference/machine
```
