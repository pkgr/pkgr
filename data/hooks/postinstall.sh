#!/bin/bash

set -e

export APP_NAME="<%= name %>"
export APP_USER="<%= user %>"
export APP_GROUP="<%= group %>"
export APP_HOME="<%= home %>"

HOME_LOGS="${APP_HOME}/log"
LOGS="/var/log/${APP_NAME}"

chown -R ${APP_USER}:${APP_GROUP} ${APP_HOME}

# link app log directory to /var/log/NAME
mkdir -p ${LOGS}
rm -rf ${HOME_LOGS}
ln -nfs ${LOGS} ${HOME_LOGS}
chown -R ${APP_USER}:${APP_GROUP} ${LOGS}

# Root writes to /etc/APP_NAME (config:set, the installer answers), so the app
# user only gets to read it, through its group. If the app user owned it, a
# symlink planted there would let it make root write anywhere.
CONFIG_DIR="/etc/${APP_NAME}"
for dir in "${CONFIG_DIR}" "${CONFIG_DIR}/conf.d"; do
  if [ -L "${dir}" ]; then
    echo "${dir} is a symbolic link: refusing to configure ${APP_NAME} through it." >&2
    exit 1
  fi
done
chown -R -h root:${APP_GROUP} "${CONFIG_DIR}"
chmod 0750 "${CONFIG_DIR}" "${CONFIG_DIR}/conf.d"
# Earlier versions let the app user create these two files that root writes to.
for file in "${CONFIG_DIR}/conf.d/other" "${CONFIG_DIR}/installer.dat"; do
  if [ -L "${file}" ]; then rm -f "${file}"; fi
done

# Add default conf.d file
[ -f "${CONFIG_DIR}/conf.d/other" ] || touch "${CONFIG_DIR}/conf.d/other"
chown root:${APP_GROUP} "${CONFIG_DIR}/conf.d/other"
find "${CONFIG_DIR}" -type f -exec chmod 0640 {} +

chown ${APP_USER}:${APP_GROUP} /var/db/${APP_NAME}

<% if crons.any? %>
mkdir -p "<%= crons_dir %>"
<% end %>

<% crons.each do |cron| %>
rm -f <%= cron.destination %>
cp <%= cron.source %> <%= cron.destination %>
chmod 0640 <%= cron.destination %>
<% end %>

<% if installer %>
echo "=============="
echo "The ${APP_NAME} package provides an installer. Please run the following command to finish the installation:"
echo "sudo ${APP_NAME} configure"
echo "=============="
<% end %>

<% if after_install && File.readable?(after_install) %>
# Call custom postinstall script.
CUSTOM_POSTINSTALL_SCRIPT="<%= Base64.encode64 File.read(after_install) %>"

<%= "tmpfile=$(#{"TMPDIR=\"#{tmpdir}\" " if tmpdir}mktemp)" %>
chmod a+x "${tmpfile}"
echo "${CUSTOM_POSTINSTALL_SCRIPT}" | base64 -d - > ${tmpfile}

"${tmpfile}" "$@"
<% end %>
