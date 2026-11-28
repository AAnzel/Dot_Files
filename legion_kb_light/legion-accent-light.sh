
#!/bin/sh

COSMIC_CONFIG="$HOME/.config/cosmic"
MODE_FILE="$COSMIC_CONFIG/com.system76.CosmicTheme.Mode/v1/is_dark"
LEGION_CMD="$HOME/Documents/legion-kb-rgb"

# Verify mode file.
if [ ! -f "$MODE_FILE" ]; then
    echo "COSMIC mode file not found: $MODE_FILE"
    exit 1
fi

# Verify keyboard command.
if [ ! -x "$LEGION_CMD" ]; then
    echo "legion-kb-rgb executable not found: $LEGION_CMD"
    exit 1
fi

# Detect COSMIC theme mode.
IS_DARK=$(tr -d '[:space:]' < "$MODE_FILE")

case "$IS_DARK" in
    true)
        THEME="Dark"
        ;;
    false)
        THEME="Light"
        ;;
    *)
        echo "Invalid COSMIC theme mode: $IS_DARK"
        exit 1
        ;;
esac

ACCENT_FILE="$COSMIC_CONFIG/com.system76.CosmicTheme.$THEME/v2/accent"

# Verify accent file.
if [ ! -f "$ACCENT_FILE" ]; then
    echo "COSMIC accent file not found: $ACCENT_FILE"
    exit 1
fi

# Extract the base accent color.
ACCENT=$(grep -m 1 -E '^[[:space:]]*base[[:space:]]*:' "$ACCENT_FILE" |
         grep -oE '#?[0-9A-Fa-f]{8}' |
         head -n 1 |
         tr -d '#')

if [ -z "$ACCENT" ]; then
    echo "Could not extract accent color."
    exit 1
fi

# Remove alpha channel.
HEX=$(printf '%s' "$ACCENT" | cut -c 1-6)

# Convert hexadecimal RGB to decimal.
R=$(printf '%d' "0x$(printf '%s' "$HEX" | cut -c 1-2)")
G=$(printf '%d' "0x$(printf '%s' "$HEX" | cut -c 3-4)")
B=$(printf '%d' "0x$(printf '%s' "$HEX" | cut -c 5-6)")

# Apply the same color to all four keyboard zones.
COLORS="$R,$G,$B,$R,$G,$B,$R,$G,$B,$R,$G,$B"

sleep 5s

# Apply keyboard lighting.
if "$LEGION_CMD" set \
    --effect Static \
    --colors "$COLORS" \
    --brightness Low; then

    echo "COSMIC theme: $THEME"
    echo "Keyboard accent updated to RGB($R, $G, $B)"
else
    echo "Failed to update keyboard lighting."
    exit 1
fi
