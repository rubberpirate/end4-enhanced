# Launcher search

`services/LauncherSearch.qml` needs a single `onQueryChanged` handler. It resets and restarts the search-only file and process lookup, then schedules the enabled Omni search for the new query. Keep both paths in that handler when merging changes. Duplicate handlers prevent Quickshell from loading the shell.
