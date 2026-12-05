#!/bin/sh

case "$(uname -m)" in
    x86_64) litsnow_multiarch=x86_64-linux-gnu litsnow_ld_abi=x86-64 ;;
    aarch64) litsnow_multiarch=aarch64-linux-gnu litsnow_ld_abi=AArch64 ;;
    *) litsnow_multiarch='' litsnow_ld_abi='' ;;
esac

litsnow_host_libva() {
    [ -n "$litsnow_ld_abi" ] || return 1
    litsnow_ld_cache=$(PATH="$PATH:/sbin:/usr/sbin" ldconfig -p 2>/dev/null) || return 1
    for litsnow_library in libva.so.2 libva-drm.so.2; do
        printf '%s\n' "$litsnow_ld_cache" \
            | grep -q "^[[:space:]]*$litsnow_library (libc6,$litsnow_ld_abi)" || return 1
    done
}

if ! litsnow_host_libva; then
    litsnow_libva_fallback="${this_dir:?}/usr/lib/libva-fallback"
    case ":${LD_LIBRARY_PATH-}:" in
        *":$litsnow_libva_fallback:"*) ;;
        *) LD_LIBRARY_PATH="$litsnow_libva_fallback${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" ;;
    esac
    export LD_LIBRARY_PATH
    if [ "${LIBVA_DRIVERS_PATH+x}" != x ]; then
        LIBVA_DRIVERS_PATH=/usr/lib/dri:/usr/lib64/dri
        if [ -n "$litsnow_multiarch" ]; then
            LIBVA_DRIVERS_PATH="$LIBVA_DRIVERS_PATH:/usr/lib/$litsnow_multiarch/dri"
        fi
        export LIBVA_DRIVERS_PATH
    fi
fi
