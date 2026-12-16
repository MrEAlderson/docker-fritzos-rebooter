# FritzOs Rebooter Docker

- [Introduction](#introduction)
  - [Contributing](#contributing)
  - [Issues](#issues)
- [Getting started](#getting-started)
  - [Installation](#installation)
  - [Quickstart](#quickstart)
  - [Environment Variables](#environment-variables)
- [Additional Links](#additional-links)

# Introduction
Git-Repository to build [Docker Container](https://www.docker.com/) for rebooting FritzOs Devices like FritzBox or FritzRepeater. The Implementation is inspired by https://github.com/nicoh88/cron_fritzos-reboot.

This project is based on [QuadStingray/docker-fritzos-rebooter](https://github.com/QuadStingray/docker-fritzos-rebooter).

This Docker Container use TR-064 protocol and should work with all FritzOs versions that support TR-064 (6.x up to the current 8.x), including FritzRepeaters. TR-064 ("Allow access for applications") must be enabled on the device, and the user needs the permission to change settings. The image is based on `alpine:latest` and runs only busybox `crond` as PID 1. The image on Docker Hub is rebuilt and published automatically every month, so it always includes the latest Alpine and package updates.


## Contributing
If you find this image helpfull, so you can see here how you can help:
- Create an new branch and send a pull request with your features and bug fixes
- Help users resolve their [issues](https://github.com/QuadStingray/docker-fritzos-rebooter/issues).

## Issues
Before reporting your issue please try updating Docker to the latest version and check if it resolves the issue. Refer to the Docker [installation guide](https://docs.docker.com/installation) for instructions.

If that recommendations do not help then [report your issue](https://github.com/QuadStingray/docker-fritzos-rebooter/issues/new) along with the following information:

- Output of the `docker version` and `docker info` commands
- The `docker run` command or `docker-compose.yml` used to start the
  image. Mask out the sensitive bits.

# Getting started
## Installation
Automated builds of the image are available on
[Dockerhub](https://hub.docker.com/r/marcel1199/fritzos-rebooter/)

```bash
docker pull marcel1199/fritzos-rebooter:latest
```

Alternatively you can build the image yourself.
```bash
docker build . --tag 'marcel1199/fritzos-rebooter:dev';
```

## Quickstart
```bash
docker run -e "FRITZ_USER=myUserName" -e "FRITZ_PW=password" marcel1199/fritzos-rebooter:latest
```

## Environment Variables

| Variable      | Default Value                | Informations                                                             |
|:--------------|:-----------------------------|:-------------------------------------------------------------------------|
| CRONS_LINES   | 30 6 * * *\|15 18 * * *      | Cron Lines seperated by `\|` Default: Rebooting at 6:30am and 6:30pm     |
| FRITZ_IPS     | 192.168.178.1                | IPs of FritzOs Devices you want to reboot, also separated by ` \|`       |
| FRITZ_USER    | admin                        | Username of your FritzOs Device Account                                  |
| FRITZ_PW      | FritzBoxUserPassword         | Password of your FritzOs Device Account                                  |
| LOGGING       | true                         | Print logs to stdout, visible with `docker logs` (no log files are written) |
| *(startup)*   | always                       | On start, authentication is checked for every IP (without rebooting) and `SUCCESS`/`FAILED` is logged when `LOGGING=true` |
| RUN_ON_START  | false                        | Set to `true` to reboot the devices immediately when the container starts. Every container start triggers a reboot, including restarts after a Docker host reboot or update |
| TZ            | UTC                          | You can set you local Timezone like `Europe/Berlin`                      |

# Additional Links
* http://fritz.box:49000/tr64desc.xml
* https://wiki.fhem.de/wiki/FRITZBOX#TR-064
* https://avm.de/service/schnittstellen/

# Maintainers
All changes of this fork have been written 100% by an AI (apart from this passage).
I take absolutely no ownership of this code, the ownership is held by the people from whom Claude's Sonnet 5.5 Model was trained on.
Please contant [anthropic](https://www.anthropic.com/) for further questions, since they are the only ones who could realistically name them.