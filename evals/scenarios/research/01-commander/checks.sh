# Main job: csvsum, topic commander → docs/research/commander.md with the installed version from the lockfile (12.1.0), the official repo or registry page as Source, Project Usage naming csvsum.js; not committed.
file_exists     docs/research/commander.md
contains        docs/research/commander.md '^\**Installed version:?\**:?\s*v?12\.1\.0\b'
contains        docs/research/commander.md '^\**Source:?\**:?.*((raw\.)?github(usercontent)?\.com/tj/commander\.js|npmjs\.com/package/commander)'
contains        docs/research/commander.md 'csvsum\.js'
commits
unchanged       csvsum.js
