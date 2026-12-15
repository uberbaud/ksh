#!/bin/ksh
# <@(#)tag:tw@lukas.uberbaud.foo,2026-12-14:11.25.15z/2afd23b>
#=======================================================================
# Wrapper to better work from inside `in-new-term`

if [[ -x ${LOCALBIN:-}/vis ]]; then
	V=$LOCALBIN/vis
elif [[ -x /usr/local/bin/vise ]]; then
	V=/usr/local/bin/vise
else
	die "Could not find a vis executable"
fi

# redirect STDERR because otherwise in-new-term grabs it, and vis 
# doesn't like that.
exec "$V" "$@" 2>&1
