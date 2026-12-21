# Copyright (C) 2026 Rootiest
# SPDX-License-Identifier: AGPL-3.0-or-later
#
# Completions for export (conf.d/export.fish).
#
# Flags, then variable names to export or un-export.

complete -c export -s h -l help -d 'Show help'
complete -c export -s p -d 'List exported variables'
complete -c export -s n -d 'Remove the export property'
complete -c export -s f -d 'Export functions (not supported in fish)'
complete -c export -f -a '(set --names)' -d Variable
