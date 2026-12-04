
# What clap leaves out: the windows, workspaces, outputs, keyboards and
# surfaces there are now, asked of oriel as the line is completed.
_oriel_ctrl() {
    local cur=$2 prev=$3 kind= i socket=() words=()
    # The words after oriel-ctrl that are not options.
    for ((i = 1; i < COMP_CWORD; i++)); do
        case ${COMP_WORDS[i]} in
            -s | --socket)
                socket=(--socket "${COMP_WORDS[i + 1]}")
                ((i++))
                ;;
            -*) ;;
            *) words+=("${COMP_WORDS[i]}") ;;
        esac
    done
    case ${words[0]}:$prev in
        screenshot:-o | screenshot:--output) kind=outputs ;;
        keyboard:-d | keyboard:--device) kind=keyboards ;;
        surfaces:-w | surfaces:--window) kind=windows ;;
    esac
    if [[ -z $kind && $cur != -* ]]; then
        case ${words[0]}:${#words[@]} in
            workspace:1 | move-to:1) kind=workspaces ;;
            damage-hint:1) kind=surfaces ;;
            focus:1 | close:1 | minimize:1 | mode:2 | move-to:2) kind=windows ;;
            output:2)
                case ${words[1]} in
                    try | focus | remove) kind=outputs ;;
                esac
                ;;
        esac
    fi
    if [[ -z $kind ]]; then
        _oriel__ctrl "$@"
        return
    fi
    local name
    COMPREPLY=()
    while IFS=$'\t' read -r name _; do
        [[ $name == "$cur"* ]] && COMPREPLY+=("$(printf '%q' "$name")")
    done < <(oriel-ctrl "${socket[@]}" complete-names "$kind" 2>/dev/null)
}
complete -F _oriel_ctrl -o nosort -o bashdefault -o default oriel-ctrl
