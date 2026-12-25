# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later

# CATEGORY
#   01-file-and-directory
#
# COMPONENT
#   aliases/filesystem
#
# CLASSIFICATION
#   bypasses-shadow(wget), network
#
# SYNOPSIS
#   wget [args...]
#
# DESCRIPTION
#   Wraps wget so it resumes a partial download: it passes -c, unless you
#   name the output file with -O or --output-document. There wget would
#   append to whatever the file already holds; without -c it replaces it.
#
#   Opinionated component (C1): when disabled via __fish_config_op_aliases
#   or its aliases/filesystem sub-category (__fish_config_op_aliases_filesystem),
#   behaves exactly like bare command wget, with no -c.
#
# ARGUMENTS
#   args...  Arguments forwarded to standard wget
#
# EXIT STATUS
#   Standard wget exit status.
#
# EXAMPLE
#   wget https://example.com/image.iso
#   wget -O settings.conf https://example.com/settings.conf
#
# NOTES
#   With -c, a complete file is kept rather than fetched again. To replace
#   one that changed on the server, name it with -O or run command wget.
function wget --wraps='wget' --description 'Download files, resuming partial ones'
    # Opinionated guard (C1): fall back to bare command wget when disabled.
    if not __fish_config_op_enabled (status current-function)
        command wget $argv
        return $status
    end

    for arg in $argv
        test "$arg" = --; and break
        # -O alone, joined to its value or in a cluster (-qO-), and any
        # abbreviation of --output-document that wget accepts.
        if string match -rq '^(-[A-Za-z0-9]*O|--output-d)' -- $arg
            command wget $argv
            return $status
        end
    end

    command wget -c $argv
end
