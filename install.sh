#!/bin/sh

readonly ETC='/etc/knapp'
readonly CACHE='/var/cache/knapp'
readonly LIBEXEC='/usr/libexec/knapp'
readonly LIB='/usr/lib/knapp/'

readonly RECIPES_DIR='/usr/share/knapp/database'
readonly INSTALLED_DIR='/var/lib/knapp/installed'

update=${UPDATE:-0}

# Checking for root

if [ "$(id -u)" -ne 0 ]; then
	printf 'install.sh: ERROR: this script requires root privileges\n'
	exit 1
fi

# Preventing unexistent directories

if ! mkdir -p $CACHE; then
	printf "install.sh: ERROR: failed to create '%s'\n" "$CACHE"
	exit 1
fi

if ! mkdir -p $ETC; then
	printf "install.sh: ERROR: failed to create '%s'\n" "$ETC"
	exit 1
fi

if ! mkdir -p $LIBEXEC; then
	printf "install.sh: ERROR: failed to create '%s'\n" "$LIBEXEC"
	exit 1
fi

if ! mkdir -p $RECIPES_DIR; then
	printf "install.sh: ERROR: failed to create '%s'\n" "$RECIPES_DIR"
	exit 1
fi

if ! mkdir -p $INSTALLED_DIR; then
	printf "install.sh: ERROR: failed to create '%s'\n" "$INSTALLED_DIR"
	exit 1
fi

if ! mkdir -p $LIB; then
	printf "install.sh: ERROR: failed to create '%s'\n" "$LIB"
	exit 1
fi

# Installating the commands

if ! install -m 755 knapp-converge.sh /usr/bin/knapp-converge; then
	printf "install.sh: ERROR: failed to install 'knapp-converge'\n"
	exit 1
fi

if ! install -m 755 knapp-packages.sh /usr/bin/knapp-packages; then
	printf "install.sh: ERROR: failed to install 'knapp-packages'\n"
	exit 1
fi

if ! install -m 755 knapp-forge.sh $LIBEXEC/forge.sh; then
	printf "install.sh: ERROR: failed to install '%s'\n" "$LIBEXEC/forge.sh"
	exit 1
fi

if ! install -m 755 knapp-purge.sh /usr/bin/knapp-purge; then
	printf "install.sh: ERROR: failed to install 'knapp-purge'\n"
	exit 1
fi

if ! install -m 755 knapp-info.sh /usr/bin/knapp-info; then
	printf "install.sh: ERROR: failed to install 'knapp-info'\n"
	exit 1
fi

# Installing lib.sh

if ! install -m 755 lib.sh "$LIB/lib.sh"; then
	printf "install.sh: ERROR: failed to install 'lib.sh'\n"
	exit 1
fi

# Base profile.knapp if desired

if [ "$update" -eq 0 ]; then
	cat > /etc/knapp/profile.knapp <<EOF
main
{
	linux.hostname your-hostname

	build.prefix /usr
	
	build.c.compiler clang
	build.c.flags -O2 -march=native
	
	build.cxx.compiler clang++	
	build.cxx.flags -O2 -march=native

	build.jobs 12	
}
EOF
cat > /etc/knapp/packages.knapp <<EOF
packages
{
	package editor/vim
		build.attributes ncurses
		install.overwrite yes

	package lib/libxa
		install.overwrite no
}
EOF
	printf "The installation is done! Don't forget to edit '/etc/knapp/profile.knapp' and '/etc/knapp/packages.knapp':)\n"
else
	printf "Sucessfully updated knapp!\n"
fi
