# Apple iOS Emoji - Oh My Font (OMF) Extension
# Author: Fuzail Mansuri (@fuzailmansuri)
# https://github.com/fuzailmansuri/omf-ios-emoji

(
    CFG_EMOJI="$(valof EMOJI 2>/dev/null)"
    [ -z "$CFG_EMOJI" ] && CFG_EMOJI="$(valof EMOJ 2>/dev/null)"
    [ "$CFG_EMOJI" = "false" ] && return

    ui_print '+ Apple iOS Emoji Extension'

    EMOJI_PRIMARY="IosEmoji.ttf"
    SRC_EMOJI=""

    # 1. Locate the iOS emoji font source
    for loc in "$OMFDIR/$EMOJI_PRIMARY" \
               "$OMFDIR/AppleColorEmoji.ttf" \
               "$OMFDIR/Emoji.ttf" \
               "$FONTS/$EMOJI_PRIMARY" \
               "$FONTS/AppleColorEmoji.ttf" \
               "$FONTS/Emoji.ttf"; do
        if [ -f "$loc" ]; then
            SRC_EMOJI="$loc"
            break
        fi
    done

    if [ -z "$SRC_EMOJI" ]; then
        SRC_EMOJI="$(find "$OMFDIR" -maxdepth 1 -type f -iname '*emoji*.[ot]tf' 2>/dev/null | head -n 1)"
    fi

    case "$SRC_EMOJI" in
        *.xz)
            ui_print '  Extracting iOS emoji archive...'
            tar xJf "$SRC_EMOJI" -C "$FONTS" 2>/dev/null || xz -dc "$SRC_EMOJI" > "$FONTS/$EMOJI_PRIMARY"
            SRC_EMOJI="$FONTS/$EMOJI_PRIMARY"
            ;;
    esac

    if [ ! -f "$SRC_EMOJI" ]; then
        ui_print '  Fetching iOS emoji font...'
        URL="https://raw.githubusercontent.com/fuzailmansuri/omf-ios-emoji/main/prebuilt/IosEmoji.ttf"
        curl -sL "$URL" -o "$FONTS/$EMOJI_PRIMARY" 2>/dev/null || \
            wget -qO "$FONTS/$EMOJI_PRIMARY" "$URL" 2>/dev/null
        [ -f "$FONTS/$EMOJI_PRIMARY" ] && SRC_EMOJI="$FONTS/$EMOJI_PRIMARY"
    fi

    [ -f "$SRC_EMOJI" ] || {
        ui_print '! iOS Emoji font file not found!'
        abort '! Place IosEmoji.ttf in /sdcard/OhMyFont and reflash.'
    }

    # 2. Install once as Emoji.ttf and symlink only existing system emoji fonts
    cp -f "$SRC_EMOJI" "$SYSFONT/Emoji.ttf"
    chmod 644 "$SYSFONT/Emoji.ttf"

    TARGET_LIST=""
    if [ -d "$ORISYSFONT" ]; then
        TARGET_LIST="$(find "$ORISYSFONT" -maxdepth 1 -type f -iname '*emoji*.[ot]t[fc]' -exec basename {} + 2>/dev/null | sort -u)"
    fi
    [ -z "$TARGET_LIST" ] && TARGET_LIST="NotoColorEmoji.ttf"

    ui_print '  Linking iOS emoji to system emoji targets...'
    for target_font in $TARGET_LIST; do
        [ "$target_font" = "Emoji.ttf" ] && continue
        ln -sf Emoji.ttf "$SYSFONT/$target_font"
    done

    # 3. Clean only downloaded emoji overrides (never nuke /data/fonts/config)
    rm -f /data/fonts/files/*Emoji*.ttf /data/fonts/files/*emoji*.ttf 2>/dev/null

    # 4. One-time post-install setup (no heavy per-boot /data/data scans or cache wipes)
    rm -f "$OMFDIR/.ios_emoji_init"
    rm -f "$OMFDIR/post-fs-data.d/00_ios_emoji_datafonts_purge.sh"

    mkdir -p "$OMFDIR/service.d"
    cat << EOF > "$OMFDIR/service.d/99_ios_emoji_service.sh"
#!/system/bin/sh
# Apple iOS Emoji - One-time GMS FontProvider disable (no per-boot lag)

[ -f "$OMFDIR/.ios_emoji_init" ] && exit 0

until [ "\$(getprop sys.boot_completed)" = "1" ]; do
    sleep 2
done

pm disable com.google.android.gms/com.google.android.gms.fonts.provider.FontsProvider 2>/dev/null
pm disable com.google.android.gms/com.google.android.gms.fonts.update.UpdateSchedulerService 2>/dev/null
rm -f /data/fonts/files/*Emoji*.ttf /data/fonts/files/*emoji*.ttf 2>/dev/null
rm -rf /data/user/0/com.google.android.gms/files/fonts/opentype/*emoji* 2>/dev/null
rm -rf /data/user_de/0/com.google.android.gms/files/fonts/opentype/*emoji* 2>/dev/null

touch "$OMFDIR/.ios_emoji_init"
EOF
    chmod +x "$OMFDIR/service.d/99_ios_emoji_service.sh"

    EMOJ=true
    ver ios-emoji
)
