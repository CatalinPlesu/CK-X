#!/bin/bash
# Mousepad launcher for the CK-X remote desktop.
#
# The desktop session itself runs as root, but the editor must not: files
# opened and saved from the panel would end up owned by uid 0 and become
# uneditable from the candidate's terminal sessions. Drop to the exam user
# instead.
#
# The candidate reaches X through the `xhost +SI:localuser:candidate` grant that
# xstartup installs, so the root-owned .Xauthority is dropped on the way down
# rather than inherited and failed on.
if [ "$(id -u)" = "0" ]; then
  exec env -u XAUTHORITY HOME=/home/candidate \
    runuser -u candidate -- "$0" "$@"
fi

exec /usr/bin/mousepad "$@"
