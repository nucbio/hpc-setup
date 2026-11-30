#!/bin/bash

echo "Install Picard"

# Single executable jar (picard.jar), not an archive: not via pkg_install -t unpack.
# The jar goes to share/java; a bin/picard wrapper runs it with java -jar so
# `picard <Tool> ...` works like on bioconda. $PICARD points at the jar for
# `java -jar $PICARD ...`. Needs Java >= 17: the module loads java (pkgs.json).

PKG_NAME="picard"
PKG_VERSION=$(pkg_version "$PKG_NAME")
PKG_URL=$(pkg_url "$PKG_NAME")
# Upstream file name is unversioned (picard.jar): version it in the sources dir
PKG_ARCHIVE="$SOURCES_DIR/picard-$PKG_VERSION.jar"
PKG_PREFIX="$INSTALL_DIR/$PKG_NAME/$PKG_NAME-$PKG_VERSION"

# Already installed by a previous run? (see functions/stamp.sh)
if skip_if_installed "$PKG_NAME" "$PKG_VERSION"; then
  return 0
fi

wget -nv -c --tries=10 --read-timeout=30 --waitretry=5 "$PKG_URL" -O "$PKG_ARCHIVE"
install -D -m 644 "$PKG_ARCHIVE" "$PKG_PREFIX/share/java/picard.jar"

# Wrapper: JVM options via PICARD_JAVA_OPTS (e.g. "-Xmx8g"), default -Xmx4g
mkdir -p "$PKG_PREFIX/bin"
cat > "$PKG_PREFIX/bin/picard" << 'EOF'
#!/bin/bash
JAR="$(cd "$(dirname "$(readlink -f "$0")")/../share/java" && pwd)/picard.jar"
exec java ${PICARD_JAVA_OPTS:--Xmx4g} -jar "$JAR" "$@"
EOF
chmod 755 "$PKG_PREFIX/bin/picard"

# Modules lua file
module_templater "$PKG_NAME"
