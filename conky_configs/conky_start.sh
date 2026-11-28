
#!/bin/sh

COSMIC_CONFIG="$HOME/.config/cosmic"
MODE_FILE="$COSMIC_CONFIG/com.system76.CosmicTheme.Mode/v1/is_dark"

CONFIG_DIR="$HOME/.config/conky_configs"

CONFIGS="
$CONFIG_DIR/conky_old
$CONFIG_DIR/conky_time
$CONFIG_DIR/conky_todo
"

# Detect COSMIC theme mode.
if [ ! -f "$MODE_FILE" ]; then
    echo "ERROR: COSMIC mode file not found."
    exit 1
fi

IS_DARK=$(tr -d '[:space:]' < "$MODE_FILE")

case "$IS_DARK" in
    true)
        THEME="Dark"

        # Dark mode: white text, gray hierarchy.
        TEXT="FFFFFF"
        SECTION="B0B0B0"
        LABEL="909090"
        MUTED="707070"
        ;;
    false)
        THEME="Light"

        # Light mode: black text, lighter gray hierarchy.
        TEXT="000000"
        SECTION="707070"
        LABEL="909090"
        MUTED="B0B0B0"
        ;;
    *)
        echo "ERROR: Invalid COSMIC theme mode: $IS_DARK"
        exit 1
        ;;
esac

THEME_DIR="$COSMIC_CONFIG/com.system76.CosmicTheme.$THEME/v2"

# Extract an 8-digit hexadecimal color from a COSMIC palette file.
get_color() {
    FILE="$1"
    PROPERTY="$2"

    if [ ! -f "$FILE" ]; then
        return 1
    fi

    grep -m 1 -E "^[[:space:]]*$PROPERTY[[:space:]]*:" "$FILE" |
        grep -oE '#[0-9A-Fa-f]{8}' |
        head -n 1 |
        tr -d '#' |
        cut -c1-6
}

# Read COSMIC accent color.
ACCENT=$(get_color "$THEME_DIR/accent" "base")

if [ -z "$ACCENT" ]; then
    echo "ERROR: Could not read COSMIC accent color."
    exit 1
fi

echo "COSMIC theme: $THEME"
echo "Accent:       $ACCENT"
echo "Text:         $TEXT"
echo "Section:      $SECTION"
echo "Label:        $LABEL"
echo "Muted:        $MUTED"

# Update Conky configurations.
for CONFIG in $CONFIGS; do

    if [ ! -f "$CONFIG" ]; then
        echo "WARNING: Config not found: $CONFIG"
        continue
    fi

    # Accent
    sed -i -E \
        "s/^([[:space:]]*local[[:space:]]+accent[[:space:]]*=[[:space:]]*')[0-9A-Fa-f]{3,8}('.*)/\1${ACCENT}\2/" \
        "$CONFIG"

    # Regular text
    sed -i -E \
        "s/^([[:space:]]*text[[:space:]]*=[[:space:]]*')[0-9A-Fa-f]{3,8}('.*)/\1${TEXT}\2/" \
        "$CONFIG"

    # Section titles
    sed -i -E \
        "s/^([[:space:]]*section[[:space:]]*=[[:space:]]*')[0-9A-Fa-f]{3,8}('.*)/\1${SECTION}\2/" \
        "$CONFIG"

    # Labels
    sed -i -E \
        "s/^([[:space:]]*label[[:space:]]*=[[:space:]]*')[0-9A-Fa-f]{3,8}('.*)/\1${LABEL}\2/" \
        "$CONFIG"

    # Muted text
    sed -i -E \
        "s/^([[:space:]]*muted[[:space:]]*=[[:space:]]*')[0-9A-Fa-f]{3,8}('.*)/\1${MUTED}\2/" \
        "$CONFIG"

done

sleep 5s

# Start Conky instances.
for CONFIG in $CONFIGS; do
    if [ -f "$CONFIG" ]; then
        conky -q -c "$CONFIG" &
    fi
done

wait
