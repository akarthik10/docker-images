FROM n8nio/runners:2.50.14
USER root
# better-sqlite3 13 (pulled in by @actual-app/api) ships prebuilt binaries for
# linux/linuxmusl x64 and arm64, so it needs no build. pnpm 12 in the runner
# image still tries "node-gyp rebuild" if the build is allowed (node-gyp isn't
# in the image), and fails the install if the build is merely skipped.
# pnpm-workspace.yaml marks the build as deliberately off.
COPY pnpm-workspace.yaml /opt/runners/task-runner-javascript/pnpm-workspace.yaml
RUN cd /opt/runners/task-runner-javascript && pnpm add imapflow mailparser @actual-app/api@26.10.0 && rm pnpm-workspace.yaml
COPY n8n-task-runners.json /etc/n8n-task-runners.json
USER runner
# Fail the build (on each platform) if the added modules or the runner's own
# libraries can't load, instead of publishing a runner that breaks at run time.
RUN --mount=type=bind,source=check-modules.cjs,target=/tmp/check-modules.cjs node /tmp/check-modules.cjs
