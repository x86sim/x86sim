#!/bin/sh
# x86Sim: a distribution package (.deb, .rpm, .pkg.tar.zst) installs with its dependencies, holds no setuid file, and its
# x86sim starts as an ordinary user with every shared library there. Installs into the system it runs on, so as root in a
# throwaway container (.github/workflows/build.yml):
#
#   docker run --rm -v DIR:/pkg:ro -v $PWD/tests/cli/package-install.sh:/t.sh:ro IMAGE sh /t.sh /pkg/x86sim-<version>-x86_64.<deb|rpm|pkg.tar.zst>
set -eu
P=${1:?usage: $0 PACKAGE}
[ -e /.dockerenv ] || [ -e /run/.containerenv ] || { echo "refusing to run outside a container (see the header)"; exit 2; }
if command -v apt-get > /dev/null; then apt-get update -q > /dev/null && DEBIAN_FRONTEND=noninteractive apt-get install -qy --no-install-recommends "$P" > /tmp/install.log 2>&1
elif command -v dnf > /dev/null; then dnf install -qy --setopt=install_weak_deps=False "$P" > /tmp/install.log 2>&1
elif command -v zypper > /dev/null; then zypper -n install --no-recommends --allow-unsigned-rpm "$P" > /tmp/install.log 2>&1
else pacman -Syu --noconfirm > /tmp/install.log 2>&1 && pacman -U --noconfirm "$P" >> /tmp/install.log 2>&1
fi || { tail -30 /tmp/install.log; echo "FAIL the package does not install"; exit 1; }
echo "ok   it installs"
command -v find > /dev/null || zypper -nq install findutils > /dev/null   # openSUSE's image has none
bad=$(find /usr/lib/x86sim ! -type l -perm /6022)
[ -z "$bad" ] || { echo "FAIL setuid, setgid or writable by others: $bad"; exit 1; }
echo "ok   no setuid file, none writable by others"
useradd -m tester
su tester -c 'set -e; cd; x86sim version; x86sim help > /dev/null; x86sim check > check.log 2>&1 || true
	grep -q "^.*Programs" check.log || { cat check.log; echo "FAIL x86sim check"; exit 1; }
	if grep -E "(Programs|Shared libraries).*missing:" check.log; then exit 1; fi
	test "$(stat -c %a ~/.local/share/x86sim/app/*/darling/libexec/darling/private/var/tmp)" = 1777'
echo "ok   it starts, with its programs and libraries"
