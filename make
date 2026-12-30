#!/bin/bash

CWD=$(dirname "$(readlink -m "${BASH_SOURCE[0]}")")
PREFIX=${PREFIX:-/usr}
MANIFEST="${DESTDIR}${PREFIX}/share/nanolx/installed-files"

# generated files (rendered dist files, gzipped manpages) are built here
# instead of polluting the source tree
WORKDIR=$(mktemp -d "${TMPDIR:-/tmp}/nanolx-make.XXXXXX")
trap 'rm -rf "${WORKDIR}"' EXIT

_deb_version=$(sed -n '1s/.*(\([^)]*\)).*/\1/p' "${CWD}/debian/changelog")
if [[ ${_deb_version} =~ :([0-9.]+)\.([0-9]{8})- ]]; then
    version="${BASH_REMATCH[1]}"
    builddate="${BASH_REMATCH[2]}"
else
    _tag=$(git describe --tags --abbrev=0)
    version="${_tag//*-}"
    builddate="$(date +%Y%m%d)"
fi
codename=Solstice

APP_LANGUAGES="de"
LOCALEDIR="${PREFIX}/share/locale"
I18N_DOMAINS=(nanolx-utils nanolx-scripts)

dirs=(/etc/apt/apt.conf.d/
 /etc/dracut.conf.d/
 /etc/fastfetch/
 /etc/kmscon/
 /etc/xdg/
 ${PREFIX}/bin/
 ${PREFIX}/lib/
 ${PREFIX}/sbin/
 ${PREFIX}/share/applications/
 ${PREFIX}/share/bash-completion/completions/
 ${PREFIX}/share/nanolx/skel/bin
 ${PREFIX}/share/nanolx/sources.d/
 ${PREFIX}/share/nanolx/apt.d/
 ${PREFIX}/share/man/man1/
 ${PREFIX}/share/cockpit/branding/nanolx/
 ${PREFIX}/share/pixmaps)

BIN_SCRIPTS=(nanolx-gtksettings-kde
repokit)
SBIN_SCRIPTS=(nanolx-apt
 nanolx-apt-hook
 nanolx-backup
 nanolx-backup-helper-usb
 nanolx-ctx
 nanolx-orbit
 nanolx-pam-yubikey
 nanolx-refind
 nanolx-skel)
SCRIPTS_CONF=(citrix_hdx_config.json
 config.pl
 hugo-push.conf
 nanolx-apt.conf
 nanolx-backup-usb.rules
 nanolx-backup-usb.service
 nanolx-backup.service
 nanolx-backup.timer
 nanolx-orbit.conf
 repokit.conf
 yubikey-lock.rules)
BRANDING_FILES=(branding.css
favicon.ico
logo-large-ascii.txt
logo-large.png
logo.png)
ETC_FILES=(issue
issue.net
motd
nanolx.conf)
DIST_FILES=(Nanolx.knsv
 pulseaudio-dummy)
SKEL_CONF=(bash_logout
 bashrc
 bashstyle.custom
 conkyrc
 profile)
SKEL_BIN=(conky-on-second-screen)
APT_SOURCES=(debian
 deb-multimedia
 i2p
 liquorix
 mozilla
 nanolx
 winehq)
APT_CONF=(99-nanolx
 pinning)

create_dirs () {
    for dir in "${dirs[@]}"; do
        mkdir -p "${DESTDIR}${dir}"
    done
}

install () {
    case "${3}" in
        /* )    local dest="${DESTDIR}${3}" ;;
        *  )    local dest="${DESTDIR}${PREFIX}/${3}" ;;
    esac

    case "${2}" in
        /* )    local in="${2}" ;;
        *  )    local in="${CWD}/${2}" ;;
    esac

    mkdir -p "${dest}"

    case "${1}" in
        data )  cp "${in}" "${dest}/$(basename "${2}")" ;;
        bin  )  cp "${in}" "${dest}/$(basename "${2}")"
                chmod +x "${dest}/$(basename "${2}")" ;;
        dir  )  cp -r "${in}" "${dest}/" ;;
    esac

    mkdir -p "$(dirname "${MANIFEST}")"
    echo "${dest}/$(basename "${2}")" >> "${MANIFEST}"
}

finalize_manifest () {
    if [ -f "${MANIFEST}" ]; then
        sort -u "${MANIFEST}" -o "${MANIFEST}"
    fi
}

install_scripts () {
    for script in "${BIN_SCRIPTS[@]}"; do
        install bin "${CWD}/scripts/${script}" bin/
    done
    for script in "${SBIN_SCRIPTS[@]}"; do
        install bin "${CWD}/scripts/${script}" sbin/
    done
    for script in "${BIN_SCRIPTS[@]}" "${SBIN_SCRIPTS[@]}"; do
        if [ -f "${CWD}/man/${script}.1" ]; then
            gzip -c "${CWD}/man/${script}.1" > "${WORKDIR}/${script}.1.gz"
            install data "${WORKDIR}/${script}.1.gz" share/man/man1/
        fi
        if [ -f "${CWD}/completion/${script}" ]; then
            install data "${CWD}/completion/${script}" share/bash-completion/completions/
        fi
    done
}

install_scripts_conf () {
    for conf in "${SCRIPTS_CONF[@]}"; do
        install data "${CWD}/conf/${conf}" share/nanolx/
    done
}

install_utils () {
    local util name
    for util in "${CWD}/utils"/*; do
        name=$(basename "${util}")
        if [[ "${name}" == "nanolx-help.in" ]]; then
            cp "${util}" "${WORKDIR}/nanolx-help"
            sed -e "s/@VERSION@/${version}/g;s/@BUILDDATE@/${builddate}/g;s/@CODENAME@/${codename}/g" -i \
                "${WORKDIR}/nanolx-help"
            install bin "${WORKDIR}/nanolx-help" bin/
            if [ -f "${CWD}/man/nanolx-help.1" ]; then
                gzip -c "${CWD}/man/nanolx-help.1" > "${WORKDIR}/nanolx-help.1.gz"
                install data "${WORKDIR}/nanolx-help.1.gz" share/man/man1/
            fi
            if [ -f "${CWD}/completion/nanolx-help" ]; then
                install data "${CWD}/completion/nanolx-help" share/bash-completion/completions/
            fi
        elif [[ "${name}" == *.in ]]; then
            continue
        else
            install bin "${util}" bin/
        fi
    done
    for util in "${CWD}/utils"/*; do
        name=$(basename "${util}")
        [[ "${name}" == *.in ]] && continue
        if [ -f "${CWD}/man/${name}.1" ]; then
            gzip -c "${CWD}/man/${name}.1" > "${WORKDIR}/${name}.1.gz"
            install data "${WORKDIR}/${name}.1.gz" share/man/man1/
        fi
        if [ -f "${CWD}/completion/${name}" ]; then
            install data "${CWD}/completion/${name}" share/bash-completion/completions/
        fi
    done
}

install_skel () {
    for conf in "${SKEL_CONF[@]}"; do
        install data "${CWD}/skel/.${conf}" share/nanolx/skel/
    done
    for bin in "${SKEL_BIN[@]}"; do
        install bin "${CWD}/skel/bin/${bin}" share/nanolx/skel/bin/
    done
    install data "${CWD}/dist/bashstyle-ng_vendor.ini" /etc/
}

install_apt () {
    for source in "${APT_SOURCES[@]}"; do
        install data "${CWD}/apt/${source}.sources" share/nanolx/sources.d/
    done
    for conf in "${APT_CONF[@]}"; do
        install data "${CWD}/apt/${conf}" share/nanolx/apt.d/
    done
    install data "${CWD}/apt/99-nanolx-hooks" /etc/apt/apt.conf.d/
}

install_dist () {
    install data "${CWD}/dist/fonts.conf" /etc/dracut.conf.d/
    install data "${CWD}/dist/cockpit.desktop" share/applications/
    install data "${CWD}/dist/nanolx-logo.png" share/pixmaps/

    for dist in "${DIST_FILES[@]}"; do
        install data "${CWD}/dist/${dist}" share/nanolx/
    done
}

install_release () {
    # disguise our Debian as Nanolx
    for file in os-release kcm-about-distrorc issue issue.net; do
        cp "${CWD}/dist/${file}.in" "${WORKDIR}/${file}"
        sed -e "s/@VERSION@/${version}/g;s/@BUILDDATE@/${builddate}/g;s/@CODENAME@/${codename}/g" -i \
            "${WORKDIR}/${file}"
    done

    install data "${WORKDIR}/os-release" lib/
    install data "${WORKDIR}/kcm-about-distrorc" /etc/xdg/
    install data "${CWD}/dist/config.jsonc" /etc/fastfetch/
    install data "${CWD}/dist/kmscon.conf" /etc/kmscon/

    for conf in "${ETC_FILES[@]}"; do
        # issue and issue.net are rendered from .in templates into WORKDIR,
        # motd has no template and is installed as-is from dist/
        if [ -f "${WORKDIR}/${conf}" ]; then
            install data "${WORKDIR}/${conf}" /etc/
        else
            install data "${CWD}/dist/${conf}" /etc/
        fi
    done

    # branding for cockpit
    for file in "${BRANDING_FILES[@]}"; do
        install data "${CWD}/dist/${file}" share/cockpit/branding/nanolx/
    done
}

generate_pot () {
    local -a util_sources=() py_sources=()
    local util domain gen final
    mkdir -p "${CWD}/i18n"

    # python utils (nvlist, cleannames) are extracted with the python parser below
    for util in "${CWD}/utils"/*; do
        case "$(basename "${util}")" in
            nvlist|cleannames) py_sources+=("${util}") ;;
            *)                util_sources+=("${util}") ;;
        esac
    done

    for domain in "${I18N_DOMAINS[@]}"; do
        gen="${WORKDIR}/${domain}.pot"
        rm -f "${gen}"

        if [[ "${domain}" == "nanolx-utils" ]]; then
            xgettext -o "${gen}" -L shell --from-code=utf-8 \
                --package-name="Nanolx" --package-version="${version}" \
                --copyright-holder="Christopher Roy Bratušek <nano@jpberlin.de>" \
                --msgid-bugs-address="nano@jpberlin.de" \
                --keyword=error \
                "${util_sources[@]}" 2>/dev/null \
                || { echo "xgettext failed for utils (is gettext installed?)" >&2; exit 1; }
            if (( ${#py_sources[@]} > 0 )); then
                xgettext -L python --from-code=utf-8 --keyword=_ --join-existing \
                    -o "${gen}" "${py_sources[@]}" 2>/dev/null \
                    || { echo "xgettext failed for python utils (is gettext installed?)" >&2; exit 1; }
            fi
        else
            xgettext -o "${gen}" -L shell --from-code=utf-8 \
                --package-name="Nanolx" --package-version="${version}" \
                --copyright-holder="Christopher Roy Bratušek <nano@jpberlin.de>" \
                --msgid-bugs-address="nano@jpberlin.de" \
                --keyword=error \
                "${CWD}"/scripts/* 2>/dev/null \
                || { echo "xgettext failed for scripts (is gettext installed?)" >&2; exit 1; }
        fi

        # keep the maintainer header of the existing pot file
        final="${CWD}/i18n/${domain}.pot"
        if [[ -f "${final}" ]]; then
            { awk '/^$/{exit} {print}' "${final}"; echo; awk 'f{print} /^$/{f=1}' "${gen}"; } > "${final}.new"
            mv "${final}.new" "${final}"
        else
            mv "${gen}" "${final}"
        fi
    done
}

update_po () {
    local lang domain
    if [[ ! -f ${CWD}/i18n/nanolx-utils.pot || ! -f ${CWD}/i18n/nanolx-scripts.pot ]]; then
        echo "run './make pot' first!" >&2
        exit 1
    fi
    for lang in ${APP_LANGUAGES}; do
        mkdir -p "${CWD}/i18n/${lang}"
        for domain in "${I18N_DOMAINS[@]}"; do
            if [[ -f ${CWD}/i18n/${lang}/${domain}.po ]]; then
                msgmerge -q -o "${CWD}/i18n/${lang}/${domain}.po" \
                    "${CWD}/i18n/${lang}/${domain}.po" "${CWD}/i18n/${domain}.pot" >/dev/null \
                    || { echo "msgmerge failed for ${lang}/${domain}" >&2; exit 1; }
            else
                cp "${CWD}/i18n/${domain}.pot" "${CWD}/i18n/${lang}/${domain}.po"
            fi
        done
    done
}

generate_mo () {
    local lang domain
    local domains=("$@")
    (( ${#domains[@]} == 0 )) && domains=("${I18N_DOMAINS[@]}")
    if ! command -v msgfmt >/dev/null; then
        echo "warning: msgfmt not found (gettext not installed?), skipping translations" >&2
        return 0
    fi
    for lang in ${APP_LANGUAGES}; do
        mkdir -p "${WORKDIR}/${lang}"
        for domain in "${domains[@]}"; do
            msgfmt --output-file="${WORKDIR}/${lang}/${domain}.mo" \
                "${CWD}/i18n/${lang}/${domain}.po" \
                || { echo "msgfmt failed for ${lang}/${domain}" >&2; exit 1; }
        done
    done
}

install_i18n () {
    local lang domain
    local domains=("$@")
    (( ${#domains[@]} == 0 )) && domains=("${I18N_DOMAINS[@]}")
    generate_mo "${domains[@]}"
    for lang in ${APP_LANGUAGES}; do
        for domain in "${domains[@]}"; do
            [[ -f "${WORKDIR}/${lang}/${domain}.mo" ]] || continue
            install data "${WORKDIR}/${lang}/${domain}.mo" "${LOCALEDIR}/${lang}/LC_MESSAGES/"
        done
    done
}

uninstall () {
    if [ ! -f "${MANIFEST}" ]; then
        echo "no install manifest found at ${MANIFEST} - nothing to uninstall" >&2
        exit 1
    fi

    while IFS= read -r file; do
        if [ -e "${file}" ] || [ -L "${file}" ]; then
            rm -f "${file}"
            echo "removed ${file}"
        fi
    done < <(sort -u "${MANIFEST}")

    # remove directories created by create_dirs if now empty
    for dir in "${dirs[@]}"; do
        rmdir "${DESTDIR}${dir}" 2>/dev/null
    done
    rmdir "${DESTDIR}${PREFIX}/share/nanolx/skel" 2>/dev/null
    rmdir "${DESTDIR}${PREFIX}/share/nanolx" 2>/dev/null

    rm -f "${MANIFEST}"
    echo "uninstall complete"
}

case "${1}" in
    install)
        create_dirs
        install_scripts
        install_scripts_conf
        install_utils
        install_skel
        install_apt
        install_dist
        install_i18n
        finalize_manifest
    ;;
    install-release)
        install_release
        finalize_manifest
    ;;
    uninstall)
        uninstall
    ;;
    updateconf)
        install_scripts_conf
        finalize_manifest
    ;;
    scripts)
        install_scripts
        install_scripts_conf
        install_i18n nanolx-scripts
        finalize_manifest
    ;;
    utils)
        install_utils
        install_i18n nanolx-utils
        finalize_manifest
    ;;

    pot)
        generate_pot
    ;;
    po)
        update_po
    ;;
    clean )
        # remove legacy generated files from older versions of this script
        rm -f "${CWD}/man"/*.1.gz
        rm -f "${CWD}/dist/issue"
        rm -f "${CWD}/dist/issue.net"
        rm -f "${CWD}/dist/os-release"
        rm -f "${CWD}/dist/kcm-about-distrorc"
        rm -f "${CWD}"/i18n/*/*.mo
    ;;
    * )
        echo "
Nanolx (${version} ${builddate}) install script

usage:

[./]make clean      - clean up legacy generated files
[./]make install    - install everything
[./]make scripts    - only install system administration scripts (incl. configuration, manpages + completions)
[./]make updateconf - only update system administration scripts configuration
[./]make utils      - only install shell utilities (incl. manpages + completions)
[./]make uninstall  - uninstall everything recorded in ${PREFIX}/share/nanolx/installed-files
[./]make pot        - generate i18n/*.pot translation templates
[./]make po         - update i18n/<lang>/*.po from the templates (run pot first)
"
    ;;
esac
