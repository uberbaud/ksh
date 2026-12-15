#!/bin/ksh
# <@(#)tag:tw@lukas.uberbaud.foo,2026-08-05:13.41.16z/f51f3>
# vim: ft=ksh ts=4 tw=72 noexpandtab nowrap foldmethod=marker

set -o nounset;: "${FPATH:?Run from within KSH}"

docstore=${BOOKSHELF:-${XDG_DOCUMENTS_DIR:?}/bookshelf}/rfcs
ietf_url=https://www.ietf.org/ietf-ftp/rfc

# Usage {{{1
this_pgm=${0##*/}
function usage {
	desparkle "$this_pgm" PGM
	sparkle >&2 <<-\
	===SPARKLE===
	^F{4}Usage^f: ^T$PGM^t
	         Download an RFC to docs/rfcs and link it here
	       ^T$PGM -h^t
	         Show this help message.
	===SPARKLE===
	exit 0
} # }}}
# process -options {{{1
while getopts ':h' Option; do
	case $Option in
		h)	usage;															;;
		\?)	die USAGE "Invalid option: ^B-$OPTARG^b.";						;;
		:)	die USAGE "Option ^B-$OPTARG^b requires an argument.";			;;
		*)	bad-programmer "No getopts action defined for ^T-$Option^t.";	;;
	esac
done
# remove already processed arguments
shift $((OPTIND-1))
# ready to process non '-' prefixed arguments
# /options }}}1
function get { # {{{1
	print -nr -- "  $1  "
	curl --progress-bar -LO "$ietf_url/$1" || warn "Could not get ^T$1^t.";
} # }}}1
function parse-xml-index { # {{{1
	NOT-IMPLEMENTED -die
} # }}}1
function has-format { # {{{1
	NOT-IMPLEMENTED -die
} # }}}1
function get-xml-or-text-rfc { # {{{1
	REPLY=
	has-format XML  "$1" && { get rfc$1.xml && REPLY=xml return; }
	has-format TEXT "$1" && { get rfc$1.txt && REPLY=txt return; }
	warn "Neither format ^BXML^b nor ^BPLAIN TEXT^b is available."
} # }}}1
function rfcxml-to-text { # {{{1
	NOT-IMPLEMENTED -die
} # }}}1
function rfctxt-to-text { # {{{1
	NOT-IMPLEMENTED -die
} # }}}1
function update-rfc-index { # {{{1
	local now one_day_ago index_age
	now=$(date +%s)
	one_day_ago=$((now-86400)) # 24*60*60 = 86400 seconds in 24 hours
	index_age=$(stat -f%m $docstore/rfc-index.xml)
	((index_age > one_day_ago))&& {
		notify "Index was updated in the last 24 hours, keeping it."
		return
	  }
	get rfc-index.xml	|| die "Could not update rfc index."
	parse-xml-index		|| die "Failed to parse index."
} # }}}1
function main { # {{{1
	update-rfc-index
	for rfc; do
		rfc=${rfc##?(RFC|rfc)?(-)}
		rfctext=$docstore/rfc$rfc.text
		[[ -f $rfctext ]]|| {
			get-xml-or-text-rfc "$rfc"
			case $REPLY in
				xml) rfcxml-to-text "rfc$rfc.xml";	;;
				txt) rfctxt-to-text "rfc$rfc.txt";	;;
			esac
		  }
		if [[ -f $rfctext ]]; then
			ln "$rfctext" . || cp "$rfctext" . ||
				warn "Could not copy ^B$rfctext^b."
		else
			warn "Did not make or copy ^B$rfctext^b."
		fi
	done
} #}}}1

needs needs-cd i-can-haz-inet

link_path=$PWD
needs-path -create -with-notice -or-die "$docstore"
needs-cd -or-die "$docstore"

i-can-haz-inet || die "$REPLY"

main "$@"; exit

# Copyright (C) 2026 by Tom Davis <tom@greyshirt.net>.
