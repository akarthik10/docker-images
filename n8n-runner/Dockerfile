FROM n8nio/runners:2.50.19
USER root
# Install the extra Code-node modules in their own folder, not with "pnpm add"
# inside the runner's folder: there, pnpm re-resolves the runner's tree and
# prunes n8n's own workspace packages (@n8n/di and others), which breaks the
# runner at start ("Cannot find module '@n8n/di'"). Each added module is then
# linked into the runner's node_modules so Code nodes can require it.
# better-sqlite3 13 (pulled in by @actual-app/api) ships prebuilt binaries for
# linux/linuxmusl x64 and arm64, so its build is marked deliberately off
# (node-gyp isn't in the image).
COPY pnpm-workspace.yaml /opt/runners/extras/pnpm-workspace.yaml
RUN cd /opt/runners/extras \
 && echo '{"name":"runner-extras","private":true}' > package.json \
 && pnpm add imapflow mailparser @actual-app/api@26.12.0 \
 && cd /opt/runners/task-runner-javascript/node_modules \
 && mkdir -p @actual-app \
 && ln -s /opt/runners/extras/node_modules/imapflow imapflow \
 && ln -s /opt/runners/extras/node_modules/mailparser mailparser \
 && ln -s /opt/runners/extras/node_modules/@actual-app/api @actual-app/api
COPY n8n-task-runners.json /etc/n8n-task-runners.json
USER runner
# Fail the build (on each platform) if the added modules or the runner's own
# libraries can't load, instead of publishing a runner that breaks at run time.
RUN --mount=type=bind,source=check-modules.cjs,target=/tmp/check-modules.cjs node /tmp/check-modules.cjs
