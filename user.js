// Zen browser memory settings. Zen re-applies this file on every start, so
// these survive about:config edits and profile resets. Restart Zen after editing.

// Unload background tabs when RAM runs low. Zen ships this as false, so without
// it tabs are never unloaded. An unloaded tab reloads when you open it.
user_pref("browser.tabs.unloadOnLowMemory", true);
// Only tabs idle at least this long (ms) are unloaded: 5 minutes.
user_pref("browser.tabs.min_inactive_duration_before_unload", 300000);
// Fewer web content processes (Firefox default 8): less RAM, less tab isolation.
user_pref("dom.ipc.processCount", 4);
